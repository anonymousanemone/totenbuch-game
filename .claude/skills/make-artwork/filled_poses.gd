extends SceneTree
## One spear-bearer's thrust poses filled with papyrus, as one sheet, for a fight where something
## passes behind him (spell 33's snake behind his skirt). Each frame is figure_mask.gd's
## create_texture of that pose in spearers.png, padding 2: R = ink, G = inside his outline.
## Building these in the game froze the fight's first entry for seconds, so the sheet is shipped.
##
## Run only on request, like the other sheet tools (AGENTS.md), and never on `art/`:
##   godot --headless --path godot --script /abs/path/.claude/skills/make-artwork/filled_poses.gd -- spear33 /abs/out.png
## The Dangers autotest checks the shipped sheet against what create_texture makes now.

const FIGURE_MASK := preload("res://scripts/figure_mask.gd")
const PAD := 2


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("usage: -- <bearer, e.g. spear33> <out.png>")
		quit(1)
		return
	var sheet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/dangers/animation/spearers.json"))
	var tex: Texture2D = load("res://assets/dangers/animation/spearers.png")
	var cw := int(sheet.cell[0])
	var ch := int(sheet.cell[1])
	var row := int(sheet.bearers[args[0]].row)
	var n: int = sheet.poses.size()
	var fw := cw + 2 * PAD
	var out := Image.create(fw * n, ch + 2 * PAD, false, Image.FORMAT_RGBA8)
	for i in n:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cw, row * ch, cw, ch)
		var img := FIGURE_MASK.create_texture(at, PAD).get_image()
		out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(i * fw, 0))
	out.save_png(args[1])
	print("saved %d poses of %s to %s" % [n, args[0], args[1]])
	quit()
