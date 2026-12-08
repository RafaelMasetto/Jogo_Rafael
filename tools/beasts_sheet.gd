extends SceneTree
## Preview sheet of beast characters or objects: each extracted PixelLab ZIP is one cell
## (its <sub>/<dir>.png); a "--row" argument starts a new row.
## --sub is the folder inside each ZIP: "Idle/rotations" for characters (default),
## "rotations" for objects such as weapons.
## Usage: godot --headless -s beasts_sheet.gd -- --out=FILE.png [--dir=south-east] [--scale=3]
##        [--sub=Idle/rotations] DIR DIR --row DIR ...

func _init() -> void:
	var out := ""
	var dir := "south-east"
	var scale := 3
	var sub := "Idle/rotations"
	var rows: Array = [[]]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--dir="):
			dir = a.get_slice("=", 1)
		elif a.begins_with("--scale="):
			scale = int(a.get_slice("=", 1))
		elif a.begins_with("--sub="):
			sub = a.get_slice("=", 1)
		elif a == "--row":
			rows.append([])
		else:
			var path := str(a).path_join(sub).path_join("%s.png" % dir)
			if not FileAccess.file_exists(path):
				push_error("missing " + path)
				continue
			var img := Image.load_from_file(path)
			img.convert(Image.FORMAT_RGBA8)
			rows[-1].append(img)
	var cell := Vector2i.ZERO
	var cols := 0
	for r in rows:
		cols = maxi(cols, r.size())
		for c in r:
			cell = Vector2i(maxi(cell.x, c.get_width()), maxi(cell.y, c.get_height()))
	var gap := 2
	var sheet := Image.create(cols * (cell.x + gap) + gap, rows.size() * (cell.y + gap) + gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1d2027"))
	for r in rows.size():
		for i in rows[r].size():
			var c: Image = rows[r][i]
			var at := Vector2i(gap + i * (cell.x + gap), gap + r * (cell.y + gap)) + (cell - c.get_size()) / 2
			sheet.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), at)
	sheet.resize(sheet.get_width() * scale, sheet.get_height() * scale, Image.INTERPOLATE_NEAREST)
	sheet.save_png(out)
	print("sheet: ", out, " ", rows.size(), " rows x ", cols, " cols")
	quit()
