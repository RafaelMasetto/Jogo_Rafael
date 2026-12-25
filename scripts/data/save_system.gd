class_name SaveSystem
extends RefCounted
## Save files: one automatic slot and three manual ones, in JSON.
##
## The files live in user://saves, which on Windows is
## %APPDATA%\Godot\app_userdata\Lâminas de Aluguel\saves\
## The JSON is readable on purpose: you can open it in Notepad and see what was saved.
##
## What goes inside each file is assembled by Game.to_save_dict(); here it is only read
## and written, taking care not to lose the old save if something goes wrong halfway.

## Current format version. Increase it when the format changes.
## v1: first version. v2: gear (armor, helmet), stash, market, levels.
## v3: Resolve and injuries. v4: shields and talents. v5: races and each town's people.
## v6: the game in English (old Portuguese ids are translated when loading, see migrate_ids()).
## v7: generated worlds of any size: settings, climate, rivers, settlement kinds and noble houses
## (older saves load as the old 56x36 temperate map, see WorldState.from_dict()).
## v8: enemy factions and lairs (older saves get lairs when loaded; their warbands are bandits).
## v9: men and women, each with a hair look (older saves load as men), and the dagger, club, cleaver,
## hammer, flail, crossbow and goblin sickle (an older build must not drop the people who carry them).
## v10: the talent tree: 24 new talents (an older build would drop them and the points spent on them).
## v11: contracts have a deadline, the giver's id, the warband's size and faction (see Game.accept_contract;
## older contracts get a fresh deadline when loaded, see Game._upgrade_contract).
## v12: up to 3 contracts ("contracts", "next_contract_id") and several offers per board
## ("contract_offers"), each with an id; offers expire (see Game._refresh_contract_offers).
## v13: contract types (ContractTypes: "type", and "lair_id" for a lair; older contracts are against a
## warband) and "reputation_events" (a stolen treasure sold, for the reputation of step 5c).
## v14: the company's standing with each settlement and house ("reputation"; older saves work it out from
## "reputation_events", see Game._load_reputation).
## v15: the company's Glory ("glory"; older saves get 3 for each battle won).
## v16: escort contracts (ContractTypes "caravan" and "escort": "dest_id", "client" and "guards", saved as
## combatants, "ambush_id"); offers on the boards carry their client too.
## v17: valuable cargo ("cargo") and town defense: raids ("raid_cell", "raid_day" on a warband) and sacked
## settlements ("sacked_until").
## v18: seven gear slots: each combatant's "equipment" (slot -> item) instead of "weapon_id", "body_id",
## "head_id" and "shield_id" (older saves load into the new slots, see Combatant.from_dict).
## v19: legs and feet are items (trousers, boots and better ones); older saves give everyone their race's basic
## pair (see Combatant.from_dict).
## v20: accessories (bone amulet, silver ring, bronze medallion): an older build must not drop them.
## v21: no classes (step 12a): each combatant's "background_id" and "kit_id" instead of "class_id"; the company's
## swordsmen and spearmen load as retired mercenaries and archers as hunters, stats kept (see Combatant.from_dict).
## v22: traits (step 12b): each combatant's "traits"; older saves roll them on load, seeded by the name (see
## Combatant.from_dict).
## v23: Prowess (step 12c): each company member's "prowess"; older saves roll it on load, seeded by the name.
## v24: skills instead of talents (step 12d): "skills", "skill_points" (older saves' "talents" and "talent_points" are
## read too) and each company member's own "skill_pool"; older saves draw a pool on load, seeded by the name.
## v25: the company's mood (step 15a): each member's "mood" (older saves start everyone at Mood.START) and the game's
## "last_town_day" (older saves: the day of the save).
## v26: events (step 15b): "event_days" (the day each event last came), "days_since_event" and the events' own dice
## ("event_rng_seed", "event_rng_state"); older saves have had no event yet.
## v27: the company's people (step 15c): each member's "joined_day" (older saves: 1), the members "away" for a while
## (saved as combatants), "town_visits", "flags" and "event_people" (who each once-each event was about); older saves
## have nobody away and none of the rest yet.
## v28: chains (step 15d): the deserters "kept" in case they come back (saved as combatants, with the day they left),
## and for each one "away" the day they "left" and whether their return is "due"; older saves keep nobody, and those
## away count as having left 20 days before their day.
## v29: Endurance (step 19a): each combatant's "endurance"; older saves roll it on loading, on dice seeded by the
## name (the same each time), and a level up already rolled gets its Endurance roll.
## v30: the skill tree's new shape (step 18a): levels to 99, skill tiers 1 to 8, pools of whole branches, and each
## combatant's "skill_tree" (GameData.SKILL_TREE_VERSION); a company member saved on an older tree gets every skill
## point back on loading and draws a new pool, on dice seeded by the name (Combatant.reset_skills).
## v31: traits with two sides (step 22a): the old common traits become the new ones (GameData.OLD_TRAITS; one that went
## for good is replaced by another, on dice seeded by the name, its Health or AP undone), and each combatant's "grudge",
## "home_region" and "days_from_home" (older saves: no grudge, home where the company is when it loads).
## v32: backgrounds of our world (step 22b): the old ones become the new (GameData.OLD_BACKGROUNDS), stats, traits, gear
## and skills as they were.
## v33: growing by doing (step 22c): each combatant's "practice", "practice_deeds" and "level_lessons"; older saves have
## no practice yet, and a level up waiting to be spent gets its two lessons on dice seeded by the name.
## v34: the weapon types' skill branches of eight tiers (step 18b): new skill ids and a "crossbows" branch; a company member
## saved on the tree of before gets every skill point back and draws a new pool (GameData.SKILL_TREE_VERSION 3, as in v30).
## v35: the fighting styles' branches of eight tiers (step 18c), as v34: every skill point back, a new pool
## (GameData.SKILL_TREE_VERSION 4).
## v36: a weapon in the left hand ("equipment", "left_hand": an older build would drop it) and the Two weapons branch (step
## 18d, GameData.SKILL_TREE_VERSION 5): every skill point back and a new pool, as v34. Whoever comes back without the skill
## for the weapon in their left hand finds it in the stash.
## v37: the skills that give actions (step 18e, GameData.SKILL_TREE_VERSION 6): every skill point back and a new pool.
## v38: the roles' branches of eight tiers (step 18f, GameData.SKILL_TREE_VERSION 7): every skill point back and a new pool;
## the Health Second wind gave before is taken back (GameData.OLD_SKILL_STATS).
## v39: the backgrounds' and races' skills (step 18g, GameData.SKILL_TREE_VERSION 8): the same, and the Health five of the old ones
## gave is taken back.
## v40: the backgrounds' new actions and the Wind rider (step 18g-2, GameData.SKILL_TREE_VERSION 9): the same.
## v41: armor that wears down (step 20a-1): each fighter's "armor_wear" (slot -> armor points lost) and the stash's
## "stash_wear" (item id -> the points lost of each worn copy); older saves' pieces are whole.
## v42: the armor branches of eight tiers and Medium armor (step 20a-3, GameData.SKILL_TREE_VERSION 10): every point back and a
## new pool, as with the trees before.
## v43: lasting injuries (step 20d): each fighter's "scars" (GameData.LASTING_INJURIES ids, their penalty already in the
## stats); older saves have none.
## v44: the surgeon (step 20e): an injury's "treated" (already halved by a surgeon); older saves' injuries are untreated.
## v45: named pieces (step 23c): the game's "found_uniques" (each found once); older saves have found none, and an older
## build must not drop the named pieces a company carries.
## v46: the bag and the usable item (step 23h-1): each fighter's "bag" ([{"id", "lost"}]) and an eighth slot, "usable", in
## "equipment"; older saves load with both empty, and an older build would drop what the bags hold.
## v47: quivers (step 23h-2): a bow or a crossbow shoots only with its arrows or bolts in the usable slot; the company's
## archers of an older save get the plain quiver as it loads (Game.apply_save_dict).
## v48: the contract givers (step 28a): each settlement's "giver" ({"name", "female", "role", "personality"}, Givers);
## older saves roll each one on dice seeded by the settlement's name and place, the giver it would have had.
## v49: signed contracts (step 28b): a contract's "signature" (the captain's strokes, SignaturePad.to_save); older saves'
## contracts were taken unsigned.
## v50: the negotiation table (step 28c): an offer's "deal" (Deal: the gold on the table, the giver's hidden limits and
## patience, the rounds, the terms granted) and a contract's "advance" (the gold paid at signing); older saves have none.
## v51: the company's supplies (step 30a): "supplies" (Supplies entries: kind, units, spoils); older saves' companies are
## given what a new one sets out with (Supplies.START).
## v52: hunger (step 30b): each fighter's "hungry_days", the campaign's "food_log" (the kinds of food eaten each of the
## last nights) and "food_warning"; older saves: everyone fed, no nights remembered.
## v53: the company's beasts of burden (step 30e): "beasts" (the mule, the cart); older saves have none.
## v54: contracts and offers may hold "supplies" (granted at the table, step 30f-3) and "in_kind" (a village's pay
## in kind); older ones have neither.
## v55: armor points tripled (step 33b-1, GameData.ARMOR_SCALE): older saves' armor wear (worn, in bags, in the stash) is
## tripled with them, so each piece is as worn as it was.
## v56: a hands slot (gloves and gauntlets, step 33e): "equipment" may hold "hands"; older saves have it empty.
## v57: warbands by step (step 33g): the orcs carry no bows; older saves' orc bows become orc throwing weapons of their
## grade (an orc axe in a weapon hand) and their orc archers spear hurlers (GameData.ORC_BOW_IDS, migrate_orc_bows).
## v58: settlements' attachments and stores (step 32a, Trade): each town's "attachments", "stores", "seen" and "seen_day",
## the world's "carts"; older saves get their attachments from the map, and a month of trade behind them.
## v59: the merchants' carts on the map (step 32b, TradeCart): "carts" with their place, path, merchant, attacker and contract;
## a warband's "prey", "sated_until" and "booty"; older saves' carts start at home, their warbands with none.
## v60: trouble at the attachments (step 32c): a town's attachments may hold "burnt_until" and "held_by", a warband
## "place_town", "place_index", "place_deed", "place_left" and "at_place", the world its "news", an offer or contract its
## "place" (clear) or "ware" and "units" (bring); older saves have none.
## v61: the company's "kit" (step 32d, Gifts.KIT) and a town's "blade_sold"; older saves have none.
## v62: trade goods and valuables (step 32f, Goods): the company's "goods", a town's "goods", "goods_day" and "glut"; older saves
## have none.
## v63: the day of the last ambush (step 36c, Ambush.GAP_DAYS): "last_ambush"; older saves had none.
## v64: the night watch (step 36d): the game's "watch" (places in the company; none: the freshest by themselves) and "watch_night", each
## fighter's "last_watch" and "tired_until", a lair's "on_guard_until"; older saves: nobody has watched yet.
## v65: a warband's "wary_until" (step 36e: it saw through the company's ambush); older saves' bands are not.
## v66: playing together (step 40a): the campaign's "players" (their names; none: somebody plays alone) and each fighter's
## "player"; older saves are played alone.
## v67: warbands and garrisons that scale with the company (step 44a, BandSize): each one's "size", "share", "own" and "numbered"; older saves' keep
## the fighters they had (new ones scale).
## v68: what settlements have (step 42a, Facilities): each one's "wealth", "facilities" and "heard"; an older save draws them from the land, the same
## every time. Its towns' surgeons are drawn too: some have none now.
## v69: the company's animals (step 43a, Pets): a fighter's "pet", the resting "pets", a town's "kennel" and "kennel_day"; older saves have none.
## v70: the arms shops (step 42b): a town's "shops" and its market's "find"; older saves' shops lay out their first stock on the next visit.
## v71: the animals' collars and coats (step 43b): "trappings"; older saves' wear none.
## v72: the animals grow (step 43c): their levels, XP and skills are the fields the people have; older saves' animals begin at level 1.
## v73: body and soul (step 42c): a fighter's "blessed", the names of the fallen no mass has been said for ("unmourned"), "bathed_day", a town's "alms_day"; older saves:
## nobody is blessed, and nobody is waiting to be mourned.
## v74: money, stables and training (step 42d): a town's "orders", "orders_day", "hall" and "hall_day", and the "xp" somebody away is being taught; older saves' trophy
## houses and halls lay out their first on the next visit.
## v75: taming (step 43d, Taming): the "cage", the "young", the settlements that paid to see a beast dance ("danced"), a fighter's "second_pet" and an animal's
## "raised"; older saves have none, and their hunters and trappers learn Handling too.
## v76: the monsters on the leash (step 43e): "gate_days" and "stare_days", when each settlement last took notice of them; older saves have none.
## v77: wealth that moves (step 42e, Fortunes): a town's "roots", "fortune", "fortune_day", "works", "shut", "seen_places" and "seen_wealth"; older saves' settlements
## begin from the wealth and the places they have.
## v78: the fighting pit (step 42f, Pit): a town's "bouts", "pit_day" and "pit_fought"; older saves' pits lay out their first bouts on the next visit.
## v79: the peoples' own animals (step 43f): four kinds more in "pet", "pets" and a town's "kennel", which an older game would drop; older saves need nothing.
## v80: the centaurs' own slots (step 45a): "barding" and "hooves" in their gear; an older save's centaurs get plain shoes and no barding.
## v81: swamps (step 41d): a new terrain value (5) in the world's "terrain" and "swamps" in its settings; an older save's land has none.
## v82: the Chudo-Yudo (step 46d, Kalinov): "kalinov", where one is and how far it has got; older saves have none, and the first may come once the company is strong enough.
const SAVE_VERSION := 82
## Saves from this version on are still read (new fields get default values).
const MIN_SAVE_VERSION := 1
const AUTOSAVE := "autosave"
const MANUAL_SLOTS := ["slot_1", "slot_2", "slot_3"]
## First version with English ids.
const ENGLISH_IDS_VERSION := 6

## Save folder. Tests switch it with --save-dir=... so they don't touch the real saves.
static var save_dir := "user://saves"


static func all_slots() -> Array:
	return [AUTOSAVE] + MANUAL_SLOTS


static func slot_path(slot: String) -> String:
	return save_dir.path_join(slot + ".json")


static func slot_label(slot: String) -> String:
	if slot == AUTOSAVE:
		return Loc.t("Autosave")
	var i := MANUAL_SLOTS.find(slot)
	return Loc.t("Slot %d") % (i + 1) if i >= 0 else slot


## "Day 3 · 350 gold · 4 mercenaries", in the current language.
static func summary_text(day: int, gold: int, members: int) -> String:
	return Loc.t("Day %d · %d gold · %d %s") % [day, gold, members,
		Loc.t("mercenary") if members == 1 else Loc.t("mercenaries")]


## A save's summary in the current language (older saves only have the text written when saving).
static func summary(meta: Dictionary) -> String:
	if not meta.has("day"):
		return str(meta.get("summary", ""))
	return summary_text(int(meta["day"]), int(meta.get("gold", 0)), int(meta.get("members", 0)))


## Writes to a temporary file and only then swaps it for the final one:
## if the game closes in the middle of saving, the previous save stays whole.
static func write(slot: String, data: Dictionary) -> bool:
	var err := DirAccess.make_dir_recursive_absolute(save_dir)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("Could not create the save folder: %s" % save_dir)
		return false
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Could not write %s (error %d)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(data, "\t", false, true))
	var write_error := f.get_error()
	f.close()
	if write_error != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	return DirAccess.rename_absolute(tmp, path) == OK


## Reads a save. Returns {} if the file does not exist, is corrupted or is from another version.
## Saves from before version 6 come back with their Portuguese ids already translated.
static func read(slot: String) -> Dictionary:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_warning("Corrupted save: %s (line %d: %s)" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	var data = json.data
	if not data is Dictionary:
		return {}
	var meta = data.get("meta")
	if not meta is Dictionary:
		return {}
	var version := int(meta.get("version", 0))
	if version < MIN_SAVE_VERSION or version > SAVE_VERSION:
		return {}
	if version < ENGLISH_IDS_VERSION:
		data = migrate_ids(data)
	if version < ORC_BOWS_GONE_VERSION:
		data = migrate_orc_bows(data)
	return data


## Step 33g: the save version from which the orcs carry no bows.
const ORC_BOWS_GONE_VERSION := 57


## Step 33g: an old save's orc bows and orc archers, anywhere in it (GameData.ORC_BOW_IDS); a bow in someone's weapon hand
## becomes an orc axe of its grade (a thrown weapon is only held in the left hand).
static func migrate_orc_bows(value, key := ""):
	if value is Dictionary:
		var out := {}
		for k in value:
			out[k] = migrate_orc_bows(value[k], str(k))
		return out
	if value is Array:
		return value.map(func(v): return migrate_orc_bows(v))
	if value is String:
		if key == "right_hand" and GameData.ORC_BOW_IN_HAND.has(value):
			return GameData.ORC_BOW_IN_HAND[value]
		return GameData.ORC_BOW_IDS.get(value, value)
	return value


## Translates the Portuguese ids of an old save (GameData.LEGACY_IDS), anywhere in it:
## the company, the stash, the towns (market, recruits, people), the warbands and the contracts.
## Ids are matched whole and lowercase, so names and log lines are left alone.
## Town names are translated too (GameData.LEGACY_TOWN_NAMES).
static func migrate_ids(value):
	if value is Dictionary:
		var out := {}
		for key in value:
			var new_key = GameData.LEGACY_IDS.get(key, key) if key is String else key
			out[new_key] = migrate_ids(value[key])
		return out
	if value is Array:
		return value.map(func(v): return migrate_ids(v))
	if value is String:
		if GameData.LEGACY_IDS.has(value):
			return GameData.LEGACY_IDS[value]
		return GameData.LEGACY_TOWN_NAMES.get(value, value)
	return value


## Save summary to show on screen (date, day, gold...). Empty if there is no save.
static func info(slot: String) -> Dictionary:
	return read(slot).get("meta", {})


static func exists(slot: String) -> bool:
	return not info(slot).is_empty()


## The most recently saved slot, or "" if there is none.
static func latest_slot() -> String:
	var best := ""
	var best_time := -1.0
	for slot in all_slots():
		var meta := info(slot)
		if meta.is_empty():
			continue
		var t := float(meta.get("saved_unix", 0.0))
		if t > best_time:
			best_time = t
			best = slot
	return best


static func delete(slot: String) -> void:
	if FileAccess.file_exists(slot_path(slot)):
		DirAccess.remove_absolute(slot_path(slot))


# ------------------------------------------------------------------ conversions to JSON
# JSON only knows numbers, text, lists and dictionaries: vectors become [x, y] lists.

static func vec_to_array(v: Vector2) -> Array:
	return [v.x, v.y]


static func array_to_vec(a) -> Vector2:
	if a is Array and a.size() >= 2:
		return Vector2(float(a[0]), float(a[1]))
	return Vector2.ZERO


static func cell_to_array(c: Vector2i) -> Array:
	return [c.x, c.y]


static func array_to_cell(a) -> Vector2i:
	if a is Array and a.size() >= 2:
		return Vector2i(int(a[0]), int(a[1]))
	return Vector2i.ZERO


## List of points -> [x0, y0, x1, y1, ...] (accepts Array or PackedVector2Array).
static func points_to_array(points) -> Array:
	var out: Array = []
	for p in points:
		var v: Vector2 = p
		out.append(v.x)
		out.append(v.y)
	return out


static func array_to_points(a) -> Array:
	var out: Array = []
	if not a is Array:
		return out
	for i in range(0, a.size() - 1, 2):
		out.append(Vector2(float(a[i]), float(a[i + 1])))
	return out


## An offer or contract coming from JSON: ids and values become integers again.
static func clean_offer(d) -> Dictionary:
	if not d is Dictionary or d.is_empty():
		return {}
	var out: Dictionary = d.duplicate()
	for key in ["party_id", "reward", "tier", "leagues", "direction", "days", "town_id", "accepted_day", "due_day",
			"done_day", "army_size", "est_tier", "est_size", "id", "posted_day", "expires_day", "lair_id", "treasure",
			"sale", "captives", "change", "house_id", "day", "house_change", "dest_id", "guard_count", "ambush_id", "cargo",
			"advance", "cart", "units"]:
		if out.has(key):
			out[key] = int(out[key])
	for key in ["supplies", "in_kind"]:  # step 30f-3: supplies at signing, pay in kind (version 54)
		if out.has(key):
			var goods := {}
			if out[key] is Dictionary:
				for id in out[key]:
					if Supplies.is_kind(str(id)) and int(out[key][id]) > 0:
						goods[str(id)] = int(out[key][id])
			if goods.is_empty():
				out.erase(key)
			else:
				out[key] = goods
	if out.has("deal"):  # step 28c: an offer's talk at the table
		out["deal"] = Deal.clean(out["deal"])
		if out["deal"].is_empty():
			out.erase("deal")
	if out.has("done"):
		out["done"] = bool(out["done"])
	return out
