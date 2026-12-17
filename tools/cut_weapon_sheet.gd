extends SceneTree
## Cuts a Gemini sheet of weapons (art_source/gemini/weapons_prompts.md) into the pictures the paper-doll figures hold
## and the market shows: one per weapon, upright, the grip at the bottom, cropped to the weapon, as
## assets/units/weapons/<name>.png (Paperdoll._weapon). The owner, 2026-12-17: weapons are painted in Gemini, not PixelLab.
##
## Usage (from the project folder; paths absolute or res://):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_weapon_sheet.gd -- [options] SHEET NAME[:HEIGHT] ...
##
## The sheet: weapons standing upright on a flat chroma-green background (#00FF00), in --rows rows, nothing else on it.
## The names go left to right, top to bottom; "-" skips one. HEIGHT is the weapon's length in the game's pixels; without
## it, the height of the weapon's current picture (its still picture in GameData, else assets/units/weapons/NAME.png).
##
## How it cuts:
## - the background goes: every pixel far greener than it is red or blue (--key=magenta for a #FF00FF background: far
##   redder and bluer than green), and the green it spilled onto the weapon's edges is taken out;
## - each weapon is a group of pieces close together (a flail's chain, a bow's string); specks are dropped; the groups
##   are sorted into the rows by height, then left to right, and must be as many as the names;
## - a weapon painted a little tilted (up to 25 degrees) is turned upright along its length (--keep-tilt=NAME,... not);
##   a weapon with a heavy head on one side (an axe) can come out a few degrees off: cut it again with --keep-tilt;
##   --flip=NAME,... turns one upside down (the grip was painted at the top), --mirror=NAME,... mirrors one (the
##   weapons' sides, as the PixelLab pictures have them: an axe's bit on the left of the haft, a bow's string on the
##   right, a crossbow's bow at the top);
## - it is shrunk to its height (Lanczos on premultiplied colours, so it stays painted and the clear background does not
##   darken its edges; no palette snap, as the painted figures and icons) and drawn WIDEN times wider than true (Gemini
##   paints true, slender shapes: a sword 32 px long came out 8 px wide, its blade a grey line; pixel art draws things
##   thicker), its half-clear pixels made clear or whole, and a 1 px dark outline drawn around it, as the PixelLab
##   weapons have (the height counts it). NAME:HEIGHT:WIDEN sets one weapon's widening (1 for a round head or a
##   crossbow's bow, which would stretch).
## Options: --rows=N (default 2), --out=DIR (default res://assets/units/weapons/), --gap=PX (sheet pixels between the
## pieces of one weapon, default 12), --preview=FILE.png (each new picture at 4x beside the one it replaces),
## --widen=F (every weapon's widening), --no-outline.
## Then let Godot import the pictures (--headless --import), and give the weapon "picture": NAME in GameData.WEAPONS
## (the painted attack clips keep its "art").

const OUTLINE_COLOUR := Color("1b1a1d")
const MAX_TILT := 25.0
## How much wider than true a weapon is drawn: Gemini paints true, slender proportions, and a 2 px blade reads as a line
## at the board's size; pixel art draws things thicker than they are (the PixelLab weapons do too).
const WIDEN := 1.4
## The opacity from which a shrunk pixel is kept whole.
const HARDEN := 0.35
const PREVIEW_SCALE := 4


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var rows := 2
	var out_dir := "res://assets/units/weapons/"
	var gap := 12
	var outline := true
	var default_widen := WIDEN
	var magenta := false
	var preview_path := ""
	var flip := PackedStringArray()
	var mirror := PackedStringArray()
	var keep_tilt := PackedStringArray()
	while not args.is_empty() and String(args[0]).begins_with("--"):
		var arg := String(args.pop_front())
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--rows="):
			rows = int(value)
		elif arg.begins_with("--out="):
			out_dir = value
		elif arg.begins_with("--gap="):
			gap = int(value)
		elif arg == "--no-outline":
			outline = false
		elif arg.begins_with("--widen="):
			default_widen = float(value)
		elif arg == "--key=magenta":
			magenta = true
		elif arg.begins_with("--preview="):
			preview_path = value
		elif arg.begins_with("--flip="):
			flip = value.split(",")
		elif arg.begins_with("--mirror="):
			mirror = value.split(",")
		elif arg.begins_with("--keep-tilt="):
			keep_tilt = value.split(",")
	if args.size() < 2:
		push_error("Usage: cut_weapon_sheet.gd -- [options] SHEET NAME[:HEIGHT] ...")
		quit(1)
		return
	var sheet := Image.load_from_file(_abs(args[0]))
	if sheet == null:
		push_error("Cannot read %s" % args[0])
		quit(1)
		return
	sheet.convert(Image.FORMAT_RGBA8)
	_key_out(sheet, magenta)
	var groups := _groups(sheet, gap)
	var ordered := _in_rows(groups, rows)
	var names := args.slice(1)
	if ordered.size() != names.size():
		push_error("The sheet has %d weapons, %d names were given: %s" % [ordered.size(), names.size(), _describe(ordered)])
		quit(1)
		return
	out_dir = _abs(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var pairs := []
	for i in names.size():
		var spec := String(names[i])
		if spec == "-":
			continue
		var name := spec.get_slice(":", 0)
		var old := _current_picture(name)
		var height := int(spec.get_slice(":", 1)) if spec.contains(":") else (old.get_height() if old != null else 0)
		if height <= 0:
			push_error("%s: no height given and no current picture to take it from" % name)
			quit(1)
			return
		var box: Rect2i = ordered[i]
		var img := _isolate(sheet, box, groups)
		var tilt := 0.0
		if not keep_tilt.has(name):
			tilt = _tilt(img)
			if absf(tilt) > 0.5 and absf(tilt) <= MAX_TILT:
				img = _rotated(img, tilt)
		img = img.get_region(img.get_used_rect())
		if flip.has(name):
			img.flip_x()
			img.flip_y()
		if mirror.has(name):
			img.flip_x()
		# The outline adds a pixel at each end, so the weapon itself is 2 px shorter than its height.
		var inner := height - 2 if outline else height
		var widen := float(spec.get_slice(":", 2)) if spec.get_slice_count(":") > 2 else default_widen
		var width := maxi(1, roundi(img.get_width() * inner / float(img.get_height()) * widen))
		img = _shrink(img, width, inner)
		_harden(img)
		img = img.get_region(img.get_used_rect())
		if outline:
			img = _outlined(img)
		img.save_png(out_dir.path_join(name + ".png"))
		print("%s: %dx%d (sheet box %s, turned %.1f degrees)%s" % [name, img.get_width(), img.get_height(), box,
			tilt if absf(tilt) > 0.5 and absf(tilt) <= MAX_TILT else 0.0, "" if old != null else ", new"])
		pairs.append([old, img])
	if preview_path != "":
		_save_preview(pairs, _abs(preview_path))
	quit(0)


func _abs(path: String) -> String:
	return ProjectSettings.globalize_path(path) if path.begins_with("res://") else path


## Clears the chroma background and takes its spill off the edges.
func _key_out(img: Image, magenta: bool) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var keyed := (c.r - c.g > 0.25 and c.b - c.g > 0.25) if magenta else (c.g - maxf(c.r, c.b) > 0.25)
			if keyed:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif magenta:
				var spill := minf(c.r, c.b) - c.g
				if spill > 0.0:
					img.set_pixel(x, y, Color(c.r - spill, c.g, c.b - spill, c.a))
			elif c.g > maxf(c.r, c.b):
				img.set_pixel(x, y, Color(c.r, maxf(c.r, c.b), c.b, c.a))


## The bounding boxes of the opaque pieces, merged when they are within `gap` pixels of each other; specks dropped.
func _groups(img: Image, gap: int) -> Array:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var boxes := []
	var sizes := []
	for start in w * h:
		if seen[start] or img.get_pixel(start % w, start / w).a < 0.5:
			continue
		var box := Rect2i(start % w, start / w, 1, 1)
		var count := 0
		var stack := PackedInt32Array([start])
		seen[start] = 1
		while not stack.is_empty():
			var p := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			count += 1
			var x := p % w
			var y := p / w
			box = box.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
			for q in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w if y > 0 else -1, p + w if y < h - 1 else -1]:
				if q >= 0 and not seen[q] and img.get_pixel(q % w, q / w).a >= 0.5:
					seen[q] = 1
					stack.append(q)
		boxes.append(box)
		sizes.append(count)
	var largest := 0
	for s in sizes:
		largest = maxi(largest, s)
	var kept := []
	for i in boxes.size():
		if sizes[i] >= maxi(20, largest / 200):
			kept.append(boxes[i])
	# Merge pieces close together until nothing changes.
	var merged := true
	while merged:
		merged = false
		for i in kept.size():
			for j in range(i + 1, kept.size()):
				if (kept[i] as Rect2i).grow(gap).intersects(kept[j]):
					kept[i] = (kept[i] as Rect2i).merge(kept[j])
					kept.remove_at(j)
					merged = true
					break
			if merged:
				break
	# A group much smaller than the others is a stray mark (a signature, a speck Gemini left): dropped.
	var biggest := 0
	for b in kept:
		biggest = maxi(biggest, (b as Rect2i).get_area())
	return kept.filter(func(b: Rect2i) -> bool: return b.get_area() >= biggest / 40)


## The groups in reading order: split into `rows` rows at the widest gaps between their centres, then left to right.
func _in_rows(groups: Array, rows: int) -> Array:
	var by_y := groups.duplicate()
	by_y.sort_custom(func(a: Rect2i, b: Rect2i) -> bool: return a.get_center().y < b.get_center().y)
	var cuts := []
	if rows > 1 and by_y.size() >= rows:
		var gaps := []
		for i in range(1, by_y.size()):
			gaps.append([(by_y[i] as Rect2i).get_center().y - (by_y[i - 1] as Rect2i).get_center().y, i])
		gaps.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		for k in rows - 1:
			cuts.append(gaps[k][1])
		cuts.sort()
	var result := []
	var from := 0
	for cut in cuts + [by_y.size()]:
		var row := by_y.slice(from, cut)
		row.sort_custom(func(a: Rect2i, b: Rect2i) -> bool: return a.position.x < b.position.x)
		result.append_array(row)
		from = cut
	return result


func _describe(boxes: Array) -> String:
	var parts := PackedStringArray()
	for b in boxes:
		parts.append(str(b))
	return ", ".join(parts)


## The weapon in `box` alone: the pixels of other groups reaching into the box are left out.
func _isolate(sheet: Image, box: Rect2i, groups: Array) -> Image:
	var img := sheet.get_region(box)
	for other in groups:
		var o: Rect2i = other
		if o == box or not o.intersects(box):
			continue
		var common := o.intersection(box)
		for y in range(common.position.y, common.end.y):
			for x in range(common.position.x, common.end.x):
				img.set_pixel(x - box.position.x, y - box.position.y, Color(0, 0, 0, 0))
	return img


## How far to turn the weapon to stand it upright, in degrees (positive: clockwise, for a top leaning left), from the
## main axis of its opaque pixels.
func _tilt(img: Image) -> float:
	var n := 0.0
	var sx := 0.0
	var sy := 0.0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a >= 0.5:
				n += 1.0
				sx += x
				sy += y
	if n < 2.0:
		return 0.0
	var mx := sx / n
	var my := sy / n
	var cxx := 0.0
	var cyy := 0.0
	var cxy := 0.0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a >= 0.5:
				cxx += (x - mx) * (x - mx)
				cyy += (y - my) * (y - my)
				cxy += (x - mx) * (y - my)
	# The main axis's angle from the x axis; upright is 90 degrees. y grows downwards, so a top leaning right is a
	# negative covariance.
	var axis := rad_to_deg(0.5 * atan2(2.0 * cxy, cxx - cyy))
	var lean := axis - 90.0 if axis > 0.0 else axis + 90.0
	return -lean


## The picture turned by `degrees` (positive: clockwise), on a canvas big enough, sampled bilinearly.
func _rotated(img: Image, degrees: float) -> Image:
	var a := deg_to_rad(degrees)
	var w := img.get_width()
	var h := img.get_height()
	var cw := ceili(absf(w * cos(a)) + absf(h * sin(a))) + 2
	var ch := ceili(absf(w * sin(a)) + absf(h * cos(a))) + 2
	var out := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var c_in := Vector2(w, h) / 2.0
	var c_out := Vector2(cw, ch) / 2.0
	for y in ch:
		for x in cw:
			# Back from the output pixel to the source: turned by -a.
			var d := Vector2(x + 0.5, y + 0.5) - c_out
			var s := Vector2(d.x * cos(a) + d.y * sin(a), -d.x * sin(a) + d.y * cos(a)) + c_in - Vector2(0.5, 0.5)
			out.set_pixel(x, y, _sample(img, s))
	return out


func _sample(img: Image, p: Vector2) -> Color:
	var x0 := floori(p.x)
	var y0 := floori(p.y)
	var fx := p.x - x0
	var fy := p.y - y0
	var top := _pixel(img, x0, y0).lerp(_pixel(img, x0 + 1, y0), fx)
	var bottom := _pixel(img, x0, y0 + 1).lerp(_pixel(img, x0 + 1, y0 + 1), fx)
	return top.lerp(bottom, fy)


func _pixel(img: Image, x: int, y: int) -> Color:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return Color(0, 0, 0, 0)
	return img.get_pixel(x, y)


## Shrinks to w x h without the clear background darkening the edges: the colours are weighted by their opacity
## (premultiplied) while they are averaged.
func _shrink(img: Image, w: int, h: int) -> Image:
	var pre := img.duplicate() as Image
	for y in pre.get_height():
		for x in pre.get_width():
			var c := pre.get_pixel(x, y)
			pre.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	pre.resize(w, h, Image.INTERPOLATE_LANCZOS)
	for y in h:
		for x in w:
			var c := pre.get_pixel(x, y)
			if c.a > 0.01:
				pre.set_pixel(x, y, Color(clampf(c.r / c.a, 0, 1), clampf(c.g / c.a, 0, 1), clampf(c.b / c.a, 0, 1), c.a))
	return pre


## Half-clear pixels become clear or whole, as pixel art has no soft edges. The bar is a little under half, so a bow's
## string or a thin haft keeps its pixels.
func _harden(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= HARDEN else Color(0, 0, 0, 0))


## The picture on a canvas 1 px bigger on every side, with a 1 px dark outline around it (every clear pixel touching an
## opaque one side by side), as the PixelLab weapons have.
func _outlined(img: Image) -> Image:
	var out := Image.create(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ONE)
	var src := out.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			if src.get_pixel(x, y).a >= 0.5:
				continue
			if _pixel(src, x - 1, y).a >= 0.5 or _pixel(src, x + 1, y).a >= 0.5 \
					or _pixel(src, x, y - 1).a >= 0.5 or _pixel(src, x, y + 1).a >= 0.5:
				out.set_pixel(x, y, OUTLINE_COLOUR)
	return out


## The weapon's picture today: its still picture when NAME is a weapon of GameData, else the file of that name.
func _current_picture(name: String) -> Image:
	var file := name
	if GameData.WEAPONS.has(name):
		file = Paperdoll.still_art(GameData.WEAPONS[name])
	var path := ProjectSettings.globalize_path("res://assets/units/weapons/%s.png" % file)
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	return img.get_region(img.get_used_rect())


## Each new picture beside the one it replaces (or an empty space), at PREVIEW_SCALE, on the battle's dark ground.
func _save_preview(pairs: Array, path: String) -> void:
	var cell := Vector2i(0, 0)
	for pair in pairs:
		for img in pair:
			if img != null:
				cell = Vector2i(maxi(cell.x, (img as Image).get_width()), maxi(cell.y, (img as Image).get_height()))
	cell += Vector2i(6, 6)
	var size := Vector2i(cell.x * 2 * pairs.size() + 4 * pairs.size(), cell.y) * PREVIEW_SCALE
	var sheet := Image.create(maxi(1, size.x), maxi(1, size.y), false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1f2229"))
	for i in pairs.size():
		for side in 2:
			var img: Image = pairs[i][side]
			if img == null:
				continue
			var big := img.duplicate() as Image
			big.resize(img.get_width() * PREVIEW_SCALE, img.get_height() * PREVIEW_SCALE, Image.INTERPOLATE_NEAREST)
			var x0 := (i * (cell.x * 2 + 4) + side * cell.x) * PREVIEW_SCALE + (cell.x * PREVIEW_SCALE - big.get_width()) / 2
			var y0 := cell.y * PREVIEW_SCALE - big.get_height() - 3 * PREVIEW_SCALE
			sheet.blend_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i(x0, y0))
	sheet.save_png(path)
	print("preview: ", path)
