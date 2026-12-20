@tool
extends EditorPlugin

const FigureImporter := preload("figure_importer.gd")
var _importer := FigureImporter.new()


func _enter_tree() -> void:
	add_import_plugin(_importer)


func _exit_tree() -> void:
	remove_import_plugin(_importer)
