## The balance (151de), a reflex game: both mummiforms rock and are unstable. A line sweeps back and forth along a bar and
## [space] must stop it inside the coloured part of the bar. The two mummiforms take turns, left then right, three times
## each, the coloured part smaller each time (large for each of them, then medium, then small). A press outside the
## coloured part, or none for IDLE_LIMIT s, and the mummiform whose turn it is falls: a loss. While nothing is pressed the
## rocking grows; every good press lowers it. The values are provisional and await the author's tuning.
extends RefCounted

const SIZES := [0.24, 0.18, 0.12]   ## the coloured part's width as a share of the bar: large, medium, small
const LINE_WIDTH := 0.02            ## the line's own width as a share of the bar (the line itself is drawn this wide)
const LEEWAY := 0.015               ## and a press still counts this much of the bar beyond the coloured part's edge, once the line itself touches it
const SPEED := 1.2                  ## bars a second the line travels
const IDLE_LIMIT := 5.0             ## s without a press before the mummiform whose turn it is falls
const START_LEVEL := 0.5            ## how much each mummiform rocks at the start: 0 still, 1 about to fall
const STEP := 0.15                  ## how much a good press lowers the rocking of the mummiform it was for
const WAITING := 0.6                ## the share of its level that the mummiform waiting for its turn rocks
const MAX_DEG := 14.0               ## degrees a mummiform rocks at level 1
const PERIOD := 1.3                 ## s for one rock there and back
const MIN_JUMP := 0.15              ## least the coloured part moves between two rounds, as a share of the bar
const ROUNDS := 6                   ## left, right, left, right, left, right
const SWAY := 6.0                   ## degrees it rocks toward Anubis before the game ...
const SWAY_BACK := 0.3              ## ... and this share away from him

var active := false
var outcome := ""                   ## "" while playing; then "win", "fail" or "quit"
var failed := -1                    ## the mummiform that fell: 0 left, 1 right
var cause := ""                     ## why: "wrong" (a press outside the coloured part) or "idle" (no press in time)
var round := 0                      ## the press being asked for, 0 to ROUNDS - 1
var line := 0.0                     ## where the line is on the bar, 0 to 1
var band_center := 0.5              ## the coloured part's middle, 0 to 1
var band_half := 0.15               ## and half its width
var level := [START_LEVEL, START_LEVEL]
var idle_time := 0.0                ## s since the last press (or the turn began)
var _dir := 1.0
var _time := 0.0
var _rng := RandomNumberGenerator.new()


## The rock before the game, at time `t` (s).
static func idle(t: float) -> float:
	var lean := sin(TAU * t / PERIOD)
	return SWAY * lean * (1.0 if lean > 0.0 else SWAY_BACK)


## Whose turn: 0 the left mummiform, 1 the right.
func mummy() -> int:
	return round % 2


## The coloured part's width this round, as a share of the bar.
func size() -> float:
	return SIZES[mini(round / 2, SIZES.size() - 1)]


func start() -> void:
	_rng.randomize()
	active = true
	outcome = ""
	failed = -1
	cause = ""
	round = 0
	line = 0.0
	_dir = 1.0
	_time = 0.0
	idle_time = 0.0
	level = [START_LEVEL, START_LEVEL]
	band_center = -1.0
	_new_band()


func _new_band() -> void:
	band_half = size() / 2.0
	var last := band_center
	for i in 8:
		band_center = _rng.randf_range(band_half, 1.0 - band_half)
		if last < 0.0 or absf(band_center - last) >= MIN_JUMP:
			break


## Whether the line is now inside the coloured part: any of its width on the colour counts, with LEEWAY more on either side.
func inside() -> bool:
	return absf(line - band_center) <= band_half + LINE_WIDTH / 2.0 + LEEWAY


func press() -> void:
	if not active or outcome != "":
		return
	if not inside():
		_fall("wrong")
		return
	var m := mummy()
	level[m] = maxf(0.0, level[m] - STEP)
	round += 1
	idle_time = 0.0
	if round >= ROUNDS:
		outcome = "win"
	else:
		_new_band()


func update(delta: float) -> void:
	if not active or outcome != "":
		return
	_time += delta
	line += _dir * SPEED * delta
	if line >= 1.0:
		line = 1.0
		_dir = -1.0
	elif line <= 0.0:
		line = 0.0
		_dir = 1.0
	idle_time += delta
	if idle_time >= IDLE_LIMIT:
		_fall("idle")


func _fall(why: String) -> void:
	outcome = "fail"
	failed = mummy()
	cause = why


## How far mummiform `m` is turned now, in degrees (positive toward Anubis for the left one, away from him for the right
## one: both rock the same way about their feet): the one whose turn it is rocks more the longer nothing is pressed.
func rock(m: int) -> float:
	return amplitude(m) * MAX_DEG * sin(TAU * _time / PERIOD + (PI if m == 1 else 0.0))


## How much mummiform `m` rocks now, 0 still to 1 about to fall.
func amplitude(m: int) -> float:
	var amount: float = level[m]
	if m == mummy() and outcome == "":
		return lerpf(amount, 1.0, clampf(idle_time / IDLE_LIMIT, 0.0, 1.0))
	return amount * WAITING


func quit() -> void:
	if active and outcome == "":
		outcome = "quit"


func finish() -> void:
	active = false
