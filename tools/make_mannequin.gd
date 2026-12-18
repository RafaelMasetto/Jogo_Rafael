extends SceneTree
## Step 25 (a pilot, 2026-12-17): turns a 12-frame bare sheet into a mannequin sheet, the same figure in every cell but
## flat: its body one bright key green, its outline and inner lines a dark green, the background white. The owner paints a
## worn thing or a weapon over it in Gemini (art_source/gemini/figures_12_<set>.md, the pilot section), and the bake can
## then cut the thing by its colour (everything not white and not green) instead of by its difference from the bare
## sheet, which Gemini's small shifts of the body spoil (docs/todo.md, the owner wants the bake perfect).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/make_mannequin.gd -- SOURCE OUT
## e.g. -- art_source/gemini/figures/elf_female/12/maces/actions_bare.jpeg art_source/gemini/figures/elf_female/12/maces/actions_mannequin.png

const BODY := Color8(0, 230, 0)
const LINE := Color8(0, 100, 0)
## Darker than this (the mean of r, g and b) is an outline or an inner line.
const DARK := 0.33


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() != 2:
		push_error("give SOURCE OUT")
		quit(1)
		return
	var img := Image.load_from_file(_abs(args[0]))
	if img == null or img.is_empty():
		push_error("%s: cannot load" % args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	# The background: the white reached from the picture's edges (the cells are separated by white).
	var outside := PackedByteArray()
	outside.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append_array([Vector2i(x, 0), Vector2i(x, h - 1)])
	for y in h:
		stack.append_array([Vector2i(0, y), Vector2i(w - 1, y)])
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or outside[p.y * w + p.x]:
			continue
		var c := img.get_pixelv(p)
		if minf(c.r, minf(c.g, c.b)) < 0.9:
			continue
		outside[p.y * w + p.x] = 1
		stack.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			if outside[y * w + x]:
				out.set_pixel(x, y, Color.WHITE)
				continue
			var c := img.get_pixel(x, y)
			out.set_pixel(x, y, LINE if (c.r + c.g + c.b) / 3.0 < DARK else BODY)
	out.save_png(_abs(args[1]))
	print("%s: mannequin written" % args[1])
	quit()


func _abs(path: String) -> String:
	return ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
