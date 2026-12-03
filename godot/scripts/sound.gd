## `Sound.play("id")` plays a sound by its name in `assets/audio.json`; every script outside `audio.gd` calls it, rather than
## naming the `Audio` autoload, because a test can compile a script before the autoloads exist (a bare `Audio` then
## fails to compile and takes everything that depends on that script with it).
class_name Sound
extends RefCounted


static func play(id: String) -> void:
	var audio = Engine.get_main_loop().root.get_node_or_null("Audio")
	if audio:
		audio.play(id)


## Hold the BGM `db` below its volume; 0 lets it back up.
static func duck(db: float) -> void:
	var audio = Engine.get_main_loop().root.get_node_or_null("Audio")
	if audio:
		audio.duck(db)


## Cut a sound short (the ending's pour when the level is restarted).
static func stop(id: String) -> void:
	var audio = Engine.get_main_loop().root.get_node_or_null("Audio")
	if audio:
		audio.stop(id)
