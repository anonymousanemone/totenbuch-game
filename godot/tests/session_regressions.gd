## Record session and Download trace, and the page after the last built level.
extends SceneTree

const TRACE := preload("res://scripts/playtest_trace.gd")
const PUZZLES := preload("res://scripts/puzzles.gd")
const DIRECTORY := "user://downloads"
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


func _rows(path: String) -> Array:
	var rows := []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		rows.append(JSON.parse_string(line))
	return rows


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))
	var scroll = root.get_node("Scroll")
	var saved: Array[String] = scroll.restored.duplicate()
	var saved_unlock: bool = scroll.unlock_all
	scroll.unlock_all = false
	_flags(scroll)
	_session()
	await _menu(scroll)
	await _finish_flow(scroll)
	scroll.load_levels(scroll.LEVELS)
	scroll.restored.assign(saved)
	scroll.unlock_all = saved_unlock
	print("SESSION REGRESSIONS ", "OK" if failures == 0 else "FAILED")
	quit(0 if failures == 0 else 1)


func _flags(scroll) -> void:
	scroll.load_levels(scroll.LEVELS)
	expect(not scroll.record and not scroll.finish_screen, "the normal game has no Record session button and no finish screen")
	scroll.release_acts_only = true
	for start_open in [false, true]:
		scroll.load_levels(scroll.LEVELS, start_open)
		expect(scroll.record and scroll.finish_screen, "release has recording and a finish screen with open_all=%s" % start_open)
	scroll.apply_levels({"record": true, "finish_screen": true})
	expect(not scroll.record and not scroll.finish_screen, "without a playable list neither is asked for")
	scroll.release_acts_only = false


func _session() -> void:
	expect(not TRACE.recording() and TRACE.download(DIRECTORY) == "", "nothing is recording at first, and there is nothing to download")
	expect(TRACE.start_session() and TRACE.recording(), "Record session starts a trace")
	expect(TRACE.start_session(), "pressing it again changes nothing")
	TRACE.click("probe", "hud")
	var path: String = TRACE.download(DIRECTORY)
	expect(path.begins_with(DIRECTORY) and path.ends_with(".jsonl") and FileAccess.file_exists(path), "Download trace saves a .jsonl file: " + path)
	expect(not TRACE.recording() and TRACE.download(DIRECTORY) == "", "downloading ends the session")
	var rows := _rows(path)
	expect(rows[0].event == "header" and rows[0].format_version == 2 and rows[0].has("commit") and rows[0].has("tree") and rows[0].has("launch"),
		"the first line is the header with the build and how it was launched")
	expect(rows.any(func(r): return r.event == "click" and r.target == "probe"), "what happened in between is recorded")
	expect(rows[-1].event == "terminal" and rows[-1].reason == "download", "the last line is the terminal event")
	var seqs := rows.map(func(r): return int(r.seq))
	expect(seqs == range(1, rows.size() + 1), "the lines are numbered in order")
	expect(TRACE.start_session(), "a new session can start after a download")
	var second: String = TRACE.download(DIRECTORY)
	expect(second != "" and second != path, "and it is a new file")


func _menu(scroll) -> void:
	scroll.load_levels(scroll.LEVELS)
	var menu = load("res://scenes/menu.tscn").instantiate()
	menu.trace_directory = DIRECTORY
	root.add_child(menu)
	await frames()
	var buttons: GridContainer = menu._title.get_node("Frame/Center/Content/Buttons")
	expect(menu._record == null and buttons.get_child_count() == 4, "no Record session button when the list does not ask for it")
	expect(menu._finish != null and not menu._finish.visible and menu._title.visible, "the finish page exists and is hidden")
	menu.free()
	scroll.release_acts_only = true
	scroll.load_levels(scroll.LEVELS)
	menu = load("res://scenes/menu.tscn").instantiate()
	menu.trace_directory = DIRECTORY
	root.add_child(menu)
	await frames()
	buttons = menu._title.get_node("Frame/Center/Content/Buttons")
	expect(menu._record != null and menu._record.get_parent() == buttons and menu._record.text == "Record session", "the title page offers Record session")
	menu._record.pressed.emit()
	expect(TRACE.recording() and menu._record.text == "Download trace" and menu._record_note.text == PUZZLES.message("session.recording"),
		"pressing it starts recording; the button reads Download trace, with a line saying what is recorded")
	menu._record.pressed.emit()
	var shown: String = menu._record_note.text
	expect(not TRACE.recording() and menu._record.text == "Record session" and shown.begins_with(PUZZLES.message("session.saved").get_slice("%s", 0)),
		"pressing it again saves the trace and says so: " + shown)
	expect(DirAccess.get_files_at(DIRECTORY).size() >= 3, "the trace is in the downloads folder")
	menu._show(menu._finish)
	await frames()
	expect(menu._finish.visible and not menu._title.visible, "the finish page replaces the title page")
	expect(menu._finish.get_node("Frame/Center/Content/Heading").text == PUZZLES.message("finish.heading"), "it reads the finish heading")
	expect(menu._finish_download.disabled and menu._finish_note.text == PUZZLES.message("finish.not_recorded"),
		"with no recording, Download playtrace is disabled and the page says why")
	menu._show(menu._title)
	menu._record.pressed.emit()
	menu._show(menu._finish)
	expect(not menu._finish_download.disabled and menu._finish_note.text == "", "with a recording, Download playtrace is enabled")
	menu._finish_download.pressed.emit()
	expect(not TRACE.recording() and menu._finish_download.disabled and menu._finish_note.text.begins_with(PUZZLES.message("session.saved").get_slice("%s", 0)),
		"pressing it saves the trace and disables the button")
	var back: Button = menu._finish.get_node("Frame/Center/Content/Buttons/TheScroll")
	back.pressed.emit()
	expect(menu._title.visible and not menu._finish.visible, "Back returns to the title page")
	menu._show(menu._finish)
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	menu._unhandled_input(cancel)
	expect(menu._title.visible and not menu._finish.visible, "Esc returns to the title page")
	for dimensions in [Vector2i(800, 600), Vector2i(640, 480)]:
		root.size = dimensions
		menu._show(menu._finish)
		await frames()
		var content: Control = menu._finish.get_node("Frame/Center/Content")
		expect(Rect2(Vector2.ZERO, Vector2(dimensions)).encloses(content.get_global_rect()), "the finish page fits %dx%d" % [dimensions.x, dimensions.y])
	root.size = Vector2i(1280, 720)
	menu.free()
	scroll.release_acts_only = false


func _finish_flow(scroll) -> void:
	scroll.release_acts_only = true
	scroll.load_levels(scroll.LEVELS, true)
	scroll.restored.assign(["procession"])
	scroll.show_finish = false
	scroll.finish("dangers")
	await scene_changed
	await frames()
	expect(scroll.restored == ["procession", "dangers"] and not scroll.show_finish and not scroll.viewing
		and current_scene.scene_file_path == "res://scenes/survival.tscn", "finishing Dangers opens playable Survival")
	scroll.finish("survival")
	await scene_changed
	await frames()
	expect(scroll.restored == ["procession", "dangers", "survival"] and not scroll.show_finish and current_scene._finish.visible,
		"finishing Survival restores it and opens the review finish page")
	current_scene.free()
	scroll.load_levels(scroll.LEVELS)
	scroll.restored.assign([])
	scroll.finish("survival")
	await scene_changed
	await frames()
	expect(current_scene._finish.visible, "the sequential release ends on the same finish page")
	current_scene.free()
	scroll.release_acts_only = false
