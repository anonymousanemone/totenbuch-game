"""Test, export and publish a release: python3 tools/release.py TAG [--godot PATH]

Stops at the first problem, before anything is published. It needs a clean checkout of a commit that is
already on main on GitHub. The tag is created on GitHub together with the release.
"""

import argparse
import hashlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = "anonymousanemone/totenbuch-game"


def output(*command):
    """The command's output, or None if it failed."""
    result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True)
    return result.stdout.strip() if result.returncode == 0 else None


def stop(reason):
    raise SystemExit(f"RELEASE STOPPED: {reason}\nNothing was published.")


def run(step, *command):
    print(f"\n== {step}", flush=True)
    if subprocess.run(command, cwd=ROOT).returncode != 0:
        stop(f"{step} failed")


def require_clean():
    if output("git", "status", "--porcelain") != "":
        stop("the working tree has uncommitted changes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tag")
    parser.add_argument("--godot", help="Path to the Godot executable")
    args = parser.parse_args()
    tag = args.tag
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", tag) or output("git", "check-ref-format", f"refs/tags/{tag}") is None:
        stop(f"'{tag}' is not a usable tag name")
    godot = args.godot or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    if not Path(godot).exists():
        stop("Godot was not found; pass its executable with --godot")
    if shutil.which("gh") is None:
        stop("the GitHub CLI (gh) is not installed")

    require_clean()
    commit = output("git", "rev-parse", "HEAD")
    if output("gh", "api", f"repos/{REPO}", "--jq", ".permissions.push") != "true":
        stop(f"gh cannot write to {REPO}; check `gh auth status`")
    if output("gh", "api", f"repos/{REPO}/compare/main...{commit}", "--jq", ".status") not in ("identical", "behind"):
        stop(f"{commit[:8]} is not on main on GitHub")
    tags = output("gh", "api", f"repos/{REPO}/git/matching-refs/tags/{tag}", "--jq", ".[].ref")
    if tags is None:
        stop("the tags on GitHub could not be read")
    if f"refs/tags/{tag}" in tags.splitlines():
        stop(f"the tag {tag} already exists")

    print("\n== Import the project", flush=True)
    # Logs a known glow-shader diagnostic, so its exit code is not used; the tests catch a real failure.
    subprocess.run([godot, "--headless", "--path", "godot", "--import"], cwd=ROOT, capture_output=True)
    run("Python tests", sys.executable, "-m", "unittest", "discover", "-s", "tests")
    run("Game tests", sys.executable, "godot/tests/run_tests.py", "--godot", godot)
    out = Path(tempfile.mkdtemp(prefix="totenbuch-release-"))
    run("Export", sys.executable, "tools/export_review_web.py", "--target", "web", "--godot", godot, "--out", str(out))
    require_clean()   # the tests or the export changed a tracked file
    if output("git", "rev-parse", "HEAD") != commit:
        stop("the checked-out commit changed during the run")

    archive = (out / "Totenbuch-review-web.zip").rename(out / f"Totenbuch-{tag}-web.zip")
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    print("\n== Publish", flush=True)
    published = subprocess.run(
        ["gh", "release", "create", tag, str(archive), "--repo", REPO, "--target", commit, "--title", f"Totenbuch {tag}",
         "--notes", f"Browser build of `{commit[:8]}`. How to run it is in the zip's `README.txt`.\n\nSHA-256 `{digest}`"],
        cwd=ROOT)
    if published.returncode != 0:
        raise SystemExit(f"RELEASE NOT CONFIRMED: gh failed while publishing. Check https://github.com/{REPO}/releases "
                         f"for a draft or a partial release.\nZip {archive}")
    print(f"\nRELEASED {tag}\nhttps://github.com/{REPO}/releases/tag/{tag}\nCommit {commit}\nZip {archive}\nSHA-256 {digest}")


if __name__ == "__main__":
    main()
