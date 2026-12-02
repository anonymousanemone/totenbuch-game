extends RefCounted

enum Kind { TAKE_PLACE, DRAG }


static func is_exit(event: InputEvent, kind: Kind) -> bool:
	return event.is_action_pressed("ui_cancel") or (kind == Kind.DRAG and (
		event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")))


## [enter] (not [space], which several games play with) begins a minigame whose view is open and waiting.
static func is_begin(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo \
		and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER)
