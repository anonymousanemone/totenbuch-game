import importlib.util
from pathlib import Path
import unittest

SPEC = importlib.util.spec_from_file_location("check_report", Path(__file__).resolve().parents[1] / "tools" / "check_report.py")
check_report = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(check_report)

BASELINE = "  [player or unassigned] dangers/e39: 17 attempts (17 failure), 348293 ms total\n"
GOOD = "Written by claude-sonnet-5-5. Observed: E39 had 17 failures (T:1181). Interpretation: persistent."


class CheckReportTest(unittest.TestCase):
    def test_good_report_is_valid(self):
        self.assertEqual(check_report.check(GOOD, 1584, BASELINE), [])

    def test_cited_line_outside_trace(self):
        problems = check_report.check(GOOD + " See T:9000.", 1584, BASELINE)
        self.assertTrue(any("9000" in p for p in problems))

    def test_count_must_match_baseline(self):
        problems = check_report.check(GOOD.replace("17 failures", "40 failures"), 1584, BASELINE)
        self.assertTrue(any("e39" in p for p in problems))

    def test_findings_must_be_labelled(self):
        problems = check_report.check("claude-sonnet-5-5 says E39 had 17 failures.", 1584, BASELINE)
        self.assertTrue(any("labelled" in p for p in problems))

    def test_model_must_be_named(self):
        problems = check_report.check("Observed: E39 had 17 failures. Interpretation: x.", 1584, BASELINE)
        self.assertTrue(any("model" in p for p in problems))


if __name__ == "__main__":
    unittest.main()
