extends RefCounted

enum Kind { TAKE_PLACE, DRAG }


static func is_exit(event: InputEvent, kind: Kind) -> bool:
	## game_left / game_right are the arrows and A / D (project.godot); the menus keep the ui_* actions.
	return event.is_action_pressed("ui_cancel") or (kind == Kind.DRAG and (
		event.is_action_pressed("game_left") or event.is_action_pressed("game_right")))


static var _open_for := {}     ## level instance -> whether its minigame view is open (the sounds follow changes of it)


## A level calls this each frame with whether its minigame view is open: the view opening and closing sound once per change.
static func track(owner: Object, open: bool) -> void:
	var id := owner.get_instance_id()
	if bool(_open_for.get(id, false)) == open:
		return
	_open_for[id] = open
	if open:
		Sound.play("minigame.open")
	else:
		Sound.play("minigame.close")


## [enter] (not [space], which several games play with) begins a minigame whose view is open and waiting.
static func is_begin(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo \
		and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER)
