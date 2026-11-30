## The balance (151de, the second Anubis): one mummy keeps trying to lean backward, away from Anubis. Each press
## of [space] pushes it back toward upright. Too little and it leans past FALL_BACK and falls backward; too much
## and it passes upright by FALL_FORWARD and falls forward. Either fall loses. Held within STEADY of upright for
## HOLD seconds in a row, it wins. Angles are degrees: positive leans forward, toward Anubis; negative, away from him.
## The values are provisional and await the author's tuning.
extends RefCounted

const DRIFT := 9.0            ## degrees a second it leans back on its own
const PUSH := 6.0             ## degrees a press of [space] pushes it forward, toward upright
const FALL_BACK := -18.0      ## past this lean backward it falls: a loss
const FALL_FORWARD := 6.0     ## past upright by this much it falls forward: a loss
const STEADY := 4.0           ## within this of upright counts as steady
const HOLD := 3.0             ## seconds steady in a row to win

var angle := 0.0
var active := false
var outcome := ""             ## "" while playing; then "win", "fall_back", "fall_forward" or "quit"
var _steady := 0.0


func start() -> void:
	angle = 0.0
	_steady = 0.0
	outcome = ""
	active = true


func push() -> void:
	if not active or outcome != "":
		return
	angle += PUSH
	_judge()


func update(delta: float) -> void:
	if not active or outcome != "":
		return
	angle -= DRIFT * delta
	_judge()
	if outcome == "" and absf(angle) <= STEADY:
		_steady += delta
		if _steady >= HOLD:
			outcome = "win"
	else:
		_steady = 0.0


func quit() -> void:
	if active and outcome == "":
		outcome = "quit"


func finish() -> void:
	active = false


func _judge() -> void:
	if angle <= FALL_BACK:
		outcome = "fall_back"
	elif angle >= FALL_FORWARD:
		outcome = "fall_forward"
