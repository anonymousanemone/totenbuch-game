## The popup boxes: the level intro, the pause box and Settings share the star border, one margin all round and
## one heading with its double rule; and the keys that open, close and step through them.
extends SceneTree

const STAR_BOX := preload("res://scripts/star_box.gd")
var SETTINGS_BOX    # loaded in _run: the script names the Scroll autoload, which is not there while this file compiles

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	if not condition:
		failures.append(label)


func frames(count := 6) -> void:
	for i in count:
		await process_frame


func key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await frames(3)


## What the margin test reads in a box: the content's rect inside the box, whole tiles, heading and its double rule.
func check_box(box: Control, name: String) -> void:
	var content: Control = box.get_child(0)
	var margin := STAR_BOX.INSET
	expect(is_equal_approx(fposmod(box.size.x, STAR_BOX.TILE), 0.0) and is_equal_approx(fposmod(box.size.y, STAR_BOX.TILE), 0.0),
		name + " is a whole number of tiles each way")
	expect(content.position == Vector2(margin, margin) and content.size == box.size - Vector2(2.0 * margin, 2.0 * margin),
		name + " has the same margin on all four sides")
	var head: Control
	for candidate in content.get_children():
		if candidate is VBoxContainer and candidate.get_child_count() == 3 and candidate.get_child(0) is Label:
			head = candidate
			break
	var label: Label = head.get_child(0)
	var first: Control = head.get_child(1)
	var second: Control = head.get_child(2)
	expect(first.size.y == 4.0 and second.size.y == 4.0 and second.position.y - first.position.y - first.size.y == 4.0
		and first.position.y - label.position.y - label.size.y == 4.0,
		name + " has the double rule: a 4 px line, a 4 px gap, a 4 px line, 4 px under the title")
	expect(label.get_theme_color("font_color") == UI.TAG and label.get_theme_font_size("font_size") == UI.BIG,
		name + " has its title in tag red at 32 px")
	expect(content.position.y + head.position.y == margin, name + " starts its title at the margin")


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(1280, 720)
	SETTINGS_BOX = load("res://scripts/settings_box.gd")
	await frames()
	var level = load("res://scenes/procession.tscn").instantiate()
	root.add_child(level)
	var hud = level.hud
	var menu_count := [0]
	var restart_count := [0]
	hud.menu_pressed.connect(func(): menu_count[0] += 1)
	hud.restart_pressed.connect(func(): restart_count[0] += 1)
	await frames(8)

	# the intro
	var intro_box: Control = hud._intro.get_child(0).get_child(0)
	expect(hud._intro.visible and intro_box.get_script().resource_path == "res://scripts/star_box.gd", "the intro card is up and in a star box")
	check_box(intro_box, "the intro")
	var play: Button = hud._overlay_layouts[0].button
	expect(play.text == "Play" and play.get_theme_stylebox("normal").bg_color == UI.TAG
		and play.get_theme_color("font_color") == UI.LIGHTTEXT, "the intro's button reads Play, tag red with light letters")
	await key(KEY_ESCAPE)
	expect(not hud._intro.visible and not paused, "[esc] leaves the intro")
	hud._intro.visible = true
	hud._sync_pause()
	await key(KEY_ENTER)
	expect(not hud._intro.visible, "[enter] plays")
	hud._intro.visible = true
	hud._sync_pause()
	await key(KEY_SPACE)
	expect(not hud._intro.visible, "[space] plays")
	hud._intro.visible = true
	hud._sync_pause()
	play.pressed.emit()
	expect(not hud._intro.visible, "a click on Play plays")
	hud.dismiss_intro()
	await frames()

	# the pause box
	hud.open_pause()
	await frames()
	expect(hud._pause.visible and paused and hud.is_blocking(), "the menu button opens the pause box and pauses the game")
	expect(menu_count[0] == 0, "the menu button does not leave the level by itself")
	check_box(hud._pause.get_child(0).get_child(0), "the pause box")
	var buttons: Array[Node] = hud._pause.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree())
	expect(buttons.map(func(b): return b.text) == ["Resume", "Restart", "Settings", "Menu"], "the pause box offers Resume, Restart, Settings and Menu")
	expect(buttons[0].get_theme_stylebox("normal").bg_color == UI.TAG and buttons[1].get_theme_stylebox("normal").bg_color == UI.DARK_PAPYRUS,
		"the first button is red, the others dark papyrus")
	expect(buttons[0].position.y == buttons[1].position.y and buttons[2].position.y > buttons[0].position.y, "the buttons stand two to a row")
	await key(KEY_ESCAPE)
	expect(not hud._pause.visible and not paused, "[esc] unpauses")
	await key(KEY_ESCAPE)
	expect(hud._pause.visible and paused, "[esc], when nothing in the level uses it, opens the pause box")
	await key(KEY_ENTER)
	expect(not hud._pause.visible and not paused, "[enter] unpauses")

	# [esc] belongs to a minigame first
	level._water_now()
	await frames()
	expect(level.water.active, "the water game is on")
	await key(KEY_ESCAPE)
	expect(not level.water.active and not hud._pause.visible, "[esc] leaves the water game and does not also pause")
	await key(KEY_ESCAPE)
	expect(hud._pause.visible, "the next [esc] pauses")
	hud.close_pause()

	# Settings in the pause box
	hud.open_pause()
	await frames()
	hud._pause._settings_button.pressed.emit()
	await frames()
	var settings: Control = hud._pause._settings
	expect(settings.visible and not hud._pause._pause.visible, "Settings opens in place of the pause box")
	check_box(settings, "Settings")
	expect(settings.size == Vector2(720, 360), "Settings is 720 x 360 as drafted")
	var texts: Array[String] = []
	for b in settings.find_children("*", "Button", true, false):
		texts.append(b.text)
	expect(not texts.has("Controls  →") and texts.has("Reset entire game") and texts.has("← Back"), "Settings has no Controls row and has Reset entire game")
	settings._again.pressed.emit()
	await frames()
	expect(settings.is_asking() and not settings._again.visible, "Reset entire game asks first")
	var asked: Array[Node] = settings.find_children("*", "Label", true, false).filter(func(l): return l.get_theme_color("font_color") == UI.RED)
	expect(not asked.is_empty(), "the question is in the red")
	await key(KEY_ESCAPE)
	expect(not settings.is_asking() and settings.visible and hud._pause.visible, "[esc] puts the question away and stays in Settings")
	await key(KEY_ESCAPE)
	expect(not settings.visible and hud._pause._pause.visible and hud._pause.visible, "[esc] in Settings steps back to the pause box")
	var chosen := [false]
	var standalone = SETTINGS_BOX.new()
	standalone.reset_confirmed.connect(func(): chosen[0] = true)
	root.add_child(standalone)
	await frames()
	standalone._again.pressed.emit()
	await frames()
	var yes: Button = standalone.find_children("*", "Button", true, false).filter(func(b): return b.text == "Yes")[0]
	var no: Button = standalone.find_children("*", "Button", true, false).filter(func(b): return b.text == "No")[0]
	var mark: Label = standalone._ask.find_children("*", "Label", true, false).back()
	expect(yes.global_position.x - (mark.global_position.x + mark.size.x) == 64.0 and no.global_position.x - (yes.global_position.x + yes.size.x) == 64.0
		and yes.global_position.y == mark.global_position.y, "Yes and No stand a tab apart after the question mark")
	no.pressed.emit()
	expect(not standalone.is_asking() and not chosen[0], "No puts the question away and resets nothing")
	standalone._again.pressed.emit()
	await frames()
	standalone.find_children("*", "Button", true, false).filter(func(b): return b.text == "Yes")[0].pressed.emit()
	expect(chosen[0], "Yes confirms the reset")
	standalone.free()

	# Restart and Menu
	hud._pause._settings.back_requested.emit()
	await frames()
	hud._pause.find_children("*", "Button", true, false).filter(func(b): return b.text == "Restart")[0].pressed.emit()
	await frames()
	expect(restart_count[0] == 1 and not hud._pause.visible and not paused, "Restart closes the pause box and restarts the level")
	hud.open_pause()
	await frames()
	hud._pause.find_children("*", "Button", true, false).filter(func(b): return b.text == "Menu")[0].pressed.emit()
	expect(menu_count[0] == 1, "Menu leaves for the title page")
	hud.close_pause()

	# small windows
	for dimensions in [Vector2i(800, 600), Vector2i(640, 480)]:
		root.size = dimensions
		await frames()
		hud.open_pause()
		await frames()
		var window := Rect2(Vector2.ZERO, Vector2(dimensions)).grow(1.0)
		expect(window.encloses(hud._pause._pause.get_global_rect()), "the pause box fits a %dx%d window" % [dimensions.x, dimensions.y])
		hud._pause._settings_button.pressed.emit()
		await frames()
		expect(window.encloses(hud._pause._settings.get_global_rect()), "Settings in the pause box fits a %dx%d window" % [dimensions.x, dimensions.y])
		hud.close_pause()
	root.size = Vector2i(1280, 720)
	await frames()

	# the blocked states do not pause
	hud._intro.visible = true
	hud._sync_pause()
	hud.open_pause()
	expect(not hud._pause.visible, "the pause box does not open over the intro card")
	hud.dismiss_intro()
	level.free()
	await frames()
	expect(not root.get_node("Scroll").open_pause.is_valid(), "leaving the level takes the pause key back")

	print("POPUP BOXES REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)
