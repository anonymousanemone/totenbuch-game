@tool
extends EditorPlugin

var _exporter := ScrollTextureExport.new()


func _enter_tree() -> void:
	add_export_plugin(_exporter)


func _exit_tree() -> void:
	remove_export_plugin(_exporter)


class ScrollTextureExport extends EditorExportPlugin:
	const WEB_SCROLL := preload("res://scripts/web_scroll_texture.gd")

	func _get_name() -> String:
		return "WebScrollTextures"

	func _export_file(path: String, type: String, features: PackedStringArray) -> void:
		if "web" not in features or type != "CompressedTexture2D" or path.get_file() not in WEB_SCROLL.WIDE_SCROLL_FILES:
			return
		var source := FileAccess.open(path, FileAccess.READ)
		source.big_endian = true
		source.seek(16)  # PNG IHDR starts with the width and height.
		if source.get_32() <= WEB_SCROLL.WEBGL_LIMIT:
			return
		source.seek(0)
		# Keep the PNG bytes as a separate file in the pack for CPU-side cropping.
		add_file(WEB_SCROLL.source_path(path), source.get_buffer(source.get_length()), false)
