extends SceneTree
## Bakes the beasts' animations into the game: PixelLab animates each look whole (beasts wear nothing, so there
## are no layers to fit, unlike tools/import_animations.gd), and this writes
##   assets/units/beasts/anim/<look>/<animation>.png  its frames side by side, all of one size
##   assets/units/beasts/anim/<look>/anims.json       per animation: its frame count and seconds per frame
## PixelArt.unit_animations() gives them to the battle. Every animation of a look shares one crop, its bottom
## centre under the standing figure's (assets/units/beasts/<look>.png), so the beast does not jump when one
## animation follows another.
##
## Source: art_source/pixellab/anims_beasts/<look>/<animation>/frame_NNN.png, facing right (the "east" view), on a
## canvas that may be wider than the still rotation's, which sits in its middle. An animation that is missing is
## left out: the battle hops or shakes the figure there, as it does a still one.
## Run after tools/import_beasts.gd, then import the new pictures:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_beast_animations.gd
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

const Beasts := preload("res://tools/import_beasts.gd")
const STILLS := "res://art_source/pixellab/beasts/"
const SOURCE := "res://art_source/pixellab/anims_beasts/"
const OUT := "res://assets/units/beasts/anim/"
## The animations the game plays, with their seconds per frame.
const ANIMS := {"idle": 0.16, "walk": 0.06, "hit": 0.06, "attack": 0.07, "death": 0.1}
## Step 37: every other folder of a look is the clip of one of its own actions (the action's "motion"; cut by
## tools/cut_beast_actions.gd), at this many seconds per frame. Each has a crop of its own, so a thrown web or a leap
## does not widen the others: the battle stands every clip on the bottom centre.
const ACTION_TIME := 0.05
## Step 43f: a clip whose last frames are held, in a loop, for as long as the stance lasts (the badger dug in): how many of them.
const HOLDS := {"go_to_ground": 4}
## The looks that hang in the air: their pictures keep the clear rows under them, down to the canvas's edge, and their death falls through those onto the ground.
const FLYING := ["hunting_eagle"]


func _init() -> void:
	var done := 0
	for look in Beasts.LOOKS:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(SOURCE + look)) and _import_look(look):
			done += 1
	print("%d beasts with animations" % done)
	quit(0)


func _import_look(look: String) -> bool:
	var source: String = Beasts.LOOKS[look]
	var still := _load(STILLS + (source if source.ends_with(".png") else source + "/x/Idle/rotations/east.png"))
	if still == null:
		push_error("%s: no still rotation" % look)
		return false
	var animations := {}
	var canvas := Vector2i.ZERO
	for anim in ANIMS:
		var frames := _frames(SOURCE + look + "/" + anim)
		if frames.is_empty():
			continue
		if canvas == Vector2i.ZERO:
			canvas = frames[0].get_size()
		for f in frames:
			if f.get_size() != canvas:
				push_error("%s %s: a frame is %s, the others %s" % [look, anim, f.get_size(), canvas])
				return false
		animations[anim] = frames
	if animations.is_empty():
		return false
	# Where the standing figure is on the animations' canvas.
	var stand := still.get_used_rect()
	stand.position += (canvas - still.get_size()) / 2
	var ground := canvas.y if FLYING.has(look) else stand.end.y
	var used := stand
	for anim in animations:
		for f in animations[anim]:
			used = used.merge(f.get_used_rect())
	# As wide to the left as to the right of the standing figure's middle, and down to
	# its feet: what a leap or a recoil draws below them is cut, so the figure never floats above the ground.
	var middle := stand.position.x * 2 + stand.size.x
	var width := maxi(middle - used.position.x * 2, used.end.x * 2 - middle)
	var crop := Rect2i((middle - width) / 2, used.position.y, width, ground - used.position.y)
	var out_dir := ProjectSettings.globalize_path(OUT + look)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var manifest := {}
	for anim in animations:
		var frames: Array = animations[anim]
		_strip(frames, crop, canvas).save_png(out_dir.path_join(anim + ".png"))
		# A 12-frame clip (the gold ant on) plays at half the time a frame: as long as six, only smoother.
		var time: float = ANIMS[anim] / 2.0 if frames.size() >= 12 else ANIMS[anim]
		manifest[anim] = {"frames": frames.size(), "time": time}
		print("%s %s: %d frames of %dx%d" % [look, anim, frames.size(), crop.size.x, crop.size.y])
	for clip in DirAccess.get_directories_at(ProjectSettings.globalize_path(SOURCE + look)):
		if ANIMS.has(clip):
			continue
		var frames := _frames(SOURCE + look + "/" + clip)
		if frames.is_empty():
			continue
		var reach := stand
		for f in frames:
			if f.get_size() != canvas:
				push_error("%s %s: a frame is %s, the others %s" % [look, clip, f.get_size(), canvas])
				return false
			reach = reach.merge(f.get_used_rect())
		var wide := maxi(middle - reach.position.x * 2, reach.end.x * 2 - middle)
		var own := Rect2i((middle - wide) / 2, reach.position.y, wide, ground - reach.position.y)
		_strip(frames, own, canvas).save_png(out_dir.path_join(clip + ".png"))
		manifest[clip] = {"frames": frames.size(), "time": ACTION_TIME}
		if HOLDS.has(clip) and frames.size() >= 12:
			manifest[clip]["hold"] = HOLDS[clip]
		print("%s %s: %d frames of %dx%d" % [look, clip, frames.size(), own.size.x, own.size.y])
	var file := FileAccess.open(out_dir.path_join("anims.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t", false) + "\n")
	return true


## The frames side by side, each cropped alike.
func _strip(frames: Array, crop: Rect2i, canvas: Vector2i) -> Image:
	var strip := Image.create(crop.size.x * frames.size(), crop.size.y, false, Image.FORMAT_RGBA8)
	# blit_rect clips a source rect that leaves the picture, and would shift it: place it by hand.
	var inside := crop.intersection(Rect2i(Vector2i.ZERO, canvas))
	for i in frames.size():
		strip.blit_rect(frames[i], inside, Vector2i(crop.size.x * i, 0) + inside.position - crop.position)
	return strip


func _frames(dir: String) -> Array:
	var frames: Array = []
	while true:
		var f := _load(dir.path_join("frame_%03d.png" % frames.size()))
		if f == null:
			break
		frames.append(f)
	return frames


func _load(path: String) -> Image:
	path = ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
