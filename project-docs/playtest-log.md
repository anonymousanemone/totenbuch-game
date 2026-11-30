# Totenbuch Playtest Log

## November 29, 2026 · Desktop playtest

- **Test question.** The GDD asks whether a player who inspects figures before acting can solve puzzles without hints. The trace can show the order of recorded actions and Hint use.
- **Participant and consent.** One external player, with the author taking over for the final two Apep attempts. Before the run, the author asked for consent verbally and told the player the session would be recorded. The player's response and prior exposure are unrecorded.
- **Build and configuration.** Godot 4.7.2 desktop debug, commit `96d688390d0acb19c1a85974f182e63a43cb7fcf` plus uncommitted changes. Trace format 1. The build started from a save that already listed Procession and Dangers as restored. The debug build made all levels selectable. The trace records no debug shortcuts.
- **Trace.** Run `faec2d6d-b8ba-48a3-a4ba-f3981d1c633e`, 1,584 events, closed normally. Procession and Dangers each recorded a finish, followed by entry into Survival (lines 793, 1580 and 1582).
- **Observations.** The player opened figure descriptions before the first puzzle action in Procession and Dangers. Four Hint presses delivered four Standards sorting hints before the solve (lines 509–545).
- **Manually added observer note.** The external player tried E39 (Apep) 17 times without winning. The author took over because the fight was too hard, lost once, and won the final attempt. Keep all attempts in the timeline. Trace attempt IDs `61` and `62` are the author’s (lines 1549–1579). The trace records thrust inputs. It does not show how many waves the external player successfully pressed before losing progress.
- **Change and verification.** No change or verification run has been linked to this session yet.

The [tracker entry](https://app.notion.com/p/42867ab14ecf81508fd8cf2fe9fe746a) records the takeover. The [raw trace](telemetry/playtraces/faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl) lives in the local checkout and is Git-ignored.

### Deterministic baseline

The [saved baseline](telemetry/2026-11-29-faec2d6d-b8ba-48a3-a4ba-f3981d1c633e-summary.txt) reports attempt outcomes, durations, visit outcomes, descriptions and hints with trace line numbers. Lines 66 and 78 give the external player and author E39 counts. Lines 84–89 give the Standards Hint counts and deliveries.

The source JSONL has SHA-256 `87de2fd8c94fad8981547260c6e35c3d1149b9c1aabdf57329a372a0d0ef7750`. From the repository root, run this to reproduce the saved output.

```bash
cd project-docs/telemetry/playtraces
python3 ../../../tools/trace_summary.py \
  faec2d6d-b8ba-48a3-a4ba-f3981d1c633e.jsonl \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:61 \
  --author-attempt faec2d6d-b8ba-48a3-a4ba-f3981d1c633e:62
```
