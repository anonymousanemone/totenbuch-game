## The Prologue's tutorial layer: it points the player at one part of the screen at a time, and forces the Hint button
## once. The steps run in this order, each done by what the player does:
##   walk    the line is ringed; done once he has walked WALKED px
##   read    the line is ringed; done when a figure has been read
##   (pause) READ_PAUSE s with that description left on the strip
##   hint    the Hint button is ringed and the rest of the screen dimmed and blocked until it is pressed
##   sprint  on the row (151de, 152, 154) the line is offered, ringed at first, until he sprints or SPRINT_SHOWN s pass
## `Scroll.tutorial` turns it all off (debug builds toggle it from the T menu). Its lines are in puzzles.json.
extends Node

const PUZZLES := preload("res://scripts/puzzles.gd")
const WALKED := 100.0         ## px he walks before the walk step is done
const READ_PAUSE := 2.5       ## s a read description stays alone on the strip before the Hint step takes over
const SPRINT_RING := 6.0      ## s the sprint line is ringed ...
const SPRINT_SHOWN := 25.0    ## ... and s of play it is offered, if he does not sprint
const WHO := "Scribe"

var step := ""                ## "walk", "read", "pause", "hint", "sprint", or "" between steps and when done
var _level
var _hud
var _from := 0.0
var _waited := 0.0
var _hint_done := false
var _sprint_done := false


func _init(level, hud) -> void:
	_level = level
	_hud = hud


func _ready() -> void:
	_hud.hint_pressed.connect(_on_hint)


## Begins the tutorial where the player is: the walk, or the sprint on the row. Does nothing when it is off.
func start() -> void:
	stop()
	_hint_done = false
	_sprint_done = false
	if not Scroll.tutorial or Scroll.viewing:
		return
	_begin("sprint" if _level.in_row() else "walk")


func stop() -> void:
	step = ""
	_hud.release_focus()
	_hud.end_instructions()


func _begin(next: String) -> void:
	_hud.release_focus()
	step = next
	_waited = 0.0
	_from = _level.avatar.position.x
	if next == "pause":
		return
	_hud.say_instructions(WHO, PUZZLES.message("prologue.tutorial." + next), "default", func(): return step == next)
	_hud.focus("hint" if next == "hint" else "line", next == "hint")


func _process(delta: float) -> void:
	if step == "":
		if Scroll.tutorial and not Scroll.viewing and not _sprint_done and _level.in_row():
			_begin("sprint")
		return
	if not Scroll.tutorial:
		stop()
		return
	if _hud.is_blocking():
		return
	if _level.in_row() and step != "sprint" and not _sprint_done:
		_begin("sprint")
		return
	match step:
		"walk":
			if absf(_level.avatar.position.x - _from) >= WALKED:
				_begin("read")
		"read":
			if _level.read_any:
				_hud.release_focus()
				step = "pause"
				_waited = 0.0
		"pause":
			_waited += delta
			if _waited >= READ_PAUSE and _level.tutorial_can_force():
				_begin("hint")
		"sprint":
			_waited += delta
			if _waited >= SPRINT_RING and _hud.is_focused():
				_hud.release_focus()
			if _level.avatar.sprinted or _level.all_done() or _waited >= SPRINT_SHOWN:
				_sprint_done = true
				stop()


func _on_hint() -> void:
	if step != "hint":
		return
	_hint_done = true
	step = ""
	_hud.release_focus()
