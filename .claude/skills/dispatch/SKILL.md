---
name: dispatch
description: How the main session sends work to the project's agents - sorts a request, a bulk list of edits or raw playtest notes into items, decides who does each, asks the author every open question first, writes the text the work will need, writes the Notion rows and handovers, starts the agents, fills in any text they left blank, and passes work between tech and QA automatically with a limit of three QA checks. Use whenever work is about to go to an agent, and whenever the author pastes a list of edits, fixes or playtest notes.
---

# Dispatching work to agents

The main session runs this skill, because only it can ask the author, create Notion rows, write shown text and start agents. An agent never runs it. Using it is the author's request to start the agents it names.

The author answers questions once, at the start. After that the work moves between agents without them, until it passes, needs a decision, or reaches the limit in section 6.

You may ask to commit or push (section 7), but do neither without a yes for that commit or push. Never decide for the author along the way.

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
| Any shown text: description, instruction, hint, feedback, caption | the main session writes it (section 4); if no code changes, it edits the JSON itself, then `team-qa` checks |
| Rule, balance or puzzle idea not yet designed | the main session drafts two or three options with `suggest-games` and `project-docs/gdd.md`; the author picks; then a build item |
| Look of a figure, effect, icon or screen | `team-art`; what it specifies becomes a build item. New art, an asset rebuild or a write to `art/` needs the author to name the item |
| Source or citation | the main session, with `cite-references` |
| Sound | the main session, with `make-sound`; the author judges by ear |
| Checking built work | `team-qa` |
| A cold playtest | `playtest-agent`: give it only the player type and card, never the item, a fix or a hint |
| A trace to explain | `game-agent` |
| A build to hand out | `export-agent` |
| A release on GitHub | `release-agent`, with a tag name (section 8) |

An item with two owners becomes two items, with the order stated. Text comes before the code that shows it, and design and art come before the build.

## 3. Ask everything first

Collect the questions for the whole list, then ask with `AskUserQuestion` (four a call, more calls if needed). Sources of questions:

- **Every item:** two possible readings, a figure or place that could be several, a conflict with an earlier decision or `AGENTS.md`, an unstated detail the player would notice that no sibling settles (`check-features` step 1), "all" or "most" without a list.
- **Observations:** which ones to act on, and how. Group similar ones.
- **Builds for `team-tech`:** start it with "Preflight: read only, change nothing. Return your questions, the details you would assume, and what you need from others." Ask those questions, then continue the same agent with the answers.
- **Wording of small fixes:** section 4.

Each question stands alone: the item, what you found, the options, your recommendation first. Don't ask what the repository, a named sibling or an earlier answer settles, and don't ask for tuning numbers (agents pick, name and report them). Items with no question need no permission: they go ahead. A clear short list may need no questions at all.

An item the author leaves undecided is not dispatched. Never set it to TBD unless they say TBD.

## 4. Text: predict it, send it, fill the gaps

The main session is Narrative. Tech agents never write shown text.

**Before the agent starts.** Work out every line the item will need: the instructions, success line, feedback, hints, descriptions, messages and journal text of a sibling mechanic are the checklist. Read `write-game-text`; also `write-hints-instructions` for instructions and hints, and `cite-references` if a line rests on a source. Write the lines and put them in the handover under **Text**: file, key, old words (if any), new words, when it shows, and `approved by the student, <date>` or `written by dispatch, not reviewed`.

**Whose approval:**

| Work | Wording |
|---|---|
| Small fix | Show the author the file, key, current line, new line and when it shows, and wait for a yes. If they change it, their words are final; point out a broken rule (too long, gives away the fix) once. |
| Large update: a new level or minigame, or anything `doc-updater` section 1 calls large | Send it without asking. Record every such line for the report (section 7). |
| Either, when the author gave the exact words | Already approved, unless they break a rule. |

Many small fixes together are not a large update. If a large update would reword a line the author wrote or approved before, ask about that line.

**When the agent comes back.** It copies the lines it was given and leaves the rest blank: the key wired in, its value `""`, and the key listed under **Text needed**. Then, before QA:

1. Write the missing lines with the same skills and the same approval rule.
2. Fill them in by editing the JSON only (`registry.json`, `puzzles.json`, `messages.json`, `journals.json`): values, never code, scenes or keys. If a line needs a different key or moment, send that back to the agent.
3. Search the changed files for values still `""`, run the level's text and hint suites, and add the lines to the handover's **Text** list.

## 5. Notion: rows and handovers

Handovers live only in Notion, on the item's own row in Totenbuch Tasks. Never write a file in `agent-team/handoffs/`: what is there is the course's record. Follow `write-notion`.

**Rows**

- Show the author the sorted list as a table (id, item, goes to, now or later, Notion row, Role). New rows and their Roles need a yes: ask once for the batch, together with the section 3 questions. For a request to do now, the request itself is the yes for its row.
- Reuse an existing row. Otherwise create one per item: **In progress** if it is dispatched now, **To do** if the author wants it later. Never create rows for observations they did not choose.
- Only the main session creates rows. `team-tech`, `small-fixes-agent` and `team-qa` write on the rows they are given; for `team-art`, the main session writes the handover from its report.

**Handovers.** Every pass adds one to the row, without being asked, above the Agent log, plus the log line `write-notion` section 4 asks for:

```
### Handover <n>: <From> → <To> (<date>)
- Use: the request in the author's words, their answers, the sibling to copy, the build (commit or working tree)
- Produce: what comes back
- Accepted when: what must hold
- Text: the lines of section 4, or "none"
- Evidence: what was run and seen
- Text needed: keys left blank, or "none"
- Check <n> of 3: pass or fail, and why (QA only)
```

- The main session writes the first one. It gives the agent the row's link and the same handover in its prompt.
- The agent that finishes writes the next one. If it did not, write it from its report before going on.
- Record as the author's decision only what the author actually said.
- If an agent has no working Notion tool, it returns the handover in its report and the main session writes it. If Notion itself is unavailable or over its limit, pass the handover on in the prompt, carry on, and write it later; list what is still missing in the report. Never fall back to a file.

Group items by level or shared script, about six small fixes to a group. Each item keeps its own row and its own count of checks. A `team-tech` build is a group of its own.

## 6. The tech and QA loop

Run it for every group that changes the game, without asking between steps:

1. **Build.** Start the agent with its rows and handovers. It finishes with a Tech → QA handover on each row.
2. **Fill the text** it left blank (section 4).
3. **Check.** Start `team-qa` with the same rows. It finishes with a QA → Tech handover on each: `Check <n> of 3`, pass or fail.
4. **Pass:** the item is done. **Fail:** send only the failed items back, and go round again. A failure that is only wording comes to the main session, not to tech.

An item fails when an **Accepted when** line is not met, a shown line differs from the handover's **Text** list, a line is still blank, or QA finds a blocker or major bug the change caused. Minor, cosmetic and older problems don't go round again: they are proposed rows (section 7).

**Limit: three QA checks per item.**

| QA's verdict | Next |
|---|---|
| Fails check 1 | back to the same agent |
| Fails check 2 | a small fix moves up to `team-tech`, with both QA handovers; a `team-tech` item goes back to it once more |
| Fails check 3 | stop and ask the author: what was tried, what still fails, and the options (accept as it is, change the request, undo it) |

- The count belongs to the item. A new handover, agent, group or name does not reset it; only a new decision from the author does.
- Stop before the limit if QA and tech disagree about what was asked, or the same failure comes back with no new idea. That is a question for the author.
- An agent may send an item to a different owner once ("not small"). A second time, ask the author.
- A question in an agent's report pauses that item only. Ask it, continue the same agent with the answer; it doesn't count as a check.
- Run one agent that edits the repository at a time, QA included: they share one working tree. Agents that only read can run alongside.
- Check each report against `git status` and the row before passing it on. Never pass on a claim of passing tests that the report does not show.

## 7. Close

1. Collect what agents found on the way (neighbour bugs, bigger tasks, minor defects) and ask once which should become Notion rows.
2. Update the rows: log lines, Outcome, and Done for what passed. A stopped item stays In progress with a blocker line.
3. If the work was large by `doc-updater`'s definition, run it.
4. Write the decision log entry (`log-decisions`).
5. Report by item: done (with the number of QA checks), waiting on the author, stopped at the limit, queued as To do, no action. Then guessed tuning values and what was not checked.
6. **List the text nobody approved.** After a large update, a table in chat of every line written without the author's approval: file and line number, key, the words, where it shows. Do this every time, however long; if there is none, say so.
7. **Ask to commit and push** when the work is ready: name the branch, the files and the message, and wait for the answer. A yes covers that commit only, and a push only if it was named. Never merge, open a pull request or push to `main` on it.

## 8. Release

Only when the author asks for a release. The dispatcher chooses the tag; `release-agent` only runs the script.

1. **Check it can go.** The work is committed and on `main` on GitHub, the checkout is that commit, and nothing is uncommitted. If not, say what is missing; merging is the author's.
2. **Choose the tag.** Look at the releases there are (`gh api repos/anonymousanemone/totenbuch-game/releases`) and continue their naming. Raise the first number for a new playable level or minigame, the second for anything else (`gold-1.0` → `gold-1.1`). Use the author's name if they gave one. Never reuse a tag.
3. **Ask.** Name the tag, the commit and what is new since the last release. The repository is public, so anyone can see and download a release: wait for a yes to that tag.
4. **Run it.** Start `release-agent` with the tag name and nothing else.
5. **Report** the release link and SHA-256, or what stopped it. A failing test becomes an item for section 1; after the fix, ask again.

## Checking

1. Every item in the author's message appears in the report.
2. No observation was built without the author choosing it, and every changed line of text is either approved or in the table of section 7.
3. Every pass between agents has a handover on its Notion row, no handoff file was made, and no item had more than three QA checks.
4. No shown text is left blank.
5. Notion records nothing as the author's decision that they did not say.
6. Nothing was committed or pushed without a yes.
