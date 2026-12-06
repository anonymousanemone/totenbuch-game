import importlib.util
from pathlib import Path
import tempfile
import json
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("trace_moments", ROOT / "tools" / "trace_moments.py")
moments = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(moments)


class Args:
    gap, burst_gap, burst_min, top = 30, 600, 5, 15


def trace(events):
    """Rows with a version 1 header and sequence numbers; each event is (elapsed_ms, kind, fields)."""
    rows = [{"event": "header", "format_version": 1, "run_id": "r1", "seq": 1, "elapsed_ms": 0}]
    for elapsed, kind, fields in events:
        rows.append({"event": kind, "elapsed_ms": elapsed, "level": "survival", "visit_id": 1, "seq": len(rows) + 1, **fields})
    return rows


def click(target, aimed=False):
    return {"target": target, "puzzle_action": aimed, "class": "x"}


class TraceMomentsTest(unittest.TestCase):
    def read(self, rows):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "t.jsonl"
            path.write_text("".join(json.dumps(row) + "\n" for row in rows), encoding="utf-8")
            return moments.read_trace(path)

    def test_attempt_counts_aimed_and_other_clicks(self):
        rows = self.read(trace(
            [(1000, "attempt_open", {"attempt_id": 1, "puzzle": "p"}), (1500, "attempt_live", {"attempt_id": 1, "puzzle": "p"})]
            + [(2000 + 100 * n, "click", click("caption")) for n in range(4)]
            + [(3000, "click", click("line", True)),
               (4000, "attempt_end", {"attempt_id": 1, "puzzle": "p", "outcome": "quit", "duration_ms": 3000})]))
        line = moments.attempt_lines("t", rows, moments.spans(rows))[0]
        self.assertIn("1 puzzle clicks, 4 other clicks", line)
        self.assertIn("waited 0.5 s", line)
        self.assertIn("median gap between puzzle inputs -", line)  # one puzzle input has no gap; caption clicks do not count

    def test_burst_found_and_slow_clicks_ignored(self):
        fast = [(2000 + 150 * n, "click", click("tree")) for n in range(6)]
        slow = [(9000 + 2000 * n, "click", click("tree")) for n in range(6)]
        rows = self.read(trace(fast + slow))
        lines = moments.burst_lines("t", rows, [], 600, 5, 15)
        self.assertEqual(len(lines), 1)
        self.assertIn("6 clicks", lines[0])
        self.assertIn("6 not puzzle clicks", lines[0])

    def test_gap_says_whether_the_avatar_moved(self):
        def sample(ms, x):
            return (ms, "position_sample", {"position": {"x": x, "y": 0}})
        still = self.read(trace([(1000, "click", click("a")), sample(11000, 5), sample(21000, 5), (41000, "click", click("b"))]))
        moved = self.read(trace([(1000, "click", click("a")), sample(11000, 5), sample(21000, 9), (41000, "click", click("b"))]))
        self.assertIn("stayed put", moments.gap_lines("t", still, [], 30, 15)[0])
        self.assertIn("avatar moved", moments.gap_lines("t", moved, [], 30, 15)[0])

    def test_input_gap_is_per_attempt(self):
        def attempt(start, step):
            return ([(start, "attempt_open", {"attempt_id": start, "puzzle": "p"})]
                    + [(start + step * n, "puzzle_action", {"control": "thrust", "target": "p"}) for n in range(1, 4)]
                    + [(start + step * 4, "attempt_end", {"attempt_id": start, "puzzle": "p", "outcome": "failure", "duration_ms": step * 4})])
        rows = self.read(trace(attempt(1000, 500) + attempt(20000, 4000)))
        lines = moments.attempt_lines("t", rows, moments.spans(rows))
        self.assertIn("median gap between puzzle inputs 0.5 s", lines[0])
        self.assertIn("median gap between puzzle inputs 4.0 s", lines[1])

    def test_reading_counts_descriptions_before_first_attempt(self):
        rows = self.read(trace(
            [(1000, "description", {"entry": "a"}), (1100, "description", {"entry": "a"}), (1200, "description", {"entry": "b"}),
             (2000, "attempt_open", {"attempt_id": 1, "puzzle": "p"}),
             (3000, "attempt_end", {"attempt_id": 1, "puzzle": "p", "outcome": "win", "duration_ms": 1000})]))
        self.assertIn("3 descriptions (2 distinct)", moments.reading_lines("t", rows, moments.spans(rows))[0])

    def test_reading_matches_a_puzzles_own_captions_anywhere(self):
        rows = self.read(trace(
            [(1000, "attempt_open", {"attempt_id": 1, "puzzle": "dangers.e37"}),
             (2000, "attempt_end", {"attempt_id": 1, "puzzle": "dangers.e37", "outcome": "failure", "duration_ms": 1000}),
             (3000, "description", {"entry": "caption_e37"}), (3100, "description", {"entry": "caption_e38"})]))
        line = moments.reading_lines("t", rows, moments.spans(rows))[0]
        self.assertIn("before: none; after: caption_e37", line)
        self.assertNotIn("caption_e38", line)


if __name__ == "__main__":
    unittest.main()
