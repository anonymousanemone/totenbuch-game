@tool
extends EditorImportPlugin

# A viewable figure PNG stores the exact original texture in its private toOR chunk.
# The grayscale and alpha channels usually encode the shader mask. A toFM chunk
# stores the exact mask for drawings whose original colours needed a separate preview.


func _get_importer_name() -> String:
	return "totenbuch.figure_texture"


func _get_visible_name() -> String:
	return "Totenbuch Figure Texture"


func _get_recognized_extensions() -> PackedStringArray:
	return ["png"]


func _get_priority() -> float:
	return 0.0


func _get_preset_count() -> int:
	return 1


func _get_preset_name(_preset_index: int) -> String:
	return "Default"


func _get_import_options(_path: String, _preset_index: int) -> Array[Dictionary]:
	return []


func _get_save_extension() -> String:
	return "res"


func _get_resource_type() -> String:
	return "ImageTexture"


func _import(source_file: String, save_path: String, _options: Dictionary,
		_platform_variants: Array[String], _gen_files: Array[String]) -> Error:
	var source := FileAccess.open(source_file, FileAccess.READ)
	if source == null:
		return FileAccess.get_open_error()
	source.big_endian = true
	source.seek(8)  # PNG signature.
	var original := Image.new()
	var mask := Image.new()
	while source.get_position() + 12 <= source.get_length():
		var size := source.get_32()
		var chunk := source.get_buffer(4).get_string_from_ascii()
		var end := source.get_position() + size
		if end + 4 > source.get_length():
			return ERR_FILE_CORRUPT
		if chunk == "toOR" and original.load_png_from_buffer(source.get_buffer(size)) != OK:
			return ERR_FILE_CORRUPT
		if chunk == "toFM" and mask.load_png_from_buffer(source.get_buffer(size)) != OK:
			return ERR_FILE_CORRUPT
		source.seek(end + 4)  # CRC.
	if original.is_empty():
		return ERR_FILE_CORRUPT
	if mask.is_empty():
		if mask.load_png_from_buffer(FileAccess.get_file_as_bytes(source_file)) != OK:
			return ERR_FILE_CORRUPT
		mask = _decode_mask(mask)
	var padding := mask.get_width() - original.get_width()
	if padding < 0 or padding % 2 != 0 or mask.get_height() - original.get_height() != padding:
		return ERR_FILE_CORRUPT
	var texture := ImageTexture.create_from_image(original)
	texture.set_meta("figure_mask", ImageTexture.create_from_image(mask))
	return ResourceSaver.save(texture, save_path + ".res", ResourceSaver.FLAG_COMPRESS)


func _decode_mask(drawing: Image) -> Image:
	drawing.convert(Image.FORMAT_RGBA8)
	var rgba := drawing.get_data()
	for i in range(0, rgba.size(), 4):
		# White is paper, alpha is visible coverage. Restore the figure shader channels.
		var alpha := rgba[i + 3]
		rgba[i] = (255 - rgba[i]) * alpha / 255
		rgba[i + 1] = 255 if alpha == 255 else 0
		rgba[i + 2] = 0
		rgba[i + 3] = 255
	return Image.create_from_data(drawing.get_width(), drawing.get_height(), false, Image.FORMAT_RGBA8, rgba)
