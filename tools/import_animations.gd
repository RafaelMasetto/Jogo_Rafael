extends SceneTree
## Bakes the paper-doll animations into the game (step 10c, "the free way"): PixelLab animates only a set's
## bare master; this fits every item layer of the set to each frame (tools/anim_fit.gd) and writes
##   assets/units/paperdoll/<set>/anim/<animation>/<layer>.png  a strip of the layer, one frame per canvas width
##                                                              ("bare.png" is PixelLab's frames themselves)
##   assets/units/paperdoll/<set>/anim/anims.json              per animation: its frame count, seconds per
##                                                              frame, and the hands on each frame
## Paperdoll stacks those strips as it stacks the still layers, and battle figures play them (BattleUnit).
##
## Source: art_source/pixellab/anims/<set>/<animation>/frame_NNN.png, each frame on the master's canvas, the
## master's rotation being the rest pose every item was drawn on (assets/units/paperdoll/<set>/bare.png).
## Run after tools/import_paperdoll.gd (which writes the layers this fits), then import the new pictures:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_animations.gd
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

const AnimFit := preload("res://tools/anim_fit.gd")
const SOURCE := "res://art_source/pixellab/anims/"
const OUT := "res://assets/units/paperdoll/"
## The animations the game plays, with their seconds per frame.
const ANIMS := {"idle": 0.22, "walk": 0.07, "hit": 0.06}
## Layers kept only on or next to the frame's body (see AnimFit.clip()): where the legs cross, a block drags
## bits of trousers and boots along.
const CLIPPED := ["bottoms", "shoes"]


func _init() -> void:
	var src := ProjectSettings.globalize_path(SOURCE)
	var sets := Array(DirAccess.get_directories_at(src))
	sets.sort()
	var done := 0
	for set_id in sets:
		if not Paperdoll._sets().has(set_id):
			push_warning("%s: no such paper-doll set" % set_id)
			continue
		if _import_set(str(set_id)):
			done += 1
	print("%d sets with animations" % done)
	quit(0)


func _import_set(set_id: String) -> bool:
	var set_dir := ProjectSettings.globalize_path(OUT + set_id)
	var rest := _load(set_dir.path_join("bare.png"))
	if rest == null:
		push_error("%s: no bare.png" % set_id)
		return false
	var fit = AnimFit.new(rest)
	var info: Dictionary = Paperdoll._sets()[set_id]
	var hands: Array = Paperdoll._hands(set_id, info)
	var layers: Array = []
	for file in DirAccess.get_files_at(set_dir):
		if file.ends_with(".png") and file != "bare.png":
			layers.append(file.get_basename())
	layers.sort()
	var manifest := {}
	for anim in ANIMS:
		var frames := _frames(ProjectSettings.globalize_path(SOURCE).path_join(set_id).path_join(anim))
		if frames.is_empty():
			continue
		if frames[0].get_size() != rest.get_size():
			push_error("%s %s: frames are %s, the master %s" % [set_id, anim, frames[0].get_size(), rest.get_size()])
			continue
		var out_dir := set_dir.path_join("anim").path_join(anim)
		DirAccess.make_dir_recursive_absolute(out_dir)
		var fields: Array = []
		var frame_hands: Array = []
		for f in frames:
			var fld: Array = fit.field(f)
			fields.append(fld)
			var near: Vector2i = fit.moved_point(f, fld, hands[0])
			var far: Vector2i = fit.moved_point(f, fld, hands[1])
			frame_hands.append([[near.x, near.y], [far.x, far.y]])
		_strip(frames).save_png(out_dir.path_join("bare.png"))
		for layer in layers:
			var src := _load(set_dir.path_join(layer + ".png"))
			var moved: Array = []
			for i in frames.size():
				var img: Image = fit.warp(src, fields[i])
				if CLIPPED.has(str(layer).get_slice("-", 0)):
					fit.clip(img, frames[i])
				moved.append(img)
			_strip(moved).save_png(out_dir.path_join(layer + ".png"))
		manifest[anim] = {"frames": frames.size(), "time": ANIMS[anim], "hands": frame_hands}
		print("%s %s: %d frames, %d layers" % [set_id, anim, frames.size(), layers.size()])
	if manifest.is_empty():
		return false
	var file := FileAccess.open(set_dir.path_join("anim/anims.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t", false) + "\n")
	return true


func _frames(dir: String) -> Array:
	var frames: Array = []
	while true:
		var f := _load(dir.path_join("frame_%03d.png" % frames.size()))
		if f == null:
			break
		frames.append(f)
	return frames


func _strip(frames: Array) -> Image:
	var size: Vector2i = frames[0].get_size()
	var strip := Image.create(size.x * frames.size(), size.y, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		strip.blit_rect(frames[i], Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
	return strip


func _load(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
