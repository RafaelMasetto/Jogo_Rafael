extends SceneTree
## Step 25: a picture of the people's Gemini attack clips as the battle draws them (Paperdoll.animations), to look at
## before keeping a set: one row per kit, its attack frames side by side, enlarged, on a light grey ground.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/figure_clips_sheet.gd -- OUT.png RACE:SEX:WEAPON[:LEFT[:CLIP]] ...
## e.g. dwarf:male:greatsword dwarf:male:spear:buckler human:female:war_axe; RACE:SEX:* for every weapon art once;
## CLIP is "attack" unless given: an action's own (elf:female:war_axe::roundhouse) or "guard"; chest=chainmail head=helmet (legs=, feet=) dress them all otherwise than in the gambeson, bareheaded

const SCALE := 3
const GAP := 4


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() < 2:
		push_error("give OUT.png and at least one RACE:SEX:WEAPON[:LEFT]")
		quit(1)
		return
	var rows: Array = []
	var width := 0
	var height := 0
	var specs: Array = []
	var worn := {"chest": "gambeson", "legs": "wool_trousers", "feet": "leather_boots", "head": ""}
	for spec in args.slice(1):
		if "=" in str(spec):
			worn[str(spec).get_slice("=", 0)] = str(spec).get_slice("=", 1)
			continue
		var q := str(spec).split(":")
		if q.size() > 2 and q[2] == "*":  # every weapon art once (the first weapon drawn with it), no shield
			var seen := {}
			for id in GameData.WEAPONS:
				var art := str(GameData.WEAPONS[id].get("art", ""))
				if art != "" and not seen.has(art) and str(GameData.WEAPONS[id].get("family", "")) != "natural":
					seen[art] = true
					specs.append("%s:%s:%s" % [q[0], q[1], id])
		else:
			specs.append(spec)
	for spec in specs:
		var p := str(spec).split(":")
		var c := Combatant.create("swordsman", RandomNumberGenerator.new(), false, p[0])
		c.sex = p[1]
		c.hair_look = 0
		for slot in worn:
			c.set_gear(slot, worn[slot])
		c.set_gear("right_hand", p[2])
		c.set_gear("left_hand", p[3] if p.size() > 3 else "")
		var anims := Paperdoll.animations(c)
		var clip := p[4] if p.size() > 4 else "attack"
		if not anims.has(clip):
			push_error("%s: no %s clip" % [spec, clip])
			continue
		var tex: Texture2D = anims[clip]["texture"]
		var img := tex.get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(img.get_width() * SCALE, img.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
		print("%s: %d frames" % [spec, int(anims[clip]["frames"])])
		rows.append(img)
		width = maxi(width, img.get_width())
		height += img.get_height() + GAP
	var out := Image.create(maxi(1, width), maxi(1, height), false, Image.FORMAT_RGBA8)
	out.fill(Color(0.86, 0.86, 0.84))
	var y := 0
	for img in rows:
		out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(0, y))
		y += img.get_height() + GAP
	var path: String = args[0]
	out.save_png(ProjectSettings.globalize_path(path) if path.begins_with("res://") else path)
	print("saved %s" % path)
	quit()
