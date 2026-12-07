extends SceneTree
## Turns an AI-generated "pixel art style" image (e.g. from Gemini) into a real sprite.
##
## The AI delivers a large image where each "pixel" of the drawing takes up several pixels
## (and has JPEG noise). Here:
##   1. the flat-colored background (magenta, preferably) becomes transparent;
##   2. the "pixel" size and the grid alignment are found from the drawing's edges;
##   3. each grid cell becomes one pixel (median of the cell's core);
##   4. the palette is reduced (k-means) and the outline gets the game's outline color.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sprite_converter.gd -- INPUT OUTPUT.png [COLORS=24] [PIXEL_SIZE]
## INPUT and OUTPUT are absolute paths. The result goes to assets/units/<race>_<class>.png, with
## English ids (e.g. assets/units/dwarf_swordsman.png), and enters the game through the PixelArt.UNIT_ART table.

const OUTLINE := Color("1b1420")

var _bg := Color()


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("Usage: ... --script res://tools/sprite_converter.gd -- INPUT OUTPUT.png [COLORS] [PIXEL_SIZE]")
		print("OUTPUT is usually assets/units/<race>_<class>.png with English ids, e.g. dwarf_swordsman.png")
		quit(1)
		return
	var img := Image.load_from_file(args[0])
	if img == null:
		print("Could not open ", args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var colors := int(args[2]) if args.size() > 2 else 24
	_bg = _corner_color(img)
	print("image %dx%d, background %s" % [img.get_width(), img.get_height(), _bg.to_html(false)])

	var box := _content_rect(img)
	print("drawing at ", box)
	var grid := _find_grid(img, box)
	if args.size() > 3:
		grid["period"] = float(args[3])
	print("pixel of %.2f px, grid starting at %s" % [grid["period"], grid["origin"]])

	var sprite := _sample_grid(img, grid["period"], grid["origin"])
	sprite = sprite.get_region(sprite.get_used_rect())
	_quantize(sprite, colors)
	_fix_outline(sprite)
	sprite.save_png(args[1])
	print("sprite %dx%d saved to %s" % [sprite.get_width(), sprite.get_height(), args[1]])
	quit()


func _corner_color(img: Image) -> Color:
	var c := Color(0, 0, 0)
	var n := 0
	for corner in [Vector2i(0, 0), Vector2i(img.get_width() - 20, 0), Vector2i(0, img.get_height() - 20), Vector2i(img.get_width() - 20, img.get_height() - 20)]:
		for y in 20:
			for x in 20:
				c += img.get_pixelv(corner + Vector2i(x, y))
				n += 1
	return Color(c.r / n, c.g / n, c.b / n)


func _is_bg(c: Color) -> bool:
	var d := Vector3(c.r - _bg.r, c.g - _bg.g, c.b - _bg.b).length()
	return d < 0.25 or (c.r > 0.55 and c.b > 0.55 and c.g < 0.35)


func _content_rect(img: Image) -> Rect2i:
	var min_p := Vector2i(img.get_width(), img.get_height())
	var max_p := Vector2i(-1, -1)
	for y in img.get_height():
		for x in img.get_width():
			if not _is_bg(img.get_pixel(x, y)):
				min_p = Vector2i(mini(min_p.x, x), mini(min_p.y, y))
				max_p = Vector2i(maxi(max_p.x, x), maxi(max_p.y, y))
	return Rect2i(min_p, max_p - min_p + Vector2i.ONE)


## The edges between "pixels" repeat at a fixed period. For each candidate period
## (fractional: the AI resizes the image) measures how much the color changes fall on the grid;
## keeps the smallest period almost as good as the best (twice the period also hits the edges).
func _find_grid(img: Image, box: Rect2i) -> Dictionary:
	var ex := PackedFloat32Array()
	ex.resize(img.get_width())
	var ey := PackedFloat32Array()
	ey.resize(img.get_height())
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x + 1, box.end.x):
			ex[x] += _diff(img.get_pixel(x, y), img.get_pixel(x - 1, y))
	for x in range(box.position.x, box.end.x):
		for y in range(box.position.y + 1, box.end.y):
			ey[y] += _diff(img.get_pixel(x, y), img.get_pixel(x, y - 1))
	var candidates := []
	var best := 0.0
	var p := 5.0
	while p <= 32.0:
		var sx: Array = _grid_score(ex, box.position.x, box.end.x - 1, p)
		var sy: Array = _grid_score(ey, box.position.y, box.end.y - 1, p)
		var score: float = sx[0] + sy[0]
		candidates.append([p, score, Vector2(box.position.x + sx[1], box.position.y + sy[1])])
		best = maxf(best, score)
		p += 0.25
	for c in candidates:
		if c[1] >= best * 0.85:
			return {"period": c[0], "origin": c[2]}
	return {"period": candidates[0][0], "origin": candidates[0][2]}


## [score, phase]: mean of the edges on the grid lines, divided by the overall mean.
func _grid_score(e: PackedFloat32Array, from: int, to: int, period: float) -> Array:
	var mean := 0.0
	for i in range(from, to + 1):
		mean += e[i]
	mean = maxf(mean / float(to - from + 1), 0.0001)
	var best := 0.0
	var best_phase := 0.0
	var phase := 0.0
	while phase < period:
		var s := 0.0
		var k := 0
		var pos := from + phase
		while pos <= to:
			s += e[int(round(pos))]
			k += 1
			pos += period
		if k > 0 and s / k > best:
			best = s / k
			best_phase = phase
		phase += 0.5
	return [best / mean, best_phase]


func _diff(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


## One pixel per cell: median of the cell's core (the edges are noisy). A cell that is
## half background or more becomes transparent.
func _sample_grid(img: Image, period: float, origin: Vector2) -> Image:
	var start := origin - Vector2(floor(origin.x / period), floor(origin.y / period)) * period
	var cols := int((img.get_width() - start.x) / period)
	var rows := int((img.get_height() - start.y) / period)
	var out := Image.create_empty(cols, rows, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var inner := period * 0.3
	for gy in rows:
		for gx in cols:
			var rs := PackedFloat32Array()
			var gs := PackedFloat32Array()
			var bs := PackedFloat32Array()
			var bg_count := 0
			var total := 0
			for y in range(int(start.y + gy * period + inner), int(start.y + (gy + 1) * period - inner) + 1):
				for x in range(int(start.x + gx * period + inner), int(start.x + (gx + 1) * period - inner) + 1):
					var c := img.get_pixel(x, y)
					total += 1
					if _is_bg(c):
						bg_count += 1
					else:
						rs.append(c.r)
						gs.append(c.g)
						bs.append(c.b)
			if total == 0 or bg_count * 2 >= total:
				continue
			rs.sort()
			gs.sort()
			bs.sort()
			var m := rs.size() / 2
			out.set_pixel(gx, gy, Color(rs[m], gs[m], bs[m], 1.0))
	return out


## K-means with a deterministic start (the points farthest from each other).
func _quantize(img: Image, k: int) -> void:
	var pts: Array[Vector3] = []
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				pts.append(Vector3(c.r, c.g, c.b))
	if pts.is_empty():
		return
	var centers: Array[Vector3] = [pts[0]]
	while centers.size() < mini(k, pts.size()):
		var far := pts[0]
		var far_d := -1.0
		for p in pts:
			var d := INF
			for c in centers:
				d = minf(d, p.distance_squared_to(c))
			if d > far_d:
				far_d = d
				far = p
		centers.append(far)
	for _iter in 12:
		var sums: Array[Vector3] = []
		var counts: Array[int] = []
		for c in centers:
			sums.append(Vector3.ZERO)
			counts.append(0)
		for p in pts:
			var i := _nearest(centers, p)
			sums[i] += p
			counts[i] += 1
		for i in centers.size():
			if counts[i] > 0:
				centers[i] = sums[i] / counts[i]
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				var q := centers[_nearest(centers, Vector3(c.r, c.g, c.b))]
				img.set_pixel(x, y, Color(q.x, q.y, q.z, 1.0))


func _nearest(centers: Array[Vector3], p: Vector3) -> int:
	var best := 0
	var best_d := INF
	for i in centers.size():
		var d := p.distance_squared_to(centers[i])
		if d < best_d:
			best_d = d
			best = i
	return best


## JPEG blends the background color into the dark outline: dark edge pixels become the game's outline color.
func _fix_outline(img: Image) -> void:
	var src: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := src.get_pixel(x, y)
			if c.a < 0.5 or c.get_luminance() > 0.3:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = Vector2i(x, y) + d
				var outside := p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height()
				if outside or src.get_pixelv(p).a < 0.5:
					img.set_pixel(x, y, OUTLINE)
					break
