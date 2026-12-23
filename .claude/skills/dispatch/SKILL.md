---
name: dispatch
description: How the main session sends work to the project's agents - sorts a request, a bulk list of edits or raw playtest notes into items, decides who does each, asks the author every open question first, drafts wording for approval, writes the Notion rows and handoffs, starts the agents, and passes work between tech and QA automatically with a limit of three QA checks. Use whenever work is about to go to an agent, and whenever the author pastes a list of edits, fixes or playtest notes.
---

# Dispatching work to agents

The main session runs this skill, because only it can ask the author, write to Notion and start agents. An agent never runs it. Using it is the author's request to start the agents it names.

The author answers questions once, at the start. After that the work moves between agents without them, until it passes, needs a decision, or reaches the limit in section 6.

Never commit, push or decide for the author along the way.

## 1. Split and sort

1. Split the message into items, one change or observation each. Keep the author's words and give each a short id (`goose-snap`). Merge duplicates and say which.
2. Mark what each item is:
   - **Request**: the author wants it done.
   - **Observation**: something a player did or said, or the author noticed, with no change asked for. It is not an order. Offer what could be done about it in section 3.
   - **Decision**: the author has not settled it, or it asks a question.
   - **No action**: praise, context, already fixed. List it in the report so nothing vanishes.
3. For playtest notes, keep what the player did apart from why. Use the participant's anonymous code only, never a name. If a trace file came with the notes, run `game-agent` on it first and sort its findings with the rest; the author's notes win where they disagree about what the author saw.
4. For each item, look before asking: search Totenbuch Tasks for the same object (`write-notion`), the decision log, and the code or JSON. Note an existing row, an earlier decision it would undo, and whether it is already done.

## 2. Who does it

| Item | Goes to |
|---|---|
| Small change to something built (`small-fixes`, "What counts as small") | `small-fixes-agent` |
| New minigame or level, shared code, refactor, a fix too big to be small | `team-tech` |
| Any shown text: description, instruction, hint, feedback, caption | the main session drafts it (section 4), then `small-fixes-agent` or `team-tech` puts it in |
| Rule, balance or puzzle idea not yet designed | `team-design` for options; the author picks; then a build item |
| Look of a figure, effect, icon or screen | `team-art`; what it specifies becomes a build item. New art, an asset rebuild or a write to `art/` needs the author to name the item |
| Source or citation | the main session, with `cite-references` |
| Sound | the main session, with `make-sound`; the author judges by ear |
| Checking built work | `team-qa` |
| A cold playtest | `playtest-agent`: give it only the player type and card, never the item, a fix or a hint |
| A trace to explain | `game-agent` |
| A build to hand out | `export-agent` |

An item with two owners becomes two items, with the order stated. Text comes before the code that shows it, and design and art come before the build.

## 3. Ask everything first

Collect the questions for the whole list, then ask with `AskUserQuestion` (four a call, more calls if needed). Sources of questions:

- **Every item:** two possible readings, a figure or place that could be several, a conflict with an earlier decision or `AGENTS.md`, an unstated detail the player would notice that no sibling settles (`check-features` step 1), "all" or "most" without a list.
- **Observations:** which ones to act on, and how. Group similar ones.
- **Builds for `team-tech`:** start it with "Preflight: read only, change nothing. Return your questions, the details you would assume, and what you need from others." Ask those questions, then continue the same agent with the answers.
- **Wording:** section 4.

Each question stands alone: the item, what you found, the options, your recommendation first. Don't ask what the repository, a named sibling or an earlier answer settles, and don't ask for tuning numbers (agents pick, name and report them). Items with no question need no permission: they go ahead. A clear short list may need no questions at all.

An item the author leaves undecided is not dispatched. Never set it to TBD unless they say TBD.

## 4. Wording: draft, approve, hand off

For every item that changes what a line says:

1. Read `write-game-text`; also `write-hints-instructions` for instructions and hints, and `cite-references` if the line rests on a source.
2. Draft it, and show the author the file, key, current line, new line, and when it shows. Offer a second version only when there is a real choice.
3. Ask for approval. If they change it, their words are final; point out a broken rule (too long, gives away the fix) once. Exact words the author already gave are approved unless they break a rule.
4. Put each approved line in the handoff under **Approved text**: file, key, old words, new words, "approved by the student, <date>". The agent copies it exactly. Only listed lines may change.

## 5. Notion and handoffs

**Notion**, following `write-notion`:

- Show the author the sorted list as a table (id, item, goes to, now or later, Notion row, Role). New rows and their Roles need a yes: ask once for the batch, together with the section 3 questions. For a request to do now, the request itself is the yes for its row.
- Reuse an existing row. Otherwise create one per item: **In progress** if it is dispatched now, **To do** if the author wants it later. Never create rows for observations they did not choose.
- The main session writes the rows, log lines, Done, Outcome. The agents have no Notion tools; they return the lines to write.
- If Notion is unavailable or over its limit, carry on, and list the rows still to write in the report.

**Handoffs** are written for every pass, without being asked. Use `team/defaults/handoff-template.md`, in `agent-team/handoffs/YYYY-MM-DD-<from>-to-<to>-<topic>.md`, and add `round: <n>` to the header for tech and QA notes.

- The main session writes the first one, `from: student`, to `tech`, `design`, `art` or `qa`. `small-fixes-agent` shares the `tech` role; name it in **Use**. Give the items in the author's words, their answers, the sibling to copy, **Approved text**, and what must hold in **Accepted when**.
- The agent that finishes writes the next one. If it did not, write it from its report before going on.
- **Student decision** holds only what the author actually said. Fill it from their answers; otherwise leave it empty.

Group items by level or shared script, about six small fixes to a group. A `team-tech` build is a group of its own.

## 6. The tech and QA loop

Run it for every group that changes the game, without asking between steps:

1. **Build.** Start the agent with the path of its handoff. It finishes with `tech-to-qa`, `round: 1`.
2. **Check.** Start `team-qa` with that note. It finishes with `qa-to-tech`, the same round, opening with `Verdict: pass` or `Verdict: fail` for each item.
3. **Pass:** the item is done. **Fail:** send only the failed items back; the next `tech-to-qa` note is one round higher.

An item fails when an **Accepted when** line is not met, a word was changed without approval, or QA finds a blocker or major bug the change caused. Minor, cosmetic and older problems don't go round again: they are proposed rows (section 7).

**Limit: three QA checks per item.**

| QA's verdict | Next |
|---|---|
| Fails check 1 | back to the same agent |
| Fails check 2 | a small fix moves up to `team-tech`, with both QA notes; a `team-tech` item goes back to it once more |
| Fails check 3 | stop and ask the author: what was tried, what still fails, and the options (accept as it is, change the request, undo it) |

- The count belongs to the item. A new note, agent, group or name does not reset it; only a new decision from the author does.
- Stop before the limit if QA and tech disagree about what was asked, or the same failure comes back with no new idea. That is a question for the author.
- An agent may send an item to a different owner once ("not small"). A second time, ask the author.
- A question in an agent's report pauses that item only. Ask it, continue the same agent with the answer; it doesn't count as a check.
- Run one agent that edits the repository at a time, QA included: they share one working tree. Agents that only read can run alongside.
- Check each report against `git status` and the notes on disk before passing it on. Never pass on a claim of passing tests that the report does not show.

## 7. Close

1. Collect what agents found on the way (neighbour bugs, bigger tasks, minor defects) and ask once which should become Notion rows.
2. Update the rows: log lines, Outcome, and Done for what passed. A stopped item stays In progress with a blocker line.
3. If the work was large by `doc-updater`'s definition, run it.
4. Run `python3 -m team validate` and `python3 -m team render`, since the board shows the handoffs.
5. Write the decision log entry (`log-decisions`).
6. Report by item: done (with the number of QA checks), waiting on the author, stopped at the limit, queued as To do, no action. Then guessed tuning values, what was not checked, and that nothing is committed.

## Checking

1. Every item in the author's message appears in the report.
2. No observation was built without the author choosing it, and no wording changed without an **Approved text** line.
3. Every pass between agents has a handoff note, and no item had more than three QA checks.
4. **Student decision** and Notion hold nothing the author did not say.
