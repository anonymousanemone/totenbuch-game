## The Prologue's tutorial layer: it points the player at one part of the screen at a time, and forces the Hint button
## once. Everything above the bottom strip is darkened (the strip with its tag and Hint button stays lit), with an
## ellipse or the avatar's own outline left lit; a highlight fades away once its step is done. The steps run in this
## order, each done by what the player does:
##   walk    the avatar is lit; WALK_LIT s after he starts walking the dark fades away
##   settle  the walk line stays on the strip; SETTLE s after he started walking the read step begins
##   read    an ellipse round the highlighted mummiform must be clicked
##   pause   the first figure is read: the dark fades away; READ_PAUSE s with that description on the strip, the scene locked
##   goal    the dark comes back whole (nothing lit) with the goal line, the scene locked for GOAL_LIT s, then the dark
##           fades; the line stays until another figure is clicked
##   combine the second of the three 151ab figures (the mummiforms and Anubis) is read: the scene is locked from that click, so
##           no third figure can be pressed, and CLUES_DELAY s later the dark comes back whole with the clues line, the
##           scene still locked for COMBINE_LIT s, then the dark fades and the scene is free; the line stays (a
##           description shows over it, then it returns) until the Hint step
##   hint    once all three 151ab figures are read and HINT_AFTER_READ s have passed (nothing is locked), the Hint step is
##           forced: the Hint button flashes red and is the only thing that can be pressed
##   hold    the hint is on the strip and the dark stays another HINT_HOLD s, so it is read; then the dark fades
##   crown   in 151c, CROWN_DELAY s after he is free, the dark comes with a circle round Nephthys's crown, hidden in the caption
##           text and pulsing red, and the signs puzzle's instructions (read the captions too) stay on the strip until the crown
##           is clicked
##   spotted a sign other than the crown is clicked first in 151c (no crown step then): it is lit for SPOTTED_LIT s with the
##           Scribe's line
##   sprint  on the row (151de, 152, 154) the avatar and the line are lit until he sprints; then the jar lesson's tutorial begins
## `Scroll.tutorial` turns it all off (debug builds toggle it from the T menu). Its lines are in puzzles.json.
extends Node

const PUZZLES := preload("res://scripts/puzzles.gd")
const MOVED := 8.0            ## px he moves before he counts as walking
const WALK_LIT := 0.5         ## s after he starts walking that the avatar stays lit
const SETTLE := 2.0           ## s after he starts walking before the read step starts
const READ_PAUSE := 4.0       ## s after the first figure is read before the goal line, the scene locked
const JOURNAL_LIT := 3.5      ## s the journal line is alone lit, the whole screen dark and the scene cannot be clicked
const GOAL_LIT := 4.0         ## s the goal line is alone lit, the whole screen dark and the scene cannot be clicked
const CLUES_DELAY := 1.5      ## s after the second figure is read before the clues line
const COMBINE_LIT := 3.5      ## s the clues line is alone lit, the whole screen dark and the scene cannot be clicked
const HINT_AFTER_READ := 7.0  ## s after the third of the three figures is read before the Hint step
const HINT_HOLD := 2.0        ## s the dark stays after Hint is pressed
const CROWN_DELAY := 1.0      ## s after he is free in 151c before the crown step
const SPOTTED_LIT := 2.5      ## s the sign the player found first is lit
const LIT_STEPS := ["walk", "read", "hint", "journal", "goal", "combine", "crown", "spotted", "sprint"]   ## the steps that darken the screen
const WHO := "Scribe"

var step := ""                ## "walk", "settle", "read", "pause", "combine", "goal", "hint", "hold", "crown", "sprint", or "" between steps and when done
var _level
var _hud
var _from := 0.0
var _waited := 0.0
var _moving := false
var hint_seen := false
var _sprint_done := false
var _goal_done := false
var _journal_done := false   ## the journal line has come: it comes once, after the first entry is saved
var _combine_wait := 0.0      ## s since the second figure was read
var _crown_done := false
var _crown_wait := 0.0        ## s he has been free in 151c with the crown still hidden
var _clues_started := false   ## the clues line has come: the scene is free again once its dark fades
var _hint_wait := 0.0         ## s since the third figure was read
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
	_goal_done = false
	_clues_started = false
	_crown_done = false
	_crown_wait = 0.0
	_combine_wait = 0.0
	_hint_wait = 0.0
	scene_locked = false
	if not Scroll.tutorial or Scroll.viewing:
		return
	_begin("sprint" if _level.in_row() else "walk")


func stop() -> void:
	if step in ["read", "crown"]:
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
	elif next == "crown":
		_level.avatar.stop()
		_level.avatar.keys = false
	if next == "goal":
		_goal_done = true
	if next == "combine":
		_clues_started = true
	if next == "journal":
		_journal_done = true
	if next in ["journal", "goal", "combine"]:
		scene_locked = true      # the whole screen is dark, and nothing can be clicked, while the line is read
	# The walk line stays on the strip through the settle, the goal line until the second figure is read, the clues line
	# until the Hint step.
	var line: String
	match next:
		"crown":
			line = PUZZLES.text("prologue.signs", "instructions")
		"spotted":
			line = PUZZLES.text("prologue.signs", "feedback", "spotted")
		_:
			line = PUZZLES.message("prologue.tutorial." + next)
	_hud.say_instructions(WHO, line, "default", _line_active.bind(next))
	if next in LIT_STEPS:
		_hud.focus(next == "hint")


## Whether a step's line may be on the strip: the walk line through the settle, the goal line until a second figure is read.
func _line_active(line: String) -> bool:
	match line:
		"walk":
			return step in ["walk", "settle"]
		"goal":
			return step == "goal" and _level.swap_read_count() < 2
	return step == line


## The ending waits while the Hint step is on. It no longer forces the Hint button before the ending if it was never
## pressed (deactivated by the author, 2026-12-02).
func hint_before_ending() -> bool:
	return step in ["hint", "hold"]


## A sign other than the crown has been clicked first: the crown step is off, and the sign (`_level.spotted_id`) is lit.
func spot() -> void:
	if not Scroll.tutorial or Scroll.viewing:
		return
	stop()
	_crown_done = true
	_begin("spotted")


func finish_sprint() -> void:
	_sprint_done = true
	if step == "sprint":
		stop()


## All three figures are read: HINT_AFTER_READ s later the Hint step starts (nothing is locked meanwhile). True when it has.
func _maybe_hint(delta: float) -> bool:
	if hint_seen or _level.swap_done or _level.swap_read_count() < 3:
		return false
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
		if Scroll.tutorial and not Scroll.viewing and not _crown_done and _level.crown_due():
			_crown_wait += delta
			if _crown_wait >= CROWN_DELAY:
				_begin("crown")
				return
		else:
			_crown_wait = 0.0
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
			_hud.set_focus_world([_level.spotlight(_level.read_target)])
			if _level.read_any:
				_hud.release_focus()
				_level.avatar.keys = true
				step = "" if _goal_done else "pause"
				_waited = 0.0
		"pause":
			if _waited == 0.0:
				_level.clear_hover()
			scene_locked = true
			_waited += delta
			if _waited >= READ_PAUSE and _level.tutorial_can_force():
				_begin("journal" if not _journal_done and not _level.journal.is_empty() else "goal")
		"journal":
			_waited += delta
			if _waited >= JOURNAL_LIT:
				_begin("goal")
		"goal":
			_waited += delta
			if _waited >= GOAL_LIT and _hud.is_focused():
				_hud.release_focus()
			_lock_for_clues()
			if _level.swap_done:
				stop()
			elif not _hud.is_focused():
				if _level.swap_read_count() >= 2:
					_combine_wait += delta
					if _combine_wait >= CLUES_DELAY and _level.tutorial_can_force():
						_begin("combine")
						return
				_maybe_hint(delta)
		"combine":
			_waited += delta
			if _waited >= COMBINE_LIT and _hud.is_focused():
				_hud.release_focus()
			scene_locked = _hud.is_focused()
			if _level.swap_done:
				stop()
			elif not _hud.is_focused():
				_maybe_hint(delta)
		"crown":
			_hud.set_focus_world([_level.spotlight(_level.CROWN)])
			if _level.crown_read:
				_hud.release_focus()
				_level.avatar.keys = true
				_crown_done = true
				step = ""
		"spotted":
			_hud.set_focus_world([_level.spotlight(_level.spotted_id)])
			_waited += delta
			if _waited >= SPOTTED_LIT:
				_hud.release_focus()
				step = ""
		"sprint":
			_hud.set_focus_world([], _level.avatar.sprite)
			if _level.avatar.sprinted:
				_sprint_done = true
				stop()
				_level.start_jar_tutorial()
			elif _level.all_done():
				_sprint_done = true
				stop()


## The scene is locked while the goal line's dark is up, and from the second figure's read until the clues line has
## come and gone: a third figure pressed meanwhile would bring the clues line out over its description.
func _lock_for_clues() -> void:
	var waiting: bool = _level.swap_read_count() >= 2 and not _clues_started and not _level.swap_done
	var locked: bool = _hud.is_focused() or waiting
	if locked and not scene_locked and not _hud.is_focused():
		_level.clear_hover()         # as in the pause: nothing stays lit under the pointer
	scene_locked = locked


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
