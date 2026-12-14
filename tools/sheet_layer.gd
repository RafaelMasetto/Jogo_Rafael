extends SceneTree
## The experiment of 2026-12-14 (layers by difference): Gemini paints a bare figure's animation sheet, then the same sheet
## with one thing added (a sword, a coat). If its poses stay the same pixel for pixel, the difference between the two sheets
## is that thing alone, frame by frame: a layer for the paper doll, turning with the body however it moves.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sheet_layer.gd -- BASE DRESSED OUT.png [COLS ROWS [TOLERANCE]]
## Prints, for each cell, how much of the bare figure moved (pixels of the base's figure that changed, out of all of
## them: a low share means the poses held), and writes OUT.png: the added layer alone, every cell in its place, on
## transparency (and OUT_check.png: the base in grey with the layer over it, to look at).

## How far a pixel must change to count as the added thing (per channel, on average); TOLERANCE=x as a 6th argument.
var tolerance := 0.16
## Holes in the layer (a coat the colour of the skin under it) filled when most of their neighbours are in it, this often.
const FILL_PASSES := 3


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var base := Image.load_from_file(String(args[0]))
	var dressed := Image.load_from_file(String(args[1]))
	base.convert(Image.FORMAT_RGBA8)
	dressed.convert(Image.FORMAT_RGBA8)
	if dressed.get_size() != base.get_size():
		dressed.resize(base.get_width(), base.get_height(), Image.INTERPOLATE_NEAREST)
	var cols := int(args[3]) if args.size() > 4 else 6
	var rows := int(args[4]) if args.size() > 4 else 5
	if args.size() > 5:
		tolerance = float(args[5])
	var cell := Vector2i(base.get_width() / cols, base.get_height() / rows)
	var layer := Image.create(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8)
	var check := Image.create(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8)
	check.fill(Color(0.33, 0.4, 0.3))
	var total_moved := 0.0
	for r in rows:
		var line := ""
		for c in cols:
			var figure := 0
			var moved := 0
			for y in range(r * cell.y, (r + 1) * cell.y):
				for x in range(c * cell.x, (c + 1) * cell.x):
					var a := base.get_pixel(x, y)
					var b := dressed.get_pixel(x, y)
					var a_fig := not _white(a)
					var differs := absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > tolerance * 3.0
					if a_fig:
						figure += 1
						check.set_pixel(x, y, Color(a.get_luminance(), a.get_luminance(), a.get_luminance()))
					if differs and not _white(b):
						layer.set_pixel(x, y, b)
						check.set_pixel(x, y, b)
						if a_fig:
							moved += 1
			var share := moved / float(maxi(1, figure))
			total_moved += share
			line += "%5.0f%%" % (share * 100.0)
		print("row %d: %s" % [r + 1, line])
	print("on average %.0f%% of the bare figure's pixels changed" % (total_moved / (rows * cols) * 100.0))
	_fill_holes(layer, dressed)
	layer.save_png(String(args[2]))
	check.save_png(String(args[2]).get_basename() + "_check.png")
	quit()


func _white(c: Color) -> bool:
	return minf(c.r, minf(c.g, c.b)) >= 0.88 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) <= 0.08


## Fills the layer's holes from the dressed sheet: a pixel left out whose neighbours are mostly in the layer (5 of 8) is
## part of it too, a coat's patch that happened to match the skin under it.
func _fill_holes(layer: Image, dressed: Image) -> void:
	for pass_i in FILL_PASSES:
		var add: Array[Vector2i] = []
		for y in range(1, layer.get_height() - 1):
			for x in range(1, layer.get_width() - 1):
				if layer.get_pixel(x, y).a > 0.5 or _white(dressed.get_pixel(x, y)):
					continue
				var n := 0
				for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
					if layer.get_pixelv(Vector2i(x, y) + d).a > 0.5:
						n += 1
				if n >= 5:
					add.append(Vector2i(x, y))
		for p in add:
			layer.set_pixelv(p, dressed.get_pixelv(p))
