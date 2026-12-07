"""Summarize Totenbuch desktop trace events with source line numbers."""

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path


def read_trace(path):
    rows = []
    with path.open(encoding="utf-8") as trace:
        for number, line in enumerate(trace, 1):
            if not line.endswith("\n"):
                raise ValueError(f"{path}:{number}: partial JSONL row")
            try:
                row = json.loads(line)
            except json.JSONDecodeError as error:
                raise ValueError(f"{path}:{number}: {error.msg}") from error
            if not isinstance(row, dict) or row.get("seq") != number:
                raise ValueError(f"{path}:{number}: invalid event sequence")
            rows.append(row)
    if not rows or rows[0].get("event") != "header" or rows[0].get("format_version") not in (1, 2):
        raise ValueError(f"{path}: expected a version 1 or 2 trace header")
    if not rows[0].get("run_id"):
        raise ValueError(f"{path}: missing run ID")
    return rows


def cite(path, rows):
    return f"{path}:" + ",".join(str(row["seq"]) for row in rows)


def summarize(path, rows, author_attempts):
    header = rows[0]
    terminal = rows[-1]["event"] == "terminal"
    debug = [row for row in rows if row["event"] == "debug_used"]
    eligibility = "review consent and observer notes"
    if not terminal or header.get("dev_args") or debug:
        eligibility = "diagnostic only (incomplete or debug activity)"
    print(f"Run {header['run_id']} | build {header.get('commit', 'unknown')} "
          f"({header.get('tree', 'unknown')}) | {eligibility} | {cite(path, [header])}")
    if terminal:
        print(f"  Terminal: {rows[-1]['reason']} | {cite(path, rows[-1:])}")
    if debug:
        print(f"  Debug activity | {cite(path, debug)}")

    visits = defaultdict(list)
    attempt_ends = defaultdict(list)
    closed = {row["attempt_id"] for row in rows if row["event"] == "attempt_end"}
    for row in rows[1:]:
        if row["visit_id"]:
            visits[row["visit_id"]].append(row)
        if row["event"] == "attempt_end":
            actor = "author takeover" if row["attempt_id"] in author_attempts else "player or unassigned"
            attempt_ends[actor, row["level"], row["puzzle"]].append(row)
            print(f"  Attempt {row['attempt_id']} [{actor}] {row['level']}/{row['puzzle']} "
                  f"{row['outcome']} {row['duration_ms']} ms | {cite(path, [row])}")
        elif row["event"] == "attempt_open" and row["attempt_id"] not in closed:
            actor = "author takeover" if row["attempt_id"] in author_attempts else "player or unassigned"
            print(f"  Unfinished attempt {row['attempt_id']} [{actor}] {row['level']}/{row['puzzle']} "
                  f"| {cite(path, [row])}")

    print("  Puzzle totals by recorded attempt duration (includes time spent playing):")
    for (actor, level, puzzle), attempts in sorted(
        attempt_ends.items(), key=lambda item: -sum(row["duration_ms"] for row in item[1])
    ):
        durations = [row["duration_ms"] for row in attempts]
        outcomes = Counter(row["outcome"] for row in attempts)
        counts = ", ".join(f"{count} {outcome}" for outcome, count in sorted(outcomes.items()))
        print(f"    [{actor}] {level}/{puzzle}: {len(attempts)} attempts ({counts}), "
              f"{sum(durations)} ms total, {max(durations)} ms longest | {cite(path, attempts)}")

    for visit_id, events in visits.items():
        first, last = events[0], events[-1]
        finish = next((row for row in events if row["event"] == "level_finish"), None)
        outcome = "finished" if finish else "ended without finish" if last["event"] == "visit_end" else "open"
        evidence = [first, finish or last] if first != (finish or last) else [first]
        print(f"  Visit {visit_id} {first['level']} ({first['mode']}): {outcome} "
              f"| {cite(path, evidence)}")
        action = next((row for row in events if row["event"] == "puzzle_action"
                       or row.get("puzzle_action")), None)
        descriptions = [row for row in events if row["event"] == "description"
                        and (action is None or row["seq"] < action["seq"])]
        if action:
            print(f"    Descriptions before first action: {len(descriptions)} "
                  f"| {cite(path, [*descriptions, action])}")
        for event in ("hint_request", "hint_delivery"):
            hints = [row for row in events if row["event"] == event]
            source = cite(path, hints) if hints else f"{path}:{first['seq']}-{last['seq']}"
            print(f"    {event}: {len(hints)} | {source}")
        for row in events:
            if row["event"] == "hint_delivery":
                print(f"    Hint delivered for {row.get('puzzle', '')}, phase {row.get('phase', '')} "
                      f"| {cite(path, [row])}")
    print("  Limits: durations alone do not establish stalls. Thrust inputs do not establish wave hits.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("traces", nargs="+", type=Path)
    parser.add_argument("--author-attempt", action="append", default=[], metavar="RUN_ID:ATTEMPT_ID")
    args = parser.parse_args()
    try:
        takeovers = defaultdict(set)
        for label in args.author_attempt:
            run_id, _, attempt_id = label.rpartition(":")
            if not run_id or not attempt_id.isdecimal() or int(attempt_id) < 1:
                raise ValueError(f"invalid author attempt {label!r}, expected RUN_ID:ATTEMPT_ID")
            takeovers[run_id].add(int(attempt_id))

        traces = [(path, read_trace(path)) for path in args.traces]
        seen = set()
        for path, rows in traces:
            run_id = rows[0]["run_id"]
            if run_id in seen:
                raise ValueError(f"{path}: duplicate run ID {run_id}")
            seen.add(run_id)
            opened = {row["attempt_id"] for row in rows if row["event"] == "attempt_open"}
            if takeovers[run_id] - opened:
                raise ValueError(f"{path}: unknown author attempt IDs {sorted(takeovers[run_id] - opened)}")
        if takeovers.keys() - seen:
            raise ValueError(f"unknown author run IDs {sorted(takeovers.keys() - seen)}")
        for path, rows in traces:
            summarize(path, rows, takeovers[rows[0]["run_id"]])
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
