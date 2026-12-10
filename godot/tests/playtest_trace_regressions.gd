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


func ink(picture: Sprite2D) -> Vector2:
	var image := picture.texture.get_image()
	for y in range(0, image.get_height(), 4):
		for x in range(0, image.get_width(), 4):
			if image.get_pixel(x, y).a > 0.8:
				return picture.to_global(picture.get_rect().position + Vector2(x, y))
	return Vector2.INF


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
	expect(ends[0].reason == "left_before_start" and ends[1].reason == "lost",
		"an attempt end says why: left before it began, or lost")

	change_scene_to_file("res://scenes/dangers.tscn")
	await scene_changed
	await process_frame
	var level = current_scene
	level.hud.dismiss_intro()
	var visit := int(rows(path, "visit_open").back().visit_id)
	var encounter: Dictionary = level.ENCOUNTERS.filter(func(entry): return entry.id == "e31")[0]
	level._click_world(Vector2(-1000, -1000))
	expect(rows(path, "click").is_empty(), "clicking empty ground produces no click record")
	var creature: Sprite2D = level._picture(level.actors[encounter.foes[0]])
	level._click_world(ink(creature))
	var first_click: Dictionary = rows(path, "click").back()
	expect(first_click.class == "puzzle_affordance" and rows(path, "description").is_empty(),
		"creature click is recorded before the approach")
	expect(first_click.has("screen") and first_click.has("at") and first_click.screen.has("x"),
		"a click records the pointer in the window and on the scroll")
	level.avatar._process(100.0)
	level.avatar._process(0.1)
	expect(level.fight.get("e", {}).get("id", "") == "e31" and level.fight.get("waiting", false),
		"the click takes up the spear, and the fight waits for [enter]")
	level._unhandled_input(press(KEY_SPACE))
	expect(rows(path, "puzzle_action").is_empty(), "pre-live thrust produces no puzzle action")
	level.fight.open = 1.0
	level._focused = true
	level._unhandled_input(press(KEY_ENTER))
	expect(not level.fight.waiting, "[enter] begins the fight once the view is open")
	level._update_fight(0.01)
	level._unhandled_input(press(KEY_SPACE))
	level._unhandled_input(press(KEY_SPACE))
	var actions := rows(path, "puzzle_action")
	expect(actions.size() == 1 and actions[0].control == "thrust",
		"only the accepted thrust is recorded")
	level.fight.heka_on = true   # e31's Hint lines are its heka phase; the fight itself has none
	level.hud._hint()
	level.hud._hint()
	var help := rows(path, "hint_delivery")
	var requests := rows(path, "hint_request")
	expect(requests.size() == 2 and help.size() == 2 and requests[0].seq < help[0].seq
		and help[0].step != help[1].step, "HUD Hint logs request and distinct authored steps in order")
	expect(requests[0].puzzle == "e31", "a Hint request names the attempt it came in")
	level._creature_struck()
	level._damage_shake()
	var results := rows(path, "puzzle_result")
	expect(results[-2].target == "e31" and results[-2].result == "hit" and results[-1].result == "hurt",
		"the creature struck and the bearer bitten are recorded as results")
	expect(not rows(path, "message").is_empty(), "lines the HUD shows are recorded")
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
	var ankh: MoveableObject = level.objects["ankh38"]
	level._object_press = ankh
	level._object_press_screen = Vector2.ZERO
	var item_motion := InputEventMouseMotion.new()
	item_motion.position = Vector2(20.0, 0.0)
	level._carried_item_input(item_motion)
	var cancel_drag := InputEventAction.new()
	cancel_drag.action = "ui_cancel"
	cancel_drag.pressed = true
	level._carried_item_input(cancel_drag)
	var ankh_cancel: Dictionary = rows(path, "drag_cancel").back()
	expect(ankh_cancel.piece == "ankh38" and ankh_cancel.result == "restored",
		"Dangers carried-item drag cancellation records recovery")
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
	var position: Vector2 = level.avatar.position
	level._process(9.5)
	expect(rows(path, "position_sample").is_empty(), "a nine-second stall has no sample")
	level._process(0.5)
	level._process(10.0)
	var samples := rows(path, "position_sample")
	expect(samples.size() == 2 and samples[0].position == samples[1].position
		and samples[0].position.x == position.x and samples[0].position.y == position.y,
		"a stationary avatar is sampled every ten active seconds in level coordinates")
	level._process(9.5)
	level.hud._hint()
	level._process(0.5)
	expect(rows(path, "position_sample").size() == 2, "a logged click restarts the sample timer")
	level._process(9.0)
	level.hud.toggle_journal(true)
	level._process(15.0)
	level.hud.toggle_journal(false)
	level._process(9.5)
	expect(rows(path, "position_sample").size() == 2, "time in the Journal is excluded and exploration resumes with a fresh timer")
	level._debug_travel(1)
	var debug := rows(path, "debug_used")
	expect(debug.size() == 1 and debug[0].source == "prologue_travel" and level.part == 1,
		"Prologue debug travel marks the run")
	progress.restored.erase("prologue")
	var before := rows(path, "level_finish").size()
	var samples_before_debug := rows(path, "position_sample").size()
	root.push_input(press(KEY_T))
	var menu: DebugMenu = progress.get_child(0)
	TRACE.explore(10.0, level.avatar.position, level._trace_can_explore())
	expect(rows(path, "position_sample").size() == samples_before_debug,
		"the open debug menu suspends exploration sampling")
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
	var sample_count := rows(path, "position_sample").size()
	level.water.enter()
	level.water.begin()
	level._process(10.0)
	expect(rows(path, "position_sample").size() == sample_count, "no exploration samples while a rite holds the view")
	level.water._complete()
	var water_end: Dictionary = rows(path, "attempt_end").back()
	expect(water_end.puzzle == "procession.water" and water_end.outcome == "win",
		"water records its win even though it exits without leave")
	level._table_now()
	var offerings = level.offerings
	var blocked: String = offerings.pieces.keys().filter(func(piece): return not offerings.can_place(piece))[0]
	offerings._hold(blocked, "floor")
	var target: Vector2 = offerings.pieces[blocked].rect.get_center()
	expect(offerings.drop_at(target) == "toppled", "the blocked drop follows normal recovery")
	var releases := rows(path, "drag_release")
	var drags := rows(path, "drag_start")
	var blocked_release: Dictionary = releases.filter(func(row): return row.piece == blocked).back()
	var blocked_drag: Dictionary = drags.filter(func(row): return row.piece == blocked).back()
	expect(blocked_release.result == "toppled" and blocked_release.target == blocked
		and blocked_release.drag_id == blocked_drag.drag_id and blocked_release.start == blocked_drag.start
		and blocked_release.end.x == target.x and blocked_release.end.y == target.y,
		"the blocked drop records its piece, target, positions and result")
	offerings._hold(blocked, "floor")
	level.leave_table()
	var cancels := rows(path, "drag_cancel").filter(func(row): return row.piece == blocked)
	expect(cancels.size() == 1 and cancels[0].result == "restored" and cancels[0].target == "floor",
		"leaving the rite records recovery as a drag cancellation")
	var offering_end: Dictionary = rows(path, "attempt_end").filter(func(row): return row.puzzle == "procession.offerings").back()
	expect(cancels[0].seq < offering_end.seq, "the offering-table drag closes before its attempt")

	for pole in level.POLES:
		level.slot[pole] = level.SLOTS[pole].home
	level.slot["pole1"] = "emb_e2"
	level.slot["pole2"] = "emb_e1"
	level.solved.t2 = false
	level._render()
	level.in_standards = true
	TRACE.attempt_open("procession.standards")
	TRACE.attempt_live("procession.standards")
	level.act_slot("pole2")
	TRACE.drag_start("emb_e1", Vector2(10.0, 20.0))
	var pole_drop: Vector2 = level.sprite_rects[level.SLOTS["pole1"].home].get_center()
	level._drop_standard(pole_drop)
	var standard_release: Dictionary = rows(path, "drag_release").back()
	var standard_end: Dictionary = rows(path, "attempt_end").filter(func(row): return row.puzzle == "procession.standards").back()
	expect(standard_release.target == "pole1" and standard_release.result == "placed"
		and standard_release.seq < standard_end.seq,
		"the winning standards release is recorded before its attempt ends")

	level.bulls.enter()
	var plumes_origin: Vector2 = level.bulls._wrong
	level.bulls.press("plumes", plumes_origin)
	level.bulls.release(plumes_origin + Vector2(1000.0, 0.0))
	var plumes_release: Dictionary = rows(path, "drag_release").back()
	expect(plumes_release.target == "sacrifice" and plumes_release.result == "restored",
		"a missed plumes drop records its actual recovery target")
	level.bulls.press("plumes", plumes_origin)
	level.bulls.leave()
	var bulls_cancel: Dictionary = rows(path, "drag_cancel").back()
	var bulls_end: Dictionary = rows(path, "attempt_end").filter(func(row): return row.puzzle == "procession.bulls").back()
	expect(bulls_cancel.seq < bulls_end.seq, "the bulls drag closes before its attempt")
	level.bulls.enter()
	level.bulls.press("plumes", plumes_origin)
	level.bulls.release(level.bulls._right)
	plumes_release = rows(path, "drag_release").back()
	expect(plumes_release.target == "plumed_ox" and plumes_release.result == "placed",
		"a successful plumes drag records the ox as its target")
	level.bulls.leave()

	change_scene_to_file("res://scenes/survival.tscn")
	await scene_changed
	await process_frame
	level = current_scene
	level.hud.dismiss_intro()
	var ready_before_view: bool = level._ready_done
	var mode_before_view = level.mode
	var scroll = root.get_node("Scroll")
	var viewing_before: bool = scroll.viewing
	var keys_before_view: bool = level.avatar.keys
	scroll.viewing = true
	level._ready_done = false
	level.mode = level.Mode.WALK
	level.avatar.keys = true
	TRACE.open_visit("survival", true, level)
	var samples_before_view := rows(path, "position_sample").size()
	level._process(10.0)
	expect(rows(path, "position_sample").size() == samples_before_view + 1
		and rows(path, "position_sample").back().mode == "view",
		"Survival View samples exploration before its rites initialize")
	level.mode = level.Mode.MUMMY
	level._process(10.0)
	expect(rows(path, "position_sample").size() == samples_before_view + 1,
		"Survival minigames suspend exploration sampling in View")
	level.mode = level.Mode.WALK
	level.avatar.keys = false
	level._process(10.0)
	expect(rows(path, "position_sample").size() == samples_before_view + 1,
		"Survival View still suspends sampling when walking is disabled")
	scroll.viewing = viewing_before
	level._ready_done = ready_before_view
	level.mode = mode_before_view
	level.avatar.keys = keys_before_view
	TRACE.open_visit("survival", false, level)
	var description_count := rows(path, "description").size()
	level.record("spell47_bird_shrine")
	var descriptions := rows(path, "description")
	expect(descriptions.size() == description_count + 1 and descriptions.back().entry == "spell47_bird_shrine",
		"the augmented shrine description records one entry")
	level.breaths.give_sail(level.pieces.spell54_sail.texture)
	var sail: MoveableObject = level.breaths.carried.back()
	level.breaths.start_drag(sail, sail.sprite.global_position)
	level.breaths.drag(Vector2(-1000.0, -1000.0))
	level.breaths.drop(Vector2(-1000.0, -1000.0))
	var breath_release: Dictionary = rows(path, "drag_release").back()
	expect(breath_release.piece == "breath_sign" and breath_release.target == "avatar"
		and breath_release.result == "restored", "a Survival breath drag records recovery outside a hand")
	level.tables.start(52)
	level.tables.leave()
	var table_end: Dictionary = rows(path, "attempt_end").back()
	expect(table_end.puzzle == "survival.52" and table_end.outcome == "canceled",
		"leaving Survival's seat before the rules start cancels the attempt")
	var walk_mode = level.mode
	level.mode = level.Mode.MUMMY
	expect(not level._trace_can_explore(), "Survival minigame modes suspend exploration sampling")
	level.mode = walk_mode
	level.hud._restart()
	level.hud.dismiss_intro()
	Engine.time_scale = 8.0
	level._take_sceptres()
	level.tables.start(52)
	await _table_waiting(level)
	level.tables.begin_play()
	level.tables._lose()
	await create_timer(1.9).timeout
	expect(level.tables.g.is_empty() and level.mode == level.Mode.WALK, "a lost table game does not start again by itself")
	level._use("#spell52_altar", level.pieces.spell52_altar.global_position)
	var retry_deadline := Time.get_ticks_msec() + 4000
	while level.mode != level.Mode.TABLE and Time.get_ticks_msec() < retry_deadline:
		await process_frame
	await _table_waiting(level)
	level.tables.begin_play()
	level.tables.leave()
	var table_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "survival.52")
	expect(table_ends.size() == 3 and table_ends[1].outcome == "failure" and table_ends[2].outcome == "quit"
		and table_ends[1].attempt_id != table_ends[2].attempt_id, "entering the table again starts a fresh live attempt")
	TRACE.description("fixture_entry")
	TRACE.message("Scribe", "default", "the description's own line")
	expect(not rows(path, "message").any(func(row): return row.text == "the description's own line"),
		"a line said right after a description is not a message row")
	await create_timer(0.2, true, false, true).timeout    # real time, whatever the engine's time scale
	TRACE.message("Scribe", "default", "a later line")
	expect(rows(path, "message").any(func(row): return row.text == "a later line"), "a line said later is")
	level.hud._restart()
	level.hud.dismiss_intro()
	level._take_sceptres()
	level._enter_gate()
	var gate_deadline := Time.get_ticks_msec() + 4000
	while level.mode != level.Mode.MUMMY and Time.get_ticks_msec() < gate_deadline:
		await process_frame
	expect(level.mode == level.Mode.MUMMY, "the gate leads to a live spell 45 attempt")
	if level.mode == level.Mode.MUMMY:
		level._begin45()
		level.click_tm()
		level._leave45()
		var gate_end: Dictionary = rows(path, "attempt_end").back()
		expect(gate_end.puzzle == "survival.45" and gate_end.outcome == "quit",
			"leaving the live mummy game reports quit")
	level.hud._restart()
	level.hud.dismiss_intro()
	level._start57()
	level._begin57()
	level._leave57()
	await create_timer(0.8).timeout      # the man fades away and he stands where he was
	level._start57()
	level._begin57()
	level._water57(0.01)      # ([enter] that began it is let go)
	Input.action_press("ui_accept")
	level._water57(0.01)
	level._water57(0.01)
	Input.action_release("ui_accept")
	level._solve57()
	var water_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "survival.57")
	var lifts := rows(path, "puzzle_action").filter(func(row): return row.target == "survival.57")
	expect(water_ends.size() == 2 and water_ends[0].outcome == "quit" and water_ends[1].outcome == "win"
		and water_ends[0].attempt_id != water_ends[1].attempt_id and lifts.size() == 1,
		"spell 57 re-entry creates another attempt and records one action for the held lift")
	level.hud._restart()
	level.hud.dismiss_intro()
	var ready_time: float = level.ZOOM59 + level.FLASH
	level._enter59()
	expect(rows(path, "attempt_open").back().puzzle == "survival.59", "spell 59: a water line opens an attempt")
	Engine.time_scale = 8.0
	await create_timer(ready_time + 0.3).timeout
	Engine.time_scale = 1.0
	var water_lives := rows(path, "attempt_live").filter(func(row): return row.puzzle == "survival.59")
	expect(water_lives.size() == 1, "spell 59 goes live once the lines have flashed")
	var first_59_id: int = water_lives.back().attempt_id
	level._line59(level.LINE_ORDER[1])
	var spell59_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "survival.59")
	expect(not spell59_ends.is_empty() and spell59_ends.back().attempt_id == first_59_id
		and spell59_ends.back().outcome == "failure",
		"a wrong line ends spell 59's attempt as failure")
	level._enter59()
	Engine.time_scale = 8.0
	await create_timer(ready_time + 0.3).timeout
	Engine.time_scale = 1.0
	var second_59_id: int = rows(path, "attempt_live").filter(func(row): return row.puzzle == "survival.59").back().attempt_id
	for line in level.LINE_ORDER:
		level._line59(line)
	spell59_ends = rows(path, "attempt_end").filter(func(row): return row.puzzle == "survival.59")
	expect(not spell59_ends.is_empty() and spell59_ends.back().attempt_id == second_59_id and second_59_id != first_59_id
		and spell59_ends.back().outcome == "win",
		"solving spell 59 ends its live attempt as win")
	level.hud._restart()
	level.hud.dismiss_intro()
	level._enter59()
	Engine.time_scale = 8.0
	await create_timer(ready_time + 0.3).timeout
	Engine.time_scale = 1.0
	var last_visit := int(rows(path, "visit_open").back().visit_id)
	TRACE.drag_start("exit_probe", Vector2(4.0, 5.0))
	trace._exit_tree()
	var tail := rows(path).slice(-4)
	expect(tail[0].event == "drag_cancel" and tail[0].piece == "exit_probe"
		and tail[1].event == "attempt_end" and tail[1].outcome == "quit" and tail[2].event == "visit_end"
		and tail[2].visit_id == last_visit and tail[3].event == "terminal",
		"clean process exit closes the drag, attempt and visit before the terminal row")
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
	await _fields_fixture()
	await _alpha_controls(id)
	print("PLAYTEST TRACE REGRESSIONS OK" if failures == 0 else "PLAYTEST TRACE REGRESSIONS FAILED")
	quit(0 if failures == 0 else 1)


## Waits until the seated table game is ready for [enter]: the seat fade ends on a tween, so a fixed timer can win the race.
func _table_waiting(level) -> void:
	var deadline := Time.get_ticks_msec() + 4000
	while not level.tables.g.get("waiting", false) and Time.get_ticks_msec() < deadline:
		await process_frame


func _walk_round(scene) -> void:
	for i in 600:
		if scene.avatar.is_walking() or scene._balance_phase != "enter":
			break
		await process_frame
	for i in 80:
		scene.avatar._process(0.1)
	await process_frame
	await process_frame

## Counts, reasons, shown lines, Hint button changes and results, on a trace of their own.
func _fields_fixture() -> void:
	var counts_id := "suite_" + Crypto.new().generate_random_bytes(8).hex_encode()
	var path := "user://playtrace/%s.jsonl" % counts_id
	TRACE.start(path, counts_id)
	TRACE.open_visit("fixture", false)
	TRACE.attempt_open("empty")
	TRACE.attempt_live("empty")
	TRACE.attempt_end("failure")
	var ends := rows(path, "attempt_end")
	expect(ends.all(func(row): return row.actions == 0 and row.clicks == 0 and row.hints == 0 and row.messages == 0),
		"every attempt end carries its action, click, hint and message counts")
	TRACE.attempt_open("counted")
	TRACE.attempt_live("counted")
	TRACE.action("counted", "press")
	TRACE.click("counted_spot", "puzzle_affordance", true)
	TRACE.message("Scribe", "minigame", "Try again.")
	TRACE.hint_request()
	TRACE.attempt_end("win", {}, "counted")
	var counted: Dictionary = rows(path, "attempt_end").back()
	expect(counted.reason == "solved" and counted.actions == 1 and counted.clicks == 1 and counted.hints == 1
		and counted.messages == 1, "the counts and the default reason follow what happened in the attempt")
	TRACE.attempt_open("kept_reason")
	TRACE.attempt_live("kept_reason")
	TRACE.attempt_end("quit", {"reason": "left_after_table_complete"}, "kept_reason")
	expect(rows(path, "attempt_end").back().reason == "left_after_table_complete", "a reason a puzzle gives is kept")
	var before_message := rows(path, "message").size()
	TRACE.message("Scribe", "default", "")
	expect(rows(path, "message").size() == before_message, "an empty line is not a message row")
	TRACE.message("Scribe", "default", "x".repeat(300))
	var long_row: Dictionary = rows(path, "message").back()
	expect(long_row.chars == 300 and long_row.text.length() == TRACE.MESSAGE_CHARS and long_row.who == "Scribe",
		"a long line is cut to its first characters and keeps its length")
	var buttons_before := rows(path, "hint_button").size()
	TRACE.hint_button(false)
	TRACE.hint_button(false)
	TRACE.hint_button(true)
	TRACE.hint_button(true)
	var buttons := rows(path, "hint_button")
	expect(buttons.size() == buttons_before + 2 and buttons.back().enabled and not buttons[buttons.size() - 2].enabled,
		"the Hint button is recorded when it changes, not each time it is set")
	TRACE.result("fixture_target", "hit", {"n": 2})
	var outcome: Dictionary = rows(path, "puzzle_result").back()
	expect(outcome.target == "fixture_target" and outcome.result == "hit" and outcome.n == 2, "a puzzle result names its target and result")
	TRACE.close_visit("fixture")
	TRACE._file.close()
	TRACE._file = null
	DirAccess.remove_absolute(path)



## The alpha's controls: interleaved Prologue lessons, the balance and the Dangers fights waiting for [enter], held
## fight controls, and moving about the Journal.
func _alpha_controls(id: String) -> void:
	var path := "user://playtrace/%s_alpha.jsonl" % id
	expect(TRACE.start(path, id + "_alpha"), "alpha fixture writes a header")
	var progress = root.get_node("Scroll")
	var tutorial: bool = progress.tutorial
	progress.tutorial = false
	change_scene_to_file("res://scenes/prologue.tscn")
	await scene_changed
	await process_frame
	var scene = current_scene
	scene.hud.dismiss_intro()
	scene.avatar.set_process(false)
	scene.place("151de")
	var bl := "spell151de_mummy_left_beard"
	var br := "spell151de_mummy_right_beard"
	for piece in [bl, br, "spell152_water_jar"]:
		scene.record(piece)
	for pair in [[bl, "spell151de_mummy_left"], [br, "spell151de_mummy_right"]]:
		scene._pieces[pair[0]].follow()
		var grip: Vector2 = scene.figures[pair[0]].global_position
		scene._press(pair[0], grip)
		scene._drag_motion(grip + Vector2(0, -80))
		scene._drag_release(scene._head(pair[1]).get_center())
	var beard_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "prologue.beards")
	expect(scene.beards_done and beard_ends.size() == 2 and beard_ends[0].outcome == "quit" and beard_ends[1].outcome == "win",
		"a lesson left for another and taken up again records its win on a new attempt")

	scene.record(scene.LEANING)
	await _walk_round(scene)
	expect(rows(path, "attempt_live").back().puzzle != "prologue.balance", "the balance is not live before [enter]")
	scene._balance_input(press(KEY_SPACE))
	scene._balance_input(press(KEY_ENTER))
	var waiting := rows(path, "waiting_input")
	expect(waiting.size() == 2 and waiting[0].key == "Space" and waiting[1].key == "Enter"
		and waiting[0].puzzle == "prologue.balance", "keys before [enter] are recorded as waiting input")
	expect(rows(path, "attempt_live").back().puzzle == "prologue.balance", "[enter] makes the balance live")
	scene._balance.idle_time = 3.0
	scene._balance.line = scene._balance.band_center
	scene._balance_input(press(KEY_SPACE))
	expect(rows(path, "puzzle_action").back().target == "prologue.balance", "a balance press is a puzzle action")
	scene._balance_input(press(KEY_ESCAPE))
	await create_timer(scene.PUSH_TIME + 0.4).timeout
	scene.record(scene.LEANING)
	await _walk_round(scene)
	scene._balance_input(press(KEY_ENTER))
	scene._balance.line = 0.0
	scene._balance.band_center = 0.9
	scene._balance_input(press(KEY_SPACE))
	await process_frame
	await process_frame
	var balance_ends := rows(path, "attempt_end").filter(func(row): return row.puzzle == "prologue.balance")
	expect(balance_ends.size() == 2 and balance_ends[0].outcome == "quit" and balance_ends[1].outcome == "fail"
		and balance_ends[0].attempt_id != balance_ends[1].attempt_id, "every balance attempt is recorded, a retry on its own")

	var hud = scene.hud
	hud.add_journal_entry("First", "", null, "fixture_first")
	hud.add_journal_entry("Second", "", null, "fixture_second")
	hud.toggle_journal(true)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var entry := "fixture_first"
	hud._journal_entries[entry].node.gui_input.emit(click)
	hud._input(press(KEY_LEFT))
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	hud._journal_scroll.gui_input.emit(wheel)
	hud.toggle_journal(false)
	var scrolls := rows(path, "journal_scroll")
	expect(rows(path, "journal_select").back().entry == entry and scrolls.size() == 2
		and scrolls[0].control == "left" and scrolls[1].control == "wheel_down", "choosing and scrolling in the Journal is recorded")
	progress.tutorial = tutorial

	change_scene_to_file("res://scenes/dangers.tscn")
	await scene_changed
	await process_frame
	scene = current_scene
	scene.hud.dismiss_intro()
	scene._instant = true
	for fight_id in ["e31", "e32"]:
		var e: Dictionary = scene.ENCOUNTERS.filter(func(entry): return entry.id == fight_id)[0]
		scene.start_fight(e, true)
		scene.fight.open = 1.0
		scene._focused = true
		scene._unhandled_input(press(KEY_UP))
		scene._unhandled_input(press(KEY_ENTER))
		scene._update_fight(0.01)
		for k in [KEY_UP, KEY_LEFT, KEY_SHIFT]:
			scene._unhandled_input(press(k))
		scene.leave_fight()
	var fight_waits := rows(path, "waiting_input").filter(func(row): return row.puzzle in ["e31", "e32"])
	expect(fight_waits.size() == 4 and fight_waits[0].key == "Up", "a key before a fight's [enter] is recorded as waiting input")
	var controls := {}
	for row in rows(path, "puzzle_action").filter(func(row): return row.target in ["e31", "e32"]):
		controls[row.target] = controls.get(row.target, []) + [row.control]
	expect(controls.get("e31", []) == ["move", "heka"] and controls.get("e32", []) == ["move", "turn", "heka"],
		"held fight controls are recorded when they act: no turn where the bearer cannot turn")
	TRACE.close_visit("fixture")
	TRACE._file = null
	DirAccess.remove_absolute(path)
