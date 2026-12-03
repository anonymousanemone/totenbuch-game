## The wave that closes Survival (spell 63): one tall rectangle of the Field's water rises from the bottom of the
## screen until it fills it, bars and all. Drafted in mockups/survival-ending-water.html, version C: a single straight
## rule on top and, under it, the band's water lines run unbroken (the lines' band, flipped on alternate copies so
## the copies meet in one line), papyrus behind them, and the lines sway sideways as it rises.
## Everything is drawn in screen px: `unit` is how many of them one strip px makes, `rise` how far up it is (0 below
## the screen, 1 filling it), `clock` the time the sway runs on.
extends Control

const RULE_ROWS := 3             ## rows of the band that are its top rule
const INNER_FROM := 6            ## the rows next to each rule hold its edge: left out of the water lines
const INNER_ROWS := 167          ## rows of clean water lines in one copy
const ROW := 2.0                 ## strip px a slice is cut in: each is moved sideways on its own
const OVERLAP := 0.4             ## strip px a slice is drawn taller by, so that no seam shows
const SWAY_PERIOD := 46.0        ## strip px rows for one swing of the sway
const SWAY_SPEED := 0.8          ## swings per second ... (the sway runs at SWAY_SPEED * 2 pi rad/s)
const MARGIN := 8.0              ## px the water reaches above the top of the screen when full

var band: Texture2D              ## the Field's water band (ending/water_band.png)
var unit := 1.0
var rise := 0.0
var clock := 0.0
var sway := 5.0                  ## strip px the lines sway either side
var _inner: Texture2D            ## the clean water lines, and the same flipped top to bottom
var _inner_flipped: Texture2D


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The state for this frame (the ending calls it each frame it plays).
func show_at(progress: float, seconds: float) -> void:
	rise = progress
	clock = seconds
	queue_redraw()


func _draw() -> void:
	if rise <= 0.0 or band == null:
		return
	if _inner == null:
		_cut()
	var screen := get_viewport_rect().size
	var top := screen.y - (screen.y + MARGIN) * rise          # the water's top edge, screen px
	draw_rect(Rect2(0.0, top + 1.0, screen.x, screen.y - top + 10.0), UI.PAPYRUS)
	var width := band.get_width()
	var tiles := ceili(screen.x / (width * unit)) + 1          # (the band is wider than any window shows; this keeps a wider one covered)
	var rows := (screen.y - top) / unit + 8.0                  # strip rows from the top edge to the bottom of the screen
	_slices(band, 0.0, 0.0, RULE_ROWS, top, tiles, false)      # the top rule, straight
	for k in ceili(rows / INNER_ROWS) + 1:
		_slices(_inner_flipped if k % 2 == 1 else _inner, RULE_ROWS + k * INNER_ROWS, 0.0, INNER_ROWS, top, tiles, true)


## Rows `from` to `from + count` of texture `tex`, drawn `y0` strip rows under the top edge, in slices of ROW rows,
## each moved by the sway (if `swaying`).
func _slices(tex: Texture2D, y0: float, from: float, count: float, top: float, tiles: int, swaying: bool) -> void:
	var width := tex.get_width()
	var wave_t := clock * TAU * SWAY_SPEED
	var r := from
	while r < from + count:
		var rows := minf(ROW, from + count - r)
		var y := y0 + (r - from)
		var dx := sway * sin(y / SWAY_PERIOD * TAU * 0.5 - wave_t) if swaying else 0.0
		for i in tiles:
			var at := Rect2((i * width + dx) * unit - sway * unit, top + y * unit, width * unit, (rows + OVERLAP) * unit)
			draw_texture_rect_region(tex, at, Rect2(0.0, r, width, rows))
		r += ROW


## The clean water lines of the band, and a copy flipped top to bottom.
func _cut() -> void:
	var image := band.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var lines := image.get_region(Rect2i(0, INNER_FROM, image.get_width(), INNER_ROWS))
	_inner = ImageTexture.create_from_image(lines)
	lines = lines.duplicate()
	lines.flip_y()
	_inner_flipped = ImageTexture.create_from_image(lines)
