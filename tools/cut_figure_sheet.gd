extends SceneTree
## The paper-doll experiment of 2026-12-14: cuts a Gemini sheet of a figure (6 columns by 5 rows on white: row 1 idle,
## row 2 walk, row 3 an overhead slash, row 4 a thrust, row 5 two flinches then a death) onto a paper-doll set's own canvas,
## so tools/anim_fit.gd can fit the set's gear to it as it does PixelLab's frames, and tools/sheet_layer.gd's layers line up.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_figure_sheet.gd -- SHEET REST OUT_DIR
## SHEET: the Gemini sheet (or a layer of one, from sheet_layer.gd, cut with the bare sheet's placement: pass the bare sheet
## as SHEET first, then the layer as a 4th argument). REST: the set's bare.png (its canvas, its height, its feet). Writes
## OUT_DIR/<idle|walk|slash|thrust|hit|death>/frame_NNN.png and OUT_DIR/rest.png.

const COLS := 6
const ROWS := 5


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var sheet := Image.load_from_file(String(args[0]))
	sheet.convert(Image.FORMAT_RGBA8)
	var rest := Image.load_from_file(String(args[1]))
	rest.convert(Image.FORMAT_RGBA8)
	var out_dir := String(args[2])
	var paint: Image = null
	if args.size() > 3:
		paint = Image.load_from_file(String(args[3]))
		paint.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(sheet.get_width() / COLS, sheet.get_height() / ROWS)
	var stand := rest.get_used_rect()
	var cells := []
	var used := []
	for r in ROWS:
		for c in COLS:
			var region := Rect2i(c * cell.x, r * cell.y, cell.x, cell.y)
			var img := _clear_white(sheet.get_region(region))
			var box := img.get_used_rect()
			if paint != null:
				var layer_box := paint.get_region(region).get_used_rect()
				if layer_box.has_area():
					box = box.merge(layer_box)
			used.append(box)
			cells.append(paint.get_region(region) if paint != null else img)
	var scale := float(stand.size.y) / _clear_white(sheet.get_region(Rect2i(Vector2i.ZERO, cell))).get_used_rect().size.y
	var rows := {"idle": [0, 6], "walk": [6, 6], "slash": [12, 6], "thrust": [18, 6], "hit": [24, 2], "death": [26, 4]}
	for anim in rows:
		var dir := out_dir.path_join(anim)
		DirAccess.make_dir_recursive_absolute(dir)
		for i in rows[anim][1]:
			var k: int = rows[anim][0] + i
			_place(cells[k] if paint == null else _clear_white(sheet.get_region(Rect2i((k % COLS) * cell.x, (k / COLS) * cell.y, cell.x, cell.y))), used[k], scale, rest.get_size(), stand, cells[k]).save_png(dir.path_join("frame_%03d.png" % i))
	rest.save_png(out_dir.path_join("rest.png"))
	print("cut at scale %.3f onto %s" % [scale, rest.get_size()])
	quit()


## The frame (or the layer painted over it) shrunk and set on the set's canvas, its feet on the standing figure's feet.
func _place(frame: Image, used: Rect2i, scale: float, size: Vector2i, stand: Rect2i, paint: Image) -> Image:
	var part := paint.get_region(used)
	part.resize(maxi(1, roundi(used.size.x * scale)), maxi(1, roundi(used.size.y * scale)), Image.INTERPOLATE_CUBIC)
	for y in part.get_height():
		for x in part.get_width():
			var c := part.get_pixel(x, y)
			part.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a > 0.5 else Color(0, 0, 0, 0))
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	# Anchored by the legs (the middle of the figure's lowest quarter), not by the cell: Gemini's figure drifts in its cell,
	# and the arms swing wide, but the feet stay where they stand.
	var x := stand.position.x + stand.size.x / 2.0 + (used.position.x - _legs_mid(frame, used)) * scale
	var feet := float(stand.end.y)
	out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(roundi(x), roundi(feet) - part.get_height()))
	return out


## The middle, left to right, of the figure's lowest quarter (its legs and feet), in the frame's pixels.
func _legs_mid(frame: Image, used: Rect2i) -> float:
	var lo := used.end.x
	var hi := used.position.x
	for y in range(used.end.y - used.size.y / 4, used.end.y):
		for x in range(used.position.x, used.end.x):
			if frame.get_pixel(x, y).a > 0.5:
				lo = mini(lo, x)
				hi = maxi(hi, x)
	return (lo + hi) / 2.0 if hi >= lo else used.position.x + used.size.x / 2.0


func _clear_white(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append(Vector2i(x, 0))
		stack.append(Vector2i(x, h - 1))
	for y in h:
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(w - 1, y))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x]:
			continue
		seen[p.y * w + p.x] = 1
		var c := img.get_pixel(p.x, p.y)
		if minf(c.r, minf(c.g, c.b)) < 0.88 or maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) > 0.08:
			continue
		img.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
		stack.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
	return img
