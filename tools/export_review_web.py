"""Export a stamped browser release or a desktop review build as a zip.

The `web` and `itch` targets use the same preset and ZIP layout. The `web` target opens every
playable level from the start. Both ZIPs can be served locally or uploaded to itch.io.
Usage: python3 tools/export_review_web.py [--target web|itch|macos|windows] [--godot PATH] [--out DIR]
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
    "web": {"preset": "Web (release)", "file": "index.html"},
    "macos": {"preset": "macOS (review)", "file": "Totenbuch.zip"},
    "windows": {"preset": "Windows (review)", "file": "Totenbuch.exe"},
}
README = {
    "web": """Totenbuch: browser build

1. Extract the ZIP into a folder.
2. On a Mac, double-click Play-on-Mac.command. It starts a local server and opens the game in your browser.
   (If macOS refuses, right-click the file, choose Open, and confirm. Python 3 must be installed.)
   Elsewhere, in a terminal inside the folder run:  python3 play_web.py
3. Keep the terminal window open while you play. Opening index.html directly will not work.

The map ends at Act II. Select View on a walk-only scene to explore it.
To record a session, press Record session on the title page before you play. Press Download trace on the
title page or Download playtrace on the finish screen. Your browser saves a file named totenbuch-trace-<id>.jsonl.
Send that file back. It holds clicks, drags, puzzle attempts and times, and nothing else. Closing the tab
before you download loses the recording.
Build: {commit} ({tree})
""",
    "macos": """Totenbuch: review build (macOS)

Extract the zip and open Totenbuch.app. The app is not signed: if macOS refuses to open it, right-click it,
choose Open, and confirm.

The map ends at Act II. Select View on a walk-only scene to explore it.
Press Record session on the title page before you play, then Download trace; the trace is saved as
totenbuch-trace-<id>.jsonl in your Downloads folder. Send that file back. It holds clicks, drags, puzzle
attempts and times, and nothing else.
Build: {commit} ({tree})
""",
    "windows": """Totenbuch: review build (Windows)

Extract the zip and run Totenbuch.exe. Windows may warn that the program is unsigned: choose More info, then Run anyway.

The map ends at Act II. Select View on a walk-only scene to explore it.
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
    """The full commit and whether the game or exporter has uncommitted changes."""
    try:
        dirty = bool(git("status", "--porcelain", "--untracked-files=all", "--",
                         "godot/", str(Path(__file__).resolve()), str(LAUNCHER)))
        return git("rev-parse", "HEAD"), "dirty" if dirty else "clean"
    except (OSError, subprocess.SubprocessError):
        return "unknown", "unknown"


def stamp_web(index, commit, tree, open_all):
    """Pass the build to the game as user arguments, which the trace header reads."""
    page = index.read_text()
    marker = '"args":[]'
    if marker not in page:
        raise SystemExit("index.html has no empty args list to stamp; the web template changed.")
    arguments = ["--", f"--playtest-commit={commit}", f"--playtest-tree={tree}"]
    if open_all:
        arguments.append("--playtest-open-all")
    index.write_text(page.replace(marker, '"args":' + json.dumps(arguments), 1))


def check_web_package(site, files):
    contents = (site / "index.pck").read_bytes()
    leaked = [name for name in (b"res://tests/", b"res://zz_") if name in contents]
    if leaked:
        raise SystemExit(f"The build holds files that must stay out: {leaked}")
    sizes = {path: path.stat().st_size for path in files}
    if len(files) > 1000 or sum(sizes.values()) > 500e6:
        raise SystemExit("The web build exceeds the itch.io limit of 1,000 files or 500 MB extracted.")
    for path, size in sizes.items():
        relative = path.relative_to(site)
        if size > 200e6 or len(str(relative)) > 240:
            raise SystemExit(f"{relative} exceeds the itch.io limit of 200 MB or 240 path characters.")


def main(default_target="web"):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=(*TARGETS, "itch"), default=default_target)
    parser.add_argument("--godot", help="Path to the Godot executable")
    parser.add_argument("--out", help="Folder for the export and zip (default: a new temporary folder)")
    args = parser.parse_args()
    is_itch = args.target == "itch"
    platform = "web" if is_itch else args.target
    target = TARGETS[platform]
    build_name = "itch-web" if is_itch else f"review-{platform}"
    godot = args.godot or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    out = Path(args.out) if args.out else Path(tempfile.mkdtemp(prefix="totenbuch-review-"))
    if ROOT in out.resolve().parents or out.resolve() == ROOT:
        parser.error("the export folder must be outside the repository")
    refuse_debug_flags()
    site = out / f"totenbuch-{build_name}"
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
    if platform == "web":
        stamp_web(site / "index.html", commit, tree, open_all=not is_itch)
        shutil.copy(LAUNCHER, site / "play_web.py")
        command = site / "Play-on-Mac.command"
        command.write_text(MAC_COMMAND)
        command.chmod(0o755)
    (site / "README.txt").write_text(README[platform].format(commit=commit[:8], tree=tree))
    files = sorted(path for path in site.rglob("*") if path.is_file())
    if platform == "web":
        check_web_package(site, files)
    archive = out / f"Totenbuch-{build_name}.zip"
    archive_root = Path() if platform == "web" else Path(site.name)
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zipped:
        for path in files:
            zipped.write(path, archive_root / path.relative_to(site))
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print(f"Exported {site}\nZip {archive} ({archive.stat().st_size / 1e6:.1f} MB)\nSHA-256 {digest}\nBuild {commit[:8]} ({tree})")


if __name__ == "__main__":
    main()
