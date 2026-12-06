"""Count what trace_summary.py leaves to hand: click bursts, idle gaps, per-attempt detail and puzzle trends.

Read-only. Every line cites path:seq. Give the files of one session in play order.
"""

import argparse
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trace_summary import read_trace  # noqa: E402


def spans(rows):
    """Every attempt as a dict with its first and last row index; an unfinished one ends at the file's end."""
    opened, found = {}, []
    for index, row in enumerate(rows):
        kind = row["event"]
        if kind == "attempt_open":
            opened[row["attempt_id"]] = {"id": row["attempt_id"], "level": row["level"], "puzzle": row["puzzle"],
                                         "first": index, "live": None, "end": None}
        elif kind == "attempt_live" and row["attempt_id"] in opened:
            opened[row["attempt_id"]]["live"] = row
        elif kind == "attempt_end" and row["attempt_id"] in opened:
            span = opened.pop(row["attempt_id"])
            span.update(last=index, end=row)
            found.append(span)
    for span in opened.values():
        span["last"] = len(rows) - 1
        found.append(span)
    return sorted(found, key=lambda span: span["first"])


def inside(all_spans, index):
    return next((span for span in all_spans if span["first"] <= index <= span["last"]), None)


def label(row):
    return f"{row['event']} {row.get('target', '')}".strip()


def seconds(ms):
    return f"{ms / 1000:.1f} s"


def top(counter, count=3):
    return ", ".join(f"{name} x{n}" for name, n in counter.most_common(count))


def input_gap(body):
    """Median ms between inputs aimed at the puzzle (controls and clicks on puzzle targets), or None."""
    times = [row["elapsed_ms"] for row in body
             if row["event"] == "puzzle_action" or (row["event"] == "click" and row.get("puzzle_action"))]
    steps = [after - before for before, after in zip(times, times[1:])]
    return median(steps) if steps else None


def gap_text(gap):
    return "-" if gap is None else seconds(gap)


def attempt_lines(path, rows, all_spans):
    lines = []
    for span in all_spans:
        body = rows[span["first"]: span["last"] + 1]
        clicks = [row for row in body if row["event"] == "click"]
        aimed = sum(row.get("puzzle_action", False) for row in clicks)
        drags = Counter(row["result"] for row in body if row["event"] == "drag_release")
        controls = Counter(row["control"] for row in body if row["event"] == "puzzle_action")
        end = span["end"]
        waited = seconds(span["live"]["elapsed_ms"] - rows[span["first"]]["elapsed_ms"]) if span["live"] else "never live"
        lines.append(
            f"  Attempt {span['id']} {span['level']}/{span['puzzle']} {end['outcome'] if end else 'unfinished'} "
            f"{seconds(end['duration_ms']) if end else '-'} | waited {waited} before live | "
            f"{aimed} puzzle clicks, {len(clicks) - aimed} other clicks | controls: {top(controls, 4) or 'none'} | "
            f"median gap between puzzle inputs {gap_text(input_gap(body))} | "
            f"drags: {top(drags, 4) or 'none'} | {path}:{rows[span['first']]['seq']}-{rows[span['last']]['seq']}")
    return lines


def trend_lines(path, rows, all_spans):
    by_puzzle = defaultdict(list)
    for span in all_spans:
        if span["end"]:
            by_puzzle[span["level"], span["puzzle"]].append(span)
    lines = []
    for (level, puzzle), group in by_puzzle.items():
        streak = longest = 0
        for span in group:
            streak = 0 if span["end"]["outcome"] == "win" else streak + 1
            longest = max(longest, streak)
        text = f"  {level}/{puzzle}: {len(group)} attempts, longest run without a win {longest}"
        if len(group) >= 6:
            half = len(group) // 2
            first = median(span["end"]["duration_ms"] for span in group[:half])
            last = median(span["end"]["duration_ms"] for span in group[half:])
            text += f", median duration {seconds(first)} then {seconds(last)}"
            gaps = [[input_gap(rows[span["first"]: span["last"] + 1]) for span in part] for part in (group[:half], group[half:])]
            early, late = (median(g for g in part if g is not None) if any(g is not None for g in part) else None for part in gaps)
            text += f", median gap between inputs {gap_text(early)} then {gap_text(late)}"
        lines.append(f"{text} | {path}:{group[0]['end']['seq']},{group[-1]['end']['seq']}")
    return lines


def burst_lines(path, rows, all_spans, gap_ms, minimum, limit):
    runs, current = [], []
    for index, row in enumerate(rows):
        if row["event"] != "click":
            continue
        if current and row["elapsed_ms"] - rows[current[-1]]["elapsed_ms"] > gap_ms:
            runs.append(current)
            current = []
        current.append(index)
    runs.append(current)
    lines = []
    for run in sorted((run for run in runs if len(run) >= minimum), key=len, reverse=True)[:limit]:
        clicks = [rows[index] for index in run]
        steps = [b["elapsed_ms"] - a["elapsed_ms"] for a, b in zip(clicks, clicks[1:])]
        other = sum(not click.get("puzzle_action", False) for click in clicks)
        where = inside(all_spans, run[0])
        lines.append(
            f"  {len(run)} clicks in {seconds(clicks[-1]['elapsed_ms'] - clicks[0]['elapsed_ms'])}, median step "
            f"{median(steps):.0f} ms | {top(Counter(click['target'] for click in clicks))} | {other} not puzzle clicks | "
            f"{'attempt ' + str(where['id']) + ' ' + where['puzzle'] if where else 'no attempt open'} | "
            f"{path}:{clicks[0]['seq']}-{clicks[-1]['seq']}")
    return lines


def gap_lines(path, rows, all_spans, minimum_s, limit):
    events = [index for index, row in enumerate(rows) if row["event"] != "position_sample"]
    found = []
    for before, after in zip(events, events[1:]):
        length = rows[after]["elapsed_ms"] - rows[before]["elapsed_ms"]
        if length >= minimum_s * 1000:
            found.append((length, before, after))
    lines = []
    for length, before, after in sorted(found, reverse=True)[:limit]:
        places = {(row["position"]["x"], row["position"]["y"]) for row in rows[before:after] if row["event"] == "position_sample"}
        where = None if rows[before]["event"] == "attempt_end" else inside(all_spans, before)
        lines.append(
            f"  {seconds(length)} between '{label(rows[before])}' and '{label(rows[after])}' | avatar {'moved' if len(places) > 1 else 'stayed put'} | "
            f"{'inside attempt ' + str(where['id']) if where else 'between attempts'} | "
            f"{path}:{rows[before]['seq']}-{rows[after]['seq']}")
    return lines


def reading_lines(path, rows, all_spans):
    lines, seen = [], set()
    for span in all_spans:
        key = span["level"], span["puzzle"]
        if key in seen:
            continue
        seen.add(key)
        start = span["first"]
        while start > 0 and rows[start - 1]["event"] not in ("attempt_end", "visit_open", "level_finish"):
            start -= 1
        before = rows[start: span["first"]]
        described = [row["entry"] for row in before if row["event"] == "description"]
        journal = sum(row["event"] == "journal" and row.get("open") for row in before)
        token = span["puzzle"].split(".")[-1]
        named = [(index, row["entry"]) for index, row in enumerate(rows) if row["event"] == "description" and token in row["entry"]]
        early = [f"{entry} (seq {rows[index]['seq']})" for index, entry in named if index < span["first"]]
        late = [f"{entry} (seq {rows[index]['seq']})" for index, entry in named if index > span["first"]]
        own = ("none anywhere in the trace" if not named else
               f"before: {', '.join(early[:4]) or 'none'}; after: {', '.join(late[:4]) or 'none'}")
        lines.append(
            f"  {span['level']}/{span['puzzle']} first attempt {span['id']}: {len(described)} descriptions "
            f"({len(set(described))} distinct), {journal} journal opens since the last attempt or visit start | "
            f"descriptions with '{token}' in the entry name, {own} | {path}:{rows[start]['seq']}-{rows[span['first']]['seq']}")
    return lines


def report(path, rows, args):
    all_spans = spans(rows)
    out = [f"Run {rows[0]['run_id']} | {path}", "Attempts (puzzle clicks hit a puzzle target; other clicks did not)"]
    out += attempt_lines(path, rows, all_spans) or ["  none"]
    out.append("Per puzzle")
    out += trend_lines(path, rows, all_spans) or ["  none"]
    out.append(f"Click bursts (clicks at most {args.burst_gap} ms apart, at least {args.burst_min}, longest first)")
    out += burst_lines(path, rows, all_spans, args.burst_gap, args.burst_min, args.top) or ["  none"]
    out.append(f"Idle gaps of {args.gap} s or more between events (position samples ignored, longest first)")
    out += gap_lines(path, rows, all_spans, args.gap, args.top) or ["  none"]
    out.append("Reading before the first attempt at each puzzle (entries are matched by the puzzle id's last part, so a caption named differently is missed)")
    out += reading_lines(path, rows, all_spans) or ["  none"]
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("traces", nargs="+", type=Path)
    parser.add_argument("--gap", type=int, default=30, help="idle gap in seconds (default 30)")
    parser.add_argument("--burst-gap", type=int, default=600, help="largest step in a burst, ms (default 600)")
    parser.add_argument("--burst-min", type=int, default=5, help="fewest clicks in a burst (default 5)")
    parser.add_argument("--top", type=int, default=15, help="most bursts and gaps listed per file (default 15)")
    args = parser.parse_args()
    for path in args.traces:
        print("\n".join(report(path, read_trace(path), args)))
        print("Counts are computed from the rows; a burst or gap shows pace, not intent.\n")


if __name__ == "__main__":
    main()
