extends SceneTree
## Step 25: turns a Gemini actions sheet saved by hand (Gemini's big JPEG, 2688 by 1512, or a WebP or PNG of any size)
## into the PNG that tools/import_figure_actions.gd reads: 1344 by 756 (the size of the sheets painted so far), shrunk
## smoothly so that the JPEG's noise averages out, and its near-white background made pure white again.
##
## Usage (from the project folder; SOURCE may be any path, OUT a res:// or absolute path ending in .png):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sheet_to_png.gd -- SOURCE OUT [SOURCE OUT ...]

const SIZE := Vector2i(1344, 756)
## How close to white a pixel must be to become pure white (JPEG leaves faint grey specks on the background).
const WHITE := 0.94


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() < 2 or args.size() % 2 != 0:
		push_error("give pairs: SOURCE OUT")
		quit(1)
		return
	for i in range(0, args.size(), 2):
		var src: String = args[i]
		var out: String = ProjectSettings.globalize_path(args[i + 1]) if str(args[i + 1]).begins_with("res://") else args[i + 1]
		var img := Image.load_from_file(ProjectSettings.globalize_path(src) if src.begins_with("res://") else src)
		if img == null or img.is_empty():
			push_error("%s: cannot load" % src)
			continue
		img.convert(Image.FORMAT_RGBA8)
		var was := img.get_size()
		if was != SIZE:
			img.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.r >= WHITE and c.g >= WHITE and c.b >= WHITE:
					img.set_pixel(x, y, Color.WHITE)
				elif c.a < 1.0:
					img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
		DirAccess.make_dir_recursive_absolute(out.get_base_dir())
		img.save_png(out)
		print("%s (%dx%d) -> %s" % [src, was.x, was.y, out])
	quit()
