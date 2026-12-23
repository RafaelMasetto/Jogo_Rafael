extends SceneTree
## Copies the PixelLab paper-doll art (art_source/pixellab, gdignored) into the game:
## - each set's bare master and item layers (hair looks, clothing, armour), south-east view, into
##   assets/units/paperdoll/<set>/<slot>-<name>.png (the PixelLab hash is dropped from the name);
## - each weapon's south-east view, cropped to the weapon and shrunk to the figures' scale (tools/weapon_art.gd), into
##   assets/units/weapons/<name>.png;
## - assets/units/paperdoll/manifest.json, which the game reads to know what is there (an exported
##   game cannot list a res:// folder of pictures).
##
## Every layer of a set keeps the set's shared canvas, so they line up when stacked. The manifest says,
## per set: the canvas size, the body's centre column and feet row (from the bare master), the hair looks
## in order and the clothing layers by slot. Winged sets start their looks with "" (the plain head).
##
## Usage (from the project folder), then import the new pictures:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_paperdoll.gd
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
## The game draws them through PixelArt.unit_texture() (see PixelArt.PAPERDOLL_DIR).

const SOURCE := "res://art_source/pixellab/"
const OUT := "res://assets/units/paperdoll/"
const WEAPONS_OUT := "res://assets/units/weapons/"
const WeaponArt := preload("res://tools/weapon_art.gd")
const VIEW := "south-east"
## Sets whose first look is the plain head (no hair layer).
const PLAIN_HEAD_SETS := ["winged_male", "winged_female"]


func _init() -> void:
	var manifest := {"view": VIEW, "sets": {}, "weapons": {}}
	var bases := ProjectSettings.globalize_path(SOURCE + "bases/")
	var set_names := Array(DirAccess.get_directories_at(bases))
	set_names.sort()
	for set_name in set_names:
		var info := _import_set(bases.path_join(set_name).path_join("x"), str(set_name))
		if not info.is_empty():
			manifest["sets"][set_name] = info
	var weapons := ProjectSettings.globalize_path(SOURCE + "weapons/")
	var out_dir := ProjectSettings.globalize_path(WEAPONS_OUT)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var weapon_names := Array(DirAccess.get_directories_at(weapons))
	weapon_names.sort()
	for weapon in weapon_names:
		var img := _load(weapons.path_join(weapon).path_join("rotations/%s.png" % VIEW))
		if img == null:
			continue
		var used := img.get_used_rect()
		img = img.get_region(used)
		# At the figures' scale (2026-12-17), as tools/shrink_weapons.gd writes it; shields stay as made.
		if WeaponArt.LENGTHS.has(weapon):
			img = WeaponArt.fit(img, int(WeaponArt.LENGTHS[weapon]))
		img.save_png(out_dir.path_join(weapon + ".png"))
		manifest["weapons"][weapon] = [img.get_width(), img.get_height()]
		print("weapon %s: %dx%d" % [weapon, used.size.x, used.size.y])
	# The sets made elsewhere (the centaurs', tools/import_centaurs.gd) keep their entries.
	var before = JSON.parse_string(FileAccess.get_file_as_string(OUT + "manifest.json")) if FileAccess.file_exists(OUT + "manifest.json") else {}
	for set_name in (before.get("sets", {}) if before is Dictionary else {}):
		if str(set_name).begins_with("centaur_") and not manifest["sets"].has(set_name):
			manifest["sets"][set_name] = before["sets"][set_name]
	var file := FileAccess.open(ProjectSettings.globalize_path(OUT + "manifest.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t", false) + "\n")
	print("%d sets, %d weapons" % [manifest["sets"].size(), manifest["weapons"].size()])
	quit(0)


func _import_set(src: String, set_name: String) -> Dictionary:
	var bare := _load(src.path_join("bare/rotations/%s.png" % VIEW))
	if bare == null:
		print("missing the bare master of ", set_name)
		return {}
	var out_dir := ProjectSettings.globalize_path(OUT + set_name)
	DirAccess.make_dir_recursive_absolute(out_dir)
	bare.save_png(out_dir.path_join("bare.png"))
	var used := bare.get_used_rect()
	var hair: Array = [""] if PLAIN_HEAD_SETS.has(set_name) else []
	var items := {}
	var folders := Array(DirAccess.get_directories_at(src.path_join("items")))
	folders.sort()
	for folder in folders:
		var img := _load(src.path_join("items").path_join(folder).path_join("rotations/%s.png" % VIEW))
		if img == null:
			continue
		var slot := str(folder).get_slice("-", 0)
		# "<slot>-<name>-<8-digit hash>": keep "<slot>-<name>".
		var layer := str(folder).substr(0, str(folder).rfind("-"))
		img.save_png(out_dir.path_join(layer + ".png"))
		if slot == "hair":
			hair.append(layer)
		else:
			if not items.has(slot):
				items[slot] = []
			items[slot].append(layer)
	print("%s: %dx%d, %d looks, %s" % [set_name, bare.get_width(), bare.get_height(), hair.size(), items.keys()])
	return {
		"canvas": [bare.get_width(), bare.get_height()],
		"center_x": used.position.x + used.size.x / 2,
		"top": used.position.y,
		"feet": used.end.y - 1,
		"hair": hair,
		"items": items,
	}


func _load(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img != null:
		img.convert(Image.FORMAT_RGBA8)
	return img
