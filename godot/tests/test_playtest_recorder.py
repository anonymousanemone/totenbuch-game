"""Exercise the recorder's warnings and status from an isolated checkout."""

import json
from pathlib import Path
import queue
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))
import playtest_recorder as recorder


class RecorderTests(unittest.TestCase):
    def setUp(self):
        fixture = tempfile.TemporaryDirectory(prefix="totenbuch-recorder-test-")
        self.addCleanup(fixture.cleanup)
        self.root = Path(fixture.name)
        (self.root / "godot").mkdir()
        self.source = self.root / "godot" / "project.godot"
        self.source.write_text("initial")
        self.git("init")
        self.git("add", ".")
        self.git("-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid",
                 "-c", "commit.gpgsign=false", "commit", "-m", "Initial")

    def git(self, *args):
        return subprocess.run(
            ["git", *args], cwd=self.root, check=True, capture_output=True,
            text=True, timeout=10, start_new_session=True,
        ).stdout.strip()

    def assert_dirty_warning(self):
        messages = []
        command = recorder.recording_command("Godot", self.root, messages.append)
        self.assertIsNone(command)
        self.assertIn("uncommitted changes", messages[0])
        command = recorder.recording_command("Godot", self.root, lambda _: True)
        self.assertIn("--playtest-tree=dirty", command)
        self.assertIn(f"--playtest-commit={self.git('rev-parse', 'HEAD')}", command)

    def test_clean_project_with_changes_outside_godot(self):
        for outside_change in [False, True]:
            if outside_change:
                (self.root / "notes.txt").write_text("observer notes")
            with self.subTest(outside_change=outside_change):
                command = recorder.recording_command("Godot", self.root, self.fail)
                self.assertIn("--playtest-tree=clean", command)
                self.assertIn("--playtest-trace", command)

    def test_unstaged_change(self):
        self.source.write_text("unstaged")
        self.assert_dirty_warning()

    def test_staged_change(self):
        self.source.write_text("staged")
        self.git("add", str(self.source))
        self.assert_dirty_warning()

    def test_untracked_file(self):
        (self.root / "godot" / "new.gd").touch()
        self.assert_dirty_warning()

    def test_missing_git_offers_cancel_or_unknown_recording(self):
        messages = []
        with patch.object(recorder.subprocess, "run", side_effect=FileNotFoundError):
            self.assertIsNone(recorder.recording_command("Godot", self.root, messages.append))
            command = recorder.recording_command("Godot", self.root, lambda _: True)
        self.assertIn("unknown", messages[0])
        self.assertIn("--playtest-tree=unknown", command)

    def test_launch_failure_reaches_status(self):
        updates = queue.SimpleQueue()
        recorder.record([str(self.root / "missing-godot")], updates)
        state, message = updates.get_nowait()
        self.assertEqual(state, "done")
        self.assertIn("Could not run", message)

    def test_launcher_reports_header_failure(self):
        updates = queue.SimpleQueue()
        recorder.record([sys.executable, "-c", f"print({(recorder.STOPPED + 'cannot open trace')!r})"], updates)
        self.assertIn("cannot open trace", updates.get_nowait()[1])
        self.assertIn("did not start", updates.get_nowait()[1])

    def test_readout_for_terminal_partial_and_stopped_traces(self):
        path = self.root / "trace.jsonl"
        announcement = recorder.STARTED + json.dumps({"path": str(path), "run_id": "fixture"})
        for terminal, stopped, complete in [
            ('{"event":"terminal"}\n', False, True),
            ('{"event":"terminal"}', False, False),
            ('{"event":"termin', False, False),
            ("", True, False),
        ]:
            with self.subTest(terminal=terminal, stopped=stopped):
                path.write_text('{"event":"header"}\n' + terminal)
                child = f"print({announcement!r})"
                if stopped:
                    child += f"\nprint({(recorder.STOPPED + 'cannot flush trace')!r})"
                updates = queue.SimpleQueue()
                recorder.record([sys.executable, "-c", child], updates)
                self.assertEqual(updates.get_nowait()[0], "recording")
                if stopped:
                    self.assertEqual(updates.get_nowait()[0], "stopped")
                state, message = updates.get_nowait()
                self.assertEqual(state, "done")
                self.assertTrue(message.startswith("Complete" if complete else "Incomplete"))
                self.assertIn(str(path), message)


if __name__ == "__main__":
    unittest.main()
