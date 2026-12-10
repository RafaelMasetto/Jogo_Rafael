extends SceneTree
## Cuts the painted pictures of the places you enter (step 14b, Gemini, 16:9; see
## art_source/gemini/places_prompts.md) into the wide strips the windows show.
##
## Usage (from the project folder; paths absolute or res://):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_place.gd -- [--size=1080x360] INPUT[@CENTER] OUTPUT.jpg [INPUT[@CENTER] OUTPUT.jpg ...]
##
## Each picture is cropped to the widest strip of the --size's shape (3:1 by default) and shrunk to --size
## (Lanczos, so it stays painted: like the skill icons, it is not snapped to the palette). The strip sits at
## the middle of the picture, or with its middle at CENTER (0 the top, 1 the bottom: "town_north.jpeg@0.6"
## keeps more of the lower half). Saved as JPEG (quality 90), or PNG if the output ends in .png.

func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var size := Vector2i(1080, 360)
	while not args.is_empty() and String(args[0]).begins_with("--"):
		var arg := String(args.pop_front())
		if arg.begins_with("--size="):
			var wh := arg.get_slice("=", 1).split("x")
			size = Vector2i(int(wh[0]), int(wh[1]))
	if args.size() < 2 or args.size() % 2 != 0:
		print("Usage: ... --script res://tools/cut_place.gd -- [--size=WxH] INPUT[@CENTER] OUTPUT.jpg [...]")
		quit(1)
		return
	for i in range(0, args.size(), 2):
		var source := String(args[i])
		var center := 0.5
		if source.contains("@"):
			center = float(source.get_slice("@", 1))
			source = source.get_slice("@", 0)
		var img := Image.load_from_file(source)
		if img == null:
			print("Could not open ", source)
			quit(1)
			return
		img.convert(Image.FORMAT_RGB8)
		var strip := strip_rect(Vector2i(img.get_width(), img.get_height()), size, center)
		img = img.get_region(strip)
		img.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		var out := String(args[i + 1])
		var err := img.save_png(out) if out.ends_with(".png") else img.save_jpg(out, 0.9)
		if err != OK:
			print("Could not write ", out)
			quit(1)
			return
		print("%s -> %s (strip %s, middle at %.2f)" % [source.get_file(), out.get_file(), strip, center])
	quit()


## The widest rectangle of the shape of "shape" inside a picture of "full" size, its middle at "center"
## of the height (or of the width, for a picture narrower than the shape), kept inside the picture.
static func strip_rect(full: Vector2i, shape: Vector2i, center: float) -> Rect2i:
	var aspect := float(shape.x) / float(shape.y)
	if float(full.x) / float(full.y) >= aspect:
		var w := int(round(full.y * aspect))
		var x := clampi(int(round(full.x * center - w / 2.0)), 0, full.x - w)
		return Rect2i(x, 0, w, full.y)
	var h := int(round(full.x / aspect))
	var y := clampi(int(round(full.y * center - h / 2.0)), 0, full.y - h)
	return Rect2i(0, y, full.x, h)
