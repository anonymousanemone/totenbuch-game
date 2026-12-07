## Run with: Godot --path godot --script tools/export_scroll_map.gd -- /tmp/scroll-map.png
extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var scene = load("res://scenes/scroll.tscn").instantiate()
	scene.set_script(null)
	root.size = Vector2i(7124, 720)
	root.add_child(scene)
	scene.size = Vector2(7124, 720)
	UI.paint(scene)
	scene.get_node("Header").hide()
	scene.get_node("Footer").hide()
	for act in scene.get_node("Levels/Acts").get_children():
		var cards = act.get_node_or_null("Cards")
		if cards == null: continue
		for card in cards.get_children():
			if not card.has_meta("key"): continue
			var inked = card.get_meta("key") in ["prologue", "procession", "survival", "dangers"]
			var pic = card.get_node("Frame/Picture")
			pic.self_modulate.a = 1.0 if inked else 0.22
			pic.get_node("Restored").hide()
			pic.get_node("Current").hide()
			card.get_node("Title").add_theme_color_override("font_color", UI.INK if inked else UI.RULE)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img = img.get_region(Rect2i(0, 96, 7124, 450))
	var args = OS.get_cmdline_user_args()
	var output = args[0] if not args.is_empty() else "/tmp/scroll-map.png"
	print("EXPORT ", img.get_size(), " ", img.save_png(output))
	quit()
