extends SceneTree
## Cuts the negotiation table's painted pieces (step 28e, Gemini; see art_source/gemini/negotiation_prompts.md) into
## the pictures the table and the signing draw (scripts/ui/world_hud.gd, Givers.seal_texture):
##   table.png              the giver's counting table, sliced in nine behind the bags and the gold (A)
##   bag_1.png .. bag_6.png the money bags: 1-3 the giver's old purses, 4-6 the same just put down (B)
##   contract.png           the vellum indenture of the signing, sliced in nine (C)
##   seal_<role>.png        the five givers' wax seals, and seal_drop.png, the wax poured before it is pressed (D)
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_negotiation.gd
##
## Reads art_source/gemini/negotiation/{table_a,bags_b,contract_c,seals_d}.* (PNG or JPEG) and writes
## assets/ui/negotiation/. The sheets painted on white (B, D) have the white taken out, each cell cropped to what is
## painted; the contract's dark surround is taken out from the edges in. Each is shrunk (Lanczos, so it stays painted,
## like the interface's frames) to the size it is drawn at, one picture pixel to one screen pixel at 1280x720.

const SRC := "res://art_source/gemini/negotiation/"
const OUT := "res://assets/ui/negotiation/"
## The bags' height: every bag shrunk by the same amount, the tallest cell this high.
const BAG_HEIGHT := 46
## The seals' size: every seal shrunk by the same amount, the widest this wide.
const SEAL_SIZE := 76
## The seals' order on their sheet (reading order), the sixth the unpressed drop.
const SEALS := ["reeve", "guild_master", "merchant", "steward", "castellan", "drop"]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# A: the table fills its picture (4:1).
	_save(_shrink(_load("table_a"), Vector2i(640, 160)), "table.png")
	# B: six bags, 3 by 2.
	var bags := _cells(_cut_white(_load("bags_b")), 3, 2)
	var tallest := 0
	for b in bags:
		tallest = maxi(tallest, (b as Image).get_height())
	for i in bags.size():
		_save(_scaled(bags[i], float(BAG_HEIGHT) / tallest), "bag_%d.png" % (i + 1))
	# C: the contract, its dark surround taken out.
	var contract := _cut_surround(_load("contract_c"))
	contract = contract.get_region(_bounds(contract, Rect2i(Vector2i.ZERO, contract.get_size())))
	_save(_shrink(contract, Vector2i(640, roundi(640.0 * contract.get_height() / contract.get_width()))), "contract.png")
	# D: six seals, 3 by 2.
	var seals := _cells(_cut_white(_load("seals_d")), 3, 2)
	var widest := 0
	for s in seals:
		widest = maxi(widest, maxi((s as Image).get_width(), (s as Image).get_height()))
	for i in seals.size():
		_save(_scaled(seals[i], float(SEAL_SIZE) / widest), "seal_%s.png" % SEALS[i])
	quit()


## Each cell of a sheet of cols by rows, cropped to what is painted in it.
func _cells(sheet: Image, cols: int, rows: int) -> Array:
	var out: Array = []
	var cw := sheet.get_width() / cols
	var ch := sheet.get_height() / rows
	for r in rows:
		for c in cols:
			var cell := Rect2i(c * cw, r * ch, cw, ch)
			out.append(sheet.get_region(_bounds(sheet, cell)))
	return out


func _load(stem: String) -> Image:
	for ext in [".png", ".jpeg", ".jpg"]:
		var path := ProjectSettings.globalize_path(SRC + stem + ext)
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(path)
			if img != null:
				img.convert(Image.FORMAT_RGBA8)
				return img
	push_error("Could not open " + stem)
	quit(1)
	return Image.create(1, 1, false, Image.FORMAT_RGBA8)


## Takes the white background out (as tools/cut_ui_frames.gd does): near-white pixels clear, the pale fringe half
## clear with its colour unmixed from the white; clear pixels take a dark brown so no white seeps back when shrunk.
func _cut_white(img: Image) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var lightest := minf(c.r, minf(c.g, c.b))
			var a := clampf((1.0 - lightest) / 0.14, 0.0, 1.0)
			if a <= 0.02:
				img.set_pixel(x, y, Color(0.16, 0.12, 0.08, 0.0))
			elif a < 1.0:
				var u := Color((c.r - (1.0 - a)) / a, (c.g - (1.0 - a)) / a, (c.b - (1.0 - a)) / a, a)
				img.set_pixel(x, y, u.clamp())
	return img


## The contract lies on a dark ground: every dark pixel reached from the picture's edge without crossing the pale
## vellum is made clear (a flood fill), so the scallops of its top edge show the window behind them.
func _cut_surround(img: Image) -> Image:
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
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] == 1:
			continue
		seen[p.y * w + p.x] = 1
		if img.get_pixel(p.x, p.y).get_luminance() > 0.42:
			continue
		img.set_pixel(p.x, p.y, Color(0.2, 0.15, 0.1, 0.0))
		stack.append(Vector2i(p.x + 1, p.y))
		stack.append(Vector2i(p.x - 1, p.y))
		stack.append(Vector2i(p.x, p.y + 1))
		stack.append(Vector2i(p.x, p.y - 1))
	return img


## The smallest rectangle inside `area` holding every pixel that is not clear.
func _bounds(img: Image, area: Rect2i) -> Rect2i:
	var lo := Vector2i(area.end)
	var hi := Vector2i(area.position) - Vector2i.ONE
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if img.get_pixel(x, y).a > 0.5:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	if hi.x < lo.x:
		push_error("Nothing painted in %s" % area)
		return area
	return Rect2i(lo, hi - lo + Vector2i.ONE)


func _shrink(img: Image, size: Vector2i) -> Image:
	var out := img.duplicate() as Image
	out.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	return out


func _scaled(img: Image, scale: float) -> Image:
	return _shrink(img, Vector2i(maxi(1, roundi(img.get_width() * scale)), maxi(1, roundi(img.get_height() * scale))))


func _save(img: Image, file: String) -> void:
	var path := ProjectSettings.globalize_path(OUT + file)
	if img.save_png(path) != OK:
		push_error("Could not write " + path)
	print("%s %dx%d" % [file, img.get_width(), img.get_height()])
