class_name BattleRecord
extends RefCounted
## Step 40c (docs/coop.md): a battle written down so that it can be played again, here or on another PC, and come out the same:
## how it started, the orders given, and at the end of each turn a fingerprint of everything the rules read. Played
## again (BattleReplay), the first fingerprint that differs says when the two came apart and in what.
##
## The start is plain data, taken from the campaign before the battle changes anything (take), and put back by restore: the same that a
## friend's PC will be sent.

const FORMAT := 1
## Where the last battle played by hand is kept.
const LAST_PATH := "user://last_battle.json"

## The tester options that change a battle (Game's variables), kept as they were.
const OPTIONS := ["autoplay", "autoplay_rounds", "debug_retreat_round", "debug_plain_ai", "debug_no_fog", "debug_no_hiding",
	"debug_no_company_hiding", "debug_flasks", "debug_allies", "debug_skills", "debug_company_level", "debug_company_size", "debug_band_size", "debug_pets", "debug_cage", "debug_company_gear",
	"debug_company_armor", "debug_vip", "debug_battle_climate", "debug_battle_terrain", "debug_battle_hour", "debug_ambush",
	"debug_laid", "debug_camp", "debug_enemy_faction", "debug_enemy_tier", "debug_players", "debug_chudo"]
## What a battle reads of Game.pending_battle, besides its allies and who must survive.
const BATTLE_KEYS := ["battle_seed", "terrain", "climate", "faction", "ambush", "laid", "camp", "enemies", "tier", "party_name",
	"allies_from", "allies_kind", "loot", "valuables", "stayed", "cage", "bout", "chudo", "finger"]
## A fighter's variables that are only drawn, or only this player's own (what they picked, what they see of a mark).
const NOT_RULES := ["data", "sprite", "portrait", "anim", "pose", "rest_y", "highlighted", "active", "picked", "low_seen", "low_from",
	"low_why", "on_moved"]

var start := {}
var orders: Array = []
## One a turn: {"round", "unit", "orders": how many had been given, "parts": {part: hash}}, only the parts that changed since the one before:
## two battles that were the same until now have changed alike, so nothing is lost.
var prints: Array = []
## The same in words, for the report of a difference; not written to the file.
var texts: Array = []
var _last := {}


# ------------------------------------------------------------------ the start

## How the battle about to begin starts. "dice": the battle's seed.
static func take(dice: int, campaign: bool) -> Dictionary:
	var s := {"seed": str(dice), "campaign": campaign, "options": {}, "players": Game.players.duplicate()}
	for name in OPTIONS:
		s["options"][name] = Game.get(name)
	if not campaign:
		return s
	var battle := {}
	for key in BATTLE_KEYS:
		if Game.pending_battle.has(key):
			battle[key] = Game.pending_battle[key]
	battle["region"] = Game.region_here() if not Game.pending_battle.has("region") else Game.pending_battle["region"]
	var allies: Array = Game.pending_battle.get("allies", [])
	battle["allies"] = allies.map(func(a): return {"sheet": a.to_dict()} if a is Combatant else a)
	battle["vip"] = allies.find(Game.pending_battle.get("vip")) if Game.pending_battle.get("vip") != null else -1
	s["battle"] = battle
	var ours := Game.going()  # step 44d: whoever guards the camp has no part in it
	s["company"] = ours.map(func(m): return m.to_dict())
	s["watch"] = Game.watchers().filter(func(m): return ours.has(m)).map(func(m): return ours.find(m))
	s["days"] = Game.time_days
	# The named pieces that cannot turn up again (Game.pick_unique): found before, or in the stash.
	s["uniques"] = Game.found_uniques.duplicate()
	s["stash"] = Game.stash.filter(func(id): return GameData.is_unique(id))
	return s.duplicate(true)


## Puts a start back, in place of the campaign that is open: the next battle to begin is that one.
static func restore(s: Dictionary) -> void:
	s = s.duplicate(true)
	var options: Dictionary = s.get("options", {})
	for name in OPTIONS:
		if options.has(name):
			var was = Game.get(name)
			Game.set(name, int(options[name]) if was is int else options[name])
	Game.players = Players.clean(s.get("players"))
	Game.pending_battle = {}
	if not s.get("campaign", false):
		Game.debug_seed = str(s["seed"]).to_int()
		return
	Game.world = null
	Game.staying = []
	Game.company = s["company"].map(func(d): return Combatant.from_dict(d))
	Game.time_days = float(s["days"])
	Game.found_uniques = s["uniques"]
	Game.stash = s["stash"]
	Game.watch = s["watch"].map(func(i): return Game.company[int(i)])
	Game.watch_auto = false
	var battle: Dictionary = s["battle"]
	battle["allies"] = battle["allies"].map(func(a): return Combatant.from_dict(a["sheet"]) if a.has("sheet") else a)
	var vip := int(battle["vip"])
	battle.erase("vip")
	if vip >= 0:
		battle["vip"] = battle["allies"][vip]
	Game.pending_battle = battle


## Step 40d: whether what another PC sent can be a battle's start: every field of its type, none too long.
static func can_start(s) -> bool:
	if not s is Dictionary or s.get("campaign") != true or not str(s.get("seed")).is_valid_int() or not s.get("options") is Dictionary \
			or not s.get("battle") is Dictionary or not s.get("company") is Array or s["company"].is_empty() or s["company"].size() > Game.MOST_TOLD:
		return false
	for name in s["options"]:
		if OPTIONS.has(name) and not _alike(s["options"][name], Game.get(name)):
			return false
	for key in ["watch", "uniques", "stash", "players"]:
		if not s.get(key) is Array or s[key].size() > 200:
			return false
	var b: Dictionary = s["battle"]
	if not b.get("enemies") is Array or b["enemies"].is_empty() or b["enemies"].size() > Game.MOST_TOLD or not b["enemies"].all(func(k): return GameData.KITS.has(k)) \
			or not b.get("allies") is Array or b["allies"].size() > 40 or not b["allies"].all(func(a): return a is Dictionary):
		return false
	for key in ["battle_seed", "region", "vip"]:
		if not (b.get(key) is float or b.get(key) is int):
			return false
	if not (b.get("stayed", 0) is float or b.get("stayed", 0) is int):
		return false
	if int(b["vip"]) >= b["allies"].size() or not (s.get("days") is float or s.get("days") is int) \
			or not s["watch"].all(func(i): return (i is float or i is int) and i >= 0 and i < s["company"].size()):
		return false
	var bout = b.get("bout")  # step 42f
	if b.has("bout") and (not bout is Dictionary or sheet_from_afar(bout.get("foe")) == null or not (bout.get("animal") is float or bout.get("animal") is int)):
		return false
	if b.has("bout") and int(bout["animal"]) > 0 and not s["company"][0].has("pet" if int(bout["animal"]) == 1 else "second_pet"):
		return false
	var people: Array = s["company"] + b["allies"].filter(func(a): return a.has("sheet")).map(func(a): return a["sheet"])
	return people.all(func(d): return sheet_from_afar(d) != null)


static func _alike(a, b) -> bool:
	return typeof(a) == typeof(b) or ((a is float or a is int) and (b is float or b is int))


## A fighter's sheet from another PC, or null if it is none. The names are only shown: without markup.
static func sheet_from_afar(d) -> Combatant:
	if not d is Dictionary or not d.get("display_name") is String or not d.get("equipment") is Dictionary or not GameData.RACES.has(d.get("race_id")):
		return null
	for key in d:
		if d[key] is String and d[key].length() > 200:
			return null
	d["display_name"] = Net.clean_text(d["display_name"], 60)
	return Combatant.from_dict(d)


# ------------------------------------------------------------------ the fingerprint

## At the end of a turn (and before the first, and at the battle's end).
func note_print(b: Battle) -> void:
	var said := parts_of(b)
	var parts := {}
	for key in said:
		var sum := str(said[key]).md5_text().left(8)
		if _last.get(key) != sum:
			parts[key] = sum
			_last[key] = sum
	prints.append({"round": b.round_number, "unit": b.current.number if b.current != null else 0, "orders": orders.size(), "parts": parts})
	texts.append(said)


## Everything the rules read, in words: the dice, the field, what counts afterwards, and each fighter who ever stood on it.
static func parts_of(b: Battle) -> Dictionary:
	var out := {"dice": str(b.rng.state)}
	var g := b.grid
	out["field"] = _plain({"round": b.round_number, "state": b.state == Battle.State.ENDED, "queue": b.turn_queue, "units": b.units,
		"revealed": b.revealed, "last_seen": b.last_seen, "moved": b._moved_at, "combed": b._combed, "seen": b.seen_cells.size(),
		"enemy_seen": b.enemy_seen_cells.size(), "roused": b._garrison_roused, "escaped": b._escaped, "retreat": b._retreating,
		"blocked": g.blocked, "snares": g.snares, "banners": g.banners, "ground": g.ground, "smoke": g.smoke, "fire": g.fire,
		"bones": b.mech.bones, "fallen": b.mech.fallen, "deep": b.mech.deep_snares}, b)
	if not g.mud.is_empty():  # step 41d (only then, so battles recorded before it still compare)
		out["mud"] = _plain(g.mud, b)
	out["deeds"] = _plain({"xp": b._xp, "deeds": b._deeds, "practice": b._practice, "bounty": b._bounty, "vip": b._vip_fallen, "caught": b.caught}, b)
	for u in b.numbered:
		if is_instance_valid(u):
			out["fighter %d" % u.number] = _fighter(u, b)
	return out


static var _rules_vars: Array = []
static var _plain_values := {}


## What is not as on a fighter just made, so that a line stays short enough to read.
static func _fighter(u: BattleUnit, b: Battle) -> String:
	if _rules_vars.is_empty():
		var fresh := BattleUnit.new()
		for p in (fresh.get_script() as Script).get_script_property_list():
			var name := str(p["name"])
			if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and not name.begins_with("_") and not NOT_RULES.has(name):
				_rules_vars.append(name)
				_plain_values[name] = _plain(fresh.get(name), b)
		fresh.free()
	var said: Array = []
	for name in _rules_vars:
		var value := _plain(u.get(name), b)
		if value != _plain_values[name]:
			said.append("%s=%s" % [name, value])
	var sheet := u.data.to_dict()
	sheet.erase("display_name")  # each PC writes the enemies' names in its own language
	var worn: Array = []
	for slot in GameData.GEAR_SLOTS:  # in the slots' order: a sheet read back has put its gear on in another
		if u.data.gear(slot) != "":
			worn.append(u.data.gear(slot))
	for key in ["equipment", "armor_wear"]:
		sheet[key] = var_to_str(_sorted(sheet[key]))
	return "%s hp=%d | %s | sheet %s" % [" ".join(said), u.data.hp, ", ".join(worn), str(sheet).md5_text().left(8)]


static func _sorted(d: Dictionary) -> Dictionary:
	var keys := d.keys()
	keys.sort()
	var out := {}
	for k in keys:
		out[k] = d[k]
	return out


## A value in words that mean the same on every PC: a fighter is their number.
static func _plain(value, b: Battle) -> String:
	if typeof(value) == TYPE_OBJECT:
		if not is_instance_valid(value):
			return "gone"
		if value is BattleUnit:
			return "#%d" % value.number
		if value is Combatant:
			var whose := b.numbered.filter(func(u): return is_instance_valid(u) and u.data == value)
			return "#%d" % whose[0].number if not whose.is_empty() else "?"
		return "?"
	if value is Array:
		return "[%s]" % ", ".join(value.map(func(v): return _plain(v, b)))
	if value is Dictionary:
		return "{%s}" % ", ".join(value.keys().map(func(k): return "%s: %s" % [_plain(k, b), _plain(value[k], b)]))
	return str(value)


## What differs between two fingerprints ([] = the same).
static func differences(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	for key in ["round", "unit", "orders"]:
		if int(a.get(key, -1)) != int(b.get(key, -1)):
			out.append(key)
	var pa: Dictionary = a.get("parts", {})
	var pb: Dictionary = b.get("parts", {})
	for key in pa:
		if pa[key] != pb.get(key):
			out.append(key)
	for key in pb:
		if not pa.has(key):
			out.append(key)
	return out


# ------------------------------------------------------------------ the file

func to_dict() -> Dictionary:
	return {"format": FORMAT, "rules": rules_version(), "start": start, "orders": orders, "prints": prints}


func write(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict(), "", false, true))
	return f.get_error() == OK


## A record read from a file, or {} if it is none.
static func read(path: String) -> Dictionary:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not data is Dictionary or int(data.get("format", 0)) != FORMAT or not data.get("start") is Dictionary \
			or not data.get("orders") is Array or not data.get("prints") is Array:
		return {}
	return data


static var _version := ""
## Step 40d: the rules' version, put into a built copy by tools/build_release.ps1.
const BUILT_WITH := "res://rules_version.txt"


## The rules this game plays by, in a few letters: two PCs with other rules cannot play the same battle. Made from the scripts
## of the battle and its data, whatever the line endings git gave them.
static func rules_version() -> String:
	if _version == "" and not FileAccess.file_exists("res://scripts/battle/battle.gd"):
		_version = FileAccess.get_file_as_string(BUILT_WITH).strip_edges()  # a copy built for playing has no sources: it brings the number
	if _version == "":
		var all: Array = []
		for dir in ["res://scripts/battle/", "res://scripts/data/", "res://scripts/net/"]:
			for file in DirAccess.get_files_at(dir):
				if file.ends_with(".gd") or file.ends_with(".gdc"):
					all.append(dir + file)
		all.sort()
		var sums: Array = all.map(func(p): return p.get_file() + (FileAccess.get_file_as_string(p).replace("\r", "").md5_text() if p.ends_with(".gd") \
			else FileAccess.get_md5(p)))
		_version = "".join(sums).md5_text().left(10)
	return _version
