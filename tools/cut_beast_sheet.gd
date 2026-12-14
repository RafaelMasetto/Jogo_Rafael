extends SceneTree
## Cuts a beast's animation sheet painted in Gemini (step 23d, the dire wolf; see
## art_source/gemini/beast_sprites_prompts.md) into the frames tools/import_beast_animations.gd bakes:
##   art_source/pixellab/beasts/<folder>/east.png          the standing figure (the idle's first frame)
##   art_source/pixellab/anims_beasts/<look>/<anim>/frame_NNN.png
## The sheet is 6 columns by 5 rows on white, the beast facing right: row 1 idle, row 2 a walk, row 3 a gallop,
## row 4 a bite, row 5 two flinches then a death. The game plays idle (row 1), walk (the gallop: a beast crosses a tile
## in a blink), hit (the still, the two flinches and back), attack (the bite, row 4) and death (row 5's last four). The white around each frame is taken out by a flood
## from the cell's edges (so a pale beast keeps its fur), each frame is shrunk to the board's size and set on one
## canvas with its feet on the canvas's ground line, where it stood in its cell left to right.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_beast_sheet.gd -- SHEET LOOK FOLDER [HEIGHT] [WHITE]
## HEIGHT: the standing figure's height in pixels on the board (default 60). WHITE (default 0.88): how light the sheet's
## white is; a white beast (the snow wolf) takes a stricter one, 0.97, so its fur is not taken for the white. Then run tools/import_beasts.gd and
## tools/import_beast_animations.gd.

const COLS := 6
const ROWS := 5
const CANVAS := Vector2i(96, 80)
## An enclosed patch of white at least this big (in the sheet's pixels) is background, not a highlight.
const MIN_PATCH := 20
## How light a pixel must be to count as the sheet's white (a white beast needs it stricter: the 5th argument).
var white_floor := 0.88


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() < 3:
		print("Usage: ... --script res://tools/cut_beast_sheet.gd -- SHEET LOOK FOLDER [HEIGHT]")
		quit(1)
		return
	var sheet := Image.load_from_file(String(args[0]))
	sheet.convert(Image.FORMAT_RGBA8)
	var look := String(args[1])
	var folder := String(args[2])
	var height := int(args[3]) if args.size() > 3 else 60
	if args.size() > 4:
		white_floor = float(args[4])
	var cell := Vector2i(sheet.get_width() / COLS, sheet.get_height() / ROWS)
	var cells := []
	for r in ROWS:
		var row := []
		for c in COLS:
			row.append(_clear_white(sheet.get_region(Rect2i(c * cell.x, r * cell.y, cell.x, cell.y))))
		cells.append(row)
	# One scale for every frame: the first idle frame stands `height` pixels tall.
	var first: Image = cells[0][0]
	var scale := float(height) / first.get_used_rect().size.y
	var frames := {
		"idle": cells[0],
		"walk": cells[2],
		"hit": [cells[0][0], cells[4][0], cells[4][1], cells[4][1], cells[4][0], cells[0][0]],
		"attack": cells[3],
		"death": (cells[4] as Array).slice(2, 6),
	}
	var anims_dir := ProjectSettings.globalize_path("res://art_source/pixellab/anims_beasts/" + look)
	for anim in frames:
		var dir := anims_dir.path_join(anim)
		DirAccess.make_dir_recursive_absolute(dir)
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		var list: Array = frames[anim]
		for i in list.size():
			_place(list[i], scale, cell).save_png(dir.path_join("frame_%03d.png" % i))
		print("%s %s: %d frames" % [look, anim, list.size()])
	var still_dir := ProjectSettings.globalize_path("res://art_source/pixellab/beasts/" + folder)
	DirAccess.make_dir_recursive_absolute(still_dir)
	var still := _place(cells[0][0], scale, cell)
	still.save_png(still_dir.path_join("east.png"))
	print("%s: still %s on a %s canvas (scale %.3f)" % [look, still.get_used_rect().size, CANVAS, scale])
	quit()


## The white around the beast made clear: a flood from the cell's edges through near-white pixels only.
func _clear_white(img: Image) -> Image:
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
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x]:
			continue
		seen[p.y * w + p.x] = 1
		var c := img.get_pixel(p.x, p.y)
		if not _white(c):
			continue
		img.set_pixel(p.x, p.y, Color(0.1, 0.06, 0.04, 0.0))
		stack.append(p + Vector2i.RIGHT)
		stack.append(p + Vector2i.LEFT)
		stack.append(p + Vector2i.DOWN)
		stack.append(p + Vector2i.UP)
	# White the legs fence in (between them, under the belly): a patch of white too big to be a highlight.
	for y in h:
		for x in w:
			if seen[y * w + x] or not _white(img.get_pixel(x, y)):
				continue
			var patch: Array[Vector2i] = []
			var todo: Array[Vector2i] = [Vector2i(x, y)]
			while not todo.is_empty():
				var p: Vector2i = todo.pop_back()
				if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] or not _white(img.get_pixel(p.x, p.y)):
					continue
				seen[p.y * w + p.x] = 1
				patch.append(p)
				todo.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
			if patch.size() >= MIN_PATCH:
				for p in patch:
					img.set_pixel(p.x, p.y, Color(0.1, 0.06, 0.04, 0.0))
	return img


## The sheet's white (and the near-white of its edges), never a beast's cream fur.
func _white(c: Color) -> bool:
	return minf(c.r, minf(c.g, c.b)) >= white_floor and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) <= 0.08


## A frame shrunk by `scale` and set on the canvas: feet on its bottom row, across it where it stood in its cell.
func _place(frame: Image, scale: float, cell: Vector2i) -> Image:
	var used := frame.get_used_rect()
	var part := frame.get_region(used)
	part.resize(maxi(1, roundi(used.size.x * scale)), maxi(1, roundi(used.size.y * scale)), Image.INTERPOLATE_CUBIC)
	for y in part.get_height():
		for x in part.get_width():
			var c := part.get_pixel(x, y)
			part.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a > 0.5 else Color(0, 0, 0, 0))
	var out := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	# Its middle where its middle was in the cell, the cell's middle at the canvas's.
	var mid := (used.position.x + used.size.x / 2.0 - cell.x / 2.0) * scale + CANVAS.x / 2.0
	var at := Vector2i(roundi(mid - part.get_width() / 2.0), CANVAS.y - part.get_height())
	out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), at)
	return out
