extends SceneTree
## Writes the PixelLab weapons' still pictures at the figures' scale (2026-12-17, the owner): each one's full-size source
## (art_source/pixellab/weapons/<name>/rotations/south-east.png, or art_source/pixellab/weapons_pixflux/<name>.png)
## shrunk to its length in tools/weapon_art.gd (LENGTHS) and outlined again, into assets/units/weapons/<name>.png. The
## sources stay full size, so the lengths can change and this be run again. tools/import_paperdoll.gd shrinks the same way.
##
## Usage (from the project folder; then let Godot import the pictures):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/shrink_weapons.gd [-- --out=DIR] [-- --preview=FILE.png] [NAME ...]
## --preview draws each weapon's old picture beside its new one, at 4x.

const WeaponArt := preload("res://tools/weapon_art.gd")
const SOURCE := "res://art_source/pixellab/weapons/%s/rotations/south-east.png"
const PIXFLUX := "res://art_source/pixellab/weapons_pixflux/%s.png"
const OUT := "res://assets/units/weapons/"
const SCALE := 4


func _init() -> void:
	var out_dir := OUT
	var preview := ""
	var names: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--preview="):
			preview = a.get_slice("=", 1)
		else:
			names.append(a)
	if names.is_empty():
		names = WeaponArt.LENGTHS.keys()
	out_dir = ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") else out_dir
	DirAccess.make_dir_recursive_absolute(out_dir)
	var pairs := []
	for name in names:
		var src := source(name)
		if src == null:
			push_error("%s: no source picture" % name)
			continue
		var target := out_dir.path_join(name + ".png")
		var old: Image = null
		if FileAccess.file_exists(target):
			old = Image.load_from_file(target)
			old.convert(Image.FORMAT_RGBA8)
		var img := WeaponArt.fit(src, int(WeaponArt.LENGTHS[name]))
		img.save_png(target)
		print("%s: %s -> %dx%d" % [name, old.get_size() if old != null else "new", img.get_width(), img.get_height()])
		pairs.append([old, img])
	if preview != "":
		_preview(pairs, preview)
	quit(0)


## The weapon's full-size PixelLab picture, or null.
static func source(name: String) -> Image:
	for pattern in [SOURCE, PIXFLUX]:
		var path := ProjectSettings.globalize_path(pattern % name)
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(path)
			img.convert(Image.FORMAT_RGBA8)
			return img
	return null


func _preview(pairs: Array, path: String) -> void:
	var w := 0
	var h := 0
	for pair in pairs:
		for img in pair:
			if img != null:
				w += (img as Image).get_width() * SCALE + 2 * SCALE
				h = maxi(h, (img as Image).get_height() * SCALE)
		w += 4 * SCALE
	var sheet := Image.create(maxi(1, w), h + 4 * SCALE, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("1f2229"))
	var x := 0
	for pair in pairs:
		for img in pair:
			if img == null:
				continue
			var big := (img as Image).duplicate() as Image
			big.resize(big.get_width() * SCALE, big.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
			sheet.blend_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i(x, h + 2 * SCALE - big.get_height()))
			x += big.get_width() + 2 * SCALE
		x += 4 * SCALE
	sheet.save_png(ProjectSettings.globalize_path(path) if path.begins_with("res://") else path)
