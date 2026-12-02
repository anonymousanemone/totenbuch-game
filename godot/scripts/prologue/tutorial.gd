## The Prologue's tutorial layer: it points the player at one part of the screen at a time, and forces the Hint button
## once. Everything above the bottom strip is darkened (the strip with its tag and Hint button stays lit), with an
## ellipse or the avatar's own outline left lit; a highlight fades away once its step is done. The steps run in this
## order, each done by what the player does:
##   walk    the avatar is lit; WALK_LIT s after he starts walking the dark fades away
##   settle  the walk line stays on the strip; SETTLE s after he started walking the read step begins
##   read    an ellipse round the highlighted mummiform must be clicked
##   pause   READ_PAUSE s with that description on the strip, the scene locked
##   combine the clues line: everything else is dark and cannot be clicked for COMBINE_LIT s
##   goal    GOAL_DELAY s after the dark fades, the goal line, with nothing lit
##   hint    once two of the three 151ab figures (the mummiforms and Anubis) are read, the scene is locked (nothing more can be
##           clicked or read) for HINT_AFTER_READ s, then forced: the Hint button flashes red and is the only thing that
##           can be pressed
##   hold    the hint is on the strip and the dark stays another HINT_HOLD s, so it is read; then the dark fades
##   sprint  on the row (151de, 152, 154) the avatar and the line are lit until he sprints; then the jar lesson's tutorial begins
## `Scroll.tutorial` turns it all off (debug builds toggle it from the T menu). Its lines are in puzzles.json.
extends Node

const PUZZLES := preload("res://scripts/puzzles.gd")
const MOVED := 8.0            ## px he moves before he counts as walking
const WALK_LIT := 0.5         ## s after he starts walking that the avatar stays lit
const SETTLE := 2.0           ## s after he starts walking before the read step starts
const READ_PAUSE := 1.5       ## s the first description is alone on the strip before the clues line
const COMBINE_LIT := 3.5      ## s the clues line is alone lit, and the scene cannot be clicked
const GOAL_DELAY := 1.0       ## s after the clues line's dark fades before the goal line
const HINT_AFTER_READ := 2.0  ## s the scene is locked after the second of the three figures is read, before the Hint step
const HINT_HOLD := 2.0        ## s the dark stays after Hint is pressed
const LIT_STEPS := ["walk", "read", "hint", "combine", "sprint"]   ## the steps that darken the screen
const WHO := "Scribe"

var step := ""                ## "walk", "settle", "read", "pause", "combine", "goal", "hint", "hold", "sprint", or "" between steps and when done
var _level
var _hud
var _from := 0.0
var _waited := 0.0
var _moving := false
var hint_seen := false
var _sprint_done := false
var _combine_done := false
var _hint_wait := 0.0         ## s since the second figure was read
var scene_locked := false     ## nothing in the scene can be clicked or read for the moment


func _init(level, hud) -> void:
	_level = level
	_hud = hud


func _ready() -> void:
	_hud.hint_pressed.connect(_on_hint)


## Begins the tutorial where the player is: the walk, or the sprint on the row. Does nothing when it is off.
func start() -> void:
	stop()
	hint_seen = false
	_sprint_done = false
	_combine_done = false
	_hint_wait = 0.0
	scene_locked = false
	if not Scroll.tutorial or Scroll.viewing:
		return
	_begin("sprint" if _level.in_row() else "walk")


func stop() -> void:
	if step == "read":
		_level.avatar.keys = true
	step = ""
	scene_locked = false
	_hud.release_focus()
	_hud.end_instructions()


func _begin(next: String) -> void:
	scene_locked = false
	_hud.release_focus()
	step = next
	_waited = 0.0
	_moving = false
	_from = _level.avatar.position.x
	if next == "hint":
		hint_seen = true
	elif next == "read":
		_level.choose_read_target()
		_level.avatar.stop()
		_level.avatar.keys = false
	if next == "combine":
		_combine_done = true
	# The walk line stays on the strip through the settle, the clues line until the goal line.
	_hud.say_instructions(WHO, PUZZLES.message("prologue.tutorial." + next), "default",
		func(): return step == next or (next == "walk" and step == "settle"))
	if next in LIT_STEPS:
		_hud.focus(next == "hint")


func hint_before_ending() -> bool:
	if step in ["hint", "hold"]:
		return true
	if not Scroll.tutorial or hint_seen:
		return false
	_sprint_done = true
	_begin("hint")
	return true


func finish_sprint() -> void:
	_sprint_done = true
	if step == "sprint":
		stop()


## Two of the three figures are read: the scene is locked for HINT_AFTER_READ s (nothing more can be read), then the Hint
## step starts. True when it has.
func _maybe_hint(delta: float) -> bool:
	if hint_seen or _level.swap_done or _level.swap_read_count() < 2:
		return false
	if _hint_wait == 0.0:
		_level.clear_hover()
	scene_locked = _hint_wait < HINT_AFTER_READ
	_hint_wait += delta
	if _hint_wait >= HINT_AFTER_READ and _level.tutorial_can_force():
		_begin("hint")
		return true
	return false


func _process(delta: float) -> void:
	if _level.balance_waiting():      # the balance's own paused step holds the dark
		return
	if step == "":
		if Scroll.tutorial and not Scroll.viewing and _maybe_hint(delta):
			return
		if Scroll.tutorial and not Scroll.viewing and not _sprint_done and _level.in_row() and not _level.is_entering():
			_begin("sprint")
		return
	if not Scroll.tutorial:
		stop()
		return
	if _hud.is_blocking():
		return
	if _level.in_row() and step != "sprint" and not _sprint_done and not _level.is_entering():
		_begin("sprint")
		return
	match step:
		"walk":
			_hud.set_focus_world([], _level.avatar.sprite)
			if not _moving and absf(_level.avatar.position.x - _from) >= MOVED:
				_moving = true
			if _moving:
				_waited += delta
				if _waited >= WALK_LIT:
					_hud.release_focus()
					step = "settle"
		"settle":
			_waited += delta
			if _waited >= SETTLE:
				_begin("read")
		"read":
			_hud.set_focus_world([_level.get_canvas_transform() * _level.bounds(_level.read_target)])
			if _level.read_any:
				_hud.release_focus()
				_level.avatar.keys = true
				step = "" if _combine_done else "pause"
				_waited = 0.0
		"pause":
			if _waited == 0.0:
				_level.clear_hover()
			scene_locked = true
			_waited += delta
			if _waited >= READ_PAUSE and _level.tutorial_can_force():
				_begin("combine")
		"combine":
			_waited += delta
			if _waited >= COMBINE_LIT and _hud.is_focused():
				_hud.release_focus()
			scene_locked = _hud.is_focused()
			if _level.swap_done:
				stop()
			elif _waited >= COMBINE_LIT + GOAL_DELAY:
				_begin("goal")
			elif not _hud.is_focused():
				_maybe_hint(delta)
		"goal":
			if _level.swap_done:
				stop()
			else:
				_maybe_hint(delta)
		"sprint":
			_hud.set_focus_world([], _level.avatar.sprite)
			if _level.avatar.sprinted:
				_sprint_done = true
				stop()
				_level.start_jar_tutorial()
			elif _level.all_done():
				_sprint_done = true
				stop()


func _on_hint() -> void:
	if step != "hint":
		return
	step = "hold"
	_hud.flash_hint(false)
	get_tree().create_timer(HINT_HOLD).timeout.connect(_end_hold)


func _end_hold() -> void:
	if step != "hold":
		return
	_hud.release_focus()
	_level._check_done()
	step = ""
