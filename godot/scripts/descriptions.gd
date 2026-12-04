## Shared inspection content; scene geometry and gameplay state remain in the level scripts.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const HIT_CELL := 4          ## outlines are traced at 1/4 size (two halvings): about this many px of air round a drawing count as a hit
var entries: Dictionary
var _level: String
var _outlines := {}          ## texture -> its drawing's filled outlines (polygons, in texture px)
var _boxes := {}             ## registry ID -> Area2D: the few targets hit by their box, not their drawing
const JOURNAL_LEVELS := ["prologue", "procession", "dangers"]   ## the levels with a Journal button (Survival and the rest have none)
var cards := {}              ## the level's journals.json: card id -> {members, and optionally title, text, picture, crop, reflash, ...}; empty where the level has none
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


## The picture of the card that `id` records into: the drawing of the card's `picture` figure (cropped to its `crop`
## rectangle, in that drawing's px), else `id`'s own drawing. `figures` maps registry id -> Sprite2D.
func journal_picture(id: String, figures: Dictionary) -> Texture2D:
	var meta: Dictionary = cards.get(card_of(id), {})
	var source: Sprite2D = figures[meta.get("picture", id)]
	if not meta.has("crop"):
		return source.texture
	var crop: Array = meta.crop
	var atlas := AtlasTexture.new()
	atlas.atlas = source.texture
	atlas.region = Rect2(crop[0], crop[1], crop[2], crop[3])
	return atlas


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
## `from` is the figure's rect in the world: a new entry's picture then flies from it into the Journal button. The card
## keeps its own `title` and `text` where it has them; its `reflash` figures, read in their default state, flash the button
## again.
func remember(id: String, hud: CanvasLayer, journal: Array[String], image: Texture2D,
		total: int, variant := "default", spoken := false, x := NAN, from := Rect2()) -> void:
	var card := card_of(id)
	if card == "":
		return
	var meta: Dictionary = cards.get(card, {})
	var content := line(id, variant, spoken)
	var title: String = meta.get("title", entries[id].name)
	var text: String = meta.get("text", content.text)
	var speaker: String = content.speaker if text == content.text else title
	if add_card(card, hud, journal, image, total, title, text, speaker, x, from):
		return
	if variant == "default" and id in meta.get("reflash", []):
		hud.flash_journal()


## Records (or updates) journal card `card`. True when it is new, with the sound and, given `from`, the flight into the button.
func add_card(card: String, hud: CanvasLayer, journal: Array[String], image: Texture2D, total: int, title: String,
		text: String, speaker := "", x := NAN, from := Rect2()) -> bool:
	var is_new := card not in journal
	if is_new:
		journal.append(card)
		Sound.play("journal.entry")
	hud.add_journal_entry(title, text, image, journal.size(), total, key(card), speaker, x, from if is_new else Rect2())
	return is_new


func inspect(id: String, hud: CanvasLayer, journal: Array[String], image: Texture2D,
		total: int, variant := "default", spoken := false, x := NAN, from := Rect2()) -> void:
	show(id, hud, variant, spoken)
	remember(id, hud, journal, image, total, variant, spoken, x, from)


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
