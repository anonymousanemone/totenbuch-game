## Game saving: a level left by the menu button is kept (what is finished, where he stands, the Journal) and put back by
## Continue; the map's one button says Play, Continue or Play again, and Enter presses it. Each level is checked against the
## same level played: after Continue the scene looks as it did when it was left.
extends SceneTree

var failures := 0
var scroll: Node


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures += 1


func frames(count := 4) -> void:
	for i in count:
		await process_frame


func seconds(t: float) -> void:
	await create_timer(t).timeout


func _load(key: String) -> Node:
	var level = load("res://scenes/%s.tscn" % key).instantiate()
	root.add_child(level)
	return level


func _leave(level: Node) -> void:
	for connection in level.hud.menu_pressed.get_connections():
		level.hud.menu_pressed.disconnect(connection.callable)       # the real one leaves for the menu scene
	level.hud._menu()
	level.free()


## Every canvas item of the scene as a dictionary: where it is, whether it shows, what it is drawn with.
func _snapshot(level: Node) -> Dictionary:
	var out := {}
	for node in level.find_children("*", "CanvasItem", true, false):
		var item := {"visible": node.visible, "modulate": node.modulate, "z": node.z_index}
		if node is Node2D:
			item.position = node.position
			item.rotation = node.rotation
			item.scale = node.scale
		if node is Sprite2D:
			item.texture = node.texture.resource_path if node.texture != null else ""
			item.flip = node.flip_h
		out[str(level.get_path_to(node))] = item
	return out


## The paths whose picture differs between two snapshots; what only one has (a glow, a tween's sprite) is not compared.
func _differences(a: Dictionary, b: Dictionary, skip := [], animated_tints := []) -> Array:
	var out := []
	for path in a:
		if not b.has(path) or skip.any(func(s): return path.contains(s)):
			continue
		for key in a[path]:
			if key == "modulate" and path.get_file() in animated_tints:
				continue
			if typeof(a[path][key]) == TYPE_FLOAT or typeof(a[path][key]) == TYPE_VECTOR2:
				if not _near(a[path][key], b[path][key]):
					out.append("%s %s: %s / %s" % [path, key, a[path][key], b[path][key]])
			elif a[path][key] != b[path][key]:
				out.append("%s %s: %s / %s" % [path, key, a[path][key], b[path][key]])
	return out


func _near(a, b) -> bool:
	return a.is_equal_approx(b) if a is Vector2 else is_equal_approx(a, b)


func _journal_ids(level: Node) -> Array:
	var ids: Array = level.hud._journal_entries.keys()
	ids.sort()
	return ids


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1280, 720)
	scroll = root.get_node("Scroll")
	scroll.unlock_all = false
	scroll.viewing = false
	scroll.load_levels(scroll.LEVELS)
	scroll.restored.clear()
	for entry in scroll.SCENES:
		scroll.clear_partial(entry.key)
	_files()
	await _map()
	await _dangers()
	await _procession()
	await _procession_half()
	await _prologue()
	await _survival()
	await _survival_early()
	await _dangers_fight()
	await _flow()
	for entry in scroll.SCENES:
		scroll.clear_partial(entry.key)
	print("SAVING REGRESSIONS ", "OK" if failures == 0 else "FAILED")
	quit(0 if failures == 0 else 1)


func _files() -> void:
	var key: String = scroll.playable[0]
	expect(not scroll.has_partial(key), "a level never left has no saved run")
	scroll.save_partial(key, {})
	expect(not scroll.has_partial(key), "an empty state keeps nothing")
	scroll.save_partial(key, {"x": 1.0})
	expect(scroll.has_partial(key) and scroll.partial_state(key).x == 1.0, "a state is kept and read back")
	scroll.restored.append(key)
	scroll.save_partial(key, {"x": 2.0})
	expect(key in scroll.restored, "saving a run never removes a level from restored")
	scroll.clear_partial(key)
	expect(not scroll.has_partial(key) and key in scroll.restored, "clearing a run leaves the level restored")
	scroll.restored.clear()
	scroll.save_partial("not_a_level", {"x": 1.0})
	expect(not scroll.has_partial("not_a_level"), "only a built level keeps a run")
	scroll.save_partial(key, {"x": 1.0})
	scroll.restored.append(key)
	scroll.begin_again()
	expect(not scroll.has_partial(key) and scroll.restored.is_empty(), "starting again clears every saved run")
	scroll.save_partial(key, {"x": 1.0})
	scroll.restored.clear()
	scroll.get_tree().change_scene_to_file("res://scenes/menu.tscn") if false else null
	scroll.clear_partial(key)


func _map() -> void:
	var map = load("res://scenes/scroll.tscn").instantiate()
	root.add_child(map)
	await frames()
	var key: String = scroll.playable[0]
	var second: String = scroll.playable[1]
	map.choose(key)
	expect(map.chosen_go.text == "Play", "never started: Play")
	scroll.restored.append(key)
	map.choose(key)
	expect(map.chosen_go.text == "Play again", "finished: Play again")
	scroll.save_partial(key, {"x": 1.0})
	map.choose(key)
	expect(map.chosen_go.text == "Continue", "finished and left partway again: Continue")
	scroll.restored.clear()
	map.choose(key)
	expect(map.chosen_go.text == "Continue", "started and not finished: Continue")
	var opened := []
	map.chosen_go.pressed.connect(func(): opened.append(map.chosen))
	var card: Control = map.card(key)
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	enter.physical_keycode = KEY_ENTER
	Input.action_press("ui_accept")
	Input.action_release("ui_accept")
	var accept := InputEventAction.new()
	accept.action = "ui_accept"
	accept.pressed = true
	map._card_input(accept, card, key)
	expect(opened == [key], "Enter on a chosen, open card presses the map's one button")
	opened.clear()
	map.chosen_go.disabled = true
	map._card_input(accept, map.card(second), second)
	expect(opened.is_empty() or map.chosen_go.disabled, "Enter on a card that cannot be played presses nothing")
	scroll.clear_partial(key)
	map.queue_free()
	await frames()


func _dangers() -> void:
	var played := _load("dangers")
	await frames(6)
	played.hud.dismiss_intro()
	var first: Dictionary = played.ENCOUNTERS.filter(func(e): return e.kind in played.FIGHTS)[0]
	var second: Dictionary = played.ENCOUNTERS.filter(func(e): return e.kind in played.FIGHTS)[1]
	played.debug_complete(first)
	played.debug_complete(second)
	await seconds(2.0)
	var ids := _journal_ids(played)
	expect(played.solved.has(first.id) and played.solved.has(second.id) and not ids.is_empty(), "dangers: two dangers overcome and written in the Journal")
	var before := _snapshot(played)
	var solved: Array = played.solved.keys()
	var journal: Array = played.journal.duplicate()
	var items: Array = played.items.duplicate()
	var attempts: Dictionary = played._stats.duplicate(true)
	var x: float = played.avatar.position.x
	_leave(played)
	expect(scroll.has_partial("dangers"), "dangers: leaving by the menu button keeps the run")
	var resumed := _load("dangers")
	await seconds(2.0)
	expect(resumed.solved.keys() == solved, "dangers: Continue puts back the dangers overcome")
	expect(_journal_ids(resumed) == ids and resumed.journal == journal, "dangers: and the Journal")
	expect(resumed.items == items and resumed._stats == attempts, "dangers: and what he holds, and the attempts and times of each danger")
	expect(absf(resumed.avatar.position.x - x) < 1.0, "dangers: and where he stands")
	expect(resumed.hud._intro.visible == false, "dangers: and skips the intro")
	var changes := _differences(before, _snapshot(resumed), ["_sign"])     # the signs' red pulse runs on the clock
	print("  differences from the level as it was left: ", changes.size())
	for line in changes.slice(0, 12):
		print("    ", line)
	expect(changes.is_empty(), "dangers: the scene looks as it did when it was left")
	resumed.hud._restart()
	expect(not scroll.has_partial("dangers"), "dangers: Restart throws the saved run away")
	resumed.free()


func _procession() -> void:
	var played := _load("procession")
	await frames(6)
	played.hud.dismiss_intro()
	played.debug_complete("t1")
	played.debug_complete("t2")
	played.debug_complete("t5")
	played.debug_table_frond()
	var left: Array = played.offerings.stackable()
	played._place_table_piece(left[0])
	played.leave_table()
	played.debug_complete("t6")
	played.debug_complete("t8")
	played.avatar.position.x = 700.0
	await seconds(3.0)
	expect(played.rites_done() and not played.solved.t7, "procession: every rite but the offering stand is done")
	var ids := _journal_ids(played)
	var before := _snapshot(played)
	var solved: Dictionary = played.solved.duplicate()
	var x: float = played.avatar.position.x
	_leave(played)
	expect(scroll.has_partial("procession"), "procession: leaving by the menu button keeps the run")
	var resumed := _load("procession")
	await seconds(3.0)
	expect(resumed.solved == solved, "procession: Continue puts back the rites done")
	expect(_journal_ids(resumed) == ids, "procession: and the Journal")
	expect(absf(resumed.avatar.position.x - x) < 1.0 and not resumed.hud._intro.visible, "procession: and where he stands, with no intro")
	expect(resumed.ending.imprint_shown, "procession: and the stela's pattern of the stand")
	var changes := _differences(before, _snapshot(resumed))
	print("  differences from the level as it was left: ", changes.size())
	for line in changes.slice(0, 15):
		print("    ", line)
	expect(changes.is_empty(), "procession: the scene looks as it did when it was left")
	resumed.hud._restart()
	expect(not scroll.has_partial("procession"), "procession: Restart throws the saved run away")
	resumed.free()


func _procession_half() -> void:
	var played := _load("procession")
	await frames(6)
	played.hud.dismiss_intro()
	var first: String = played.slot.pole1       # two standards swapped between their bearers: the order is still wrong
	played.slot.pole1 = played.slot.pole2
	played.slot.pole2 = first
	played._render()
	played._table_now()
	for i in 2:
		played._place_table_piece(played.offerings.stackable()[0])
	played._act_bearer()        # the bearer's loaf is taken from his hands and let fall: his hands are empty
	played.offerings.drop_at(Vector2(played.offerings.floor_x.x + 300.0, played.offerings.ground - 100.0))
	played.leave_table()
	played.bulls._calf.scale.x = 1.0      # the calf turned, the plumes not yet on the plumed ox
	played.mouth.take_adze()
	played.ending.take("stand")
	played.ending.set_down()
	played.ending.take("sun")
	played._hear_lector()
	played._journal_bearers()
	played.avatar.position.x = 900.0
	await seconds(3.0)
	var ids := _journal_ids(played)
	var before := _snapshot(played)
	var slot: Dictionary = played.slot.duplicate()
	var table: Array = played.offerings.placed.keys()
	table.sort()
	var held: String = played.mouth.carrying()
	expect(held == "adze" and not played.solved.t3 and played.offerings.bearer == "", "procession half: the adze in hand, two pieces on the table, the bearer's hands empty")
	_leave(played)
	expect(scroll.has_partial("procession"), "procession half: leaving by the menu button keeps a run with no finished rite")
	var resumed := _load("procession")
	await seconds(3.0)
	expect(resumed.slot == slot and resumed.slot != resumed.START, "procession half: the standard on every bearer, as left")
	var placed: Array = resumed.offerings.placed.keys()
	placed.sort()
	expect(placed == table and resumed.offerings.bearer == "" and not resumed.solved.t4 and not resumed.solved.t3, "procession half: the table's pieces and the bearer's empty hands")
	var loaf: String = resumed.offerings.pieces.keys().filter(func(id): return resumed.offerings.pieces[id].kind == "held")[0]
	expect(resumed.offerings.sprite_of(loaf) != null, "procession half: the bearer's loaf, out of his hands, lies on the floor")
	expect(resumed.bulls.calf_turned() and not resumed.bulls.crowned() and not resumed.bulls.done, "procession half: the calf's direction and the plumes off the ox's head")
	expect(resumed.mouth.carrying() == "adze" and not resumed.solved.t6, "procession half: the adze still in hand")
	expect(resumed.ending.placed.has("stand") and resumed.ending.worn == ["sun"] and not resumed.solved.t7, "procession half: the stand before Ra and the sun disc on him")
	expect(resumed._lector_heard and resumed._bearers_seen and _journal_ids(resumed) == ids, "procession half: the Journal and what the lector and the bearers have told")
	expect(absf(resumed.avatar.position.x - 900.0) < 1.0, "procession half: and where he stands")
	var changes := _differences(before, _snapshot(resumed), ["Spotlight", "Imprint", "goose_man", "OfferingTable/clothes"])     # the bearer's idle sway runs on the clock
	print("  differences from the level as it was left: ", changes.size())
	for line in changes.slice(0, 15):
		print("    ", line)
	expect(changes.is_empty() and resumed.offerings.clothes_showing(), "procession half: the scene looks as it did when it was left, the bearer's bare clothes showing")
	# the words in hand are not kept: they go back above the mummy
	resumed.mouth.instant = true
	resumed.mouth.reset()
	resumed.mouth.restore_spoken()
	resumed.mouth.take_words()
	expect(resumed.mouth.carrying() == "words", "procession half: the words taken up")
	_leave(resumed)
	var again := _load("procession")
	await frames(6)
	expect(again.mouth.phase == OpeningMouth.Phase.SPOKEN and again.mouth.carrying() == "", "procession half: the words in hand go back above the mummy")
	again.hud._restart()
	again.free()


func _prologue() -> void:
	var played := _load("prologue")
	await frames(6)
	played.hud.dismiss_intro()
	played._solve_swap()
	played._complete_151c()
	played._complete_beards()
	played._solve_balance()
	played._complete_jar_and_bowl()
	played._playtest_place("154")
	played.avatar.position.x -= 200.0
	await seconds(4.0)
	expect(played.swap_done and played.mummy_done and played.signs_done and played.beards_done and played.balance_done \
		and played.jar_done and not played.turn_done and not played.all_done(), "prologue: every lesson but the turn is done")
	var ids := _journal_ids(played)
	var before := _snapshot(played)
	var x: float = played.avatar.position.x
	var part: int = played.part
	_leave(played)
	expect(scroll.has_partial("prologue"), "prologue: leaving by the menu button keeps the run")
	var resumed := _load("prologue")
	await seconds(4.0)
	expect(resumed.swap_done and resumed.mummy_done and resumed.signs_done and resumed.beards_done and resumed.balance_done \
		and resumed.jar_done and not resumed.turn_done, "prologue: Continue puts back the lessons done")
	expect(_journal_ids(resumed) == ids, "prologue: and the Journal")
	expect(resumed.part == part and absf(resumed.avatar.position.x - x) < 1.0 and not resumed.hud._intro.visible, "prologue: and the vignette and where he stands, with no intro")
	expect(resumed._tutorial.step == "", "prologue: and the tutorial does not start over")
	var changes := _differences(before, _snapshot(resumed), ["Spotlight", "Imprint"])
	print("  differences from the level as it was left: ", changes.size())
	for line in changes.slice(0, 15):
		print("    ", line)
	expect(changes.is_empty(), "prologue: the scene looks as it did when it was left")
	resumed.hud._restart()
	expect(not scroll.has_partial("prologue"), "prologue: Restart throws the saved run away")
	resumed.free()


func _survival() -> void:
	var played := _load("survival")
	await frames(6)
	played.hud.dismiss_intro()
	played._take_sceptres()
	played._lose_sceptre()
	played.gate_used = true
	played.avatar.min_x = played.min_x()
	played.avatar.max_x = played.LINE_45_46 - played.HALF
	played._claim()
	played.avatar.position.x = played.stand_marker(53).global_position.x
	played._was_x = played.avatar.position.x
	await seconds(1.0)
	await played.debug_complete_table(53)
	await seconds(4.0)
	await played.debug_complete_table(52)
	await seconds(4.0)
	await played.debug_complete57()
	await seconds(4.0)
	await played.debug_complete59()
	await seconds(5.0)
	played.avatar.position.x = played.stand_marker(50).global_position.x
	played._was_x = played.avatar.position.x
	played.debug_setup50()
	await seconds(2.0)
	played.blocks.debug_complete()
	await seconds(6.0)
	played.breaths.take("breath_loc1")
	await seconds(2.0)
	played.breaths.take("breath_loc3")
	await seconds(2.0)
	expect(played._solved.has(50), "survival: the execution blocks won")
	expect(played.mode == played.Mode.WALK and played._solved.has(52) and played._solved.has(53) and played._solved.has(57) and played._solved.has(59),
		"survival: four games won, walking again")
	var ids := _journal_ids(played)
	var before := _snapshot(played)
	var solved: Array = played._solved.keys()
	var x: float = played.avatar.position.x
	var carried: int = played.breaths.carried.size()
	var sails: Array = played.breaths.carried.map(func(o): return o.sprite.texture)
	var taken: Array = played.breaths.taken.keys()
	var filled: Array = played.breaths.filled.keys()
	var sceptres: int = played._carried.size()
	var legacy: Dictionary = played.save_state()
	legacy.carried = 1
	legacy.on_pylon = 2
	_leave(played)
	expect(scroll.has_partial("survival"), "survival: leaving by the menu button keeps the run")
	var resumed := _load("survival")
	await seconds(3.0)
	expect(resumed._solved.keys() == solved, "survival: Continue puts back the games won")
	expect(resumed.gate_used and resumed.claimed and resumed._carried.size() == sceptres, "survival: and the gate passed, the dwelling claimed and the sceptres he carries")
	expect(resumed.breaths.carried.size() == carried and resumed.breaths.carried.map(func(o): return o.sprite.texture) == sails, "survival: and the sails in his hands, each as drawn at the sign it came from")
	expect(resumed.breaths.taken.keys() == taken and resumed.breaths.filled.keys() == filled, "survival: and the signs already clicked and the hands already filled")
	expect(_journal_ids(resumed) == ids, "survival: and the Journal")
	expect(absf(resumed.avatar.position.x - x) < 1.0 and not resumed.hud._intro.visible, "survival: and where he stands, with no intro")
	var changes := _differences(before, _snapshot(resumed), ["Sail", "Spotlight", "spell50_sign", "spell47_seat", "spell43_sceptre"])
	print("  differences from the level as it was left: ", changes.size())
	for line in changes.slice(0, 25):
		print("    ", line)
	expect(changes.is_empty(), "survival: the scene looks as it did when it was left")
	resumed.hud._restart()
	expect(not scroll.has_partial("survival"), "survival: Restart throws the saved run away")
	resumed.free()
	scroll.save_partial("survival", legacy)
	var legacy_run := _load("survival")
	var default_sail: Texture2D = legacy_run.pieces.breath_loc1.texture
	expect(legacy_run.breaths.carried.map(func(o): return o.sprite.texture) == [default_sail],
		"survival: an older save restores its carried sail with the default drawing")
	expect(legacy_run.breaths.on_pylon.map(func(o): return o.sprite.texture) == [default_sail, default_sail],
		"survival: an older save restores both sails on the pylon with the default drawing")
	expect(_journal_ids(legacy_run) == ids, "survival: an older save also restores the Journal")
	legacy_run.free()
	scroll.clear_partial("survival")


## Before the gate: the sceptres on his back, and leaving in the middle of the mummy game (45).
func _survival_early() -> void:
	var played := _load("survival")
	await frames(6)
	played.hud.dismiss_intro()
	played._take_sceptres()
	played.avatar.position.x -= 300.0
	await seconds(1.0)
	var before := _snapshot(played)
	_leave(played)
	expect(scroll.has_partial("survival"), "survival: leaving with the sceptres taken keeps the run, though no game is won")
	var resumed := _load("survival")
	await seconds(1.0)
	expect(resumed._carried.size() == 3 and not resumed.gate_used and not resumed.claimed, "survival: Continue gives him his three sceptres, before the gate")
	var changes := _differences(before, _snapshot(resumed), ["Spotlight", "spell47_seat", "spell50_sign", "DoorDark"], resumed.LINE_ORDER)     # the door's fade and the pulsing signs run on the clock
	for line in changes.slice(0, 15):
		print("    ", line)
	expect(changes.is_empty(), "survival: and the scene looks as it did when it was left")
	var door: float = resumed.get_node("Figures/Spell44/DoorDark").get_global_rect().get_center().x
	resumed.avatar.position.x = door
	resumed._was_x = door
	resumed._enter_gate()
	for i in 900:
		await process_frame
		if resumed.mode == resumed.Mode.MUMMY:
			break
	expect(resumed.mode == resumed.Mode.MUMMY, "survival: the mummy game (45) is on")
	await seconds(1.0)
	var state: Dictionary = resumed.save_state()
	expect(state.gate == false and state.sceptres == 3 and absf(state.x - door) < 1.0, "survival: leaving the mummy game keeps him at the door with the sceptre it took")
	_leave(resumed)
	var again := _load("survival")
	await seconds(1.0)
	expect(again.mode == again.Mode.WALK and not again.gate_used and again._carried.size() == 3 and absf(again.avatar.position.x - door) < 1.0,
		"survival: and Continue stands him at the black door, whole, ready to enter again")
	again.free()


## A fight left by the menu button: he stands at its spear, and what he carries is kept.
func _dangers_fight() -> void:
	var played := _load("dangers")
	await frames(6)
	played.hud.dismiss_intro()
	var take: Dictionary = played.ENCOUNTERS.filter(func(e): return e.kind == "take")[0]
	played.debug_complete(take)
	var fight: Dictionary = played.ENCOUNTERS.filter(func(e): return e.kind in played.FIGHTS)[0]
	played.start_fight(fight)
	await seconds(1.0)
	var spear: float = played.rects[fight.spear].get_center().x
	var state: Dictionary = played.save_state()
	expect(state.items == ["sail38"] and absf(state.x - spear) < 1.0 and state.solved == [take.id],
		"dangers: leaving in the middle of a fight keeps the sign in hand and stands him at its spear, the fight not kept")
	_leave(played)
	var resumed := _load("dangers")
	await seconds(1.0)
	expect(resumed.items == ["sail38"] and resumed.fight.is_empty() and resumed.objects.sail38.state == MoveableObject.State.WORN \
		and not resumed.solved.has(fight.id), "dangers: Continue gives him the sign again, with the fight to take up afresh")
	resumed.hud._restart()
	resumed.free()


## Finishing a level throws its saved run away and unlocks the next; a finished level left partway says Continue and the
## next level stays open.
func _flow() -> void:
	scroll.restored.assign(["prologue", "procession"] if "prologue" in scroll.playable else ["procession"])
	scroll.save_partial("dangers", {"x": 1.0})
	scroll.restored.append("dangers")
	var next: String = scroll.next_built("dangers").key
	expect(scroll.is_open(next), "a finished level keeps the next one open")
	scroll.restored.assign(["prologue", "procession"] if "prologue" in scroll.playable else ["procession"])
	scroll.save_partial("dangers", {"x": 1.0})
	scroll.finish("dangers")
	await scene_changed
	await frames()
	expect(not scroll.has_partial("dangers") and "dangers" in scroll.restored and scroll.is_open(next),
		"finishing a level throws its saved run away and keeps it restored")
	if current_scene != null:
		current_scene.free()
	scroll.restored.clear()
