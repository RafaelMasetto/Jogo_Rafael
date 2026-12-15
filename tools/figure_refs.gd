extends SceneTree
## Step 25: the references Gemini is shown for a paper-doll set's action sheets (art_source/gemini/figures_prompts.md):
##   art_source/gemini/figures/refs/<set>_bare.png      the set's bare body
##   art_source/gemini/figures/refs/<set>_<layer>.png   the bare body wearing only that layer (top-gambeson, hair-hair-1-...)
## each enlarged SCALE times, nearest neighbour, on white, with a margin around the figure. Weapons and shields have their
## own pictures in refs/ already (shared by every set).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/figure_refs.gd -- SET ...

const SETS := "res://assets/units/paperdoll/"
const OUT := "res://art_source/gemini/figures/refs/"
const SCALE := 6
const MARGIN := 8


func _init() -> void:
	for set_id in OS.get_cmdline_user_args():
		var dir := ProjectSettings.globalize_path(SETS).path_join(set_id)
		var bare := _load(dir.path_join("bare.png"))
		if bare == null:
			push_error("%s: no paper-doll set" % set_id)
			continue
		_save(bare, "%s_bare" % set_id)
		var count := 1
		for file in DirAccess.get_files_at(dir):
			if not file.ends_with(".png") or file == "bare.png":
				continue
			var layer := _load(dir.path_join(file))
			if layer == null or layer.get_size() != bare.get_size():
				continue
			var worn := bare.duplicate() as Image
			worn.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)
			_save(worn, "%s_%s" % [set_id, file.get_basename()])
			count += 1
		print("%s: %d references" % [set_id, count])
	quit()


func _load(path: String) -> Image:
	var img := Image.load_from_file(path)
	if img != null:
		img.convert(Image.FORMAT_RGBA8)
	return img


func _save(figure: Image, name: String) -> void:
	var used := figure.get_used_rect()
	var size := (used.size + Vector2i(MARGIN, MARGIN) * 2) * SCALE
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color.WHITE)
	var crop := figure.get_region(used)
	crop.resize(used.size.x * SCALE, used.size.y * SCALE, Image.INTERPOLATE_NEAREST)
	out.blend_rect(crop, Rect2i(Vector2i.ZERO, crop.get_size()), Vector2i(MARGIN, MARGIN) * SCALE)
	out.save_png(ProjectSettings.globalize_path(OUT).path_join(name + ".png"))
