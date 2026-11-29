## Writer and gameplay integration through the desktop playtest trace hooks.
extends SceneTree

const TRACE := preload("res://scripts/playtest_trace.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func expect(value: bool, label: String) -> void:
	print(("PASS " if value else "FAIL ") + label)
	if not value:
		failures += 1


func rows(path: String, name := "") -> Array:
	var result := []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var row = JSON.parse_string(line)
		if row is Dictionary and (name == "" or row.event == name):
			result.append(row)
	return result


func press(key: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	return event


func _run() -> void:
	var trace = root.get_node("PlaytestTrace")
	var flag := PackedStringArray(["--playtest-trace"])
	expect(TRACE.enabled(true, flag, false), "only an opted-in normal debug launch enables capture")
	expect(not TRACE.enabled(false, flag, false), "release gate stays closed")
	expect(not TRACE.enabled(true, [], false), "flag is required")
	expect(not TRACE.enabled(true, flag, true), "script gate stays closed")

	var id := "suite_" + Crypto.new().generate_random_bytes(8).hex_encode()
	var path := "user://playtrace/%s.jsonl" % id
	expect(TRACE.start(path, id), "new writer flushed the header")
	TRACE.open_visit("fixture", false)
	TRACE.attempt_open("pre_live")
	TRACE.attempt_end("quit")
	TRACE.attempt_open("played")
	TRACE.attempt_live("played")
	TRACE.attempt_live("played")
	TRACE.attempt_end("failure")
	TRACE.attempt_end("quit")
	var ends := rows(path, "attempt_end")
	expect(ends.size() == 2 and ends[0].outcome == "canceled" and ends[0].duration_ms == 0
		and ends[1].outcome == "failure", "pre-live attempts cancel and the first result wins")
	var live := rows(path, "attempt_live")
	expect(live.size() == 1 and ends[1].duration_ms == ends[1].elapsed_ms - live[0].elapsed_ms,
		"live is emitted once and duration matches the row timestamps")

	change_scene_to_file("res://scenes/dangers.tscn")
	await scene_changed
	await process_frame
	var level = current_scene
	level.hud.dismiss_intro()
	var visit := int(rows(path, "visit_open").back().visit_id)
	var encounter: Dictionary = level.ENCOUNTERS.filter(func(entry): return entry.id == "e31")[0]
	level._click_world(Vector2(-1000, -1000))
	expect(rows(path, "click").is_empty(), "clicking empty ground produces no click record")
	level.start_fight(encounter)
	level._unhandled_input(press(KEY_SPACE))
	expect(rows(path, "puzzle_action").is_empty(), "pre-live thrust produces no puzzle action")
	level.fight.open = 1.0
	level._focused = true
	level._update_fight(0.01)
	level._unhandled_input(press(KEY_SPACE))
	level._unhandled_input(press(KEY_SPACE))
	var actions := rows(path, "puzzle_action")
	expect(actions.size() == 1 and actions[0].control == "thrust",
		"only the accepted thrust is recorded")
	level.hud._hint()
	level.hud._hint()
	var help := rows(path, "hint_delivery")
	var requests := rows(path, "hint_request")
	expect(requests.size() == 2 and help.size() == 2 and requests[0].seq < help[0].seq
		and help[0].step != help[1].step, "HUD Hint logs request and distinct authored steps in order")
	level.hud._restart()
	var visits := rows(path, "visit_open")
	ends = rows(path, "attempt_end")
	expect(ends.back().outcome == "quit" and ends.back().reason == "restart"
		and ends.back().visit_id == visit and visits.back().visit_id != visit, "HUD Restart closes the old attempt and opens a fresh visit")
	level.hud.dismiss_intro()
	level._instant = true
	level.start_fight(encounter)
	level._update_fight(0.01)
	level.fight.lost = true
	level._disintegrate(encounter)
	level.leave_fight()
	expect(rows(path, "attempt_end").back().outcome == "failure", "Esc during Dangers loss preserves failure")
	level.start_fight(encounter)
	level._update_fight(0.01)
	level.end_fight()
	expect(rows(path, "attempt_end").back().outcome == "win", "finishing the Dangers rules records a win")
	level.take(level.ENCOUNTERS.filter(func(entry): return entry.id == "e38")[0], "ankh38")
	var endless: Dictionary = level.ENCOUNTERS.filter(func(entry): return entry.id == "e39")[0]
	level.start_fight(endless)
	level._update_fight(0.01)
	level._life_hit()
	level.leave_fight()
	var result: Dictionary = rows(path, "attempt_end").back()
	expect(result.outcome == "quit" and result.endless and result.successful_actions == 1,
		"ending an endless ankh fight reports quit and actions gained on this attempt")
	level.finished = true
	level.hud._hint()
	expect(rows(path, "hint_request").size() == 3 and rows(path, "hint_delivery").size() == 2,
		"a Hint press can produce no delivery")
	level.hud._menu()
	await scene_changed
	await process_frame
	expect(rows(path, "visit_end").back().reason == "menu", "HUD Menu ends the visit")

	var progress = root.get_node("Scroll")
	change_scene_to_file("res://scenes/prologue.tscn")
	await scene_changed
	await process_frame
	level = current_scene
	level.hud.dismiss_intro()
	level._debug_travel(1)
	var debug := rows(path, "debug_used")
	expect(debug.size() == 1 and debug[0].source == "prologue_travel" and level.part == 1,
		"Prologue debug travel marks the run")
	progress.restored.erase("prologue")
	var before := rows(path, "level_finish").size()
	root.push_input(press(KEY_T))
	var menu: DebugMenu = progress.get_child(0)
	menu._entries.get_child(-1).pressed.emit()
	await scene_changed
	await process_frame
	progress.finish("prologue")
	await scene_changed
	await process_frame
	debug = rows(path, "debug_used")
	var finishes := rows(path, "level_finish")
	expect(debug.size() == 2 and debug[0].seq == debug[0].first_debug_seq
		and debug[1].source == "debug_menu" and debug[1].first_debug_seq == debug[0].seq
		and debug[1].seq < finishes[before].seq, "debug menu records the effect after the first debug sequence")
	expect(finishes.size() == before + 2 and finishes[before].newly_restored and not finishes.back().newly_restored,
		"every finish is recorded and repeat restoration is marked")

	level = current_scene
	level.hud.dismiss_intro()
	level.mouth.take_adze()
	level.mouth.touch()
	level.mouth.leave()
	level.mouth.touch()
	for stroke in [0, 1]:
		while level.mouth.active and not level.mouth.stroke_done(stroke):
			level.mouth.strike(level.mouth.next_chip(stroke))
	var mouth_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "procession.opening_mouth")
	expect(mouth_ends.size() == 2 and mouth_ends[0].outcome == "quit" and mouth_ends[1].outcome == "win"
		and mouth_ends[0].attempt_id != mouth_ends[1].attempt_id, "carving quits and wins on distinct attempts")
	level.water.enter()
	level.water._complete()
	var water_end: Dictionary = rows(path, "attempt_end").back()
	expect(water_end.puzzle == "procession.water" and water_end.outcome == "win",
		"water records its win even though it exits without leave")

	change_scene_to_file("res://scenes/survival.tscn")
	await scene_changed
	await process_frame
	level = current_scene
	level.hud.dismiss_intro()
	var description_count := rows(path, "description").size()
	level.record("spell47_bird_shrine")
	var descriptions := rows(path, "description")
	expect(descriptions.size() == description_count + 1 and descriptions.back().entry == "spell47_bird_shrine",
		"the augmented shrine description records one entry")
	level.tables.start(52)
	level.tables.leave()
	var table_end: Dictionary = rows(path, "attempt_end").back()
	expect(table_end.puzzle == "survival.52" and table_end.outcome == "canceled",
		"leaving Survival's seat before the rules start cancels the attempt")
	level.hud._restart()
	level.hud.dismiss_intro()
	level.avatar.position.x = (level.VIGNETTE_59.x + level.VIGNETTE_59.y) / 2.0
	var action_count := rows(path, "puzzle_action").size()
	var click_count := rows(path, "click").size()
	level._crossings(level.avatar.position.x)
	expect(rows(path, "attempt_open").back().puzzle == "survival.59" and rows(path, "click").size() == click_count
		and rows(path, "puzzle_action").size() == action_count, "spell 59 walk-in opens without recording player action")
	var sequence_time: float = (level.LINE_ORDER.size() + 1) * (level.FLASH + level.FLASH_GAP) + level.FLASH
	Engine.time_scale = 8.0
	await create_timer(sequence_time + 0.3).timeout
	level._line59(level.LINE_ORDER[1])
	await create_timer(sequence_time + 0.3).timeout
	Engine.time_scale = 1.0
	var water_lives := rows(path, "attempt_live").filter(func(row): return row.puzzle == "survival.59")
	expect(water_lives.size() == 1, "spell 59 replay does not re-emit live")
	var last_visit := int(rows(path, "visit_open").back().visit_id)
	trace._exit_tree()
	var tail := rows(path).slice(-3)
	expect(tail[0].event == "attempt_end" and tail[0].outcome == "quit" and tail[1].event == "visit_end"
		and tail[1].visit_id == last_visit and tail[2].event == "terminal", "clean process exit closes attempt and visit before the terminal row")
	var previous := FileAccess.get_file_as_string(path)
	expect(not TRACE.start(path, id) and FileAccess.get_file_as_string(path) == previous,
		"capture refuses to replace an existing trace")
	DirAccess.remove_absolute(path)

	var failing := "user://playtrace/%s_failure.jsonl" % id
	expect(TRACE.start(failing, id), "failure fixture writes a header")
	TRACE.open_visit("procession", false)
	TRACE.attempt_open("abandoned")
	TRACE.attempt_live("abandoned")
	TRACE._file.close()
	current_scene.hud.dismiss_intro()
	current_scene.hud._hint()
	trace._exit_tree()
	expect(rows(failing, "terminal").is_empty() and rows(failing, "attempt_end").is_empty()
		and rows(failing, "attempt_live").size() == 1 and current_scene.hud._text != "",
		"post-header failure leaves the attempt and run incomplete while HUD still works")
	DirAccess.remove_absolute(failing)
	print("PLAYTEST TRACE REGRESSIONS OK" if failures == 0 else "PLAYTEST TRACE REGRESSIONS FAILED")
	quit(0 if failures == 0 else 1)
