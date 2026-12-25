extends Node
## The world map's land as the game draws it (step 41b, LandPainter), saved whole: to look at a change of the drawing without playing.
## Needs a window (not --headless). Prints how long each part took.
##
##   Godot --path . res://tools/land_shot.tscn -- OUT.png [--preset=medium] [--seed=7] [--snow=0.6] [--crop=X,Y,W,H] [--zoom=2]
## --crop is in tiles.


func _ready() -> void:
	var out := "user://land.png"
	var preset := "medium"
	var world_seed := 7
	var snow := 0.0
	var crop := Rect2i()
	var zoom := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--preset="):
			preset = a.get_slice("=", 1)
		elif a.begins_with("--seed="):
			world_seed = int(a.get_slice("=", 1))
		elif a.begins_with("--snow="):
			snow = float(a.get_slice("=", 1))
		elif a.begins_with("--zoom="):
			zoom = int(a.get_slice("=", 1))
		elif a.begins_with("--crop="):
			var n := a.get_slice("=", 1).split_floats(",")
			crop = Rect2i(int(n[0] * 32), int(n[1] * 32), int(n[2] * 32), int(n[3] * 32))
		elif not a.begins_with("--"):
			out = a
	var settings := WorldSettings.from_preset(preset)
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	var world := WorldState.new()
	world.generate(rng, settings)
	world.snow_cover = snow
	if snow > 0.0:
		world.season = Seasons.Season.WINTER
	var t0 := Time.get_ticks_msec()
	var plan := LandPainter.plan(world)
	var t1 := Time.get_ticks_msec()
	var bogs: Array = []
	for i in world.terrain.size():
		if world.terrain[i] == WorldState.Terrain.SWAMP:
			bogs.append(Vector2i(i % world.width, i / world.width))
	print("%d tiles of swamp, some at " % bogs.size(), bogs.slice(0, 200, 40))
	print("bridges ", world.bridges.keys().slice(0, 3), " fords ", world.fords.keys().slice(0, 3), " lairs ", world.lairs.slice(0, 3).map(func(l): return l.cell))
	LandPainter.paint(world, self, func(picture: Texture2D):
		if picture is ViewportTexture:
			return  # not finished
		var t2 := Time.get_ticks_msec()
		print("%s, seed %d: %d pieces laid out in %d ms, painted in %d ms" % [preset, world_seed, plan.feet.size(), t1 - t0, t2 - t1])
		var image := picture.get_image()
		image.clear_mipmaps()
		for t in world.towns:  # where the settlements stand
			var icon := WorldMap.settlement_picture(world, t).get_image()
			icon.convert(image.get_format())
			image.blend_rect(icon, Rect2i(Vector2i.ZERO, icon.get_size()), Vector2i(world.cell_center(t.cell)) - icon.get_size() / 2 - Vector2i(0, 4))
		if crop.has_area():
			image = image.get_region(crop)
		if zoom > 1:
			image.resize(image.get_width() * zoom, image.get_height() * zoom, Image.INTERPOLATE_NEAREST)
		image.save_png(out)
		get_tree().quit())
