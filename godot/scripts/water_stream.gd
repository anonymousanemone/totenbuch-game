## A drawn stream of water running out (Survival 57 and 59, the prologue's 152): `share` (0 to 1) of the drawing shows,
## from its top down, by the sprite's region; none of it is hidden.
extends RefCounted

const RUN := 1.2             ## s a stream takes to run its whole length


static func set_share(sprite: Sprite2D, share: float) -> void:
	sprite.region_enabled = true
	var size := sprite.texture.get_size()
	sprite.region_rect = Rect2(0, 0, size.x, size.y * clampf(share, 0.0, 1.0))
	if sprite.centered:            # keep its top where it is drawn
		sprite.offset.y = (sprite.region_rect.size.y - size.y) / 2.0
	sprite.visible = share > 0.0


## Add to tween `t`: the stream runs out from its top to its end over `seconds`.
static func run(t: Tween, sprite: Sprite2D, seconds := RUN) -> void:
	t.tween_method(func(v: float): set_share(sprite, v), 0.0, 1.0, seconds)
