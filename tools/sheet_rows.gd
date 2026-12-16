extends SceneTree
## Step 25: one row (1 to 5) cut from several actions sheets and stacked into one picture, to compare a set's weapons
## frame by frame before baking (art_source/gemini/figures/<set>/).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sheet_rows.gd -- OUT.png ROW SHEET ...

const COLS := 6
const ROWS := 5
const WIDTH := 1344


func _init() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var row := int(a[1]) - 1
	var strips: Array = []
	for path in a.slice(2):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path) if str(path).begins_with("res://") else path)
		if img == null or img.is_empty():
			push_error("%s: cannot load" % path)
			continue
		img.convert(Image.FORMAT_RGBA8)
		if img.get_width() != WIDTH:
			img.resize(WIDTH, WIDTH * img.get_height() / img.get_width(), Image.INTERPOLATE_LANCZOS)
		var h := img.get_height() / ROWS
		strips.append(img.get_region(Rect2i(0, row * h, img.get_width(), h)))
		print("%d: %s" % [strips.size(), str(path).get_file()])
	if strips.is_empty():
		quit(1)
		return
	var h0: int = (strips[0] as Image).get_height()
	var out := Image.create(WIDTH, h0 * strips.size(), false, Image.FORMAT_RGBA8)
	out.fill(Color.WHITE)
	for i in strips.size():
		out.blit_rect(strips[i], Rect2i(Vector2i.ZERO, (strips[i] as Image).get_size()), Vector2i(0, i * h0))
	out.save_png(a[0])
	quit()
