extends SceneTree
## Step 25d (2026-12-18): gives a one-clip bare sheet (6 by 2, a big weapon's one move) the room its blade needs. Gemini
## drew the figure two thirds of the cell tall even when asked for half, so a greatsword standing over her head or held
## level at full reach could never fit. This lays every frame, at the size it was painted, into a cell twice as wide and
## twice as tall: the picture doubles, the figure stays at the bottom of its cell, and the white above and beside it is
## the blade's. Each frame goes to the Left, Centre or Right of its new cell, away from where its blade points (a blade
## level to the left of the picture: the figure on the Right). The bake places every frame by its own legs, so moving a
## frame sideways in its cell changes nothing in the game; the layers are painted over this sheet's mannequin.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/make_tall_sheet.gd -- SOURCE OUT PLACES
## PLACES: twelve letters, L, C or R, one a frame, e.g.
##   -- art_source/gemini/figures/elf_female/12/greatsword_slash/actions_painted.jpeg art_source/gemini/figures/elf_female/12/greatsword_slash/actions_bare.png CCRRRRCLLLCC

const COLS := 6
const ROWS := 2


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() != 3 or (args[2] as String).length() != COLS * ROWS:
		push_error("give SOURCE OUT PLACES (twelve letters L, C or R)")
		quit(1)
		return
	var img := Image.load_from_file(_abs(args[0]))
	if img == null or img.is_empty():
		push_error("%s: cannot load" % args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	var out := spread(img, (args[2] as String).to_upper())
	if out == null:
		push_error("PLACES: only L, C or R")
		quit(1)
		return
	out.save_png(_abs(args[1]))
	print("%s: %dx%d, every frame in a cell twice as big" % [args[1], out.get_width(), out.get_height()])
	quit()


## The sheet twice as wide and as tall, each frame at the bottom of its doubled cell, to the side PLACES gives it.
static func spread(img: Image, places: String) -> Image:
	var cell := Vector2i(img.get_width() / COLS, img.get_height() / ROWS)
	var out := Image.create(cell.x * 2 * COLS, cell.y * 2 * ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color.WHITE)
	for k in COLS * ROWS:
		var side := "LCR".find(places[k])
		if side < 0:
			return null
		var from := Rect2i(Vector2i(k % COLS, k / COLS) * cell, cell)
		var to := Vector2i(k % COLS, k / COLS) * cell * 2 + Vector2i(side * cell.x / 2, cell.y)
		out.blit_rect(img, from, to)
	return out


func _abs(path: String) -> String:
	return ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
