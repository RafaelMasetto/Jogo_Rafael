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
##
## The 12-frame clips (the owner, 2026-12-20; the gold ant first): SHEET is two sheets joined by a comma, A,B, each 6
## columns by 4 rows, two clips of twelve read like a book. A: rows 1-2 the idle, rows 3-4 the walk; B: rows 1-2 the
## bite, rows 3-4 the death. The hit is the death's first frames and back (as the 6x5 hit is its flinches).
## tools/import_beast_animations.gd plays a 12-frame clip at half the time a frame, so it lasts as long as six.

const COLS := 6
const ROWS := 5
const ROWS_12 := 4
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
	var look := String(args[1])
	var folder := String(args[2])
	var height := int(args[3]) if args.size() > 3 else 60
	if args.size() > 4:
		white_floor = float(args[4])
	var paths := String(args[0]).split(",")
	var cell := Vector2i.ZERO
	var frames := {}
	var first: Image
	if paths.size() == 2:
		var a := _cut(paths[0], ROWS_12)
		# Gemini saves a sheet at either of two sizes: sheet B is scaled to sheet A's, so their frames match.
		var b := _cut(paths[1], ROWS_12, a.get("size", Vector2i.ZERO))
		if a.is_empty() or b.is_empty():
			quit(1)
			return
		if a["cell"] != b["cell"]:
			push_error("sheets A and B are not the same size: cells %s and %s" % [a["cell"], b["cell"]])
			quit(1)
			return
		cell = a["cell"]
		var ca: Array = a["cells"]
		var cb: Array = b["cells"]
		var death: Array = cb[2] + cb[3]
		# The hit: the blow lands (the death's first frames, the reel back), then the same way back to the stance.
		frames = {
			"idle": ca[0] + ca[1],
			"walk": ca[2] + ca[3],
			"hit": [ca[0][0], death[0], death[1], death[2], death[2], death[2], death[1], death[1], death[0], death[0], ca[0][0], ca[0][0]],
			"attack": cb[0] + cb[1],
			"death": death,
		}
		first = ca[0][0]
	else:
		var s := _cut(paths[0], ROWS)
		if s.is_empty():
			quit(1)
			return
		cell = s["cell"]
		var cells: Array = s["cells"]
		frames = {
			"idle": cells[0],
			"walk": cells[2],
			"hit": [cells[0][0], cells[4][0], cells[4][1], cells[4][1], cells[4][0], cells[0][0]],
			"attack": cells[3],
			"death": (cells[4] as Array).slice(2, 6),
		}
		first = cells[0][0]
	# One scale for every frame: the first idle frame stands `height` pixels tall.
	var scale := float(height) / first.get_used_rect().size.y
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
	var still := _place(first, scale, cell)
	still.save_png(still_dir.path_join("east.png"))
	print("%s: still %s on a %s canvas (scale %.3f)" % [look, still.get_used_rect().size, CANVAS, scale])
	quit()


## A sheet cut into its cells (6 columns, `rows` rows), each with its white made clear: {"cell": a cell's size,
## "cells": the rows of frames}, or {} when the sheet cannot be read.
func _cut(path: String, rows: int, size: Vector2i = Vector2i.ZERO) -> Dictionary:
	var sheet := Image.load_from_file(path)
	if sheet == null:
		push_error("cannot read " + path)
		return {}
	sheet.convert(Image.FORMAT_RGBA8)
	if size != Vector2i.ZERO and sheet.get_size() != size:
		sheet.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	var cell := Vector2i(sheet.get_width() / COLS, sheet.get_height() / rows)
	var cells := []
	for r in rows:
		var row := []
		for c in COLS:
			row.append(_clear_white(sheet.get_region(Rect2i(c * cell.x, r * cell.y, cell.x, cell.y))))
		cells.append(row)
	return {"cell": cell, "cells": cells, "size": sheet.get_size()}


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
