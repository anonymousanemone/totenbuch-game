## The playable list: a made scene that is not on it is view-only. It is grayed out, always viewable,
## never restored, and progress never goes to it.
extends SceneTree

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures += 1


func frames(count := 4) -> void:
	for i in count:
		await process_frame


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1280, 720)
	var scroll = root.get_node("Scroll")
	var saved: Array[String] = scroll.restored.duplicate()
	var saved_unlock: bool = scroll.unlock_all
	scroll.unlock_all = false    # as in a release build
	var normal := _files(scroll)
	_normal_rules(scroll, normal)
	_review_rules(scroll)
	_other_lists(scroll)
	_no_debug_defaults()
	await _map(scroll, normal)
	await _release_map(scroll)
	scroll.load_levels(scroll.LEVELS)
	scroll.restored.assign(saved)
	scroll.unlock_all = saved_unlock
	print("LEVELS REGRESSIONS ", "OK" if failures == 0 else "FAILED")
	quit(0 if failures == 0 else 1)


## What the review export ships with: the road is not opened by default, and the debug menu and
## unlock-all come only from a debug build (the export script refuses to build with the flag on).
func _no_debug_defaults() -> void:
	var dangers: Script = load("res://scripts/dangers/dangers.gd")
	expect(dangers.get_script_constant_map().DEBUG_OPEN_ROAD == false, "debug: the road is not open by default")
	var source := FileAccess.get_file_as_string("res://scripts/scroll.gd")
	expect("var unlock_all := OS.is_debug_build()" in source and "if OS.is_debug_build():\n\t\tadd_child(DebugMenu.new())" in source,
		"debug: unlock-all and the T menu are added only in a debug build")


## The two lists in assets: their keys are real scenes, and the missing-file case.
func _files(scroll) -> Array:
	var keys: Array = scroll.SCENES.map(func(e): return e.key)
	scroll.load_levels(scroll.LEVELS)
	var normal: Array = scroll.playable.duplicate()
	expect(scroll.has_list and not scroll.finish_screen, "the normal list is read and asks for no finish screen")
	expect(normal.all(func(k): return k in keys), "every key on the normal list is a scene of the scroll")
	expect(normal == ["prologue", "procession", "dangers", "survival"], "the normal game plays the prologue, Procession, Dangers and Survival")
	scroll.load_levels(scroll.LEVELS_REVIEW)
	expect(scroll.playable == ["prologue", "procession", "dangers", "survival"] and scroll.finish_screen and scroll.record,
		"the review list plays all four levels and asks for a finish screen and recording")
	scroll.load_levels("res://assets/no_such_list.json")
	expect(not scroll.has_list and scroll.playable.is_empty() and not scroll.finish_screen, "a missing file means no list")
	scroll.apply_levels({"finish_screen": true})
	expect(not scroll.has_list and not scroll.finish_screen, "a finish screen is only asked for by a list")
	return normal


func _normal_rules(scroll, normal: Array) -> void:
	scroll.apply_levels({"playable": normal})
	scroll.restored.assign([])
	var view_only := ["cosmos", "mouth", "field", "gates", "mounds", "doors", "hall"]
	expect(normal.all(scroll.is_built), "the listed levels are built")
	for key in view_only:
		expect(scroll.is_viewable(key) and not scroll.is_built(key), key + " is made but view-only")
		expect(scroll.can_view(key) and not scroll.is_open(key), key + " can be viewed with nothing restored, and cannot be played")
	expect(not scroll.is_viewable("councils") and not scroll.is_built("councils") and not scroll.can_view("councils") and not scroll.is_open("councils"),
		"a level not made yet can be neither viewed nor played")
	expect(scroll.current() == "prologue" and scroll.first_built() == "prologue", "a new game starts at the prologue")
	expect(scroll.next_built("prologue").key == "procession", "the prologue goes on to Procession")
	expect(scroll.next_built("procession").key == "dangers", "Procession goes on to Dangers, over the view-only levels between them")
	expect(scroll.next_built("dangers").key == "survival", "Dangers goes on to Survival")
	expect(scroll.next_built("survival").is_empty(), "nothing follows Survival")
	scroll.restored.assign(["prologue", "procession"])
	expect(scroll.current() == "dangers" and scroll.is_open("dangers") and not scroll.is_open("survival"), "progress is at Dangers")
	expect(scroll.can_view("procession") and not scroll.can_view("survival"), "a built level can be viewed once restored")
	scroll.restored.assign(["prologue", "procession", "dangers", "survival"])
	expect(scroll.current() == "", "progress is complete once the four built levels are restored")
	scroll.restored.assign(["cosmos", "prologue"])
	expect(scroll.restored_count() == 1 and scroll.current() == "procession", "a saved view-only level counts for nothing")
	scroll.restored.assign([])
	expect(not scroll.restore("cosmos") and scroll.restored.is_empty(), "a view-only level is never restored")
	expect(scroll.restore("prologue") and not scroll.restore("prologue") and scroll.restored == ["prologue"], "a built level is restored once")
	expect(scroll.opens_view("cosmos", false) and scroll.opens_view("cosmos", true), "a view-only level opens as a view")
	expect(not scroll.opens_view("procession", false) and scroll.opens_view("procession", true), "a built level opens to play unless viewed")
	scroll.unlock_all = true    # as in a debug build
	scroll.restored.assign([])
	expect(scroll.is_open("cosmos") and scroll.can_view("cosmos") and not scroll.opens_view("cosmos", false), "debug builds can play a view-only level")
	expect(scroll.current() == "prologue" and scroll.next_built("procession").key == "dangers" and not scroll.restore("cosmos"),
		"progress still skips it, and playing it restores nothing")
	expect(not scroll.is_open("councils"), "debug builds cannot play a level that is not made")
	scroll.unlock_all = false


func _review_rules(scroll) -> void:
	scroll.load_levels(scroll.LEVELS_REVIEW)
	scroll.restored.assign([])
	var listed: Array = scroll.playable.duplicate()
	for entry in scroll.SCENES:
		var key: String = entry.key
		if scroll.is_viewable(key) and key not in listed:
			expect(not scroll.is_built(key) and scroll.can_view(key) and not scroll.is_open(key), "review: " + key + " is view-only")
	expect(listed.all(scroll.is_built), "review: every listed level is built")
	expect(scroll.current() == listed[0] and scroll.first_built() == listed[0] and scroll.is_open(listed[0]), "review: Play starts at " + listed[0])
	for i in range(1, listed.size()):
		expect(scroll.next_built(listed[i - 1]).key == listed[i] and scroll.is_open(listed[i]),
			"review: %s follows %s and is open from the start" % [listed[i], listed[i - 1]])
	expect(scroll.next_built(listed[-1]).is_empty(), "review: nothing follows the last listed level")
	scroll.restored.assign(listed)
	expect(scroll.current() == "" and scroll.first_built() == listed[0] and scroll.is_open(listed[0]), "review: finished, Play replays the first level")


func _other_lists(scroll) -> void:
	scroll.apply_levels({"playable": ["procession", "dangers"]})
	scroll.restored.assign([])
	expect(scroll.is_open("procession") and not scroll.is_open("dangers"), "without open_all, the next level stays locked")
	scroll.apply_levels({"playable": ["procession", "dangers"], "open_all": true})
	expect(scroll.is_open("dangers") and not scroll.is_open("prologue"), "open_all opens every built level, and no view-only one")
	scroll.apply_levels({"open_all": true})
	expect(not scroll.open_all, "open_all needs a list")
	scroll.apply_levels({})
	scroll.restored.assign([])
	expect(scroll.is_built("cosmos") and scroll.is_built("prologue") and not scroll.is_built("councils"), "no list: every made level is built, as before")
	expect(scroll.next_built("procession").key == "cosmos", "no list: progress goes level by level, as before")
	scroll.apply_levels({"playable": []})
	expect(scroll.first_built() == "" and scroll.current() == "" and scroll.can_view("prologue") and not scroll.is_open("prologue"),
		"an empty list: nothing is built, everything made is view-only")


func _map(scroll, normal: Array) -> void:
	scroll.apply_levels({"playable": normal})
	scroll.restored.assign(["prologue", "procession", "cosmos"])
	var menu = load("res://scenes/menu.tscn").instantiate()
	root.add_child(menu)
	await frames()
	var map: Control = menu._map
	expect(map.count.text == "2 of %d scenes restored" % scroll.SCENES.size(), "the map counts built restored levels only: " + map.count.text)
	var cosmos: Control = map.card("cosmos")
	expect(cosmos.get_node("Frame/Picture").self_modulate.a < 1.0 and not cosmos.get_node("Frame/Picture/Restored").visible
		and not cosmos.get_node("Frame/Picture/Current").visible, "a view-only card is grayed, not restored, not the current one")
	expect(map.card("procession").get_node("Frame/Picture").self_modulate.a == 1.0 and map.card("dangers").get_node("Frame/Picture").self_modulate.a == 1.0 and map.card("survival").get_node("Frame/Picture").self_modulate.a < 1.0
		and map.card("dangers").get_node("Frame/Picture/Current").visible,
		"a restored level and the next one are inked, later built levels are grayed, and You are here is at Dangers")
	menu._choose("cosmos")
	expect(menu._chosen_go.disabled and menu._chosen_go.text == "View only" and map.chosen_view.visible, "a view-only level offers View only and View")
	menu._choose("councils")
	expect(menu._chosen_go.disabled and menu._chosen_go.text == "Not yet made" and not map.chosen_view.visible, "a level not made yet offers nothing")
	menu._choose("dangers")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text == "Play" and not map.chosen_view.visible, "the next built level can be played, and not yet viewed")
	expect(menu._play_key() == "dangers" and not menu._title.get_node("Frame/Center/Content/Buttons/Play").disabled, "Play continues at Dangers")
	scroll.unlock_all = true
	menu._refresh_map()
	menu._choose("cosmos")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text.begins_with("Play") and map.chosen_view.visible, "a debug build plays a view-only level")
	scroll.unlock_all = false
	menu.free()

	scroll.load_levels(scroll.LEVELS_REVIEW)
	scroll.restored.assign([])
	menu = load("res://scenes/menu.tscn").instantiate()
	root.add_child(menu)
	await frames()
	expect(menu._play_key() == "prologue" and not menu._title.get_node("Frame/Center/Content/Buttons/Play").disabled, "review: Play opens Prologue")
	menu._choose("prologue")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text == "Play" and not menu._map.chosen_view.visible, "review: Prologue is playable from the map")
	menu._choose("procession")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text == "Play", "review: Procession is playable")
	expect(menu._map.card("prologue").get_node("Frame/Picture").self_modulate.a == 1.0 and menu._map.card("dangers").get_node("Frame/Picture").self_modulate.a == 1.0
		and menu._map.card("cosmos").get_node("Frame/Picture").self_modulate.a < 1.0 and menu._map.card("procession").get_node("Frame/Picture").self_modulate.a == 1.0,
		"review: Prologue, Procession, and Dangers are inked from the start, and the view-only levels are grayed")
	menu._choose("dangers")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text == "Play", "review: Dangers is playable before Procession is restored")
	menu._choose("survival")
	expect(not menu._chosen_go.disabled and menu._chosen_go.text == "Play" and not menu._map.chosen_view.visible,
		"review: Survival is playable from a fresh map")
	scroll.restored.assign(["procession"])
	menu._refresh_map()
	menu._choose("dangers")
	expect(not menu._chosen_go.disabled and menu._map.card("dangers").get_node("Frame/Picture").self_modulate.a == 1.0, "review: Dangers is still open once Procession is restored")
	menu.free()
	scroll.apply_levels({"playable": []})
	menu = load("res://scenes/menu.tscn").instantiate()
	root.add_child(menu)
	await frames()
	expect(menu._play_key() == "" and menu._title.get_node("Frame/Center/Content/Buttons/Play").disabled, "an empty list leaves Play disabled")
	menu.free()


func _release_map(scroll) -> void:
	scroll.release_acts_only = true
	for list in [scroll.LEVELS, scroll.LEVELS_REVIEW]:
		scroll.load_levels(list)
		scroll.restored.assign(["gates"])
		var menu = load("res://scenes/menu.tscn").instantiate()
		root.add_child(menu)
		await frames()
		var map: Control = menu._map
		var keys: Array = map.cards.map(func(card): return card.get_meta("key"))
		expect(keys == ["prologue", "procession", "cosmos", "councils", "mouth", "dangers", "survival"], "release map ends at Act II")
		var acts: HBoxContainer = map.get_node("Levels/Acts")
		var shown := acts.get_children().filter(func(node): return node.visible)
		expect(shown.map(func(node): return str(node.name)) == ["PadRight", "CapRight", "Prologue", "Gap1", "ActI", "Gap2", "ActII", "CapLeft", "PadLeft"],
				"release map keeps the scroll ends and only the gaps between shown acts")
		expect(map.count.text.get_slice(" ", 2).to_int() == 7 and scroll.restored_count() == 0, "release map counts only the shown acts")
		for key in ["cosmos", "mouth"]:
			menu._choose(key)
			expect(map.chosen_view.visible and map.chosen_go.disabled and scroll.opens_view(key, false), key + " keeps walk-only access")
		menu._choose("gates")
		expect(map.chosen == "mouth" and not scroll.can_view("gates") and not scroll.is_open("gates"), "release cannot select, view or play a later scene even with an old save")
		expect(scroll.is_built("survival") and not scroll.opens_view("survival", false), "Survival opens in play mode in both releases")
		menu.free()
	scroll.viewing = false
	scroll.open("gates", true)
	expect(not scroll.viewing, "direct View requests cannot open a later scene in release")
	scroll.release_acts_only = false
