# Playtest notes: Skimmer, The Funeral Procession, run 25f927a11812f9683981b2dd

Condensed log (about 130 tool calls, about 12 minutes). Times are relative.

- 0:00 Title page. Clicked Record session; button became Download trace. Page already showed an old "trace is saved as ..." line before recording.
- 0:30 The scroll: Funeral Procession already selected ("You are here"). Play.
- 0:40 Intro dialog (Spells 1-15 ... [enter]). Skimmer: clicked [enter] only.
- 0:50 Pressed Left x20: nothing moved (keys sent as instant press/release). Expected walking; got none.
- 1:00 Clicked papyrus floor: avatar (right-most man) walked slowly left, camera scrolled. OK.
- 1:30 Clicked further left several times; walked past three women, Anubis sledge with pullers, a boat with the bier.
- 2:30 Clicked pullers (rope holders) of the Anubis sledge: no response, no text (twice). Clicked canopy frame, Anubis, bier: descriptions appear after the avatar walks there. Clicking a figure far away makes the avatar walk a long way before text appears; text arrived late.
- 3:30 Hint: "Look for the ox-driver in front of the processional boat, raising a whip." Useful nudge.
- 4:00 Walked further left; clicked priest with censer (description). Then ox-driver: text "Can you help us haul the bier? Heave with [space] when my whip falls. Wait for my count, then pull on each beat. Press [esc] to leave. Click the rope to take your place."
- 4:20 Clicked rope: avatar walked to it, camera moved, text lost "Click the rope" sentence.
- 4:40 Pressed space: "Ready...", then "and...", then "Heave!". Next press: "Too early. Heave as the whip falls." Then text reverted to the intro line and several presses gave no visible feedback at all.
- 5:30 Over about 60 presses: sometimes "That's it. Keep the beat.", often "Too early", "Too late", "Missed a beat". I could not read the beat from the picture: the whip and figures looked static between screenshots. Found by timing that hits repeat at roughly 2.2 s multiples, but could not hold it for a run. The ox drifted slightly across the screen, which may be progress, but no counter or progress cue.
- 12:00 Stuck, gave up the haul. Esc, then menu: went to title. Download trace: run id 25f927a11812f9683981b2dd.

## Report

- Player: Skimmer. Card: The Funeral Procession (spells 1-15). Run id 25f927a11812f9683981b2dd. Trace: project-docs/telemetry/playtraces/playtest-agent-trace-25f927a11812f9683981b2dd.jsonl (the page says it was saved as totenbuch-trace-25f927a11812f9683981b2dd.jsonl; I could not verify the file landed in that folder). About 130 actions, about 12 minutes. Only the first puzzle (haul the bier) was reached; not completed.
- Stuck: the haul rhythm game (see above). Tried pressing space after waits of 1 to 2 s, in bursts; got isolated hits but never a sustained run and never a success or failure end state. What I did to go on: nothing worked; left with Esc.
- Confused: (1) Left/Right arrow keys did nothing from the browser tool; clicking the papyrus worked. (2) The ox-driver was far left of the start and the pullers near the start (sledge with Anubis) looked like the obvious haul puzzle but did nothing when clicked. (3) After the first "Heave!" the screen did not tell me what the beat period was.
- Friction: walking is slow; each click at a far target means waiting 5 to 10 s. The "Click the rope to take your place" sentence disappears once the avatar arrives. Feedback after a press often reverts to the intro text with no "too early/late", so a miss is sometimes silent.
- Notes: the opening banner "Walk left and see what is wrong" is the only direction and works. The Hint named the ox-driver clearly. The intro dialog mentions arrow keys and clicking the papyrus. The rhythm cue ("when my whip falls") is a visual that I could not see change between screenshots; whether a human sees it is unknown. Unclear how many hits complete the haul and whether a miss resets the count.
- Browser/tool: key presses are instant press/release; screenshot latency is about 100 ms but tool calls are about 1 to 2 s apart, so a timing game may be unfairly hard to play with this tool. The first scroll-map load displayed an old "trace is saved" line before I pressed Record session.
