## A picture of the world as it is drawn now with some of it left out: the frame (strip, lines, text, papyrus) without the
## figures. A minigame's closer view draws the frame from it at walking size, under the figures, which the camera
## brings closer (band_cover.gd holds the picture). The picture is rendered by a second viewport that shares the world
## and leaves out what is marked, so nothing on screen blinks. Nothing is drawn in a headless run: no picture (null).
extends RefCounted

const HIDDEN_LAYER := 2          ## the canvas layer the left-out nodes are moved to (the screen draws every layer)


## The viewport as drawn from the camera now, without `hidden` (canvas items and everything under them).
static func take(host: Node2D, hidden: Array) -> Image:
	if DisplayServer.get_name() == "headless":
		await host.get_tree().process_frame
		return null
	var was := {}
	for n in hidden:
		if n is CanvasItem:
			was[n] = n.visibility_layer
			n.visibility_layer = HIDDEN_LAYER
	var main := host.get_viewport()
	var logical: Vector2 = host.get_viewport_rect().size
	var px := float(main.get_texture().get_width()) / logical.x
	var sub := SubViewport.new()
	sub.world_2d = main.find_world_2d()
	sub.canvas_cull_mask = 1
	sub.size = Vector2i((logical * px).round())
	sub.size_2d_override = Vector2i(logical)
	sub.size_2d_override_stretch = true
	sub.disable_3d = true
	sub.render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera2D.new()
	camera.position = host.camera.get_screen_center_position()
	camera.zoom = host.camera.zoom
	sub.add_child(camera)
	host.add_child(sub)
	await RenderingServer.frame_post_draw
	var img := sub.get_texture().get_image()
	sub.queue_free()
	for n in was:
		if is_instance_valid(n):
			n.visibility_layer = was[n]
	return img
