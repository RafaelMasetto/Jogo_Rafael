extends SceneTree
## Preview sheet of paper-doll looks: one row per set (an extracted PixelLab "outfit" ZIP),
## first the bare base, then the base with each hair-* layer on top.
## Usage: godot --headless -s variants_sheet.gd -- --out=FILE.png [--dir=south-east] [--scale=3] SET_DIR...

func _init() -> void:
	var out := ""
	var dir := "south-east"
	var scale := 3
	var sets: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--dir="):
			dir = a.get_slice("=", 1)
		elif a.begins_with("--scale="):
			scale = int(a.get_slice("=", 1))
		else:
			sets.append(a)
	var rows: Array = []
	var canvas := Vector2i.ZERO
	for s in sets:
		var bare := _load(str(s).path_join("bare/rotations/%s.png" % dir))
		if bare == null:
			push_error("no bare base in " + str(s))
			continue
		var cells: Array = [bare]
		var items_dir := str(s).path_join("items")
		var names := Array(DirAccess.get_directories_at(items_dir))
		names.sort()
		for n in names:
			if not str(n).begins_with("hair-"):
				continue
			var layer := _load(items_dir.path_join(n).path_join("rotations/%s.png" % dir))
			if layer == null:
				continue
			cells.append(_stack(bare, layer))
		for c in cells:
			canvas = Vector2i(maxi(canvas.x, c.get_width()), maxi(canvas.y, c.get_height()))
		rows.append(cells)
	# Center every cell on a shared canvas, then crop to what is drawn anywhere.
	var used := Rect2i()
	for r in rows.size():
		for i in rows[r].size():
			var c: Image = _center(rows[r][i], canvas)
			rows[r][i] = c
			var u := c.get_used_rect()
			if u.size != Vector2i.ZERO:
				used = u if used.size == Vector2i.ZERO else used.merge(u)
	used = used.grow(2).intersection(Rect2i(Vector2i.ZERO, canvas))
	var cols := 0
	for r in rows:
		cols = maxi(cols, r.size())
	var gap := 2
	var sheet := Image.create(cols * (used.size.x + gap) + gap, rows.size() * (used.size.y + gap) + gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1d2027"))
	for r in rows.size():
		for i in rows[r].size():
			var c: Image = rows[r][i]
			sheet.blend_rect(c, used, Vector2i(gap + i * (used.size.x + gap), gap + r * (used.size.y + gap)))
	sheet.resize(sheet.get_width() * scale, sheet.get_height() * scale, Image.INTERPOLATE_NEAREST)
	sheet.save_png(out)
	print("sheet: ", out, " ", rows.size(), " rows x ", cols, " cols")
	quit()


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
	var size := Vector2i(maxi(base.get_width(), layer.get_width()), maxi(base.get_height(), layer.get_height()))
	var out := _center(base.duplicate(), size)
	out.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), (size - layer.get_size()) / 2)
	return out
