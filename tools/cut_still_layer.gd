extends SceneTree
## The Gemini figures pilot (2026-12-20, art_source/gemini/gemini_figures_pilot_prompts.md): cuts a still paper-doll layer
## that Gemini painted over a set's still mannequin (tools/make_mannequin.gd on art_source/gemini/figures/refs/<set>_bare.png)
## back onto the set's canvas, and fits it to the set's idle, walk and hit as tools/import_animations.gd fits PixelLab's
## layers (without rewriting anims.json, which also holds the Gemini clips). Writes
##   assets/units/paperdoll/<set>/<layer>.png                 the layer, on the set's canvas
##   assets/units/paperdoll/<set>/anim/<idle|walk|hit>/<layer>.png   the layer fitted to each frame
##   <painted>_check.png                                      the bare body with the layer, six times, to look at
## The paper doll then draws the item with it in that set (Paperdoll.set_layers: a set's own "top-<id>" or "head-<look>").
##
## How it reads the picture: tools/still_layer.gd (shared with tools/gear_layers.gd, the sheets of several peoples).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_still_layer.gd -- PAINTED MANNEQUIN SET LAYER
## e.g. -- art_source/gemini/pilot/elf_female_top-chainmail.jpeg art_source/gemini/pilot/elf_female_still_mannequin.png elf_female top-chainmail
## Then let Godot import the new pictures (--import).

const StillLayer := preload("res://tools/still_layer.gd")


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() != 4:
		push_error("give PAINTED MANNEQUIN SET LAYER")
		quit(1)
		return
	var painted := StillLayer.load_image(_abs(args[0]))
	var mannequin := StillLayer.load_image(_abs(args[1]))
	var set_id := str(args[2])
	var layer_name := str(args[3])
	var bare := StillLayer.load_image(ProjectSettings.globalize_path(StillLayer.OUT + set_id).path_join("bare.png"))
	if painted == null or mannequin == null or bare == null:
		push_error("cannot load the painting, the mannequin or %s/bare.png" % set_id)
		quit(1)
		return
	# Where the mannequin's picture sits on the canvas: its figure is the bare body's, ZOOM times.
	var body := bare.get_used_rect()
	var drawn := _non_white(mannequin)
	if drawn.size != body.size * StillLayer.ZOOM:
		push_error("the mannequin's figure is %s, not %s times the bare body's %s" % [drawn.size, StillLayer.ZOOM, body.size])
		quit(1)
		return
	var origin := Vector2(body.position) - Vector2(drawn.position) / StillLayer.ZOOM  # the canvas point at the mannequin's (0, 0)
	var stretch := Vector2(painted.get_size()) / Vector2(mannequin.get_size())
	if StillLayer.cut(painted, set_id, layer_name, origin, stretch, _abs(args[0]).get_basename() + "_check.png") == 0:
		push_error("%s: nothing but white and green in the painting" % layer_name)
		quit(1)
		return
	quit(0)


func _non_white(img: Image) -> Rect2i:
	var lo := Vector2i(img.get_width(), img.get_height())
	var hi := Vector2i(-1, -1)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if minf(c.r, minf(c.g, c.b)) < 0.9 and c.a > 0.5:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)


func _abs(path: String) -> String:
	return path if path.is_absolute_path() else ProjectSettings.globalize_path("res://" + path)
