"""Check a game-agent report against its trace files and the scripted baseline.

Fails (exit 1, "UNVALIDATED") when a cited line is past the end of the longest trace, a per-puzzle
count disagrees with the baseline, findings are not labelled, or the model is not named.
"""

import argparse
from pathlib import Path
import re
import sys

CITE = re.compile(r"(?:\bT:|\.jsonl:)(\d+)(?:\s*[–-]\s*(\d+))?")
BASELINE_ROW = re.compile(r"\[[^\]]+\] ([\w/.]+): (\d+) attempts? \(([^)]*)\)")
PUZZLE = re.compile(r"\b(e\d+|procession\.\w+)\b", re.IGNORECASE)
COUNT = re.compile(r"\b(\d+) (?:failed|failures?|attempts?|wins?|quits?)\b")
MODEL = re.compile(r"claude-[a-z0-9-]+|sonnet|haiku|opus", re.IGNORECASE)


def baseline_counts(text):
    """Map puzzle id to every count the baseline gives for it, across groups."""
    counts = {}
    for path, attempts, detail in BASELINE_ROW.findall(text):
        found = counts.setdefault(path.split("/")[-1].lower(), set())
        found.add(int(attempts))
        found.update(int(n) for n in re.findall(r"(\d+) \w+", detail))
    return counts


def check(report, trace_lines, baseline):
    problems = []
    for first, last in CITE.findall(report):
        for number in (first, last):
            if number and not 1 <= int(number) <= trace_lines:
                problems.append(f"cited line {number} is outside the trace (1-{trace_lines})")
    allowed = baseline_counts(baseline)
    for match in PUZZLE.finditer(report):
        puzzle = match.group(1).lower()
        if puzzle not in allowed:
            continue
        window = report[match.end(): match.end() + 120]
        found = COUNT.search(window)
        if found and int(found.group(1)) not in allowed[puzzle]:
            problems.append(f"{puzzle}: report says {found.group(1)}, baseline has {sorted(allowed[puzzle])}")
    lowered = report.lower()
    if "observed" not in lowered or "interpretation" not in lowered:
        problems.append("findings are not labelled observed and interpretation")
    if not MODEL.search(report):
        problems.append("the report does not name the model")
    return sorted(set(problems))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("traces", nargs="+", type=Path)
    parser.add_argument("--baseline", type=Path, required=True)
    args = parser.parse_args()
    lines = max(sum(1 for _ in trace.open(encoding="utf-8")) for trace in args.traces)
    problems = check(args.report.read_text(encoding="utf-8"), lines, args.baseline.read_text(encoding="utf-8"))
    if problems:
        print("UNVALIDATED")
        for problem in problems:
            print(f"- {problem}")
        return 1
    print("VALID")
    return 0


if __name__ == "__main__":
    sys.exit(main())
