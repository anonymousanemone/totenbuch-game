## Draws a wide scroll in smaller horizontal tiles on WebGL. Sprite and atlas coordinates
## still address the original pixels, including the cropped columns used in minigames.
class_name WebScrollTexture
extends Texture2D

const WIDE_SCROLL_FILES := ["strip.png", "strip144_145.png", "moveable_vert.png", "illustration.png"]
const TILE_WIDTH := 4094  # Leave one pixel of overlap on each side for linear filtering.
const WEBGL_LIMIT := 8192

var _image: Image
var _tiles: Array[ImageTexture] = []


static func source_path(path: String) -> String:
	return path + ".web-source"


static func for_web(texture: Texture2D) -> Texture2D:
	var source := load_source(texture)
	if source == null:
		return texture
	var tiled := WebScrollTexture.new()
	tiled._load_tiles(source)
	return tiled


static func load_source(texture: Texture2D) -> Image:
	if not OS.has_feature("web") or texture.get_width() <= WEBGL_LIMIT:
		return null
	var path := source_path(texture.resource_path)
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		push_error("Could not decode wide scroll: " + path)
		return null
	image.fix_alpha_edges()
	return image


static func prepare_scene(scene: Node) -> void:
	if not OS.has_feature("web"):
		return
	var textures := {}
	for node: Sprite2D in scene.find_children("*", "Sprite2D", true, false):
		if node.texture == null:
			continue
		var atlas := node.texture as AtlasTexture
		var source := atlas.atlas if atlas != null else node.texture
		if source == null or source.get_width() <= WEBGL_LIMIT:
			continue
		if not textures.has(source):
			textures[source] = for_web(source)
		if textures[source] == source:
			continue
		if atlas != null:
			atlas = atlas.duplicate()
			atlas.atlas = textures[source]
			node.texture = atlas
		else:
			node.texture = textures[source]


static func pixels(texture: Texture2D) -> Image:
	if texture is WebScrollTexture:
		return texture._image
	return texture.get_image()


static func region(texture: Texture2D, rect: Rect2, source: Image = null) -> Texture2D:
	if texture is WebScrollTexture:
		source = texture._image
	var atlas := AtlasTexture.new()
	if source == null:
		atlas.atlas = texture
		atlas.region = rect
	else:
		var origin := rect.position.floor()
		var bounds := Rect2i(Vector2i(origin), Vector2i(rect.end.ceil() - origin))
		atlas.atlas = ImageTexture.create_from_image(source.get_region(bounds))
		atlas.region = Rect2(rect.position - origin, rect.size)
	return atlas


func _load_tiles(image: Image) -> void:
	_image = image
	for x in range(0, _image.get_width(), TILE_WIDTH):
		var left := maxi(x - 1, 0)
		var right := mini(x + TILE_WIDTH + 1, _image.get_width())
		_tiles.append(ImageTexture.create_from_image(_image.get_region(Rect2i(left, 0, right - left, _image.get_height()))))


func _get_width() -> int:
	return _image.get_width()


func _get_height() -> int:
	return _image.get_height()


func _has_alpha() -> bool:
	return _image.get_format() in [Image.FORMAT_LA8, Image.FORMAT_RGBA8]


func _draw(canvas: RID, pos: Vector2, modulate: Color, transpose: bool) -> void:
	_draw_rect(canvas, Rect2(pos, get_size()), false, modulate, transpose)


func _draw_rect(canvas: RID, rect: Rect2, _tile: bool, modulate: Color, transpose: bool) -> void:
	_draw_rect_region(canvas, rect, Rect2(Vector2.ZERO, get_size()), modulate, transpose, false)


func _draw_rect_region(canvas: RID, rect: Rect2, source: Rect2, modulate: Color, transpose: bool, _clip_uv: bool) -> void:
	if not source.has_area() or not rect.abs().has_area():
		return
	var source_size := Vector2(source.size.y, source.size.x) if transpose else source.size
	var scale := rect.size.abs() / source_size
	for i in _tiles.size():
		var x := i * TILE_WIDTH
		var width := mini(TILE_WIDTH, _get_width() - x)
		var visible := source.intersection(Rect2(x, 0, width, _get_height()))
		if not visible.has_area():
			continue
		var offset := visible.position - source.position
		var size := visible.size
		if transpose:
			offset = Vector2(offset.y, offset.x)
			size = Vector2(size.y, size.x)
		if rect.size.x < 0.0:
			offset.x = source_size.x - offset.x - size.x
		if rect.size.y < 0.0:
			offset.y = source_size.y - offset.y - size.y
		var target := Rect2(rect.position + offset * scale, size * scale * rect.size.sign())
		visible.position.x -= maxi(x - 1, 0)
		_tiles[i].draw_rect_region(canvas, target, visible, modulate, transpose, false)
