## UI integration checks: pause, layout, pagination, context, and state-aware hints.
## Optional --ui-images=/tmp/totenbuch-ui saves representative rendered screenshots.
extends SceneTree

var failures: Array[String] = []
var image_dir := ""


func _initialize() -> void:
	_run.call_deferred()


func expect(condition: bool, description: String) -> void:
	print(("PASS " if condition else "FAIL ") + description)
	if not condition:
		failures.append(description)


## True when `text` is one of the Hint-button steps of a puzzle phase, as `puzzles.gd` shows them.
func in_phase(reader, puzzle: String, phase: String, text: String) -> bool:
	var entries: Array = reader.data.puzzles[puzzle].hints.phases[phase]
	for step in entries.size():
		if text == entries[step].text + (reader.MORE_HINTS if step < entries.size() - 1 else ""):
			return true
	return false


func frames(count := 5) -> void:
	for i in count:
		await process_frame


func inside(control: Control) -> bool:
	var rect := control.get_global_rect()
	return Rect2(Vector2.ZERO, Vector2(root.size)).grow(1.0).encloses(rect)


func shot(name: String) -> void:
	if image_dir == "":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(image_dir.path_join(name + ".png"))


func _message_lifetime(level) -> void:
	var hud = level.hud
	var band: float = hud.bottom_height()
	hud.say("Scribe", "Timed line")
	hud._expiry.custom_step(4.9)
	expect(hud._text == "Timed line" and hud._say.modulate.a == 1.0, "ordinary text has five seconds of reading time")
	hud._expiry.custom_step(0.2)
	expect(hud._say.modulate.a < 1.0 and is_equal_approx(hud._tag.modulate.a, hud._say.modulate.a)
		and hud.bottom_height() == band, "tag and text fade together without resizing the band")
	hud.say("Scribe", "Replacement", "default", -1.0)
	expect(hud._expiry == null and hud._text == "Replacement" and hud._say.modulate.a == 1.0
		and hud._tag.modulate.a == 1.0, "a persistent replacement cancels the fade and restores opacity")

	hud.say("Scribe", "Paused line", "default", 0.02)
	hud.toggle_journal(true)
	await create_timer(0.32).timeout
	expect(hud._text == "Paused line" and hud._say.modulate.a == 1.0, "reading the Journal pauses message expiry")
	hud.toggle_journal(false)
	await create_timer(0.32).timeout
	expect(hud._text == "" and not hud._tag.visible, "a duration override expires after play resumes")

	# the tag hidden by an expired line and shown again a frame or two later (a player clicking one figure after another)
	# is as wide as its speaker's name, whichever name came before
	var names := ["Jackal standard", "Ibis standard", "Placenta standard", "Bull standard", "Scribe", "Vulture standard"]
	var small: Array[String] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 400:
		hud.say(names[rng.randi() % names.size()], "A line.", "default", 0.3)
		if rng.randf() < 0.3:
			hud._show_line("", "", "default")
		var waited := rng.randi() % 3
		for f in waited:
			await process_frame
		if waited > 0 and hud._tag.visible and hud._tag.size.x + 0.5 < hud._tag.get_combined_minimum_size().x:
			small.append(hud._tag_label.text)
	expect(small.is_empty(), "the speaker's tag is never narrower than its name after spam clicking %s" % [small.slice(0, 3)])
	hud.say("Scribe", "Expiring line", "default", 0.01)
	hud.say_later("Scribe", "Scheduled after clear", 0.04)
	hud._expiry.custom_step(0.3)
	await create_timer(0.06).timeout
	expect(hud._text == "Scheduled after clear", "clearing a line preserves a scheduled follow-up")

	level._table_now()
	var instructions: String = hud._text
	hud.say("Scribe", "Temporary feedback")
	hud.flash_success()
	hud.say_later("Scribe", "Scheduled after restoration", 0.04)
	hud._expiry.custom_step(7.0)
	expect(hud._text == instructions and hud._say.modulate.a == 1.0, "temporary feedback restores active table instructions")
	await create_timer(0.06).timeout
	expect(hud._text == "Scheduled after restoration", "restoring instructions preserves a scheduled follow-up")
	hud.say("Hint", "Hint remains visible")
	expect(hud._expiry == null, "Hint replaces feedback without expiring")
	level.leave_table()

	var item: MoveableObject = level.ending.objects["stand"]
	level.ending.take("stand")
	item.request_description()
	var description: String = hud._text
	expect(hud._expiry != null, "inspecting a carried object uses the ordinary timer")
	level.ending.hold("stand")
	item.request_description()
	expect(hud._expiry == null and hud._text == description, "starting a drag protects the object's description")
	level.ending.unhold()
	hud._expiry.custom_step(2.9)
	expect(hud._text == description and hud._say.modulate.a == 1.0, "ending a drag quietly leaves three seconds to read")
	hud._expiry.custom_step(0.4)
	expect(hud._text == "", "the description fades after the post-drag reading time")
	level.ending.hold("stand")
	item.request_description()
	hud.say("Scribe", "Gameplay feedback")
	level.ending.unhold()
	hud._expiry.custom_step(3.4)
	expect(hud._text == "Gameplay feedback" and hud._say.modulate.a == 1.0, "releasing an item does not shorten replacement feedback")
	level.ending.reset()

	hud.say("Scribe", "Expires before outro", "default", 0.01)
	hud.show_outro_later("Scheduled outro", 0.04)
	hud._expiry.custom_step(0.3)
	await create_timer(0.06).timeout
	expect(hud._outro.visible, "automatically clearing text preserves a scheduled outro")
	hud.reset_view()


func _run() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--ui-images="):
			image_dir = argument.trim_prefix("--ui-images=")
			DirAccess.make_dir_recursive_absolute(image_dir)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for dimensions in [Vector2i(1280, 720), Vector2i(800, 600), Vector2i(640, 480)]:
		root.size = dimensions
		await frames()
		for name in ["procession", "dangers"]:
			var level = load("res://scenes/%s.tscn" % name).instantiate()
			root.add_child(level)
			var hud = level.hud
			await frames(8)
			var label := "%s %dx%d" % [name, dimensions.x, dimensions.y]
			expect(paused, label + " introduction pauses gameplay")
			var layout: Dictionary = hud._overlay_layouts[0]
			expect(inside(layout.scroll.get_parent().get_parent()), label + " introduction fits viewport")
			if dimensions.x == 1280:
				await shot(name + "-intro")
			hud.dismiss_intro()
			expect(not paused, label + " begin resumes gameplay")
			level.set_process(false)
			hud.say("Scribe", "Drag offerings into place, lowest first. Use the upper shelf to clear space. Ask the lector what can go next.")
			await frames(8)
			var message: Control = hud._say
			var row: Control = message.get_parent()
			expect(hud._say.get_theme_font_size("normal_font_size") == UI.DIALOGUE, label + " long dialogue keeps the dialogue size")
			hud.say("Scribe", "Walk left, toward the crocodiles.")
			await frames(8)
			expect(hud._say.get_theme_font_size("normal_font_size") == UI.DIALOGUE, label + " a short line keeps the large font")
			expect(absf(message.get_global_rect().get_center().y - row.get_global_rect().get_center().y) <= 2.0, label + " dialogue is centred in the strip")
			hud.say("You, before the last judge", "The judges have heard you.")
			await frames()
			expect(inside(hud._tag), label + " long speaker tag fits viewport")
			hud.say("Scribe", "Drag offerings into place, lowest first. The upper shelf catches loose offerings. Drag them across it to use them.")
			await frames()
			if dimensions.x == 800 and name == "procession":
				await shot("dialogue-800")
			for i in 12:
				hud.add_journal_entry("Figure %d" % i, "A figure in the procession.", level.get_node("Strip").texture)
			level.set_process(true)
			hud.toggle_journal(true)
			var before: Vector2 = level.avatar.position
			var press := InputEventAction.new()
			press.action = "ui_left"
			press.pressed = true
			Input.parse_input_event(press)
			await frames()
			expect(paused and level.avatar.position == before, label + " Journal blocks keyboard movement")
			press.pressed = false
			Input.parse_input_event(press)
			expect(inside(hud._journal_sheet), label + " Journal fits viewport")
			if dimensions.x == 640 and name == "procession":
				await shot("journal-640")
			Input.action_press("ui_down")
			hud.toggle_journal(false)
			expect(not paused, label + " closing Journal resumes gameplay")
			expect(not Input.is_action_pressed("ui_down"), label + " reading keys cannot exit a scene on resume")
			if dimensions.x == 1280 and name == "dangers":
				level.start_fight(level.ENCOUNTERS.filter(func(entry): return entry.id == "e37")[0])
				level.hint()
				expect(hud._text == level._hints.data.puzzles["dangers." + level.fight.e.id].hints.phases.fight[0].text + level._hints.MORE_HINTS, "hint describes the chosen fight rather than the first unsolved one")
				var before_time: float = level.fight.t
				hud.toggle_journal(true)
				await frames()
				expect(level.fight.t == before_time, "Journal freezes active danger timing")
				hud.toggle_journal(false)
				hud.say("Scribe", "Fight feedback")
				level.leave_fight()
				hud._expiry.custom_step(7.0)
				expect(hud._text == "", "fight instructions cannot return while its vignette closes")
			if dimensions.x == 1280 and name == "procession":
				await _message_lifetime(level)
				for c in level.CAPTIONS:   # each caption in the top register is a spell's title
					var at: Vector2 = level._descriptions.box(c.id).get_center()
					var cap: Dictionary = level._pick(at)
					expect(cap.get("type", "") == "caption" and cap.spell == c.spell, "procession caption at x %d is spell %d" % [at.x, c.spell])
					level._set_hover(cap)
					expect(not level._glows.is_empty(), "procession caption of spell %d glows" % c.spell)
				level._set_hover({})
				level._table_now()
				level.hint()
				expect(in_phase(level._hints, "procession.offerings", "build", hud._text), "offering hints take priority over unfinished hauling")
				level.leave_table()
				hud.say("Scribe", "Old interaction")
				hud.say_later("Scribe", "Stale message", 0.01)
				hud.say("Scribe", "New interaction")
				await create_timer(0.03).timeout
				expect(hud._text == "New interaction", "delayed feedback cannot overwrite a newer instruction")
			if dimensions.x == 1280 and name != "procession":
				level.finish()
				await create_timer(1.3).timeout
				if name == "dangers":   # no outro: the breath signs sweep it away into the next level
					expect(is_instance_valid(level._wipe) and level._wipe.get_parent() == root, name + " ending sweeps on with the breath signs")
					await create_timer(1.0).timeout
					await shot(name + "-wipe")
					level._wipe.free()
				else:
					expect(hud._outro.visible, name + " actual ending remains readable")
					var next: Dictionary = root.get_node("Scroll").next_built(name)
					expect(hud._outro_text.text.contains(next.get("title", "Return to the scroll")), name + " ending names the actual next destination")
					await shot(name + "-outro")
			hud.show_outro("The road is clear. You carry the breath of life.\n\nGo on to the next scene.")
			await frames(8)
			expect(paused and inside(hud._overlay_layouts[1].scroll.get_parent().get_parent()), label + " outro pauses and fits viewport")
			if dimensions.x == 640 and name == "dangers":
				await shot("outro-640")
			level.free()
			await frames()
		var menu = load("res://scenes/menu.tscn").instantiate()
		root.add_child(menu)
		await frames()
		for page in [menu._title, menu._settings, menu._map]:
			menu._show(page)
			await frames()
			if page == menu._title:
				expect(inside(menu._title.get_child(0).get_child(4).get_child(0)), "%dx%d title page fits viewport" % [dimensions.x, dimensions.y])
				if dimensions.x == 640:
					await shot("title-640")
			if page == menu._settings:
				expect(inside(page.get_child(0).get_child(0)), "%dx%d menu sheet fits viewport" % [dimensions.x, dimensions.y])
			if page == menu._map:
				var card: Control = menu._map.cards[0]
				card.grab_focus()
				expect(menu._chosen == card.get_meta("key"), "keyboard focus selects and highlights its map card")
			if dimensions.x == 800 and page == menu._settings:
				await shot("settings-800")
		menu.free()
		await frames()
	await _test_feedback()
	await _test_procession_scenes()
	await _test_procession_camera_hold()
	await _test_journal_button()
	await _test_journal_page()
	await _test_success_over_hover()
	print("UI REGRESSIONS ", "OK" if failures.is_empty() else "FAILED")
	quit(0 if failures.is_empty() else 1)


func _test_feedback() -> void:
	root.size = Vector2i(1280, 720)
	var level = load("res://scenes/dangers.tscn").instantiate()
	root.add_child(level)
	level.hud.dismiss_intro()
	level._instant = true
	for e in level.ENCOUNTERS:   # each spell's caption in the top register gives its title
		if e.has("caption"):
			var at := Vector2(e.caption[0] + 30.0, 70.0)   # clear of any heka word or clue sign
			while level._clue_sign_at(at) != "":
				at.x += 20.0
			var c: Dictionary = level._caption_at(at)
			expect(c.get("id", "") == e.id, e.id + " caption is under its own frame")
			level._set_caption_hover(c)
			var inked: bool = level._caption_ink_rect(c).size != Vector2.ZERO
			expect(is_instance_valid(level._caption_glow) == inked, e.id + (" caption glows" if inked else " caption has no ink, so nothing glows"))
	level._set_caption_hover({})
	for id in level.level.heka:   # the heka words in a caption keep their own click
		var words: Array = level.level.heka[id]
		var r: Rect2 = level.actor_rect(words[0])
		expect(level._caption_at(r.get_center()).is_empty(), words[0] + " stays the heka sign, not the caption")
		expect(level._hover_at(r.get_center()) == [words[0]], words[0] + " glows alone on the scroll (part for whole)")
		var owner: Dictionary = level.ENCOUNTERS.filter(func(e): return e.id == id)[0]
		expect(words.all(func(w): return w in level._caption_signs(owner)), id + " the whole caption glows with its heka word")
	var e31: Dictionary = level.ENCOUNTERS[0]
	level.hud.say("Scribe", "Test message")
	level.avatar.position.x = level.span(e31).y - 100.0 * level.unit
	level._check_position()
	expect(level.hud._text == "Test message", "walking into spell 31 keeps the current line")
	level.take(level.ENCOUNTERS.filter(func(e): return e.id == "e38")[0])
	var volume := AudioServer.get_bus_volume_db(0)
	AudioServer.set_bus_volume_db(0, -80.0)
	for encounter in level.ENCOUNTERS:
		if encounter.kind not in level.FIGHTS:
			continue
		level.set_process(false)     # the fight stands still between the checks and the pictures
		level.start_fight(encounter)
		expect(level.hud._text == UI.plain(level._hints.text("dangers." + encounter.id, "instructions")), encounter.id + " clicking the danger says its rule, with no Space to start")
		expect(level.hud._tag_label.text == encounter.tag, encounter.id + " the fight speaks under the danger's name, not the scribe's")
		var f0: Dictionary = level.fight.frame0
		var f1: Dictionary = level.fight.frame1
		var lw: float = (level.level.rules[0][1] - level.level.rules[0][0]) * level.fight.cam0.z
		var vp: Vector2 = level.get_viewport_rect().size
		var wide: bool = encounter.kind in ["crocs", "roach", "creep"]
		expect(is_equal_approx(level.fight.line, lw) and f1.l == 0.0 and f1.r == vp.x and f1.top == f0.top,
			encounter.id + " the frame opens to the screen's edges, its lines as thick as while walking, the band's top line where it is")
		expect(f1.bot <= vp.y - level.hud.bottom_height() - level.hud.tag_reach(), encounter.id + " the frame's bottom line stays clear of the speaker's tag")
		expect(wide or (is_equal_approx(f1.s, f0.s) and is_equal_approx(f1.rule, f0.rule)),
			encounter.id + " the caption keeps its walking size and height (only the wide fights zoom it out)")
		var ink: Vector2 = level._caption_ink(level.fight.cell)
		var mid: float = f1.cap.x + ((ink.x + ink.y) / 2.0 - level.fight.cell.position.x) * f1.s
		expect(absf(mid - vp.x / 2.0) < 1.0, encounter.id + " the caption is centred")
		level._update_fight(0.1)
		expect(level.fight.t > 0.0, encounter.id + " the danger starts at once")
		level._feedback_once("test", "First mistake")
		level._feedback_once("test", "Repeated mistake")
		expect(level.hud._text == "First mistake", encounter.id + " repeated mistakes do not spam instructions")
		if encounter.kind == "crocs":
			var croc: Dictionary = level.fight.crocs[0]
			croc.s = "crawl"
			croc.red = true
			croc.node.position = level.fight.pos + level._tip_offset() - level.crocodiles._croc_head(croc.node, croc.dir)
			level.fight.force_heka = false
			level.crocodiles._croc_strike()
			expect(croc.s == "crawl" and not level.hud._text.contains("shift"), encounter.id + " plain bronze does nothing to a red crocodile, and no one says to hold Shift")
		level.fight.health = 2 if level.fight.has("health") else 0
		if encounter.kind in ["crocs", "twin", "creep", "apep", "sheaf"]:
			await frames()
			await shot("danger-" + encounter.id)
			if encounter.id == "e31" and image_dir != "":
				var filter := CanvasLayer.new()
				filter.layer = 100
				var rect := ColorRect.new()
				rect.size = Vector2(root.size)
				rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var shader := Shader.new()
				shader.code = "shader_type canvas_item; uniform sampler2D screen : hint_screen_texture, filter_nearest; void fragment() { vec3 c = texture(screen, SCREEN_UV).rgb; COLOR = vec4(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), 1.0); }"
				var material := ShaderMaterial.new()
				material.shader = shader
				rect.material = material
				filter.add_child(rect)
				root.add_child(filter)
				await frames()
				await shot("danger-grayscale")
				filter.free()
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		level._unhandled_input(escape)
		expect(level.fight.is_empty() and level.avatar.visible, encounter.id + " Esc returns to exploration")
		level.start_fight(encounter)
		expect(level.fight.get("feedback", {}).is_empty(), encounter.id + " reopening resets first-occurrence advice")
		level.leave_fight()
		level.set_process(true)
	AudioServer.set_bus_volume_db(0, volume)
	level.free()
	await frames()


func _test_procession_scenes() -> void:
	root.size = Vector2i(1280, 720)
	var level = load("res://scenes/procession.tscn").instantiate()
	root.add_child(level)
	level.hud.dismiss_intro()
	var bounds: Rect2 = level._slot_hit_rect(level.POLES[0])
	for pole in level.POLES:
		bounds = bounds.merge(level._slot_hit_rect(pole))
	for side in [-1, 1]:
		level.avatar.position.x = bounds.position.x - 80.0 * level.unit if side < 0 else bounds.end.x + 80.0 * level.unit
		level._update_camera(1.0)
		level.enter_standards()
		level.avatar._process(0.0)
		await frames(20)
		expect(level.in_standards, "standards entry works from either side")
		expect(level.SCROLL_CAMERA.visible_rect(level.camera, level.get_viewport_rect().size).has_point(level.avatar.position), "avatar remains in the standards frame")
		if not level.SCROLL_CAMERA.visible_rect(level.camera, level.get_viewport_rect().size).has_point(level.avatar.position):
			print("FRAME ", level.SCROLL_CAMERA.visible_rect(level.camera, level.get_viewport_rect().size), " avatar=", level.avatar.position)
		level.act_slot("pole1")
		expect(level.held != "" and level.slot.pole1 == "", "taking a standard-bearer takes him from his place")
		level.hint()
		expect(in_phase(level._hints, "procession.standards", "sort", level.hud._text), "carried-standard hint stays with the sorting task")
		if side < 0:
			await frames()
			await shot("standards-frame")
		level._unhandled_input(key_press(KEY_UP))
		level._unhandled_input(key_press(KEY_DOWN))
		expect(level.in_standards, "vertical arrows keep the standards open")
		level._unhandled_input(key_press(KEY_LEFT if side < 0 else KEY_RIGHT))
		expect(not level.in_standards and level.held == "", "arrow exit returns carried standard safely")
	level._table_now()
	level.reset()
	level._table_now()
	expect(level.hud._text == level.PUZZLES.text("procession.offerings", "instructions"), "table entry after restart shows instructions")
	level.leave_table()
	var haul_y: float = level.avatar.position.y
	var driver: Dictionary = level.hotspots.filter(func(h): return h.label == "Ox-driver")[0]
	var driver_ink := procession_ink(level, driver)
	expect(driver_ink.is_finite(), "the ox-driver has clickable ink")
	if driver_ink.is_finite():
		level._click_world(driver_ink)
	level.avatar._process(100.0)
	level.avatar._process(0.1)
	expect(level.haul.active and level.haul.phase != HaulSledge.Phase.PLAYING, "clicking the ox-driver takes up the rope, and nothing begins yet")
	expect(level.avatar.position == Vector2(11407.0, haul_y) and not level.avatar.sprite.flip_h,
		"taking up the rope uses the authored position and facing")
	level.haul._tween.custom_step(1.0)
	expect(level.haul.phase == HaulSledge.Phase.WAITING and level.hud._text == level.PUZZLES.text("procession.haul", "instructions"),
		"the open view waits for [enter], showing the instructions")
	level._unhandled_input(key_press(KEY_ESCAPE))
	level.haul._tween.custom_step(2.0)
	level._process(0.0)
	expect(not level.haul.active and level.avatar.visible, "[esc] leaves before [enter]")
	expect(level.avatar.position == Vector2(11407.0, haul_y) and not level.avatar.sprite.flip_h,
		"letting go of the rope returns to the authored position and facing")
	level.avatar._process(100.0)
	var hauler: Dictionary = level.hotspots.filter(func(h): return h.id == "hauler")[0]
	var rope_ink := procession_ink(level, hauler)
	expect(rope_ink.is_finite(), "the rope has clickable ink")
	if rope_ink.is_finite():
		level._click_world(rope_ink)
		level.avatar._process(100.0)
		level.avatar._process(0.1)
	expect(level.haul.active, "clicking the rope starts the haul")
	if not level.haul.active:
		level.free()
		return
	level.haul._tween.custom_step(1.0)
	expect(level.haul.phase == HaulSledge.Phase.WAITING, "the hauling does not start after the opening by itself")
	level._unhandled_input(key_press(KEY_SPACE))
	expect(level.haul.phase == HaulSledge.Phase.WAITING, "[space] does not begin it")
	level._unhandled_input(key_press(KEY_ENTER))
	expect(level.haul.phase == HaulSledge.Phase.PLAYING, "[enter] starts the hauling count-in")
	level.haul.instant = true
	level._unhandled_input(key_press(KEY_RIGHT))
	level._process(0.0)
	expect(not level.haul.active and level.avatar.visible and level.avatar.is_processing(), "[→] lets go of the rope and restores the walking avatar")

	level.free()
	await frames()


func procession_ink(level, spot: Dictionary) -> Vector2:
	for sprite: Sprite2D in level._hot_sprites(spot.id):
		var rect := sprite.get_rect()
		var art := sprite.texture.get_image()
		for y in range(0, art.get_height(), 2):
			for x in range(0, art.get_width(), 2):
				if art.get_pixel(x, y).a < 0.8:
					continue
				var point := sprite.to_global(rect.position + Vector2(x, y))
				var target: Dictionary = level._pick(point)
				if target.get("spot", {}).get("id") == spot.id:
					return point
	return Vector2.INF


func _test_procession_camera_hold() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	root.add_child(viewport)
	var level = load("res://scenes/procession.tscn").instantiate()
	viewport.add_child(level)
	level.hud.dismiss_intro()
	level.set_process(false)
	for focus in ["table", "water"]:
		viewport.size = Vector2i(1280, 720)
		level.reset()
		level.set_process(false)
		var origin: Vector2 = level.camera.position
		level.avatar.position.x = level.level.table.stand if focus == "table" else level.water.stand_x()
		level._update_camera(1.0)
		expect(level.camera.position != origin, "walking to " + focus + " moves the camera")
		if focus == "table":
			level._table_now()
			for step in 10:
				level._update_camera(0.1)
		else:
			level._water_now()
			level._update_camera(1.0)
		var size: Vector2 = viewport.size
		var v: Vector2 = Vector2(level.level.table.view[0], level.level.table.view[1]) if focus == "table" else level.water.view()
		var fit: float = (size.y - level.hud.top_height() - level.hud.bottom_height() - 10.0) / (level.SCROLL_CAMERA.view_height(level.level) - level.VIEW_TOP)
		var z := clampf(minf(fit, size.x / (v.y - v.x + 2.0 * level.SCENE_MARGIN)), 0.2 / level.unit, 2.4 / level.unit)
		var x: float = level.SCROLL_CAMERA.clamp_horizontal((v.x + v.y) / 2.0, size.x / z, level.level.width)
		var y: float = level.VIEW_TOP + (size.y / 2.0 - level.hud.top_height()) / z if level.FRAME_FROM_TOP else level.SCROLL_CAMERA.vertical_center(
			level.SCROLL_CAMERA.view_height(level.level), level.hud.top_height(), level.hud.bottom_height(), z, level.VIEW_TOP)
		expect(level._focus == focus and level.camera.zoom.is_equal_approx(Vector2(z, z))
			and level.camera.position.is_equal_approx(Vector2(x, y)), focus + " starts with the expected framing")
		var framing := Transform2D(0.0, level.camera.zoom, 0.0, level.camera.position)
		viewport.size = Vector2i(800, 600)
		level._update_camera(0.1)
		expect(level.camera.zoom == framing.get_scale() and level.camera.position == framing.origin, focus + " keeps its framing after resize")
		level._unhandled_input(key_press(KEY_LEFT))
		level._update_camera(1.0)
		expect(level._focus == "" and level.camera.position != framing.origin, focus + " releases framing on exit")
	viewport.free()
	await frames()


## The Journal button is in the Prologue, Procession, Dangers and Survival strips and nowhere else; no level has a J key. The button opens
## and closes the page, does nothing under the intro or a forced tutorial step, and shows the recorded count once there is one.
func _test_journal_button() -> void:
	for key in ["hall", "survival", "prologue", "procession", "dangers"]:
		var level = load("res://scenes/%s.tscn" % key).instantiate()
		root.add_child(level)
		await frames(8)
		var hud = level.hud
		var wanted: bool = key in ["prologue", "procession", "dangers", "survival"]
		var buttons := []
		for b in hud._root.find_children("*", "TextureButton", true, false):
			if b.texture_normal != null and b.texture_normal.resource_path.contains("icon_journal"):
				buttons.append(b)
		expect(buttons.size() == (1 if wanted else 0), "%s has %s Journal button" % [key, "a" if wanted else "no"])
		hud._input(key_press(KEY_J))
		expect(not hud._journal_page.visible, "%s: J does not open the Journal" % key)
		if wanted and buttons.size() == 1:
			var button: TextureButton = buttons[0]
			button.pressed.emit()
			expect(not hud._journal_page.visible, "%s: the Journal button does nothing under the intro" % key)
			hud.dismiss_intro()
			expect((hud._journal_box.get_child(1) as Label).text == "journal", "%s: the button's word is 'journal' before anything is recorded" % key)
			button.pressed.emit()
			expect(hud._journal_page.visible and paused, "%s: the Journal button opens the page and pauses" % key)
			button.pressed.emit()
			expect(not hud._journal_page.visible and not paused, "%s: the Journal button closes the page and resumes" % key)
			hud.add_journal_entry("A figure", "Text.", load("res://assets/procession/figures/avatar.png"))
			expect((hud._journal_box.get_child(1) as Label).text == "journal", "%s: the button still says 'journal' once something is recorded: it shows no count" % key)
			hud.focus(false)
			expect(button.disabled, "%s: the Journal button is greyed out while the tutorial's dark is up" % key)
			hud.focus(true)
			button.pressed.emit()
			expect(not hud._journal_page.visible, "%s: the Journal button does nothing in a forced step" % key)
			hud.release_focus(false)
			expect(not button.disabled, "%s: the Journal button comes back when the dark goes" % key)
			hud.reset_view()
			expect((hud._journal_box.get_child(1) as Label).text == "journal", "%s: a restart clears the count on the button" % key)
		level.queue_free()
		await frames(2)
	await frames()


## The Journal page (menus.html, B): the chosen entry's name and description on the page, one icon for each entry in a row in scroll
## order (the first figure on the scroll at the right edge, entries with no place on the scroll newest first at the left end),
## the chosen icon boxed, the scribe's strip hidden and the title bar's close sign in place of restart and menu while it is open.
func _test_journal_page() -> void:
	var level = load("res://scenes/prologue.tscn").instantiate()
	root.add_child(level)
	await frames(8)
	var hud = level.hud
	hud.dismiss_intro()
	var tex: Texture2D = load("res://assets/procession/figures/avatar.png")
	expect(hud._journal_empty.visible and not hud._journal_name.visible, "an empty Journal shows the level's hint, not an entry")
	hud.add_journal_entry("Left figure", "Left text.", tex, "a", "Left", 100.0)
	hud.add_journal_entry("Right figure", "Right text.", tex, "b", "Right", 300.0)
	hud.add_journal_entry("Lesson", "Lesson text.", tex, "c")
	hud.add_journal_entry("Later lesson", "Later text.", tex, "d")
	var cells: Array = hud._journal_reel.get_children()
	var expected := ["d", "c", "a", "b"]
	expect(expected.all(func(id): return cells[expected.find(id)] == hud._journal_entries[id].node),
		"the icons run: entries without a place on the scroll newest first at the left, then the figures from the scroll's end back, so the first sits at the right edge")
	expect(hud._journal_sel == "d" and hud._journal_name.text == "Later lesson" and hud._journal_text.text == "Later text.",
		"the page shows the entry just recorded")
	hud.toggle_journal(true)
	await frames(3)
	expect(not hud._strip.visible and hud._journal_back.visible and not hud._bar_buttons.any(func(b): return b.visible),
		"an open Journal hides the scribe's strip and shows the close sign in place of restart and menu")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	hud._journal_entries["a"].node.gui_input.emit(click)
	expect(hud._journal_name.text == "Left figure" and hud._journal_text.text == "Left text.", "clicking an icon puts its entry on the page")
	var chosen: StyleBoxFlat = hud._journal_entries["a"].frame.get_theme_stylebox("panel")
	var other: StyleBoxFlat = hud._journal_entries["b"].frame.get_theme_stylebox("panel")
	expect(chosen.border_color == UI.TAG and other.border_color.a == 0.0, "the chosen icon is boxed in red")
	expect(hud._journal_pic.get_global_rect().size.y <= hud._journal_pic_max.y + 1.0 and hud._journal_sheet.get_global_rect().encloses(hud._journal_pic.get_global_rect()),
		"the figure stays inside the sheet")
	var band: StyleBoxFlat = hud._journal_sheet.get_theme_stylebox("panel")
	expect(band.bg_color == UI.TAG_HINT and band.border_color == UI.INK and band.content_margin_left >= band.border_width_left + 4,
		"the sheet's border is ink, then a band of hint gold that the papyrus leaves showing")
	if Vector2(root.size) == Vector2(1280, 720):
		expect(hud._journal_sheet.get_global_rect() == Rect2(120, hud.top_height() + 90, 1040, 720 - hud.top_height() - 180),
			"at 1280 x 720 the sheet sits 120 px in from the sides and 90 px under the title bar and above the bottom (journal draft B)")
	hud._journal_back.pressed.emit()
	expect(not hud._journal_page.visible and hud._strip.visible and not hud._journal_back.visible and hud._bar_buttons.all(func(b): return b.visible),
		"the close sign closes the Journal and gives back the strip, restart and menu")
	hud.toggle_journal(true)
	hud._input(key_press(KEY_ESCAPE))
	expect(not hud._journal_page.visible and hud._strip.visible, "[esc] closes the Journal")
	hud.reset_view()
	await frames(2)
	expect(hud._journal_entries.is_empty() and hud._journal_reel.get_child_count() == 0 and hud._journal_empty.visible,
		"a restart clears the row and the page")
	level.queue_free()
	await frames(2)


## A success flash overtakes the hover glow of the same drawing, whichever came first, and the hover glow comes back after it.
func _test_success_over_hover() -> void:
	for hover_first in [true, false]:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/procession/figures/avatar.png")
		root.add_child(sprite)
		var hover: Sprite2D
		if hover_first:
			hover = UI.hover_glow(sprite)
		UI.success_flash(sprite)
		if not hover_first:
			hover = UI.hover_glow(sprite)
		var order := "hover then success" if hover_first else "success then hover"
		expect(not hover.visible, "%s: the hover glow gives way while the success glow shows" % order)
		await create_timer(UI.SUCCESS_IN + UI.SUCCESS_OUT + 0.3).timeout
		expect(is_instance_valid(hover) and hover.visible, "%s: the hover glow returns when the success glow is gone" % order)
		sprite.free()
	await frames()


func key_press(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event
