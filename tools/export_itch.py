"""Export the web build formatted for itch.io: a zip with index.html at its root, ready to upload as an HTML project.

Uses the "Web (itch)" preset in godot/export_presets.cfg: a release export without the `review` feature (so the
game reads levels.json, with no Record session button or review finish screen), single-threaded (itch needs no
special headers), with tests and the zz_* scratch scripts left out. Checks itch.io's HTML5 limits (1,000 files,
500 MB extracted, 200 MB per file, 240-character paths) and prints the zip and its SHA-256. Lands in a folder
outside the repository and never touches art/ or any asset. Nothing is uploaded.
Usage: python3 tools/export_itch.py [--godot PATH] [--out DIR]
"""

import argparse
import hashlib
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path

from export_review_web import ROOT, build_stamp, refuse_debug_flags

PRESET = "Web (itch)"
MAX_FILES, MAX_TOTAL, MAX_FILE, MAX_PATH = 1000, 500e6, 200e6, 240


def check_limits(site):
    files = [path for path in site.rglob("*") if path.is_file()]
    problems = []
    if len(files) > MAX_FILES:
        problems.append(f"{len(files)} files; itch.io allows {MAX_FILES}")
    if sum(path.stat().st_size for path in files) > MAX_TOTAL:
        problems.append("more than 500 MB extracted")
    for path in files:
        if path.stat().st_size > MAX_FILE:
            problems.append(f"{path.name} is over 200 MB")
        if len(str(path.relative_to(site))) > MAX_PATH:
            problems.append(f"{path.name}: path over {MAX_PATH} characters")
    if not (site / "index.html").exists():
        problems.append("no index.html at the root")
    return files, problems


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Path to the Godot executable")
    parser.add_argument("--out", help="Folder for the export and zip (default: a new temporary folder)")
    args = parser.parse_args()
    godot = args.godot or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    out = Path(args.out) if args.out else Path(tempfile.mkdtemp(prefix="totenbuch-itch-"))
    if ROOT in out.resolve().parents or out.resolve() == ROOT:
        parser.error("the export folder must be outside the repository")
    refuse_debug_flags()
    site = out / "totenbuch-itch-web"
    if site.exists():
        parser.error(f"{site} already exists; choose another --out")
    site.mkdir(parents=True)
    result = subprocess.run(
        [godot, "--headless", "--path", str(ROOT / "godot"), "--export-release", PRESET, str(site / "index.html")],
        capture_output=True, text=True)
    print(result.stdout + result.stderr)
    if result.returncode != 0 or not (site / "index.html").exists():
        raise SystemExit("The export failed; see the output above.")
    pack = (site / "index.pck").read_bytes()
    leaked = [name for name in (b"res://tests/", b"res://zz_") if name in pack]
    if leaked:
        raise SystemExit(f"The build holds files that must stay out: {leaked}")
    files, problems = check_limits(site)
    if problems:
        raise SystemExit("itch.io would refuse this build: " + "; ".join(problems))
    archive = out / "Totenbuch-itch-web.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zipped:
        for path in sorted(files):
            zipped.write(path, path.relative_to(site))
    commit, tree = build_stamp()
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print(f"Exported {site} ({len(files)} files)\nZip {archive} ({archive.stat().st_size / 1e6:.1f} MB)\n"
          f"SHA-256 {digest}\nBuild {commit[:8]} ({tree})")
    print("Upload the zip as an HTML project: tick 'This file will be played in the browser', "
          "and set the embed size (1280x720 or fullscreen button on).")


if __name__ == "__main__":
    main()
