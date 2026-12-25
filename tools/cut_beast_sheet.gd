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
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_beast_sheet.gd -- SHEET LOOK FOLDER [HEIGHT] [WHITE] [skip=N,N] [grid=L,T,W,H] [air=N]
## HEIGHT: the standing figure's height in pixels on the board (default 60). WHITE (default 0.88): how light the sheet's
## white is; a white beast (the snow wolf) takes a stricter one, 0.97, so its fur is not taken for the white. Then run tools/import_beasts.gd and
## tools/import_beast_animations.gd.
##
## The 12-frame clips (the owner, 2026-12-20; the gold ant first): SHEET is two sheets joined by a comma, A,B, each 6
## columns by 4 rows, two clips of twelve read like a book. A: rows 1-2 the idle, rows 3-4 the walk; B: rows 1-2 the
## bite, rows 3-4 the death. The hit is the death's first frames and back (as the 6x5 hit is its flinches).
## A third sheet, A,B,D (the war dog, 2026-12-24): a death painted again by itself, 6 columns by 2 rows, in the place of B's; the hit stays
## B's. "skip=7,8" after WHITE leaves out frames of the death (counted from 1), the last one held in their place, so it is twelve still
## (of sheet B's own death too, when there is no third sheet: the sheepdog's twelfth, where it curls up again).
## "grid=65,34,1219,688": where the grid lies in the sheet, in its pixels, when Gemini drew the animals closer together than the picture's sixths
## and quarters (the elkhound, the wolfhound: their noses were cut off into the next frame). The same for both sheets.
## "air=5" (the hunting eagle): it hangs so many pixels of the board above the ground. Its frames are not set on their lowest pixel, which is a wingtip as often as a
## talon and would make the body jump, but left as high as they are painted in their row, counted from the row's frame with the wings up (a clip's first and last); the
## death's second row from its last frame, which lies on the ground. A 12-frame look only; its name goes into FLYING in tools/import_beast_animations.gd.
## tools/import_beast_animations.gd plays a 12-frame clip at half the time a frame, so it lasts as long as six.

const SheetWhite := preload("res://tools/sheet_white.gd")
const COLS := 6
const ROWS := 5
const ROWS_12 := 4
const CANVAS := Vector2i(96, 80)
## An enclosed patch of white at least this big (in the sheet's pixels) is background, not a highlight.
const MIN_PATCH := 20
## How light a pixel must be to count as the sheet's white (a white beast needs it stricter: the 5th argument).
var white_floor := 0.88
## The 12-frame sheets (painted 2026-12-20 on) get their pale fringe cleared after the shrink (SheetWhite.clear_fringe);
## the older 30-frame looks are cut as they were (the snow wolf's white fur would read as fringe).
var fringe := false
## The part of a sheet its grid fills (grid=); empty: all of it.
var grid := Rect2i()
## How far above the ground it hangs (air=), and how far each of its frames does, on the board: a frame -> rows, not rounded.
var air := 0
var _lifts := {}


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var skip: Array = []
	for arg in args.duplicate():
		if String(arg).begins_with("skip="):
			skip = String(arg).trim_prefix("skip=").split(",")
			args.erase(arg)
		elif String(arg).begins_with("grid="):
			var g := String(arg).trim_prefix("grid=").split(",")
			grid = Rect2i(int(g[0]), int(g[1]), int(g[2]), int(g[3]))
			args.erase(arg)
		elif String(arg).begins_with("air="):
			air = int(String(arg).trim_prefix("air="))
			args.erase(arg)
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
	fringe = paths.size() >= 2
	var death_size := 1.0  # how much larger the third sheet draws the animal
	var cell := Vector2i.ZERO
	var frames := {}
	var first: Image
	if paths.size() >= 2:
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
		if paths.size() == 3:
			var d := _cut(paths[2], 2, a.get("size", Vector2i.ZERO))
			if d.is_empty():
				quit(1)
				return
			var again: Array = d["cells"][0] + d["cells"][1]
			death_size = float((again[0] as Image).get_used_rect().size.y) / first.get_used_rect().size.y
			frames["death"] = again
		if not skip.is_empty():
			var all: Array = frames["death"]
			var kept := range(all.size()).filter(func(i): return not skip.has(str(i + 1))).map(func(i): return all[i])
			while kept.size() < all.size():
				kept.append(kept[-1])
			frames["death"] = kept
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
	if air > 0:
		for anim in ["idle", "walk", "attack", "death"]:
			var clip: Array = frames[anim]
			for i in clip.size():
				var stands: Image = clip[0 if i < COLS else clip.size() - 1]
				var lift := (stands.get_used_rect().end.y - (clip[i] as Image).get_used_rect().end.y) * scale + (air if anim != "death" or i < COLS else 0)
				if anim == "death" and i > 3:
					lift = minf(lift, _lifts[clip[i - 1]])  # it falls, and never rises again between the sheet's two rows
				_lifts[clip[i]] = maxf(0.0, lift)
	var anims_dir := ProjectSettings.globalize_path("res://art_source/pixellab/anims_beasts/" + look)
	for anim in frames:
		var dir := anims_dir.path_join(anim)
		DirAccess.make_dir_recursive_absolute(dir)
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		var list: Array = frames[anim]
		for i in list.size():
			_place(list[i], scale / (death_size if anim == "death" else 1.0), cell).save_png(dir.path_join("frame_%03d.png" % i))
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
	var whole := sheet.get_size()
	if grid.has_area():
		sheet = sheet.get_region(grid)
	var cell := Vector2i(sheet.get_width() / COLS, sheet.get_height() / rows)
	var cells := []
	for r in rows:
		var row := []
		for c in COLS:
			row.append(SheetWhite.clear(sheet.get_region(Rect2i(c * cell.x, r * cell.y, cell.x, cell.y)), white_floor, MIN_PATCH))
		cells.append(row)
	return {"cell": cell, "cells": cells, "size": whole}


## A frame shrunk by `scale` and set on the canvas: feet on its bottom row, across it where it stood in its cell.
func _place(frame: Image, scale: float, cell: Vector2i) -> Image:
	var used := frame.get_used_rect()
	var part := SheetWhite.shrink(frame, scale)
	if fringe:
		SheetWhite.clear_fringe(part)
	var out := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	# Its middle where its middle was in the cell, the cell's middle at the canvas's.
	var mid := (used.position.x + used.size.x / 2.0 - cell.x / 2.0) * scale + CANVAS.x / 2.0
	var at := Vector2i(roundi(mid - part.get_width() / 2.0), CANVAS.y - part.get_height())
	if _lifts.has(frame):  # (its top is where it was painted, in one rounding: two made the body tremble by a pixel)
		at.y = mini(at.y, roundi(CANVAS.y - _lifts[frame] - used.size.y * scale))
	out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), at)
	return out
