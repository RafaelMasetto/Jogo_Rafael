extends SceneTree
## Cuts the interface's painted pieces (step 24b, Gemini; see art_source/gemini/ui_frames_prompts.md) into the
## small pictures UIFrame slices in nine: the window frame, the title plaque, the button, the parchment page, and
## from the ornaments sheet the divider strap and its coin, the bar's trough, the leather tooltip frame and the crest (24c).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_ui_frames.gd
##
## Reads art_source/gemini/ui/{frame_a,plaque_b,button_c,parchment_d,ornaments_e}.png and writes
## assets/ui/frames/*.png. The pieces painted on white (B, C, E) have the white taken out first, then each is cropped
## to what is painted and shrunk (Lanczos, so it stays painted, like the skill icons: not snapped to the palette)
## to the size it is drawn at, one picture pixel to one screen pixel at 1280x720.

const SRC := "res://art_source/gemini/ui/"
const OUT := "res://assets/ui/frames/"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# A: the frame fills its picture; its border (about a sixth of it) becomes about 21 pixels.
	var frame := _load("frame_a.png")
	_save(_shrink(frame, Vector2i(128, 128)), "window.png")
	# B: the plaque, 48 pixels high, as long as it comes.
	var plaque := _cut_white(_load("plaque_b.png"))
	_save(_to_height(plaque.get_region(_bounds(plaque, Rect2i(Vector2i.ZERO, plaque.get_size()))), 48), "plaque.png")
	# C: the button, 36 pixels high.
	var button := _cut_white(_load("button_c.png"))
	_save(_to_height(button.get_region(_bounds(button, Rect2i(Vector2i.ZERO, button.get_size()))), 36), "button.png")
	# D: the page fills its picture.
	_save(_shrink(_load("parchment_d.png"), Vector2i(230, 173)), "page.png")
	# E: the ornaments, each found in its part of the sheet.
	var sheet := _cut_white(_load("ornaments_e.png"))
	var divider := sheet.get_region(_bounds(sheet, Rect2i(0, 200, 520, 220)))
	_cut_divider(divider)
	var trough := sheet.get_region(_bounds(sheet, Rect2i(0, 600, 520, 200)))
	_save(_to_height(trough, 15), "trough.png")
	var leather := sheet.get_region(_bounds(sheet, Rect2i(530, 580, 240, 240)))
	_save(_shrink(leather, Vector2i(64, 64)), "leather.png")
	# The crest (crossed blades behind a buckler), for the main menu (24c): 64 pixels high.
	var crest := sheet.get_region(_bounds(sheet, Rect2i(770, 580, 254, 240)))
	_save(_to_height(crest, 64), "crest.png")
	quit()


## The divider: an iron strap with a brass coin in its middle. The strap is saved without the coin (its two halves
## joined), so it stretches to any length; the coin is saved alone, to be set on it.
func _cut_divider(divider: Image) -> void:
	var w := divider.get_width()
	var h := divider.get_height()
	var mid := w / 2
	var coin_half := h / 2
	_save(_shrink(divider.get_region(Rect2i(mid - coin_half, 0, coin_half * 2, h)), Vector2i(14, 14)), "coin.png")
	# The strap's own rows: where it is painted a little in from its left end.
	var probe := Rect2i(24, 0, 1, h)
	var band := _bounds(divider, probe)
	var gap := coin_half + 6
	var left := divider.get_region(Rect2i(0, band.position.y, mid - gap, band.size.y))
	var right := divider.get_region(Rect2i(mid + gap, band.position.y, w - mid - gap, band.size.y))
	var strap := Image.create(left.get_width() + right.get_width(), band.size.y, false, Image.FORMAT_RGBA8)
	strap.blit_rect(left, Rect2i(Vector2i.ZERO, left.get_size()), Vector2i.ZERO)
	strap.blit_rect(right, Rect2i(Vector2i.ZERO, right.get_size()), Vector2i(left.get_width(), 0))
	_save(_to_height(strap, 6), "strap.png")


func _load(file: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(SRC + file))
	if img == null:
		push_error("Could not open " + file)
		quit(1)
	img.convert(Image.FORMAT_RGBA8)
	return img


## Takes the white background out: near-white pixels become clear, the pale fringe half clear (its colour unmixed
## from the white), so the piece's edge stays soft. Clear pixels take a dark brown, so no white seeps back in when
## the piece is shrunk.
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


func _to_height(img: Image, height: int) -> Image:
	var width := maxi(1, roundi(img.get_width() * float(height) / img.get_height()))
	return _shrink(img, Vector2i(width, height))


func _save(img: Image, file: String) -> void:
	var path := ProjectSettings.globalize_path(OUT + file)
	if img.save_png(path) != OK:
		push_error("Could not write " + path)
	print("%s %dx%d" % [file, img.get_width(), img.get_height()])
