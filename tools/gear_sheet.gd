extends SceneTree
## Preview sheet of paper-doll gear: one row per set (an extracted PixelLab "outfit" ZIP).
## Columns: bare master | + legs and feet | + chest | + a hair look | + headwear.
## Layers stack in the game's order: bottoms, shoes, top, hair, head.
## --items lists the gear by name (each matches the item folder whose name contains it);
## --hair picks the look shown (1 = the first hair-* folder in name order).
## Usage: godot --headless --path tools -s gear_sheet.gd -- --out=FILE.png
##        [--items=wool-trousers,leather-boots,gambeson,hood] [--hair=1] [--dir=south-east] [--scale=4] SET_DIR...

const ORDER := ["bottoms", "shoes", "top", "hair", "head"]


func _init() -> void:
	var out := ""
	var dir := "south-east"
	var scale := 4
	var hair := 1
	var wanted := PackedStringArray(["wool-trousers", "leather-boots", "gambeson", "hood"])
	var sets: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--dir="):
			dir = a.get_slice("=", 1)
		elif a.begins_with("--scale="):
			scale = int(a.get_slice("=", 1))
		elif a.begins_with("--hair="):
			hair = int(a.get_slice("=", 1))
		elif a.begins_with("--items="):
			wanted = a.get_slice("=", 1).split(",")
		else:
			sets.append(a)
	var rows: Array = []
	var canvas := Vector2i.ZERO
	for s in sets:
		var bare := _load(str(s).path_join("bare/rotations/%s.png" % dir))
		if bare == null:
			push_error("no bare base in " + str(s))
			continue
		var layers := _layers(str(s), dir, wanted, hair)
		var cells: Array = [bare]
		var img := bare
		for step in [["bottoms", "shoes"], ["top"], ["hair"], ["head"]]:
			for slot in step:
				if layers.has(slot):
					img = _stack(img, layers[slot])
			cells.append(img)
		for c in cells:
			canvas = Vector2i(maxi(canvas.x, c.get_width()), maxi(canvas.y, c.get_height()))
		rows.append(cells)
	var used := Rect2i()
	for r in rows.size():
		for i in rows[r].size():
			var c: Image = _center(rows[r][i], canvas)
			rows[r][i] = c
			var u := c.get_used_rect()
			if u.size != Vector2i.ZERO:
				used = u if used.size == Vector2i.ZERO else used.merge(u)
	used = used.grow(2).intersection(Rect2i(Vector2i.ZERO, canvas))
	var cols := 5
	var gap := 2
	var sheet := Image.create(cols * (used.size.x + gap) + gap, rows.size() * (used.size.y + gap) + gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1d2027"))
	for r in rows.size():
		for i in rows[r].size():
			sheet.blend_rect(rows[r][i], used, Vector2i(gap + i * (used.size.x + gap), gap + r * (used.size.y + gap)))
	sheet.resize(sheet.get_width() * scale, sheet.get_height() * scale, Image.INTERPOLATE_NEAREST)
	sheet.save_png(out)
	print("sheet: ", out, " ", rows.size(), " rows")
	quit()


## Slot -> layer image for this set: the wanted gear, plus the chosen hair look.
func _layers(set_dir: String, dir: String, wanted: PackedStringArray, hair: int) -> Dictionary:
	var found := {}
	var items_dir := set_dir.path_join("items")
	var names := Array(DirAccess.get_directories_at(items_dir))
	names.sort()
	var hairs := names.filter(func(n): return str(n).begins_with("hair-"))
	if hair >= 1 and hair <= hairs.size():
		found["hair"] = _load(items_dir.path_join(hairs[hair - 1]).path_join("rotations/%s.png" % dir))
	for n in names:
		var slot := str(n).get_slice("-", 0)
		if slot == "hair" or not slot in ORDER:
			continue
		for w in wanted:
			if str(n).contains(w):
				found[slot] = _load(items_dir.path_join(n).path_join("rotations/%s.png" % dir))
	return found


func _load(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	return img


func _center(img: Image, size: Vector2i) -> Image:
	if img.get_size() == size:
		return img
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), (size - img.get_size()) / 2)
	return out


func _stack(base: Image, layer: Image) -> Image:
	if layer == null:
		return base
	var size := Vector2i(maxi(base.get_width(), layer.get_width()), maxi(base.get_height(), layer.get_height()))
	var out := _center(base.duplicate(), size)
	out.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), (size - layer.get_size()) / 2)
	return out
