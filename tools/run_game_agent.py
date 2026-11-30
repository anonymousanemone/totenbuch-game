"""Run the game-agent on one trace within a time limit and a cost cap.

If the run times out, fails, or writes no report, the scripted baseline is published
instead, labelled "baseline only". A finished report is then checked by check_report.py.
"""

import argparse
from datetime import date
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
QUESTIONS = (
    "Answer these four questions: (1) where do the instructions, hints and feedback seem adequate, and where "
    "might the player need more guidance; (2) where does the player stall, hesitate or backtrack, and which of "
    "those could be ordinary exploration; (3) what kind of player is this in this session; (4) what is the "
    "highest-priority follow-up for the next playtest, and what evidence would tell a guidance problem from an "
    "execution problem. End with a section 'What the scripted baseline already gives, and what this agent adds'. "
    "Mark every claim as an observed action or an interpretation, cite trace lines as T:<line>, state what the "
    "trace cannot show, and name the model each subagent used. Write with the relative path given, and do not "
    "edit the Playtest Log."
)
TOOLS = ["Agent", "Read", "Grep", "Glob", "Bash(python3 tools/trace_summary.py:*)", "Bash(python3 -I tools/trace_summary.py:*)"]


def baseline(trace, authors):
    command = [sys.executable, "tools/trace_summary.py", str(trace)]
    for attempt in authors:
        command += ["--author-attempt", attempt]
    return subprocess.run(command, cwd=ROOT, capture_output=True, text=True, check=True).stdout


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("trace", type=Path)
    parser.add_argument("--author-attempt", action="append", default=[], metavar="RUN:ATTEMPT")
    parser.add_argument("--timeout", type=int, default=300, help="seconds (default 300)")
    parser.add_argument("--budget", default="0.50", help="USD cap per run (default 0.50)")
    args = parser.parse_args()
    trace = args.trace.resolve().relative_to(ROOT)
    run_id = trace.stem
    stem = f"project-docs/telemetry/{date.today().isoformat()}-{run_id}"
    report, summary, record = f"{stem}-game-agent-report.md", f"{stem}-summary.txt", f"{stem}-game-agent-run.json"
    (ROOT / summary).write_text(baseline(trace, args.author_attempt), encoding="utf-8")

    prompt = (
        f"Use the game-agent subagent, run in the foreground, and wait for it to finish. Give it the trace {trace}, "
        f"the matching entry in project-docs/playtest-log.md and these author attempts: {args.author_attempt}. "
        f"{QUESTIONS} Save the report to {report}."
    )
    command = ["claude", "-p", "--model", "claude-haiku-5-5", "--max-budget-usd", args.budget,
               "--output-format", "json", "--permission-mode", "acceptEdits", "--allowedTools", *TOOLS, "--", prompt]
    reason = ""
    try:
        done = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=args.timeout)
        (ROOT / record).write_text(done.stdout, encoding="utf-8")
        cost = json.loads(done.stdout).get("total_cost_usd", 0) if done.stdout.strip() else 0
        if done.returncode != 0 or not (ROOT / report).exists():
            reason = "the agent did not finish or wrote no report"
        elif cost > float(args.budget):
            reason = f"the run cost USD {cost:.3f}, over the USD {args.budget} cap"
    except subprocess.TimeoutExpired:
        reason = f"the run passed {args.timeout} seconds"
    if reason:
        text = (ROOT / summary).read_text(encoding="utf-8")
        (ROOT / report).write_text(f"BASELINE ONLY: {reason}. Scripted baseline output follows.\n\n{text}", encoding="utf-8")
        print(f"BASELINE ONLY ({reason}): {report}")
        return 1
    check = subprocess.run([sys.executable, "tools/check_report.py", report, str(trace), summary], cwd=ROOT, text=True)
    return check.returncode


if __name__ == "__main__":
    sys.exit(main())
