"""Verify the recorder gate and the real process lifecycle with isolated Godot data."""

import json
import os
from pathlib import Path
import resource
import signal
import subprocess
import tempfile
import time

STARTED = "PLAYTEST_TRACE started "


def limit_trace_file():
    signal.signal(signal.SIGXFSZ, signal.SIG_IGN)
    resource.setrlimit(resource.RLIMIT_FSIZE, (450, 450))


def check(godot, project):
    with tempfile.TemporaryDirectory(prefix="totenbuch-trace-launch-") as home:
        base = [godot, "--headless", "--path", str(project)]

        def launch(*args, file_limit=False):
            result = subprocess.run(
                [*base, *args], env={**os.environ, "HOME": home}, capture_output=True,
                text=True, timeout=30, start_new_session=True,
                preexec_fn=limit_trace_file if file_limit else None,
            )
            errors = [
                line for line in result.stderr.splitlines()
                if "ERROR:" in line and 'Condition "ret != noErr"' not in line
            ]
            assert result.returncode == 0 and not errors, result.stdout + result.stderr
            return result.stdout

        launch("--quit-after", "3")
        assert not list(Path(home).rglob("*.jsonl")), "ordinary launch recorded a trace"
        print("PASS ordinary launch is inert")

        output = launch("--quit-after", "3", "--", "--playtest-trace")
        signal = next(line for line in output.splitlines() if line.startswith(STARTED))
        announcement = json.loads(signal[len(STARTED):])
        path = Path(announcement["path"])
        assert path.resolve().is_relative_to(Path(home).resolve()), path
        payload = path.read_bytes()
        rows = [json.loads(line) for line in payload.splitlines()]
        header, terminal = rows[0], rows[-1]
        assert payload.endswith(b"\n") and terminal["event"] == "terminal", rows
        assert header["event"] == "header" and header["run_id"] == announcement["run_id"], rows
        assert header["commit"] == "unknown" and header["tree"] == "unknown", header
        assert header["launch"] == "direct" and not header["dev_args"], header
        assert header["started_utc"].endswith("Z") and header["unlock_all"], header
        assert header["restored"] == [] and header["open_road"] is False, header
        print("PASS opt-in direct launch announces a complete trace with build and save fields")

        output = launch("--quit-after", "3", "--", "--playtest-trace", file_limit=True)
        signal_line = next(line for line in output.splitlines() if line.startswith(STARTED))
        limited_path = Path(json.loads(signal_line[len(STARTED):])["path"])
        limited_payload = limited_path.read_bytes()
        assert "PLAYTEST_TRACE stopped:" in output and limited_payload.endswith(b"\n")
        assert [json.loads(line)["event"] for line in limited_payload.splitlines()] == ["header"], limited_payload
        print("PASS a short write after the header rolls back to a complete prefix and stops capture")

        output = launch(
            "--quit-after", "3", "--", "--playtest-trace",
            f"--playtest-run-id={header['run_id']}",
        )
        assert "PLAYTEST_TRACE stopped:" in output and path.read_bytes() == payload, output
        print("PASS a collision leaves the first trace intact")

        (path.parent.parent / "scroll.cfg").write_text('[progress]\nrestored=["prologue","procession"]\n')
        output = launch(
            "--quit-after", "50", "--", "--playtest-trace",
            f"--playtest-commit={'a' * 40}", "--playtest-tree=dirty",
            "--level=prologue", "--view", "--record=/private/observer-folder",
        )
        signal = next(line for line in output.splitlines() if line.startswith(STARTED))
        recorded = Path(json.loads(signal[len(STARTED):])["path"]).read_text()
        header, *events = [json.loads(line) for line in recorded.splitlines()]
        assert header["dev_args"] and header["launch"] == "launcher" and header["tree"] == "dirty"
        assert header["restored"] == ["prologue", "procession"], header
        assert header["options"] == ["--playtest-trace", "--playtest-commit", "--playtest-tree", "--level", "--view", "--record"]
        assert "observer-folder" not in recorded
        assert events[0]["event"] == "visit_open" and events[0]["mode"] == "view"
        assert events[0]["level"] == "prologue" and events[-1]["event"] == "terminal"
        print("PASS option values stay private and the direct level opens a View visit")

        count = len(list(Path(home).rglob("*.jsonl")))
        output = launch("--script", "res://tests/playtest_trace_gate_probe.gd", "--", "--playtest-trace")
        assert "PLAYTEST TRACE SCRIPT PROBE OK" in output, output
        assert STARTED not in output and len(list(Path(home).rglob("*.jsonl"))) == count
        print("PASS script launch with the flag is inert")

        interrupted = path.with_name("interrupted.jsonl")
        with tempfile.TemporaryFile(mode="w+t") as log, subprocess.Popen(
            [*base, "--", "--playtest-trace", "--playtest-run-id=interrupted",
             "--level=procession", "--pour=0.0"], env={**os.environ, "HOME": home},
            stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
        ) as game:
            try:
                deadline = time.monotonic() + 10
                while game.poll() is None and time.monotonic() < deadline:
                    if interrupted.exists() and '"attempt_live"' in interrupted.read_text():
                        break
                    time.sleep(0.05)
                else:
                    log.seek(0)
                    raise AssertionError(log.read())
            finally:
                if game.poll() is None:
                    game.kill()
                    game.wait(timeout=5)
        events = [json.loads(line)["event"] for line in interrupted.read_text().splitlines()]
        assert "attempt_live" in events and "attempt_end" not in events and "terminal" not in events, events
        print("PASS killing an active game leaves the attempt and trace incomplete")
