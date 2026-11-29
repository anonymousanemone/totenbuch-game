"""Launch a desktop debug playtest and show where Godot saved the trace."""

import argparse
import json
from pathlib import Path
import queue
import shutil
import subprocess
import threading
import uuid

ROOT = Path(__file__).resolve().parents[1]
STARTED = "PLAYTEST_TRACE started "
STOPPED = "PLAYTEST_TRACE stopped: "


def provenance(root):
    def git(*args):
        return subprocess.run(
            ["git", *args], cwd=root, text=True, capture_output=True,
            check=True, timeout=10,
        ).stdout.strip()

    try:
        commit = git("rev-parse", "HEAD")
    except (OSError, subprocess.SubprocessError):
        return "", "unknown"
    try:
        status = git("status", "--porcelain", "--untracked-files=all", "--", "godot/")
    except (OSError, subprocess.SubprocessError):
        return commit, "unknown"
    return commit, "dirty" if status else "clean"


def launch_command(godot, root, run_id, commit, tree):
    return [
        godot, "--path", str(root / "godot"), "--", "--playtest-trace",
        f"--playtest-run-id={run_id}", f"--playtest-commit={commit}",
        f"--playtest-tree={tree}",
    ]


def trace_complete(path):
    try:
        with Path(path).open("rb") as trace:
            header = json.loads(trace.readline())
            if header.get("event") != "header":
                return False
            last = b""
            for last in trace:
                pass
        return last.endswith(b"\n") and json.loads(last).get("event") == "terminal"
    except (OSError, ValueError, AttributeError):
        return False


def record(command, updates):
    trace = None
    stopped = None
    try:
        with subprocess.Popen(
            command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, errors="replace",
        ) as game:
            for line in game.stdout:
                line = line.rstrip("\r\n")
                if line.startswith(STARTED):
                    trace = json.loads(line[len(STARTED):])
                    updates.put(("recording", f"Recording {trace['run_id']}\n{trace['path']}"))
                elif line.startswith(STOPPED):
                    stopped = line[len(STOPPED):]
                    updates.put(("stopped", f"Capture stopped. {stopped}"))
            code = game.wait()
    except (OSError, ValueError, KeyError) as error:
        updates.put(("done", f"Could not run the recorder. {error}"))
        return

    if trace is None:
        reason = stopped or f"Godot exited with status {code} before announcing a trace."
        updates.put(("done", f"Capture did not start. {reason}"))
        return
    complete = stopped is None and trace_complete(trace["path"])
    status = "Complete" if complete else "Incomplete"
    if stopped:
        status += f". Capture stopped. {stopped}"
    updates.put(("done", f"{status}\n{trace['run_id']}\n{trace['path']}"))


def confirm(tk, window, message):
    dialog = tk.Toplevel(window)
    dialog.title("Build provenance")
    dialog.transient(window)
    accepted = tk.BooleanVar(window, False)

    def accept():
        accepted.set(True)
        dialog.destroy()

    tk.Label(dialog, text=message, wraplength=420, justify="left", padx=16, pady=12).pack()
    buttons = tk.Frame(dialog, padx=12, pady=8)
    buttons.pack(fill="x")
    tk.Button(buttons, text="Record Anyway", command=accept).pack(side="left")
    cancel = tk.Button(buttons, text="Cancel", command=dialog.destroy)
    cancel.pack(side="right")
    cancel.focus_set()
    dialog.bind("<Escape>", lambda _event: dialog.destroy())
    dialog.grab_set()
    window.wait_window(dialog)
    return accepted.get()


def recording_command(godot, root, ask):
    commit, tree = provenance(root)
    warnings = {
        "dirty": "`godot/` has uncommitted changes. Keep a copy of the build used for this recording.",
        "unknown": "Git could not verify the Godot build. Build provenance is unknown.",
    }
    if tree in warnings and not ask(warnings[tree]):
        return None
    return launch_command(godot, root, uuid.uuid4().hex, commit, tree)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Path to the Godot executable")
    args = parser.parse_args()
    try:
        import tkinter as tk
    except ImportError:
        parser.error("this launcher needs a Python installation with tkinter")
    godot = args.godot or shutil.which("godot") or shutil.which("godot4")
    if not godot:
        macos = Path("/Applications/Godot.app/Contents/MacOS/Godot")
        if macos.is_file():
            godot = str(macos)

    window = tk.Tk()
    window.title("Totenbuch Playtest Recorder")
    status = tk.StringVar(window, "Ready")
    updates = queue.SimpleQueue()

    def play():
        if not godot:
            status.set("Godot could not be found. Launch the recorder with --godot and its executable path.")
            return
        command = recording_command(godot, ROOT, lambda message: confirm(tk, window, message))
        if command is None:
            status.set("Recording canceled.")
            return
        button.config(state="disabled")
        status.set("Waiting for Godot to start capture…")
        threading.Thread(target=record, args=(command, updates), daemon=True).start()
        window.after(100, poll)

    def poll():
        while not updates.empty():
            state, message = updates.get()
            status.set(message)
            if state == "done":
                button.config(state="normal")
                return
        window.after(100, poll)

    button = tk.Button(window, text="Record & Play", command=play)
    button.pack(anchor="w", padx=16, pady=(16, 8))
    # A selectable multiline status keeps long trace paths easy to copy.
    readout = tk.Text(window, width=68, height=5, wrap="char", state="disabled")
    readout.pack(fill="both", expand=True, padx=16, pady=(0, 16))

    def show_status(*_):
        readout.config(state="normal")
        readout.delete("1.0", "end")
        readout.insert("1.0", status.get())
        readout.config(state="disabled")

    status.trace_add("write", show_status)
    show_status()
    window.mainloop()


if __name__ == "__main__":
    main()
