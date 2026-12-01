## The balance (151de): the mummy left of Anubis wobbles on its feet, leaning away from him. Before the game it rocks
## as Survival's mummy does (45): a sway that leans one way more than the other (`idle`). In the game it is an
## upright body balanced on its feet: the further it leans, the faster it tips (TIP), it is pulled back, away from
## Anubis (PULL), its sway goes on (WOBBLE), and the air slows it (DAMP). Each press of [space] gives it a push
## toward Anubis (KICK). Past FALL_BACK it falls backward, past FALL_FORWARD forward: either loses. Held within
## STEADY of upright, and nearly still (CALM), for HOLD seconds in a row, it wins.
## Angles are degrees, speeds degrees a second: positive leans forward, toward Anubis; negative, away from him.
## The values are provisional and await the author's tuning.
extends RefCounted

const SWAY := 6.0             ## degrees it rocks away from Anubis before the game ...
const SWAY_TOWARD := 0.3      ## ... and this share of that toward him (Survival's MUMMY_BACK)
const PERIOD := 1.3           ## s for one rock there and back (Survival's MUMMY_PERIOD)
const TIP := 1.5              ## 1/s²: how much faster it tips for each degree it leans
const PULL := 10.0            ## deg/s²: the pull backward, away from Anubis
const WOBBLE := 6.0           ## deg/s²: the sway that goes on in the game, over PERIOD
const DAMP := 2.0             ## 1/s: how much the air slows it
const KICK := 8.0             ## deg/s a press of [space] adds toward Anubis
const FALL_BACK := -20.0      ## past this lean backward it falls: a loss
const FALL_FORWARD := 12.0    ## past this lean forward it falls toward Anubis: a loss
const STEADY := 4.0           ## within this of upright ...
const CALM := 12.0            ## ... and slower than this, it counts as steady
const HOLD := 3.0             ## seconds steady in a row to win

var angle := 0.0
var speed := 0.0
var active := false
var outcome := ""             ## "" while playing; then "win", "fall_back", "fall_forward" or "quit"
var _time := 0.0
var _steady := 0.0


## The rock before the game, at time `t` (s).
static func idle(t: float) -> float:
	var lean := sin(TAU * t / PERIOD)
	return -SWAY * lean * (1.0 if lean > 0.0 else SWAY_TOWARD)


## The game starts where the rock has it now.
func start(t := 0.0) -> void:
	angle = idle(t)
	speed = 0.0
	_time = t
	_steady = 0.0
	outcome = ""
	active = true


func push() -> void:
	if not active or outcome != "":
		return
	speed += KICK


func update(delta: float) -> void:
	if not active or outcome != "":
		return
	_time += delta
	speed += (TIP * angle - PULL - DAMP * speed + WOBBLE * sin(TAU * _time / PERIOD)) * delta
	angle += speed * delta
	if angle <= FALL_BACK:
		outcome = "fall_back"
	elif angle >= FALL_FORWARD:
		outcome = "fall_forward"
	elif absf(angle) <= STEADY and absf(speed) <= CALM:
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
