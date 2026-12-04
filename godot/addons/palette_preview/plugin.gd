@tool
extends EditorPlugin
## The papyrus is a shader whose colours the game sets at run time (`UI.paint`), so in the editor it
## shows black. This swaps each papyrus rectangle of the open scene for a flat `UI.PAPYRUS` fill, for
## display only. Before every save the real material and colour are put back, so a scene never saves
## the placeholder.

var _flat := {}   ## scene root -> [[rect, its material, its colour], ...]


func _enter_tree() -> void:
	scene_changed.connect(_show_flat)
	_show_flat(EditorInterface.get_edited_scene_root())


func _exit_tree() -> void:
	scene_changed.disconnect(_show_flat)
	_restore_all()


func _show_flat(root: Node) -> void:
	if root == null or _flat.has(root):
		return
	var swapped := []
	for rect in root.find_children("*", "ColorRect", true, false):
		var material := (rect as ColorRect).material as ShaderMaterial
		if material != null and material.shader != null and material.shader.resource_path == UI.PAPER_SHADER:
			swapped.append([rect, material, rect.color])
			rect.material = null
			rect.color = UI.PAPYRUS
	_flat[root] = swapped


## Called by the editor before it saves a scene (and when it switches tabs).
func _apply_changes() -> void:
	_restore_all()
	_show_current.call_deferred()   # after the save has been written


func _show_current() -> void:
	_show_flat(EditorInterface.get_edited_scene_root())


func _restore_all() -> void:
	for root in _flat:
		for entry in _flat[root]:
			if is_instance_valid(entry[0]):
				entry[0].material = entry[1]
				entry[0].color = entry[2]
	_flat.clear()
