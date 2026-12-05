## Shared inspection content; scene geometry and gameplay state remain in the level scripts.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const HIT_CELL := 4          ## outlines are traced at 1/4 size (two halvings): about this many px of air round a drawing count as a hit
const JOURNAL_PICTURE_GAP := 8
var entries: Dictionary
var _level: String
var _outlines := {}          ## texture -> its drawing's filled outlines (polygons, in texture px)
var _boxes := {}             ## registry ID -> Area2D: the few targets hit by their box, not their drawing
const JOURNAL_LEVELS := ["prologue", "procession", "dangers", "survival"]   ## the levels with a Journal button (the rest have none)
var cards := {}              ## the level's journals.json: card id -> {members, and optionally title, text, picture (an image file), reflash, ...}; empty where the level has none
var _card_of := {}           ## registry id -> the card it records into
static var _ink_bounds := {}


func _init(level: String) -> void:
	_level = level
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/%s/registry.json" % level))
	entries = content.entries
	var path := "res://assets/%s/journals.json" % level
	if FileAccess.file_exists(path):
		cards = JSON.parse_string(FileAccess.get_file_as_string(path)).cards
		for card in cards:
			for member in cards[card].get("members", []):
				_card_of[member] = card


## Whether this level's HUD has the Journal button.
func journal_enabled() -> bool:
	return _level in JOURNAL_LEVELS


## The journal's key for entry `id`.
func key(id: String) -> String:
	return _level + "/" + id


## How many cards the level's Journal can hold: its journals.json cards, or, in a level without one, its registry entries
## that are not marked `journal: false`.
func journal_total() -> int:
	if not cards.is_empty():
		return cards.size()
	return entries.values().filter(func(entry): return entry.get("journal", true)).size()


## The card that clicking registry entry `id` records into ("" if it records none).
func card_of(id: String) -> String:
	if not cards.is_empty():
		return _card_of.get(id, "")
	return id if entries[id].get("journal", true) else ""


## Catalog paths are relative to the level folder. Named pictures can replace the default or form a row on one groundline.
func _journal_picture(card: Dictionary, picture_ids: Array) -> Texture2D:
	var pictures: Dictionary = card.get("pictures", {})
	if picture_ids.size() <= 1:
		var path: String = card.picture if picture_ids.is_empty() else pictures.get(picture_ids[0], card.picture)
		return load("res://assets/%s/%s" % [_level, path])
	var images: Array[Image] = []
	var width := 0
	var height := 0
	for id in picture_ids:
		if id == "":
			continue
		var texture: Texture2D = load("res://assets/%s/%s" % [_level, pictures[id]])
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		images.append(image)
		width += image.get_width() + JOURNAL_PICTURE_GAP
		height = maxi(height, image.get_height())
	var canvas := Image.create(maxi(width - JOURNAL_PICTURE_GAP, 1), maxi(height, 1), false, Image.FORMAT_RGBA8)
	var x := 0
	for image in images:
		canvas.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(x, height - image.get_height()))
		x += image.get_width() + JOURNAL_PICTURE_GAP
	return ImageTexture.create_from_image(canvas)


func text(id: String, variant := "default") -> String:
	var descriptions: Dictionary = entries[id].descriptions
	return descriptions.get(variant, descriptions.default)


func line(id: String, variant := "default", spoken := false) -> Dictionary:
	var entry: Dictionary = entries[id]
	return {"speaker": entry.get("speaker", entry.name) if spoken else entry.name,
		"text": entry.speech if spoken and entry.has("speech") else text(id, variant)}


func target_class(id: String) -> String:
	return "caption" if "caption" in id else "figure"


func show(id: String, hud: CanvasLayer, variant := "default", spoken := false,
		item: MoveableObject = null) -> void:
	var content := line(id, variant, spoken)
	TRACE.description(id)
	hud.say(content.speaker, content.text, "default", hud.MESSAGE_SECONDS, item)


## `x` is the figure's place on the scroll (world x), which orders the Journal's row of icons; NAN where it has none.
## The card keeps its own `title` and `text` where it has them; its `reflash` figures, read in their default state, flash
## the button again.
func remember(id: String, hud: CanvasLayer, journal: Array[String], fallback: Texture2D,
		variant := "default", spoken := false, x := NAN, picture_ids: Array = []) -> void:
	var card := card_of(id)
	if card == "":
		return
	var meta: Dictionary = cards.get(card, {})
	var content := line(id, variant, spoken)
	var title: String = meta.get("title", entries[id].name)
	var text: String = meta.get("text", content.text)
	var speaker: String = content.speaker if text == content.text else title
	if add_card(card, hud, journal, fallback, title, text, speaker, x, picture_ids):
		return
	if variant == "default" and id in meta.get("reflash", []):
		hud.flash_journal()


## Records (or updates) journal card `card`; the HUD plays the writing sound and flashes for a new or changed entry. True when it is new.
func add_card(card: String, hud: CanvasLayer, journal: Array[String], fallback: Texture2D, title: String,
		text: String, speaker := "", x := NAN, picture_ids: Array = []) -> bool:
	var is_new := card not in journal
	if is_new:
		journal.append(card)
	var image := _journal_picture(cards[card], picture_ids) if cards.has(card) else fallback
	hud.add_journal_entry(title, text, image, key(card), speaker, x)
	return is_new


func inspect(id: String, hud: CanvasLayer, journal: Array[String], image: Texture2D,
		variant := "default", spoken := false, x := NAN) -> void:
	show(id, hud, variant, spoken)
	remember(id, hud, journal, image, variant, spoken, x)


## The level's Hitboxes node: one box per figure, an editor reference only, except boxes marked
## `hit_by_box` (captions, figures sharing one drawing), which are what a click on them means.
func use_boxes(hitboxes: Node) -> void:
	for region in hitboxes.get_children():
		if region.get_meta("hit_by_box", false):
			_boxes[region.get_meta("registry_id", region.name)] = region


## The box of a `hit_by_box` target, in world coordinates.
func box(id: String) -> Rect2:
	return region_bounds(_boxes[id])


## A click on a figure: inside its drawing's outline (with everything the outline encloses), plus
## about HIT_CELL px of air, respecting the sprite's saved transform. A `hit_by_box` figure is hit
## by its box instead.
func hit(sprite: Sprite2D, point: Vector2) -> bool:
	if not sprite.is_visible_in_tree():
		return false
	if _boxes.has(sprite.get_meta("registry_id", "")):
		return box(sprite.get_meta("registry_id")).has_point(point)
	var texture: Texture2D = sprite.texture
	var pixel := sprite.to_local(point) - sprite.get_rect().position
	if not Rect2(Vector2.ZERO, texture.get_size()).grow(2 * HIT_CELL).has_point(pixel):
		return false
	if not _outlines.has(texture):
		_outlines[texture] = outlines(texture)
	return _outlines[texture].any(func(polygon): return Geometry2D.is_point_in_polygon(pixel, polygon))


## The drawing's outlines, filled: traced on a quarter-size copy (two box-averaging halvings, so
## any ink in a HIT_CELL-px cell counts and small gaps in a stroke are sealed), grown by one cell,
## and scaled back to texture px. Native image calls: a few ms even for the largest figures.
static func outlines(texture: Texture2D) -> Array:
	var source := texture.get_image()
	if source.is_compressed():
		source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	# one empty cell all round, so outlines close at the texture's edge
	var cells := Vector2i((source.get_size() + Vector2i(2 * HIT_CELL, 2 * HIT_CELL) + Vector2i(HIT_CELL - 1, HIT_CELL - 1)) / HIT_CELL)
	var canvas := Image.create(cells.x * HIT_CELL, cells.y * HIT_CELL, false, Image.FORMAT_RGBA8)
	canvas.blit_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), Vector2i(HIT_CELL, HIT_CELL))
	canvas.shrink_x2()
	canvas.shrink_x2()
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(canvas, 0.01)
	bitmap.grow_mask(1, Rect2i(Vector2i.ZERO, cells))
	var out := []
	for polygon in bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO, cells), 0.5):
		var scaled := PackedVector2Array()
		for point in polygon:
			scaled.append(point * HIT_CELL - Vector2(HIT_CELL, HIT_CELL))
		out.append(scaled)
	return out


## A tight rectangle around the texture's nontransparent pixels, in world coordinates.
static func sprite_bounds(sprite: Sprite2D) -> Rect2:
	var texture := sprite.texture
	if not _ink_bounds.has(texture):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		_ink_bounds[texture] = Rect2(image.get_used_rect())
	var bounds: Rect2 = _ink_bounds[texture]
	if sprite.flip_h:
		bounds.position.x = texture.get_width() - bounds.end.x
	if sprite.flip_v:
		bounds.position.y = texture.get_height() - bounds.end.y
	bounds.position += sprite.get_rect().position
	return sprite.global_transform * bounds


static func region_bounds(region: Area2D) -> Rect2:
	var shape: CollisionShape2D = region.get_node("Shape")
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	return shape.global_transform * Rect2(-size / 2.0, size)
