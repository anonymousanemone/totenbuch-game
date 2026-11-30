"""Export the review build as a zip: a release export with the `review` feature, plus a README.

Targets: `web` (served from a local web server), `macos` or `windows` (a download to run). Presets are in
godot/export_presets.cfg and need the Godot export templates. The export lands in a folder outside the
repository and never touches art/ or any asset. The playable levels, the Record session button and the
finish screen come from godot/assets/levels_review.json, not from this script.
Usage: python3 tools/export_review_web.py [--target web|macos|windows] [--godot PATH] [--out DIR]
"""

import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGETS = {
    "web": {"preset": "Web (review)", "file": "index.html", "zip": "Totenbuch-review-web.zip"},
    "macos": {"preset": "macOS (review)", "file": "Totenbuch.zip", "zip": "Totenbuch-review-macos.zip"},
    "windows": {"preset": "Windows (review)", "file": "Totenbuch.exe", "zip": "Totenbuch-review-windows.zip"},
}
README = {
    "web": """Totenbuch: review build

1. Extract the whole folder.
2. On a Mac, double-click Play-on-Mac.command. It starts a local server and opens the game in your browser.
   (If macOS refuses, right-click the file, choose Open, and confirm. Python 3 must be installed.)
   Elsewhere, in a terminal inside the folder run:  python3 play_web.py
3. Keep the terminal window open while you play. Opening index.html directly will not work.

Only the scenes on the map that are not grayed out can be played; the others can be viewed.
To record a session, press Record session on the title page before you play. When you finish, or at any
time from the title page, press Download trace; your browser saves a file named totenbuch-trace-<id>.jsonl.
Send that file back. It holds clicks, drags, puzzle attempts and times, and nothing else. Closing the tab
before you download loses the recording.
Build: {commit} ({tree})
""",
    "macos": """Totenbuch: review build (macOS)

Extract the zip and open Totenbuch.app. The app is not signed: if macOS refuses to open it, right-click it,
choose Open, and confirm.

Only the scenes on the map that are not grayed out can be played; the others can be viewed.
Press Record session on the title page before you play, then Download trace; the trace is saved as
totenbuch-trace-<id>.jsonl in your Downloads folder. Send that file back. It holds clicks, drags, puzzle
attempts and times, and nothing else.
Build: {commit} ({tree})
""",
    "windows": """Totenbuch: review build (Windows)

Extract the zip and run Totenbuch.exe. Windows may warn that the program is unsigned: choose More info, then Run anyway.

Only the scenes on the map that are not grayed out can be played; the others can be viewed.
Press Record session on the title page before you play, then Download trace; the trace is saved as
totenbuch-trace-<id>.jsonl in your Downloads folder. Send that file back. It holds clicks, drags, puzzle
attempts and times, and nothing else.
Build: {commit} ({tree})
""",
}


LAUNCHER = ROOT / "tools/review_web_launcher.py"
MAC_COMMAND = """#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec python3 -B play_web.py
"""


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, text=True, capture_output=True, check=True).stdout.strip()


def refuse_debug_flags():
    """Stop before exporting if a debug switch is on in the source. The debug menu ([T]), unlock-all and the
    prologue's travel keys already exist only in a debug build, and this build is always a release export."""
    dangers = (ROOT / "godot/scripts/dangers/dangers.gd").read_text()
    if "const DEBUG_OPEN_ROAD := false" not in dangers:
        raise SystemExit("DEBUG_OPEN_ROAD is on in godot/scripts/dangers/dangers.gd; set it to false before exporting.")


def build_stamp():
    """The full commit and whether godot/ has uncommitted changes."""
    try:
        dirty = bool(git("status", "--porcelain", "--untracked-files=all", "--", "godot/"))
        return git("rev-parse", "HEAD"), "dirty" if dirty else "clean"
    except (OSError, subprocess.SubprocessError):
        return "unknown", "unknown"


def stamp_web(index, commit, tree):
    """Pass the build to the game as user arguments, which the trace header reads."""
    page = index.read_text()
    marker = '"args":[]'
    if marker not in page:
        raise SystemExit("index.html has no empty args list to stamp; the web template changed.")
    arguments = ["--", f"--playtest-commit={commit}", f"--playtest-tree={tree}"]
    index.write_text(page.replace(marker, '"args":' + json.dumps(arguments), 1))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=TARGETS, default="web")
    parser.add_argument("--godot", help="Path to the Godot executable")
    parser.add_argument("--out", help="Folder for the export and zip (default: a new temporary folder)")
    args = parser.parse_args()
    target = TARGETS[args.target]
    godot = args.godot or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    out = Path(args.out) if args.out else Path(tempfile.mkdtemp(prefix="totenbuch-review-"))
    if ROOT in out.resolve().parents or out.resolve() == ROOT:
        parser.error("the export folder must be outside the repository")
    refuse_debug_flags()
    site = out / f"totenbuch-review-{args.target}"
    if site.exists():
        parser.error(f"{site} already exists; choose another --out")
    site.mkdir(parents=True)
    result = subprocess.run(
        [godot, "--headless", "--path", str(ROOT / "godot"), "--export-release", target["preset"], str(site / target["file"])],
        capture_output=True, text=True)
    print(result.stdout + result.stderr)
    if result.returncode != 0 or not (site / target["file"]).exists():
        raise SystemExit("The export failed; see the output above.")
    commit, tree = build_stamp()
    if args.target == "web":
        stamp_web(site / "index.html", commit, tree)
    if args.target == "web":
        shutil.copy(LAUNCHER, site / "play_web.py")
        command = site / "Play-on-Mac.command"
        command.write_text(MAC_COMMAND)
        command.chmod(0o755)
    (site / "README.txt").write_text(README[args.target].format(commit=commit[:8], tree=tree))
    archive = out / target["zip"]
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zipped:
        for path in sorted(site.rglob("*")):
            if path.is_file():
                zipped.write(path, Path(site.name) / path.relative_to(site))
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print(f"Exported {site}\nZip {archive} ({archive.stat().st_size / 1e6:.1f} MB)\nSHA-256 {digest}\nBuild {commit[:8]} ({tree})")


if __name__ == "__main__":
    main()
