extends SceneTree


func _initialize() -> void:
	_finish.call_deferred()


func _finish() -> void:
	print("PLAYTEST TRACE SCRIPT PROBE OK")
	quit()
