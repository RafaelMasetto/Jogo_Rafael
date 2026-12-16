extends SceneTree
## Step 25: a baked action clip of a paper-doll set drawn from its layer strips stacked in order (bare first), enlarged,
## to look at a set before all of its layers are painted (the battle draws a clip only when every part has frames).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/clip_layers_sheet.gd -- OUT.png SET CLIP LAYER ...
## e.g. OUT.png dwarf_female attack_heavy bottoms-wool-trousers shoes-leather-boots top-gambeson weapon-war_axe

const SCALE := 4


func _init() -> void:
	var a := Array(OS.get_cmdline_user_args())
	if a.size() < 3:
		push_error("give OUT.png SET CLIP [LAYER ...]")
		quit(1)
		return
	var dir := ProjectSettings.globalize_path("res://assets/units/paperdoll/%s/anim/%s/" % [a[1], a[2]])
	var out: Image = null
	for layer in ["bare"] + a.slice(3):
		var img := Image.load_from_file(dir + str(layer) + ".png")
		if img == null or img.is_empty():
			push_error("%s: no strip" % layer)
			continue
		img.convert(Image.FORMAT_RGBA8)
		if out == null:
			out = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
			out.fill(Color(0.86, 0.86, 0.84))
		out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	if out == null:
		quit(1)
		return
	out.resize(out.get_width() * SCALE, out.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
	out.save_png(a[0])
	print("saved %s" % a[0])
	quit()
