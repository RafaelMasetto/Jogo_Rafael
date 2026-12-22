extends SceneTree
## Cuts a sheet of painted icons (Gemini, a grid of equal square cells on a plain dark background, see
## art_source/gemini/skill_icons_prompts.md) into one picture per cell, with the background made clear.
##
## Usage (from the project folder; paths absolute or res://):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- [--grid=4x4] [--inset=10] [--tolerance=0.05] [--hole=600] [--trim] [--top-corners] [--bg=1c1c1c] [--size=48] [--clear-below=ROW:FRACTION,...] SHEET OUT_DIR NAME1 NAME2 ...
##
## The names go left to right, top to bottom; "-" skips a cell. Each cell is written as OUT_DIR/NAME.png.
##
## --inset trims that many pixels off every side of a cell (the dark lines between cells).
## The background is the colour at the cell's corners. A patch of pixels within --tolerance of it (0-1, per
## channel) becomes clear if it touches the cell's edge, or if it is at least --hole pixels big (the gap between
## a bow and its string); smaller dark patches inside an icon are its own shading and stay.
## --top-corners reads the background at the top two corners only: for a scene whose ground or water fills the cell's foot.
## --bg=1c1c1c gives the background's colour instead of reading it at the corners: for a scene that covers some of them.
## --clear-below=4:0.8 clears everything in row 4 below 80% of the cell's height: for the names Gemini sometimes
## writes under the icons although the prompt says not to.
## --trim crops each icon to its drawing and pads it back to a square with a small margin, so it fills the
## picture once shrunk.
## --size=48 shrinks each icon to 48x48 (Lanczos, so it stays painted; it is not snapped to the palette, which
## made the icons grainy and shifted their colours). Without it the cells keep the sheet's size.

func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var grid := Vector2i(4, 4)
	var inset := 10
	var tolerance := 0.05
	var hole := 600
	var clear_below := {}
	var trim := false
	var top_corners := false
	var background := Color(0, 0, 0, 0)  # clear: read at the corners
	var size := 0
	while not args.is_empty() and String(args[0]).begins_with("--"):
		var arg := String(args.pop_front())
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--grid="):
			grid = Vector2i(int(value.get_slice("x", 0)), int(value.get_slice("x", 1)))
		elif arg.begins_with("--inset="):
			inset = int(value)
		elif arg.begins_with("--tolerance="):
			tolerance = float(value)
		elif arg.begins_with("--hole="):
			hole = int(value)
		elif arg.begins_with("--size="):
			size = int(value)
		elif arg == "--top-corners":
			top_corners = true
		elif arg.begins_with("--bg="):
			background = Color.html(value)
		elif arg == "--trim":
			trim = true
		elif arg.begins_with("--clear-below="):
			for pair in value.split(","):
				clear_below[int(pair.get_slice(":", 0))] = float(pair.get_slice(":", 1))
	if args.size() < 3:
		push_error("Usage: cut_icon_sheet.gd -- [options] SHEET OUT_DIR NAME1 NAME2 ...")
		quit(1)
		return
	var sheet := Image.load_from_file(_abs(args[0]))
	if sheet == null:
		push_error("Cannot read %s" % args[0])
		quit(1)
		return
	sheet.convert(Image.FORMAT_RGBA8)
	var out_dir := _abs(args[1])
	DirAccess.make_dir_recursive_absolute(out_dir)
	var names := args.slice(2)
	var cell := Vector2(sheet.get_width() / float(grid.x), sheet.get_height() / float(grid.y))
	for i in names.size():
		if names[i] == "-" or i >= grid.x * grid.y:
			continue
		var col := i % grid.x
		var row := i / grid.x
		var rect := Rect2i(int(col * cell.x) + inset, int(row * cell.y) + inset,
				int(cell.x) - 2 * inset, int(cell.y) - 2 * inset)
		var img := sheet.get_region(rect)
		_clear_background(img, tolerance, hole, top_corners, background)
		if clear_below.has(row + 1):
			var from_y := int((row * cell.y + cell.y * clear_below[row + 1]) - rect.position.y)
			for y in range(clampi(from_y, 0, img.get_height()), img.get_height()):
				for x in img.get_width():
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		if trim:
			img = _trim_square(img)
		if size > 0:
			img.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var path := out_dir.path_join("%s.png" % names[i])
		img.save_png(path)
		print("%s  (cell %d, row %d col %d)" % [path, i + 1, row + 1, col + 1])
	quit(0)


## Crops to the drawing (the pixels left opaque), then pads the shorter side so the picture stays square and
## centred, with a margin of about 1/22 of its side (2 px once shrunk to 48).
func _trim_square(img: Image) -> Image:
	var used := img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return img
	var side := maxi(used.size.x, used.size.y)
	var margin := side / 22
	side += 2 * margin
	var out := Image.create(side, side, false, Image.FORMAT_RGBA8)
	out.blit_rect(img, used, Vector2i((side - used.size.x) / 2, (side - used.size.y) / 2))
	return out


## Clears each patch of background-coloured pixels that touches the edge or is at least `hole` pixels big.
func _clear_background(img: Image, tolerance: float, hole: int, top_corners := false, background := Color(0, 0, 0, 0)) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var corners := [img.get_pixel(1, 1), img.get_pixel(w - 2, 1), img.get_pixel(1, h - 2), img.get_pixel(w - 2, h - 2)]
	if top_corners:
		corners = corners.slice(0, 2)
	var bg := Color(0, 0, 0)
	for c in corners:
		bg += c / float(corners.size())
	if background.a > 0.0:
		bg = background
	var like_bg := PackedByteArray()
	like_bg.resize(w * h)
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if absf(c.r - bg.r) <= tolerance and absf(c.g - bg.g) <= tolerance and absf(c.b - bg.b) <= tolerance:
				like_bg[y * w + x] = 1
	var seen := PackedByteArray()
	seen.resize(w * h)
	for start in w * h:
		if seen[start] or not like_bg[start]:
			continue
		# One patch: gather it, note whether it reaches the edge.
		var patch := PackedInt32Array()
		var stack := PackedInt32Array([start])
		seen[start] = 1
		var edge := false
		while not stack.is_empty():
			var p := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			patch.append(p)
			var x := p % w
			var y := p / w
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				edge = true
			for q in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w if y > 0 else -1, p + w if y < h - 1 else -1]:
				if q >= 0 and not seen[q] and like_bg[q]:
					seen[q] = 1
					stack.append(q)
		if edge or patch.size() >= hole:
			for p in patch:
				img.set_pixel(p % w, p / w, Color(0, 0, 0, 0))


func _abs(path: String) -> String:
	return ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
