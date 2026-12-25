class_name Paperdoll
extends RefCounted
## Humanoid figures stacked from the PixelLab paper-doll layers (imported by tools/import_paperdoll.gd):
## a bare body for each race and sex, the person's hair look, then what is in their legs, feet, chest and
## head slots and the shield and weapon they carry, so every change of gear shows on the figure. An empty
## legs or feet slot shows the bare body.
##
## The figures face south-east (towards the viewer and to the right); the battle mirrors the enemy's.
## Gear with no art of its own yet borrows the nearest layer, recoloured (BODY_ART, HEAD_ART); shields
## are drawn here. The picture is cropped around the body with its bottom row on the feet, like every
## other unit picture, so battle units, portraits and map tokens place it the same way.
## Races and sexes with no art yet (women of the undead) are drawn by PixelArt instead. The centaurs (2026-12-23,
## tools/import_centaurs.gd) stand on a canvas of their own; from the waist up they wear what was painted on the humans.

const DIR := "res://assets/units/paperdoll/"
const WEAPON_DIR := "res://assets/units/weapons/"
## The accessories' icons (Pixel Engine, 2026-12-13), "<item id>.png": nobody wears them on the figure.
const ITEM_ICON_DIR := "res://assets/ui/item_icons/"
## On-screen scale (step 10f): a whole 2x, so every art pixel is a clean square; the same as the beasts. A
## figure is about 45 px tall: 90 px on screen, on the 64 px battle tile.
const SCALE := 2.0
## Room around the set's canvas for weapons that reach past it.
const MARGIN := 48

## What is worn on the chest, legs and feet: the layers drawn for each item, each [layer, tint] (tint "" = as
## drawn; see _tint()), by the race's table ("" = the free peoples). An item a table does not list is drawn
## from the free peoples' layers. Only the gambeson, the basic trousers and boots and the faction pieces have art
## yet: the rest are recoloured stand-ins (leather leggings and mail chausses are the race's trousers, hobnailed
## boots its boots).
const BODY_ART := {
	"": {
		"wool_trousers": [["bottoms-wool-trousers", ""]],
		"leather_boots": [["shoes-leather-boots", ""]],
		"hide_leggings": [["bottoms-wool-trousers", "leather"]],
		"fur_boots": [["shoes-leather-boots", ""]],
		"patched_trousers": [["bottoms-wool-trousers", ""]],
		"foot_wraps": [["shoes-leather-boots", ""]],
		"grave_rags": [["bottoms-wool-trousers", "iron"]],
		"rotted_boots": [["shoes-leather-boots", "iron"]],
		"leather_leggings": [["bottoms-wool-trousers", "leather"]],
		"mail_chausses": [["bottoms-wool-trousers", "mail"]],
		"hobnailed_boots": [["shoes-leather-boots", "iron"]],
		"gambeson": [["top-gambeson", ""]],
		"leather_armor": [["top-gambeson", "leather"]],
		"chainmail": [["top-gambeson", "mail"]],
		"plate_armor": [["top-gambeson", "plate"]],
		"tunic": [["top-gambeson", "leather"]],  # step 20a-3: borrowed until they have art
		"scale_coat": [["top-gambeson", "iron"]],
		"coat_of_plates": [["top-gambeson", "mail_dark"]],
		# Step 23b: borrowed until they have art.
		"boiled_jack": [["top-gambeson", "leather"]],
		"riveted_mail": [["top-gambeson", "mail"]],
		"full_plate": [["top-gambeson", "plate"]],
		"gilded_hauberk": [["top-gambeson", "gilded"]],  # step 23c
		"coat_of_twelve_necks": [["top-gambeson", "iron"]],  # step 46d: borrowed until painted
		"the_iron_saint": [["top-gambeson", "plate"]],
		"plate_greaves": [["bottoms-wool-trousers", "plate"]],
		"sabatons": [["shoes-leather-boots", "plate"]],
	},
	"orc": {
		"hide_leggings": [["bottoms-orc-hide-leggings", ""]],
		"fur_boots": [["shoes-orc-fur-boots", ""]],
		"leather_leggings": [["bottoms-orc-hide-leggings", "leather"]],
		"mail_chausses": [["bottoms-orc-hide-leggings", "mail"]],
		"hobnailed_boots": [["shoes-orc-fur-boots", "iron"]],
		"gambeson": [["top-orc-bone-armor", ""]],
		"leather_armor": [["top-orc-bone-armor", ""]],
		"chainmail": [["top-orc-bone-armor", "iron"]],
		"plate_armor": [["top-orc-bone-armor", "plate"]],
		"tunic": [["top-orc-bone-armor", ""]],
		"scale_coat": [["top-orc-bone-armor", "iron"]],
		"coat_of_plates": [["top-orc-bone-armor", "plate"]],
		"boiled_jack": [["top-orc-bone-armor", "leather"]],
		"riveted_mail": [["top-orc-bone-armor", "iron"]],
		"full_plate": [["top-orc-bone-armor", "plate"]],
		"gilded_hauberk": [["top-orc-bone-armor", "gilded"]],
		"coat_of_twelve_necks": [["top-orc-bone-armor", "iron"]],
		"the_iron_saint": [["top-orc-bone-armor", "plate"]],
		"plate_greaves": [["bottoms-orc-hide-leggings", "plate"]],
		"sabatons": [["shoes-orc-fur-boots", "plate"]],
	},
	"goblin": {
		"patched_trousers": [["bottoms-goblin-patched-trousers", ""]],
		"foot_wraps": [["shoes-goblin-foot-wraps", ""]],
		"leather_leggings": [["bottoms-goblin-patched-trousers", "leather"]],
		"mail_chausses": [["bottoms-goblin-patched-trousers", "mail"]],
		"hobnailed_boots": [["shoes-goblin-foot-wraps", "iron"]],
		"gambeson": [["top-goblin-patched-jerkin", ""]],
		"leather_armor": [["top-goblin-patched-jerkin", ""]],
		"chainmail": [["top-goblin-patched-jerkin", "iron"]],
		"plate_armor": [["top-goblin-patched-jerkin", "plate"]],
		"tunic": [["top-goblin-patched-jerkin", ""]],
		"scale_coat": [["top-goblin-patched-jerkin", "iron"]],
		"coat_of_plates": [["top-goblin-patched-jerkin", "plate"]],
		"boiled_jack": [["top-goblin-patched-jerkin", "leather"]],
		"riveted_mail": [["top-goblin-patched-jerkin", "iron"]],
		"full_plate": [["top-goblin-patched-jerkin", "plate"]],
		"gilded_hauberk": [["top-goblin-patched-jerkin", "gilded"]],
		"coat_of_twelve_necks": [["top-goblin-patched-jerkin", "iron"]],
		"the_iron_saint": [["top-goblin-patched-jerkin", "plate"]],
		"plate_greaves": [["bottoms-goblin-patched-trousers", "plate"]],
		"sabatons": [["shoes-goblin-foot-wraps", "plate"]],
	},
	"skeleton": {
		"grave_rags": [["bottoms-tattered-cloth-loincloth", ""], ["arms-worn-leather-arm-bindings", ""]],
		"rotted_boots": [["shoes-worn-leather-boots", ""]],
		"leather_leggings": [["bottoms-tattered-cloth-loincloth", "leather"], ["arms-worn-leather-arm-bindings", ""]],
		"mail_chausses": [["bottoms-tattered-cloth-loincloth", "mail"], ["arms-worn-leather-arm-bindings", ""]],
		"hobnailed_boots": [["shoes-worn-leather-boots", "iron"]],
		"gambeson": [["top-rusty-chainmail-shirt", ""]],
		"leather_armor": [["top-rusty-chainmail-shirt", ""]],
		"chainmail": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"plate_armor": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"tunic": [["top-rusty-chainmail-shirt", ""]],
		"scale_coat": [["top-rusty-chainmail-shirt", ""]],
		"coat_of_plates": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"boiled_jack": [["top-rusty-chainmail-shirt", ""]],
		"riveted_mail": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"full_plate": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"gilded_hauberk": [["top-rusty-chainmail-shirt", "gilded"]],
		"coat_of_twelve_necks": [["top-rusty-chainmail-shirt", "iron"]],
		"the_iron_saint": [["top-rusty-chainmail-shirt", ""], ["shoulders-rusty-metal-shoulder-armour", ""]],
		"plate_greaves": [["bottoms-tattered-cloth-loincloth", "plate"], ["arms-worn-leather-arm-bindings", ""]],
		"sabatons": [["shoes-worn-leather-boots", "plate"]],
	},
	"draugr": {
		"grave_rags": [["bottoms-draugr-tattered-trousers", ""]],
		"rotted_boots": [["shoes-draugr-wrapped-boots", ""]],
		"leather_leggings": [["bottoms-draugr-tattered-trousers", "leather"]],
		"mail_chausses": [["bottoms-draugr-tattered-trousers", "mail"]],
		"hobnailed_boots": [["shoes-draugr-wrapped-boots", "iron"]],
		"gambeson": [["top-draugr-rusted-mail", ""]],
		"leather_armor": [["top-draugr-rusted-mail", ""]],
		"chainmail": [["top-draugr-rusted-mail", ""]],
		"plate_armor": [["top-draugr-rusted-mail", ""]],
		"tunic": [["top-draugr-rusted-mail", ""]],
		"scale_coat": [["top-draugr-rusted-mail", ""]],
		"coat_of_plates": [["top-draugr-rusted-mail", ""]],
		"boiled_jack": [["top-draugr-rusted-mail", ""]],
		"riveted_mail": [["top-draugr-rusted-mail", ""]],
		"full_plate": [["top-draugr-rusted-mail", ""]],
		"gilded_hauberk": [["top-draugr-rusted-mail", "gilded"]],
		"coat_of_twelve_necks": [["top-draugr-rusted-mail", "iron"]],
		"the_iron_saint": [["top-draugr-rusted-mail", ""]],
		"plate_greaves": [["bottoms-draugr-tattered-trousers", "plate"]],
		"sabatons": [["shoes-draugr-wrapped-boots", "plate"]],
	},
}
## Headwear, by the helmet's "look" (GameData.ARMORS): [layer, tint]. Missing = drawn bare-headed.
## The helmets of the free peoples are the hood recoloured as a mail coif for now.
const HEAD_ART := {
	"": {"hood": ["head-hood", ""], "helmet": ["head-hood", "mail"], "closed_helmet": ["head-hood", "mail_dark"],
		"great_helm": ["head-hood", "plate"]},  # step 23b
	"orc": {"helmet": ["head-orc-horned-helmet", ""], "closed_helmet": ["head-orc-horned-helmet", "iron"],
		"great_helm": ["head-orc-horned-helmet", "plate"]},
	"goblin": {"hood": ["head-goblin-red-cap", ""], "helmet": ["head-goblin-red-cap", "iron"],
		"closed_helmet": ["head-goblin-red-cap", "mail_dark"], "great_helm": ["head-goblin-red-cap", "plate"]},
	"skeleton": {"helmet": ["head-undead-rusted-helmet", ""], "closed_helmet": ["head-undead-rusted-helmet", ""],
		"great_helm": ["head-undead-rusted-helmet", "steel"]},
	"draugr": {"helmet": ["head-draugr-spectacle-helm", ""], "closed_helmet": ["head-draugr-spectacle-helm", ""],
		"great_helm": ["head-draugr-spectacle-helm", "steel"]},
}
## Hands, where the weapon (near hand, screen left) and the shield or bow (far hand) are held,
## in the set's canvas pixels. Sets not listed find theirs from the bare body (see _hands()).
const HANDS := {}
## Where the hand holds a weapon, from the bottom of its upright picture (pixels; default GRIP).
## Long weapons are held further up the shaft. Scaled with the pictures (2026-12-17: tools/weapon_art.gd, LENGTHS).
const GRIP := 4
const GRIPS := {"spear": 15, "undead_old_spear": 16, "goblin_spear": 11, "orc_axe": 5, "undead_bearded_axe": 5,
	"orc_spiked_club": 4, "orc_cleaver": 4, "undead_flanged_mace": 4, "crossbow": 5,
	"woodcutter_axe": 6, "orc_great_cleaver": 7,
	# Sheet A of the Gemini weapons (2026-12-17).
	"war_spear": 14, "partisan": 15, "dane_axe": 10, "morning_star": 4, "arbalest": 6}
## The set whose armour layers are the item icons.
const ICON_SET := "human_male"
## ... but for the armor only its makers wear (GameData.fits_race), once it is painted on them.
const MAKER_ICON_SETS := {"orc": "orc_male", "goblin": "goblin_male"}
## Breathing: frames of the strip (0 = standing, 1 = the upper body 1 px lower), each IDLE_FRAME long.
const BREATH := [0, 0, 0, 0, 1, 1, 1, 1]

static var _manifest := {}
static var _images := {}
static var _cache := {}


## The set of layers this person is drawn from ("" if there is none yet).
static func set_for(c: Combatant) -> String:
	var id := "%s_%s" % [c.race_id, c.sex]
	match c.race_id:
		"skeleton":
			id = "skeleton"
		"draugr":
			id = "draugr_male"
	return id if _sets().has(id) else ""


## The standing figure, or null if there is no art for this race and sex.
static func texture(c: Combatant) -> Texture2D:
	var frames := _frames(c)
	return frames[0] if not frames.is_empty() else null


## The breathing frames side by side (each the size of texture()), or null without art.
static func idle_strip(c: Combatant) -> Texture2D:
	var frames := _frames(c)
	return frames[1] if not frames.is_empty() else null


## An item's icon from the same art the figures wear: the weapon's picture, the human man's armour or
## headwear layer (with the same stand-in colours), the shield, the accessory's own icon. null if it has none (beasts'
## fangs, gear with no layer): PixelArt draws those.
static func item_icon(id: String) -> Image:
	var key := "icon|" + id
	if _images.has(key):
		return _images[key]
	var img: Image = null
	var item := GameData.item(id)
	match GameData.item_slot(id):
		"right_hand":
			img = _weapon(still_art(item), still_tint(item))
		"chest", "legs", "feet", "head":
			var from: String = MAKER_ICON_SETS.get(str(item.get("faction", "")), ICON_SET)
			if not has_own_layer(from, id):
				from = ICON_SET
			var parts := set_layers(from, "", GameData.item_slot(id), id)
			if not parts.is_empty():
				img = _layer(from, parts[0][0], parts[0][1])
		"left_hand":
			img = shield_picture(item)
		"accessory", "hands", "usable", "barding", "hooves":  # step 33f-2: the gloves' painted icons too; 42c: the flasks', once painted; 45a: the centaurs' own
			var path := ITEM_ICON_DIR + id + ".png"
			if ResourceLoader.exists(path):
				img = _rgba((load(path) as Texture2D).get_image())
	if img != null:
		img = img.get_region(img.get_used_rect())
	_images[key] = img
	return img


## The animations of this person's figure (see animations_of()), built the first time a battle asks for them
## (cached by look and gear): name -> {"texture": the frames side by side, "frames": how many, "time": seconds
## per frame}. Every animation of a figure shares one frame size, its bottom centre on the feet as texture()'s
## is, so the battle lines them up by that point. {} without art or animations.
static func animations(c: Combatant) -> Dictionary:
	var set_id := set_for(c)
	if set_id == "":
		return {}
	var anims := animations_of(set_id)
	if anims.is_empty():
		return {}
	var key := "anim|%s|%d|%s" % [set_id, c.hair_look, c.gear_key()]
	if _cache.has(key):
		return _cache[key]
	var info: Dictionary = _sets()[set_id]
	var figure := _figure(c, set_id, info)
	var held := _held(c, set_id, info)
	figure.blend_rect(held, Rect2i(Vector2i.ZERO, held.get_size()), Vector2i.ZERO)
	var used := figure.get_used_rect()
	# Each animation's frames: the layers fitted to that frame, the weapon and shield at its hands.
	var anim_images := {}
	var times := {}
	for anim in anims:
		if bool(anims[anim].get("gemini", false)):
			continue  # step 25: Gemini's action clips are stacked below, each layer drawn for them
		var blow := bool(anims[anim].get("blow", false))
		if blow and anim != blow_clip(c):
			continue  # a centaur's blow with another weapon than theirs (2026-12-25)
		times["attack" if blow else anim] = float(anims[anim]["time"])
		var frames: Array = []
		for i in int(anims[anim]["frames"]):
			var img := _figure(c, set_id, info, anim, i)
			var h: Array = anims[anim]["hands"][i]
			var hands := [Vector2i(int(h[0][0]), int(h[0][1])), Vector2i(int(h[1][0]), int(h[1][1]))]
			if not bool(anims[anim].get("drops", false)):  # (a centaur's death: the fallen let go of what they held, as in _action_frames())
				var gone := i + 1 >= int(anims[anim].get("gone", 99))
				var held_here := _held(c, set_id, info, hands, float(anims[anim]["aim"][i]) if blow else 0.0, int(anims[anim]["slide"][i]) if anims[anim].has("slide") else 0, gone, blow and anim == "throw")
				img.blend_rect(held_here, Rect2i(Vector2i.ZERO, held_here.get_size()), Vector2i.ZERO)
			used = used.merge(img.get_used_rect())
			frames.append(img)
		anim_images["attack" if blow else anim] = frames
	# Step 25: the attack of their weapon's family and the death, when every part of them is drawn for it; step 27: sheet
	# B's guard (one hand or two), brace, shield punch and thrown back, the same way.
	var holds := {}
	var strikes := {}
	if anims.has(blow_clip(c)):
		strikes["attack"] = int(anims[blow_clip(c)].get("strike", 7))
	for pair in action_clips(c) + special_moves(c):
		# The blow tries its clips in turn (a spear's sheet C thrust, then sheet A's): the first drawn for all of them.
		var clip := ""
		var frames: Array = []
		for candidate in (attack_clips(c) if pair[0] == "attack" else (DEATH_CLIPS if pair[0] == "death" else (guard_clips(c) if pair[0] == "guard" else [pair[1]]))):
			if not bool(anims.get(candidate, {}).get("gemini", false)):
				continue
			frames = _action_frames(c, set_id, info, candidate, int(anims[candidate]["frames"]))
			if not frames.is_empty():
				clip = candidate
				break
		if clip == "":
			continue
		for img in frames:
			used = used.merge((img as Image).get_used_rect())
		anim_images[pair[0]] = frames
		times[pair[0]] = float(anims[clip]["time"])
		if int(anims[clip].get("hold", 0)) > 0:
			holds[pair[0]] = int(anims[clip]["hold"])
		if STRIKE_FRAMES.has(clip):
			strikes[pair[0]] = int(STRIKE_FRAMES[clip])
	var crop := _crop(used, info, figure.get_width())
	var animated := {}
	for anim in anim_images:
		var cropped: Array = []
		for img in anim_images[anim]:
			cropped.append(img.get_region(crop))
		animated[anim] = {"texture": _texture(_side_by_side(cropped)), "frames": cropped.size(), "time": times[anim]}
		if holds.has(anim):
			animated[anim]["hold"] = holds[anim]  # step 27: a stance's last frames, looped while it lasts
		if strikes.has(anim):
			animated[anim]["strike"] = strikes[anim]  # step 25e: the frame a special move lands on
	_cache[key] = animated
	return animated


## Step 27: the battle's names for Gemini's clips and the clip each plays for this person: [name, clip] pairs. The guard
## is sheet B's two-handed one for a two-handed weapon, the one-handed one otherwise.
static func action_clips(c: Combatant) -> Array:
	var w: Dictionary = GameData.WEAPONS.get(c.gear("right_hand"), {})
	var guard := "guard_two" if bool(w.get("two_handed", false)) else "guard_one"
	return [["attack", attack_clip(c)], ["death", "death"], ["guard", guard], ["brace", "brace"],
		["shield_punch", "shield_punch"], ["thrown_back", "thrown_back"]]


## Step 25: the action clip a person's blow plays, by the weapon in their right hand: a shot for bows and crossbows, a
## thrust for spears and daggers, a two-handed swing for two-handed weapons, and a one-handed slash for the rest (and
## for bare fists). Spears thrust from sheet C (2026-12-17): two-handed ones with both hands (C1), one-handed ones overhand
## over the shield (C7); a set without sheet C falls back on sheet A's thrust (attack_clips()).
static func attack_clip(c: Combatant) -> String:
	var w: Dictionary = GameData.WEAPONS.get(c.gear("right_hand"), {})
	if bool(w.get("ranged", false)):
		return "attack_shoot"
	if str(w.get("family", "")) == "spear":
		return "attack_thrust_two" if bool(w.get("two_handed", false)) else "attack_thrust_over"
	if str(w.get("family", "")) == "polearm":  # step 33b-2: the two-handed spear's thrust until a polearm sheet is painted
		return "attack_thrust_two"
	if str(w.get("family", "")) == "dagger":
		return "attack_thrust"
	if bool(w.get("two_handed", false)):
		return "attack_heavy"
	return "attack_slash"


## The clips a person's blow may play, the best first: the 12-frame clip of their way of fighting (twelve_clip), then a
## spear's sheet C thrust, then sheet A's for the sets without them.
static func attack_clips(c: Combatant) -> Array:
	var first := attack_clip(c)
	var old: Array = [first, "attack_thrust"] if first in ["attack_thrust_two", "attack_thrust_over"] else [first]
	return [twelve_clip(c)] + old


## The clip of a centaur's blow, by what they hold (2026-12-25, tools/import_centaurs.gd): one painting of the body for each way of fighting, everything worn laid along it
## and the weapon turned in the fist. Until a clip is painted they lunge as before.
static func blow_clip(c: Combatant) -> String:
	var w: Dictionary = GameData.WEAPONS.get(c.gear("right_hand"), {})
	var family := str(w.get("family", ""))
	if family == "" or bool(w.get("natural", false)):
		return "hooves"
	match family:
		"crossbow", "bow":
			return "crossbow" if family == "crossbow" else "shoot"
		"thrown":
			return "throw"
		"spear", "polearm":
			return "thrust"
	return "heavy" if bool(w.get("two_handed", false)) else "cut"


## The 12-frame polearms that do not thrust (art_source/gemini/figures_12frame_plan.md): the glaives cut, the hooks hook.
## The death's clips, the best first: the 12-frame fall (the sheet `body/`), then the 6-frame one.
const DEATH_CLIPS := ["die", "death"]
const POLE_MOTION := {"goblin_pole_cleaver": "pole_cut", "goblin_gutting_glaive": "pole_cut",
	"goblin_crows_beak": "pole_hook", "goblin_moonhook": "pole_hook"}
## Weapon pictures whose 12-frame move is not their family's: the flail swings, the sickles hook, darts and knives are flicked.
const ART_MOTION := {"flail": "flail_bash", "goblin_sickle": "sickle_stab"}
const FLICKED_ART := ["goblin_shiv", "dagger"]
## Clips painted with one weapon for its whole kind (2026-12-19): every two-handed mace swings the elf woman's painted
## war maul in the maul's clips, whatever picture it borrows elsewhere ("art"), until its own layer is painted there
## (the elf woman's eight other mauls are, since 2026-12-21: _action_frames() tries the weapon's "picture" first).
const CLIP_WEAPON := {"maul_bash": "maul", "maul_daze": "maul", "maul_nerve": "maul"}


## The 12-frame clip of a person's plain blow (2026-12-17, figures_12frame_plan.md): by the right hand's weapon, its family,
## two hands or one, and the few whose move is not their family's. A set without 12-frame sheets has none of these
## clips, and attack_clips() goes on to its 6-frame ones.
static func twelve_clip(c: Combatant) -> String:
	var id := c.gear("right_hand")
	var w: Dictionary = GameData.WEAPONS.get(id, {})
	var family := str(w.get("family", ""))
	var art := str(w.get("art", ""))
	var two := bool(w.get("two_handed", false))
	if POLE_MOTION.has(id):
		return POLE_MOTION[id]
	if ART_MOTION.has(art) and family != "thrown":
		return ART_MOTION[art]
	match family:
		"sword":
			return "greatsword_slash" if two else "sword_slash"
		"axe", "cleaver":  # (step 33b-2: a cleaver chops as an axe)
			return "greataxe_strike" if two else "axe_chop"
		"flail":
			return "flail_bash"
		"polearm":
			return "pole_cut"
		"mace":
			return "maul_bash" if two else "mace_bash"
		"dagger":
			return "dagger_stab"
		"spear":
			return "spear_thrust_two" if two else "spear_thrust"
		"bow":
			return "bow_shoot"
		"crossbow":
			return "crossbow_shoot"
		"thrown":
			return "throw_flick" if art in FLICKED_ART else "throw_over"
	return "punch"


## Step 25e (2026-12-24): the special moves, each action its own painted clip: the weapon's plain clip (twelve_clip) -> action
## -> clip. An action plays its clip when every part of the figure is painted for it, and the plain blow until then. A clip
## named here and not painted yet waits for its sheet (figures_12frame_plan.md): once baked, it plays with nothing to change.
const SPECIAL_MOVES := {
	"sword_slash": {"false_blow": "sword_feint"},
	"greatsword_slash": {"overhead_cut": "greatsword_headsman"},
	"axe_chop": {"hook_shield": "axe_hook", "make_kindling": "axe_kindling"},
	"greataxe_strike": {"roundhouse": "greataxe_roundhouse", "make_kindling": "greataxe_kindling"},
	"mace_bash": {"daze": "mace_daze", "break_their_nerve": "mace_nerve"},
	"flail_bash": {"daze": "flail_daze"},
	"maul_bash": {"daze": "maul_daze", "break_their_nerve": "maul_nerve"},
	"dagger_stab": {"find_the_gap": "dagger_gap", "last_kindness": "dagger_kindness"},
	"spear_thrust": {"stake_down": "spear_stake"},
	"spear_thrust_two": {"stake_down": "spear_stake_two", "sweep": "spear_sweep"},
	"bow_shoot": {"rain_of_arrows": "bow_rain"},
}
## The guard a weapon's own way of fighting takes in a stance, before sheet B's.
const SPECIAL_GUARDS := {"sword_slash": "sword_parry", "greatsword_slash": "greatsword_parry",
	"spear_thrust": "spear_brace", "spear_thrust_two": "spear_brace"}
## The frame (from 1) a special move lands on, as its painting's prompt says (figures_12_prompts.ps1); halfway for the rest.
## The roundhouse meets the first of them on its fifth and sweeps on round.
const STRIKE_FRAMES := {"greatsword_headsman": 9, "axe_hook": 10, "greataxe_roundhouse": 5, "mace_daze": 8, "flail_daze": 8,
	"maul_daze": 8, "maul_nerve": 7, "dagger_gap": 8, "dagger_kindness": 9,
	"bow_shoot": 8, "bow_rain": 8, "spear_thrust": 8, "spear_thrust_two": 8, "pole_cut": 8}


## The special moves of the weapon in their right hand: [action, clip] pairs.
static func special_moves(c: Combatant) -> Array:
	var moves: Dictionary = SPECIAL_MOVES.get(twelve_clip(c), {})
	return moves.keys().map(func(id): return [id, moves[id]])


## The clips of a person's guard, the best first: their weapon's own, then sheet B's.
static func guard_clips(c: Combatant) -> Array:
	var own := str(SPECIAL_GUARDS.get(twelve_clip(c), ""))
	var old: Array = action_clips(c).filter(func(p): return p[0] == "guard").map(func(p): return p[1])
	return old if own == "" else [own] + old


## Step 25: the frames of one of Gemini's action clips for this person (on the canvas with MARGIN, like _figure()'s):
## the body, what they wear, their hair under their headwear, then their shield and weapon (in an attack; the fallen drop
## theirs). [] when any of those has no frames in the clip yet, or they hold a second weapon (not drawn for it yet): the
## battle then lunges or topples the standing figure as before.
static func _action_frames(c: Combatant, set_id: String, info: Dictionary, clip: String, count: int) -> Array:
	var parts: Array = [["bare", ""]]
	var kind := _kind(c.race_id)
	for slot in WORN_ORDER:
		parts.append_array(set_layers(set_id, kind, slot, c.gear(slot), clip))
	var looks: Array = info["hair"]
	var hair := str(looks[posmod(c.hair_look, looks.size())]) if not looks.is_empty() else ""
	if hair != "":
		parts.append([hair, ""])
	var head_parts := set_layers(set_id, kind, "head", c.gear("head"), clip)
	parts.append_array(head_parts)
	if not clip in DEATH_CLIPS:
		if GameData.WEAPONS.has(c.gear("left_hand")) and not GameData.is_thrown(c.gear("left_hand")):
			return []  # (step 23h-3: a weapon to throw is not drawn in these clips; the figure keeps them)
		var shield_look := str(GameData.item(c.gear("left_hand")).get("look", ""))
		if shield_look != "":
			parts.append(["shield-" + shield_look, ""])
		var w: Dictionary = GameData.WEAPONS.get(c.gear("right_hand"), {})
		if str(w.get("art", "")) != "":
			var weapon := ["weapon-" + str(w["art"]), str(w.get("art_tint", ""))]
			# A weapon painted in this clip under its own picture swings that (the maul sheets 9a-9c, 2026-12-21); then the
			# picture it borrows ("art"), then the one weapon the clip was painted with.
			var own := "weapon-" + str(w.get("picture", ""))
			if str(w.get("picture", "")) != "" and ResourceLoader.exists("%s%s/anim/%s/%s.png" % [DIR, set_id, clip, own]):
				weapon = [own, ""]
			elif CLIP_WEAPON.has(clip) and not ResourceLoader.exists("%s%s/anim/%s/%s.png" % [DIR, set_id, clip, weapon[0]]):
				weapon = ["weapon-" + str(CLIP_WEAPON[clip]), ""]
			parts.append(weapon)
	for part in parts:
		if not ResourceLoader.exists("%s%s/anim/%s/%s.png" % [DIR, set_id, clip, part[0]]):
			return []
	var size := Vector2i(int(info["canvas"][0]), int(info["canvas"][1])) + Vector2i(MARGIN, MARGIN) * 2
	# A big weapon's clip (a one-clip 12-frame sheet, 2026-12-18) is drawn taller, the extra all above the set's canvas,
	# for the blade held high, and wider on each side, for the blade held level: it goes out into the MARGIN, the figure
	# where it always is.
	var above := mini(MARGIN, int(animations_of(set_id).get(clip, {}).get("above", 0)))
	var side := mini(MARGIN, clip_side(set_id, clip))
	var frames: Array = []
	for i in count:
		var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		var head: Image = null
		if not head_parts.is_empty():
			head = _layer(set_id, head_parts[0][0], head_parts[0][1], clip, i)
		for part in parts:
			var layer := _layer(set_id, part[0], part[1], clip, i)
			if part[0] == hair and head != null and layer != null:
				# Crests and ponytails would poke through the top of a hood or helmet.
				layer = layer.duplicate()
				layer.fill_rect(Rect2i(0, 0, layer.get_width(), head.get_used_rect().position.y + 1), Color(0, 0, 0, 0))
			_stack(img, layer, above, side)
		frames.append(img)
	return frames


## The animations baked for a set (anim/anims.json, written by tools/import_animations.gd): name ->
## {"frames", "time", "hands": [[near x, y], [far x, y]] on each frame}. {} for a set with none yet.
static func animations_of(set_id: String) -> Dictionary:
	var key := "anims|" + set_id
	if not _images.has(key):
		var parsed = null
		var path := "%s%s/anim/anims.json" % [DIR, set_id]
		if FileAccess.file_exists(path):
			parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		_images[key] = parsed if parsed is Dictionary else {}
	return _images[key]


## [still texture, breathing strip] (cached by look and gear), or [] without art.
static func _frames(c: Combatant) -> Array:
	var set_id := set_for(c)
	if set_id == "":
		return []
	var key := "%s|%d|%s" % [set_id, c.hair_look, c.gear_key()]
	if _cache.has(key):
		return _cache[key]
	var info: Dictionary = _sets()[set_id]
	var figure := _figure(c, set_id, info)
	var breathing := _breathe(figure, info)
	var held := _held(c, set_id, info)
	for img in [figure, breathing]:
		img.blend_rect(held, Rect2i(Vector2i.ZERO, held.get_size()), Vector2i.ZERO)
	var crop := _crop(figure.get_used_rect().merge(breathing.get_used_rect()), info, figure.get_width())
	var still := figure.get_region(crop)
	var second := breathing.get_region(crop)
	var strip_frames: Array = []
	for i in BREATH.size():
		strip_frames.append(still if BREATH[i] == 0 else second)
	var result := [_texture(still), _texture(_side_by_side(strip_frames))]
	if info.has("bust_x"):  # (a centaur in a small portrait: the human half and the horse's front, PixelArt.bust)
		var wide := mini(still.get_width(), roundi(still.get_height() * 0.8))
		var left := clampi(int(info["bust_x"]) + MARGIN - crop.position.x - wide / 2, 0, still.get_width() - wide)
		result[0].set_meta("bust", Rect2(left, 0, wide, still.get_height()))
	_cache[key] = result
	return result


## The crop around what is drawn ("used"): centred on the body, the bottom row on the feet (the battle puts
## the picture's bottom centre at the feet); a weapon past the margin, or a foot stepping below the feet row, is cut.
static func _crop(used: Rect2i, info: Dictionary, width: int) -> Rect2i:
	var centre := int(info["center_x"]) + MARGIN
	var feet := int(info["feet"]) + MARGIN
	var half := maxi(centre - used.position.x, used.end.x - centre)
	half = mini(half, mini(centre, width - centre))
	return Rect2i(centre - half, used.position.y, half * 2, feet + 1 - used.position.y)


static func _side_by_side(frames: Array) -> Image:
	var size: Vector2i = frames[0].get_size()
	var strip := Image.create(size.x * frames.size(), size.y, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		strip.blit_rect(frames[i], Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
	return strip


static func _texture(img: Image) -> ImageTexture:
	var tex := ImageTexture.create_from_image(img)
	tex.set_meta("pixel_scale", SCALE)
	return tex


## The body, clothing, armour, hair and headwear, on the canvas with MARGIN around it.
static func _figure(c: Combatant, set_id: String, info: Dictionary, anim := "", frame := 0) -> Image:
	var size := Vector2i(int(info["canvas"][0]), int(info["canvas"][1])) + Vector2i(MARGIN, MARGIN) * 2
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	_stack(img, _layer(set_id, "bare", "", anim, frame))
	var kind := _kind(c.race_id)
	for slot in WORN_ORDER:
		for part in set_layers(set_id, kind, slot, c.gear(slot)):
			_stack(img, _layer(set_id, part[0], part[1], anim, frame))
	var head: Image = null
	var head_parts := set_layers(set_id, kind, "head", c.gear("head"))
	if not head_parts.is_empty():
		head = _layer(set_id, head_parts[0][0], head_parts[0][1], anim, frame)
	var looks: Array = info["hair"]
	if not looks.is_empty():
		var look: String = looks[posmod(c.hair_look, looks.size())]
		if look != "":
			var hair := _layer(set_id, look, "", anim, frame)
			if head != null and hair != null:
				# Crests and ponytails would poke through the top of a hood or helmet.
				hair = hair.duplicate()
				var top := head.get_used_rect().position.y
				hair.fill_rect(Rect2i(0, 0, hair.get_width(), top + 1), Color(0, 0, 0, 0))
			_stack(img, hair)
	_stack(img, head)
	return img


## The figure breathing out: everything above the chest 1 px lower.
static func _breathe(figure: Image, info: Dictionary) -> Image:
	var out: Image = figure.duplicate()
	var top := int(info["top"]) + MARGIN
	var chest := top + int((int(info["feet"]) - int(info["top"])) * 0.4)
	out.fill_rect(Rect2i(0, top, out.get_width(), chest - top), Color(0, 0, 0, 0))
	out.blit_rect(figure, Rect2i(0, top, figure.get_width(), chest - top), Vector2i(0, top + 1))
	return out


## The shield (far hand) and the weapon (near hand), on a canvas the size of _figure()'s. They stay
## still while the body breathes. "hands": [near, far] on an animation's frame; the set's own by default. "aim": how far the weapon has turned in the fist, in degrees,
## clockwise (a centaur's blows, blow_clip()).
## "slide": how far a shaft has run forward through that fist, never so far that its butt leaves it. "gone": thrown, and no longer in the hand.
## "throwing": what is carried upright in the far hand is in the near one now, level, by its middle.
static func _held(c: Combatant, set_id: String, info: Dictionary, hands: Array = [], aim := 0.0, slide := 0, gone := false, throwing := false) -> Image:
	var size := Vector2i(int(info["canvas"][0]), int(info["canvas"][1])) + Vector2i(MARGIN, MARGIN) * 2
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	if hands.is_empty():
		hands = _hands(set_id, info)
	var near: Vector2i = hands[0] + Vector2i(MARGIN, MARGIN)
	var far: Vector2i = hands[1] + Vector2i(MARGIN, MARGIN)
	var shield_item := GameData.item(c.gear("left_hand"))
	var shield_look := str(shield_item.get("look", ""))
	if shield_look != "" and shield_look != "buckler":
		var shield := shield_picture(shield_item)
		img.blend_rect(shield, Rect2i(Vector2i.ZERO, shield.get_size()), far - shield.get_size() / 2 + Vector2i(1, 0))
	# A second weapon (step 18d): held upright in the far hand, by the grip, as a guard.
	var second: Dictionary = GameData.WEAPONS.get(c.gear("left_hand"), {})
	var other := _weapon(still_art(second), still_tint(second))
	if other != null:
		var hold := GRIPS.get(still_art(second), GRIP) as int
		img.blend_rect(other, Rect2i(Vector2i.ZERO, other.get_size()), far - Vector2i(other.get_width() / 2, other.get_height() - hold))
	var w: Dictionary = GameData.WEAPONS.get(c.gear("right_hand"), {})
	var art := still_art(w)
	var weapon := _weapon(art, still_tint(w))
	if weapon != null and not gone:
		var bow := bool(w.get("ranged", false)) and art != "crossbow" and str(w.get("family", "")) != "crossbow" and not throwing
		var grip := weapon.get_height() / 2 if throwing else GRIPS.get(art, GRIP) as int
		if bow:
			# Bows are held upright in the far hand, by the middle.
			_lay_turned(img, weapon, weapon.get_size() / 2, far, aim)
		else:
			# Everything else is held level in the near hand, pointing at the enemy (to the right).
			weapon = weapon.duplicate()
			weapon.rotate_90(CLOCKWISE)
			_lay_turned(img, weapon, Vector2i(grip - clampi(slide, 0, maxi(0, grip - 2)), weapon.get_height() / 2), near, aim)
	# The buckler (17c) is small enough to vanish behind the weapon: held up in the fist, over it and a little below.
	if shield_look == "buckler":
		var buckler := shield_picture(shield_item)
		img.blend_rect(buckler, Rect2i(Vector2i.ZERO, buckler.get_size()), far - buckler.get_size() / 2 + Vector2i(1, 3))
	return img


## Lays "picture" on "img" with its "pivot" at "at", turned about it by "degrees" (clockwise). Turned, nine points of each pixel vote for its colour, so that a blade stays
## of whole pixels in its own colours.
static func _lay_turned(img: Image, picture: Image, pivot: Vector2i, at: Vector2i, degrees: float) -> void:
	if is_zero_approx(degrees):
		img.blend_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), at - pivot)
		return
	var size := picture.get_size()
	var reach := ceili(Vector2(size).length())
	var back := -deg_to_rad(degrees)
	for y in range(maxi(0, at.y - reach), mini(img.get_height(), at.y + reach + 1)):
		for x in range(maxi(0, at.x - reach), mini(img.get_width(), at.x + reach + 1)):
			var mid := Vector2(x - at.x, y - at.y).rotated(back) + Vector2(pivot)
			if mid.x < -1.5 or mid.y < -1.5 or mid.x > size.x + 0.5 or mid.y > size.y + 0.5:
				continue
			var votes := {}
			for k in 9:
				var q := Vector2i((Vector2(x - at.x + (k % 3 - 1) / 3.0, y - at.y + (k / 3 - 1) / 3.0).rotated(back) + Vector2(pivot)).round())
				var c := picture.get_pixelv(q) if q.x >= 0 and q.y >= 0 and q.x < size.x and q.y < size.y else Color(0, 0, 0, 0)
				if c.a > 0.5:
					votes[c] = int(votes.get(c, 0)) + 1
			var best := Color(0, 0, 0, 0)
			var most := 0
			var all := 0
			for c in votes:
				all += votes[c]
				if votes[c] > most:
					most = votes[c]
					best = c
			if all >= 4:  # (four of nine and not five: a shaft two pixels thick keeps its width)
				img.set_pixel(x, y, best)


## [near hand, far hand] of the set, in canvas pixels: from HANDS, or the lowest point of each arm of
## the bare body (the outermost columns between the chest and the thighs).
static func _hands(set_id: String, info: Dictionary) -> Array:
	if HANDS.has(set_id):
		return HANDS[set_id]
	if info.has("hands"):  # (the centaurs': their arms are not the outermost thing about them)
		return info["hands"].map(func(p): return Vector2i(int(p[0]), int(p[1])))
	var key := "hands|" + set_id
	if _images.has(key):
		return _images[key]
	var bare := _layer(set_id, "bare", "")
	var top := int(info["top"])
	var height := int(info["feet"]) - top
	var from := top + int(height * 0.42)
	var to := top + int(height * 0.72)
	var left := bare.get_width()
	var right := 0
	for y in range(from, to):
		for x in bare.get_width():
			if bare.get_pixel(x, y).a > 0.5:
				left = mini(left, x)
				right = maxi(right, x)
	var result := [Vector2i(left + 2, _lowest(bare, left, left + 2, from, to) - 1),
		Vector2i(right - 2, _lowest(bare, right - 2, right, from, to) - 1)]
	_images[key] = result
	return result


static func _lowest(img: Image, x0: int, x1: int, from: int, to: int) -> int:
	var lowest := from
	for y in range(from, to):
		for x in range(x0, x1 + 1):
			if img.get_pixel(x, y).a > 0.5:
				lowest = y
	return lowest


## The picture a weapon is drawn with in a still figure and as an icon: its own "picture" when it has one
## (2026-12-16), else its "art". The painted attack clips keep "art" (their layers are named after it), so a weapon
## with a picture of its own but no painted clips of its own still swings the borrowed one.
static func still_art(w: Dictionary) -> String:
	return str(w.get("picture", w.get("art", "")))


## The recolouring of still_art(): "picture_tint" with a picture of its own, else "art_tint".
static func still_tint(w: Dictionary) -> String:
	return str(w.get("picture_tint", "")) if w.has("picture") else str(w.get("art_tint", ""))


## The weapon's picture (upright, grip at the bottom), recoloured if asked, or null.
static func _weapon(art: String, tint: String) -> Image:
	if art == "":
		return null
	var key := "weapon|%s|%s" % [art, tint]
	if not _images.has(key):
		var path := WEAPON_DIR + art + ".png"
		var img: Image = null
		if ResourceLoader.exists(path):
			img = _rgba((load(path) as Texture2D).get_image())
			if tint != "":
				img = _tint(img, tint)
		_images[key] = img
	return _images[key]


## Step 33f-2: the picture a shield is held and shown with: its own (Gemini, "picture" in GameData.ARMORS) when that file
## is there, else its look's (shield_image()). null for an item that is not a shield.
static func shield_picture(item: Dictionary) -> Image:
	var own := str(item.get("picture", ""))
	if own != "":
		var art := _weapon(own, "")
		if art != null:
			return art
	var look := str(item.get("look", ""))
	return shield_image(look) if look != "" else null


## A shield's picture: its PixelLab art when there is one, else a round shield drawn in code in the PixelLab style:
## dark outline, wooden planks lit from the
## upper left, an iron boss. "reinforced": darker wood, an iron rim and studs.
static func shield_image(look: String) -> Image:
	var key := "shield|" + look
	if _images.has(key):
		return _images[key]
	if look == "buckler":
		_images[key] = _buckler_image()
		return _images[key]
	# Its PixelLab picture when it has one (assets/units/weapons/<look>_shield.png, from art_source/pixellab/weapons/,
	# 2026-12-11); the code drawing below otherwise.
	var art := _weapon(look + "_shield", "")
	if art != null:
		_images[key] = art
		return art
	if look == "heater" or look == "tower":
		_images[key] = _heater_or_tower_image(look == "tower")
		return _images[key]
	var reinforced := look == "reinforced"
	var size := Vector2i(13, 17)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var iron := Color("767882")
	var iron_light := Color("b4b6bc")
	var woods := [Color("4e3520"), Color("432d1b")] if reinforced else [Color("74512f"), Color("62432a")]
	var centre := Vector2(size) / 2.0 - Vector2(0.5, 0.5)
	var radius := Vector2(size) / 2.0
	for y in size.y:
		for x in size.x:
			var d := Vector2((x - centre.x) / radius.x, (y - centre.y) / radius.y).length()
			if d > 1.0:
				continue
			var col: Color
			if d > 0.84:
				col = outline
			elif reinforced and d > 0.7:
				col = iron if (x + y) % 5 != 0 else iron_light
			else:
				col = woods[(x / 3) % 2]
				# Light from the upper left, shade to the lower right.
				var light := (centre.x - x) / radius.x * 0.5 + (centre.y - y) / radius.y * 0.3
				col = col.lightened(clampf(light, 0.0, 1.0) * 0.35).darkened(clampf(-light, 0.0, 1.0) * 0.35)
			img.set_pixel(x, y, col)
	# The boss.
	var boss := Vector2i(int(centre.x), int(centre.y))
	for p in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0),
			Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
		img.set_pixelv(boss + p, outline)
	img.set_pixelv(boss, iron_light)
	if reinforced:
		for p in [Vector2i(0, -5), Vector2i(0, 5), Vector2i(-4, 0), Vector2i(4, 0)]:
			img.set_pixelv(boss + p, iron_light)
	_images[key] = img
	return img


## Step 23b: the heater shield, a knight's: flat-topped, its sides curving to a point, steel-rimmed over a blue field with
## a pale stripe; and the tower shield: a tall rounded-top rectangle of dark planks, iron bands across, a steel rim.
## Both lit from the upper left like the others.
static func _heater_or_tower_image(tower: bool) -> Image:
	var size := Vector2i(13, 22) if tower else Vector2i(13, 17)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var rim := Color("9a9ea8")
	var rim_light := Color("d2d6dc")
	var half := size.x / 2.0
	for y in size.y:
		for x in size.x:
			var dx := absf(x + 0.5 - half)
			var width := half
			if tower:
				if y < 3:
					width = half - (3 - y) * 0.9  # the rounded top
			elif y > size.y * 0.45:
				var t := (y - size.y * 0.45) / (size.y * 0.55)
				width = half * (1.0 - t * t)  # the sides curve to the point
			if dx > width:
				continue
			var edge := dx > width - 1.0 or y == 0 or (tower and y == size.y - 1)
			var col: Color
			if edge:
				col = outline
			elif dx > width - 2.0 or y == 1 or (tower and y == size.y - 2):
				col = rim_light if (x + y) % 3 == 0 else rim
			elif tower:
				col = Color("4a3220") if (x / 3) % 2 == 0 else Color("3e2a1a")
				if y % 6 == 3:
					col = rim  # the iron bands
			else:
				col = Color("2e4a7a") if absi(x - int(half)) > 1 else Color("d8cfb4")  # blue field, pale stripe
			var light := (half - x) / half * 0.5 + (size.y / 2.0 - y) / size.y * 0.6
			col = col.lightened(clampf(light, 0.0, 1.0) * 0.3).darkened(clampf(-light, 0.0, 1.0) * 0.3)
			img.set_pixel(x, y, col)
	return img


## The buckler (step 17c): a small round iron dish held in the fist, lit from the upper left like the shields, a
## raised boss in the middle and a dark rim.
static func _buckler_image() -> Image:
	var size := Vector2i(9, 9)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var centre := Vector2(4.0, 4.0)
	for y in size.y:
		for x in size.x:
			var d := Vector2(x, y).distance_to(centre) / 4.6
			if d > 1.0:
				continue
			var col := outline
			if d <= 0.8:
				var light := (centre.x - x) / 4.0 * 0.5 + (centre.y - y) / 4.0 * 0.35
				col = Color("6e7079").lightened(clampf(light, 0.0, 1.0) * 0.45).darkened(clampf(-light, 0.0, 1.0) * 0.4)
			img.set_pixel(x, y, col)
	for p in [Vector2i(4, 3), Vector2i(3, 4), Vector2i(5, 4), Vector2i(4, 5)]:
		img.set_pixelv(p, Color("3a3b42"))
	img.set_pixel(4, 4, Color("d2d4da"))
	img.set_pixel(3, 3, Color("b4b6bc"))
	return img


## A layer of the set ("bare", "top-gambeson"...), recoloured if asked, or null if it is missing.
## With "anim": that layer on one frame of the animation (anim/<anim>/<layer>.png, a strip baked by
## tools/import_animations.gd); a layer with no strip there falls back to the still one.
static func _layer(set_id: String, layer: String, tint: String, anim := "", frame := 0) -> Image:
	if anim != "":
		var fkey := "%s|%s|%s|%s|%d" % [set_id, layer, tint, anim, frame]
		if not _images.has(fkey):
			var strip := _layer(set_id, "anim/%s/%s" % [anim, layer], tint)
			var img: Image = null
			if strip != null:
				var w := int(_sets()[set_id]["canvas"][0]) + clip_side(set_id, anim) * 2
				img = strip.get_region(Rect2i(frame * w, 0, w, strip.get_height()))
			else:
				img = _layer(set_id, layer, tint)
			_images[fkey] = img
		return _images[fkey]
	var key := "%s|%s|%s" % [set_id, layer, tint]
	if not _images.has(key):
		var img: Image = null
		var path := "%s%s/%s.png" % [DIR, set_id, layer]
		if ResourceLoader.exists(path):
			img = _rgba((load(path) as Texture2D).get_image())
			if tint != "":
				img = _tint(img, tint)
		_images[key] = img
	return _images[key]


static func _stack(img: Image, layer: Image, above := 0, side := 0) -> void:
	if layer != null:
		img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i(MARGIN - side, MARGIN - above))


## The pixels a baked clip's frames keep on each side of the set's canvas (a big weapon's clip, anims.json "side").
static func clip_side(set_id: String, clip: String) -> int:
	return int(animations_of(set_id).get(clip, {}).get("side", 0))


## Recolours a layer, keeping its shading and its dark outline:
## leather (brown), mail and mail_dark (grey iron rings), plate (bright steel), iron (dull grey),
## steel (rust turned to clean metal, for weapons).
static func _tint(src: Image, kind: String) -> Image:
	var img: Image = src.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0 or c.v < 0.16:
				continue
			var v := c.v
			match kind:
				"leather":
					c = Color.from_hsv(0.075, 0.5, v * 0.62, c.a)
				"mail", "mail_dark":
					v *= 0.68 if kind == "mail" else 0.5
					if (x + y) % 2 == 0:
						v *= 0.78  # the rings
					c = Color.from_hsv(0.6, 0.07, v, c.a)
				"plate":
					c = Color.from_hsv(0.6, 0.14, clampf((v - 0.7) * 1.8 + 0.48, 0.18, 0.78), c.a)
				"iron":
					c = Color.from_hsv(0.6, 0.05, v * 0.62, c.a)
				"steel":
					if c.s > 0.25 and (c.h < 0.11 or c.h > 0.95):
						c = Color.from_hsv(0.6, 0.07, minf(v * 1.25, 0.9), c.a)
				"gilded":  # step 23c, the named pieces: the grey metal turned to old gold, the wood and leather as drawn
					if c.s < 0.22:
						c = Color.from_hsv(0.12, 0.55, clampf(v * 1.1 + 0.05, 0.0, 0.95), c.a)
				"fine":  # step 23b, masterwork: the grey metal brighter and a little blue, the wood and leather as drawn
					if c.s < 0.22:
						c = Color.from_hsv(0.58, 0.12, clampf(v * 1.18 + 0.06, 0.0, 0.96), c.a)
			img.set_pixel(x, y, c)
	return img


static func _rgba(img: Image) -> Image:
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


## Which worn items still lack their own art, for each set: {item id: {set id: "what it borrows"}}.
## An item has its own art in a set when every layer it is drawn with exists in that set, untinted (and, for a helmet,
## is its own, not its look's: step 33f-2).
## Otherwise it is a stand-in ("bottoms-wool-trousers, mail": a layer recoloured) or has nothing to
## draw ("nothing": drawn bare). Covers chest, legs, feet and head; a people's basic pair counts only for
## that people's sets. Shields, accessories and weapons are listed by missing_other_art().
static func missing_layers() -> Dictionary:
	var out := {}
	var sets := _sets()
	var names: Array = sets.keys()
	names.sort()
	for id in GameData.ARMORS:
		var slot := GameData.item_slot(id)
		if not ["chest", "legs", "feet", "head", "barding"].has(slot):
			continue
		for set_id in names:
			var race_id := _race_of(set_id)
			if GameData.is_basic(id) and GameData.basic_pair(race_id).get(slot, "") != id:
				continue  # nobody of this people is born in it, and it is never sold or looted
			if not GameData.fits_race(id, race_id):
				continue  # an orc's armor on a man, a man's on an orc: never worn
			if not GameData.BODY_TYPES[str(GameData.race(race_id).get("body", "humanoid"))].has(slot):
				continue  # a centaur has no legs or feet to dress
			var parts := set_layers(set_id, _kind(race_id), slot, id)
			var lacking := "" if not parts.is_empty() else "nothing"
			for part in parts:
				var exists := ResourceLoader.exists("%s%s/%s.png" % [DIR, set_id, part[0]])
				if not exists:
					lacking = "nothing (%s missing)" % part[0]
				elif str(part[1]) != "" and lacking == "":
					lacking = "%s, %s" % [part[0], part[1]]
			# Step 33f-2: a helmet worn as its look's layer (a kettle hat drawn as the iron helmet) still lacks its own.
			var look := str(GameData.item(id).get("look", ""))
			if slot == "head" and lacking == "" and look != "" and look != id and parts.size() == 1 \
					and str(parts[0][0]) == "head-" + look.replace("_", "-"):
				lacking = "%s (its look's)" % parts[0][0]
			if lacking == "" and (sets[set_id].get("lent", []) as Array).has(parts[0][0]):
				lacking = "%s (the humans', cut at the waist)" % parts[0][0]
			if lacking == "" and wears_own_make(set_id, id) and not has_own_layer(set_id, id):
				lacking = "%s (their people's one look)" % parts[0][0]
			if lacking != "":
				if not out.has(id):
					out[id] = {}
				out[id][set_id] = lacking
	return out


## Gear with no PixelLab art of its own, apart from what missing_layers() covers:
## {"weapons": {id: "borrows X recoloured" | "drawn in code"}, "shields": [...], "accessories": [...]}.
static func missing_other_art() -> Dictionary:
	var weapons := {}
	for id in GameData.WEAPONS:
		if GameData.is_natural(id):
			continue
		var w: Dictionary = GameData.WEAPONS[id]
		var art := still_art(w)
		if art == "" or not ResourceLoader.exists(WEAPON_DIR + art + ".png"):
			weapons[id] = "drawn in code"
		elif still_tint(w) != "":
			weapons[id] = "%s, %s" % [art, still_tint(w)]
	var shields: Array = []
	var accessories: Array = []
	for id in GameData.ARMORS:
		match GameData.item_slot(id):
			"left_hand":
				var look := str(GameData.ARMORS[id].get("look", ""))
				var own := str(GameData.ARMORS[id].get("picture", ""))
				if not ResourceLoader.exists(WEAPON_DIR + look + "_shield.png") and (own == "" or not ResourceLoader.exists(WEAPON_DIR + own + ".png")):
					shields.append(id)  # still drawn in code
			"accessory", "hands":
				if not ResourceLoader.exists(ITEM_ICON_DIR + id + ".png"):
					accessories.append(id)  # still drawn in code
	return {"weapons": weapons, "shields": shields, "accessories": accessories}


## The race of a set ("human_male" -> human, "skeleton" -> skeleton).
static func _race_of(set_id: String) -> String:
	return set_id.get_slice("_", 0)


## The slots drawn on the body, bottom to top: trousers, then boots over them, a centaur's barding (step 45c), then the chest piece, whose skirt falls over it.
const WORN_ORDER := ["legs", "feet", "barding", "chest"]
## The PixelLab slot each of our slots' layers are named after ("top-chainmail").
const SLOT_PREFIX := {"chest": "top", "legs": "bottoms", "feet": "shoes", "head": "head"}


## The [layer, tint] pairs an item is drawn with on a body of this kind (BODY_ART), [] for none.
static func worn_layers(kind: String, id: String) -> Array:
	if id == "":
		return []
	var table: Dictionary = BODY_ART.get(kind, {})
	if not table.has(id) and not BODY_ART[""].has(id) and GameData.item(id).has("art_as"):
		id = str(GameData.item(id)["art_as"])  # step 23f: a faction's piece with no art yet wears the nearest one's layers
	return table.get(id, BODY_ART[""].get(id, []))


## The layers a set draws an item with: its own layer when it has one (named "<slot>-<item>", e.g.
## "top-chainmail", "head-sallet", or for headwear its look's, "head-closed-helmet": PixelLab art made for it, step 8d's
## missing gear, or Gemini's, step 33f-2) in place of a
## recoloured stand-in from BODY_ART or HEAD_ART; the tables' untinted entries (an orc's bone armour for any
## chest piece) are choices, not stand-ins, and stay. `slot` is the item's slot; for the head, `id` is the item.
## With `clip` (one of Gemini's action clips, step 25), the own layer only if it is drawn for that clip too: a layer cut
## from a still painting (tools/cut_still_layer.gd, 2026-12-20) has the idle, walk and hit but no action sheets yet, so
## the clip keeps the stand-in rather than losing the painted blow.
static func set_layers(set_id: String, kind: String, slot: String, id: String, clip := "") -> Array:
	if id == "":
		return []
	var parts: Array
	var own_names: Array = []
	if slot == "head":
		# Step 33f-2 (2026-12-20): a helmet's own layer ("head-sallet") first, then its look's ("head-helmet").
		var look := str(GameData.item(id).get("look", ""))
		parts = [HEAD_ART[kind][look]] if HEAD_ART.get(kind, {}).has(look) else []
		own_names.append("head-" + id.replace("_", "-"))
		if look != "" and look != id:
			own_names.append("head-" + look.replace("_", "-"))
	else:
		parts = worn_layers(kind, id)
		own_names.append("%s-%s" % [SLOT_PREFIX.get(slot, slot), id.replace("_", "-")])
	var stand_in := parts.is_empty() or parts.any(func(p): return str(p[1]) != "")
	if not stand_in and wears_own_make(set_id, id):
		own_names = own_names.slice(0, 1)  # in their own people's armor: the piece's own layer over their chosen look
		stand_in = true
	if stand_in:
		for own_name in own_names:
			if ResourceLoader.exists("%s%s/%s.png" % [DIR, set_id, own_name]):
				if clip == "" or ResourceLoader.exists("%s%s/anim/%s/%s.png" % [DIR, set_id, clip, own_name]):
					return [[own_name, ""]]
	return parts


## Is there a layer painted for this very piece on this set (not its look's, nor a stand-in)?
static func has_own_layer(set_id: String, id: String) -> bool:
	var slot := GameData.item_slot(id)
	return ResourceLoader.exists("%s%s/%s-%s.png" % [DIR, set_id, SLOT_PREFIX.get(slot, slot), id.replace("_", "-")])


## An orc, a goblin or one of the dead in a piece of their own people's: it is painted on them (2026-12-22), in place of the
## one look their people had for any (bone armour and a horned helmet, a patched jerkin and a red cap, rusty mail). Not the
## pieces that are that look (OWN_LOOKS).
const OWN_LOOKS := ["goblin_patched_jerkin", "goblin_red_cap", "grave_wrappings", "grave_cap"]


static func wears_own_make(set_id: String, id: String) -> bool:
	var maker := GameData.race_maker(_race_of(set_id))
	return maker != "" and str(GameData.item(id).get("faction", "")) == maker \
		and GameData.CUT_TO_BODY_SLOTS.has(GameData.item_slot(id)) and not OWN_LOOKS.has(id)


## Which table rows a race uses: its own, or the free peoples' ("").
static func _kind(race_id: String) -> String:
	return race_id if BODY_ART.has(race_id) else ""


static func _sets() -> Dictionary:
	if _manifest.is_empty():
		var text := FileAccess.get_file_as_string(DIR + "manifest.json")
		var parsed = JSON.parse_string(text)
		_manifest = parsed if parsed is Dictionary else {"sets": {}}
	return _manifest.get("sets", {})
