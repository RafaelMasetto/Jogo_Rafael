extends SceneTree
## Checking sheet for the paper-doll figures (scripts/art/paperdoll.gd): one row per set, drawn the
## way the game draws them, so the hands, weapons, shields and stand-in armour can be looked over.
## Columns: the bare body with its hands marked (red: weapon hand, blue: shield and bow hand), then
## the figure in several outfits (see OUTFITS), then its breathing frame.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/paperdoll_sheet.gd -- --out=C:/somewhere/sheet.png [--scale=4] [--sets=human_male,orc_female]
## --weapons=a,b,... draws those weapons instead, one an outfit (a two-handed one with no shield).
##
## With --missing (no picture needed) it lists the gear that has no art of its own yet, by item and set,
## with what each borrows: the shopping list for the next PixelLab credits.
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/paperdoll_sheet.gd -- --missing

## [weapon, body, head, shield, hair look, legs, feet] ("basic" = the people's own pair, "" = bare)
const OUTFITS := [
	["sword", "chainmail", "helmet", "wooden_shield", 0, "mail_chausses", "hobnailed_boots"],
	["spear", "leather_armor", "hood", "", 1, "leather_leggings", "basic"],
	["bow", "gambeson", "hood", "", 2, "basic", "basic"],
	["greatsword", "plate_armor", "closed_helmet", "", 3, "mail_chausses", "hobnailed_boots"],
	["axe", "", "", "reinforced_shield", 4, "basic", ""],
	["dagger", "gambeson", "", "", 5, "", ""],
	["crossbow", "leather_armor", "helmet", "", 6, "leather_leggings", "hobnailed_boots"],
	["flail", "chainmail", "", "wooden_shield", 7, "basic", "basic"],
	["woodcutter_axe", "gambeson", "hood", "", 0, "basic", "basic"],  # step 17c
	["axe", "chainmail", "closed_helmet", "buckler", 1, "basic", "basic"],  # step 17c
]


func _init() -> void:
	var out := ""
	var scale := 4
	var only: Array = []
	var weapons: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--scale="):
			scale = int(a.get_slice("=", 1))
		elif a.begins_with("--sets="):
			only = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--weapons="):
			weapons = Array(a.get_slice("=", 1).split(","))
		elif a == "--missing":
			_print_missing()
			quit(0)
			return
	if out == "":
		print("usage: ... -- --out=FILE.png [--scale=4] [--sets=a,b]")
		quit(1)
		return
	var rows: Array = []
	var cell := Vector2i.ZERO
	var sets: Dictionary = Paperdoll._sets()
	var names := sets.keys()
	names.sort()
	for set_id in names:
		if not only.is_empty() and not only.has(set_id):
			continue
		var row: Array = [_hands_image(set_id, sets[set_id])]
		var outfits := OUTFITS
		if not weapons.is_empty():
			outfits = []
			for i in weapons.size():
				var o: Array = OUTFITS[i % OUTFITS.size()].duplicate()
				o[0] = weapons[i]
				if GameData.WEAPONS[weapons[i]].get("two_handed", false):
					o[3] = ""
				outfits.append(o)
		for outfit in outfits:
			var c := _person(set_id, outfit)
			if Paperdoll.set_for(c) != set_id:
				continue
			row.append(Paperdoll.texture(c).get_image())
		var strip := Paperdoll.idle_strip(_person(set_id, OUTFITS[0])).get_image()
		var w := strip.get_width() / Paperdoll.BREATH.size()
		row.append(strip.get_region(Rect2i(w * Paperdoll.BREATH.find(1), 0, w, strip.get_height())))
		for img in row:
			cell = Vector2i(maxi(cell.x, img.get_width()), maxi(cell.y, img.get_height()))
		rows.append(row)
	var columns := 0
	for row in rows:
		columns = maxi(columns, row.size())
	var pad := 4
	var sheet := Image.create((cell.x + pad) * columns, (cell.y + pad) * rows.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color("2a2522"))
	for r in rows.size():
		for i in rows[r].size():
			var img: Image = rows[r][i]
			img.convert(Image.FORMAT_RGBA8)
			# Bottom-centred in its cell, as the battle places them.
			var at := Vector2i((cell.x + pad) * i + (cell.x - img.get_width()) / 2, (cell.y + pad) * r + cell.y - img.get_height())
			sheet.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), at)
	sheet.resize(sheet.get_width() * scale, sheet.get_height() * scale, Image.INTERPOLATE_NEAREST)
	sheet.save_png(out)
	print("%d sets, %dx%d px: %s" % [rows.size(), sheet.get_width(), sheet.get_height(), out])
	quit(0)


func _person(set_id: String, outfit: Array) -> Combatant:
	var c := Combatant.new()
	c.kit_id = "swordsman"
	c.race_id = set_id.get_slice("_", 0)
	c.sex = "female" if set_id.ends_with("_female") else "male"
	c.set_gear("right_hand", outfit[0])
	c.set_gear("chest", outfit[1])
	c.set_gear("head", outfit[2])
	c.set_gear("left_hand", outfit[3])
	c.hair_look = outfit[4]
	var pair := GameData.basic_pair(c.race_id)
	for i in 2:
		var slot: String = ["legs", "feet"][i]
		var id: String = outfit[5 + i]
		c.set_gear(slot, pair[slot] if id == "basic" else id)
	return c


## Prints the gear still drawn from stand-ins (Paperdoll.missing_layers and missing_other_art).
func _print_missing() -> void:
	var layers := Paperdoll.missing_layers()
	var set_count := Paperdoll._sets().size()
	print("Worn items with no art of their own (%d sets):" % set_count)
	for id in layers:
		var sets: Dictionary = layers[id]
		var borrowed := {}
		for set_id in sets:
			borrowed[sets[set_id]] = true
		var which := "every set" if sets.size() == set_count else ", ".join(sets.keys())
		print("  %s (%s): %s  <- %s" % [id, GameData.item_slot(id), which, " / ".join(borrowed.keys())])
	var other := Paperdoll.missing_other_art()
	print("Weapons with no art of their own:")
	for id in other["weapons"]:
		print("  %s  <- %s" % [id, other["weapons"][id]])
	print("Shields (drawn in code): %s" % ", ".join(other["shields"]))
	print("Accessories (icon drawn in code, not on the figure): %s" % ", ".join(other["accessories"]))


## The bare body with the hands Paperdoll uses: red = weapon hand, blue = shield and bow hand.
func _hands_image(set_id: String, info: Dictionary) -> Image:
	var bare: Image = Paperdoll._layer(set_id, "bare", "").duplicate()
	var hands: Array = Paperdoll._hands(set_id, info)
	for i in 2:
		var p: Vector2i = hands[i]
		var col := Color.RED if i == 0 else Color(0.3, 0.6, 1.0)
		for d in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if Rect2i(Vector2i.ZERO, bare.get_size()).has_point(q):
				bare.set_pixelv(q, col)
	var used := bare.get_used_rect()
	return bare.get_region(Rect2i(used.position.x, used.position.y, used.size.x, int(info["feet"]) + 1 - used.position.y))
