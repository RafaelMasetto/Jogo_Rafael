class_name Facilities
extends RefCounted
## Step 42a (docs/facilities.md): what a settlement has besides the basics of its kind: the places drawn for it when the world is made, as many as
## its kind and its wealth have room for, likelier where the land and the people suit them. (The design calls them houses; here that word is
## the noble families'.)
##
## Always there, by kind, and so in none of this: the tavern, the inn, the market or the quartermaster, the contract board; a smith who mends in towns and cities; a
## surgeon in cities and castles (Game.has_smith, Game.has_surgeon).

enum Wealth { POOR, GETTING_BY, WELL_OFF, RICH }
const WEALTH_NAMES := ["Poor", "Getting by", "Well off", "Rich"]
## How many places a settlement has room for, by its wealth.
const ROOM := {"village": [0, 0, 1, 2], "town": [2, 3, 4, 5], "city": [4, 5, 6, 7], "castle": [1, 2, 2, 3]}
## What makes a settlement rich: a throw of the dice, the ways that meet there (each, up to four) and the best of the wares it makes;
## the points each word begins at.
const PER_WAY := 0.12
const WARE_WORTH := {"iron": 0.3, "cloth": 0.25, "hides": 0.15, "herbs": 0.15, "timber": 0.1, "meat": 0.05, "fish": 0.05, "grain": 0.0}
const WEALTH_FROM := [0.0, 0.52, 0.98, 1.32]
## A kind already standing in the world is less likely to be drawn again: its weight over 1 and this for each.
const AGAIN := 0.6

## "in": the kinds of settlement it may stand in; "weight": how often; "wares", "races", "regions": times as likely where those are.
## "open": whether it has a window yet: all of them, since 42f. (A kind without it is drawn with the rest and saved, and nobody is told of it: so the
## campaigns of 42a to 42e never had to be drawn again.)
const KINDS := {
	"weaponsmith": {"name": "Weaponsmith", "in": ["town", "city", "castle"], "weight": 1.2, "wares": {"iron": 2.5}, "races": {"dwarf": 1.8}, "open": true},
	"armourer": {"name": "Armourer", "in": ["town", "city", "castle"], "weight": 1.0, "wares": {"iron": 2.5}, "races": {"dwarf": 1.6}, "regions": {"heartlands": 1.4}, "open": true},
	"leatherworker": {"name": "Leatherworker", "in": ["village", "town", "city"], "weight": 1.1, "wares": {"hides": 2.5, "cloth": 1.6}, "open": true},
	"bowyer": {"name": "Bowyer", "in": ["village", "town", "city", "castle"], "weight": 0.9, "wares": {"timber": 2.2}, "races": {"elf": 1.8, "winged": 1.6}, "open": true},
	"surgeon": {"name": "Surgeon", "in": ["village", "town"], "weight": 5.0, "wares": {"herbs": 2.0}, "open": true},
	"church": {"name": "Church", "in": ["village", "town", "city", "castle"], "weight": 1.2, "regions": {"heartlands": 1.6, "south": 1.5}, "open": true},
	"bathhouse": {"name": "Bathhouse", "in": ["town", "city"], "weight": 0.8, "regions": {"south": 2.0, "desert": 2.0}, "open": true},
	"alchemist": {"name": "Alchemist", "in": ["town", "city"], "weight": 0.8, "wares": {"herbs": 2.2}, "regions": {"desert": 1.8}, "open": true},
	"training_ground": {"name": "Training ground", "in": ["town", "city", "castle"], "weight": 0.8, "castle": 2.5, "open": true},
	"kennel": {"name": "Kennel", "in": ["village", "town", "city", "castle"], "weight": 1.1, "wares": {"meat": 2.0}, "regions": {"north": 1.7, "east": 1.7}, "open": true},
	"stables": {"name": "Stables", "in": ["village", "town", "city", "castle"], "weight": 1.0, "wares": {"meat": 1.8}, "races": {"centaur": 2.0}, "open": true},
	"trophy_house": {"name": "Trophy house", "in": ["town", "city"], "weight": 0.8, "wares": {"hides": 1.6}, "open": true},
	"merchants_hall": {"name": "Merchants' hall", "in": ["town", "city"], "weight": 0.8, "ways": 0.35, "open": true},
	"goldsmith": {"name": "Goldsmith", "in": ["town", "city"], "weight": 0.6, "wealth": 0.5, "open": true},
	"fighting_pit": {"name": "Fighting pit", "in": ["town", "city"], "weight": 0.6, "regions": {"south": 1.8, "east": 1.8}, "open": true},
}
## Step 42b: the arms shops: what each is made of for the most part (with none of it there, little is laid out), and whether it sells Common pieces too,
## its kinds being few.
const TRADES := {
	"weaponsmith": {"ware": "iron"},
	"armourer": {"ware": "iron"},
	"leatherworker": {"ware": "hides", "common": true},
	"bowyer": {"ware": "timber", "common": true},
	"alchemist": {"ware": "herbs"},  # step 42c: its flasks (Town.refresh_shop)
	"goldsmith": {"ware": "", "common": true},  # step 42d: the accessories
}
## The legs, feet and hands that are leather, or leather with a little iron on it: the leatherworker's; the mail and plate ones are the armourer's.
const LEATHER_PIECES := ["leather_leggings", "splinted_leggings", "hobnailed_boots", "iron_toed_boots", "splinted_boots", "leather_gloves", "riveted_gloves"]
## The settlement where a campaign begins (the first of the list) has one of these, so that a new company can arm itself.
const AT_THE_START := ["weaponsmith", "leatherworker"]


## Gives every settlement its wealth and its places. The dice come from the land itself, so the same world always has the same ones, and an
## older save gets them when it is loaded, the same each time. Every kind stands once at least, where there is room for them all; no
## settlement has two alike.
static func draw(w: WorldState) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([w.terrain, w.towns.map(func(t): return t.cell), "facilities"])
	var room := {}
	var count := {}
	for id in KINDS:
		count[id] = 0
	for t in w.towns:
		t.wealth = first_wealth(w, t, dice)
		t.facilities = []
		room[t.id] = int(ROOM[t.kind][t.wealth])
	var put := func(t: Town, id: String) -> void:
		t.facilities.append(id)
		room[t.id] -= 1
		count[id] += 1
	if not w.towns.is_empty() and int(room[w.towns[0].id]) > 0 and w.towns[0].kind != "castle":
		put.call(w.towns[0], _pick(w, w.towns[0], AT_THE_START, count, dice))
	# Once each first, those with the fewest places to stand before the others.
	var kinds: Array = KINDS.keys()
	var stands := {}
	for id in kinds:
		stands[id] = w.towns.filter(func(t): return can_stand(id, t)).size()
	kinds.sort_custom(func(a, b): return stands[a] < stands[b] or (stands[a] == stands[b] and KINDS.keys().find(a) < KINDS.keys().find(b)))
	for id in kinds:
		if int(count[id]) > 0:
			continue
		var best: Town = null
		var best_score := 0.0
		for t in w.towns:
			if int(room[t.id]) <= 0 or not can_stand(id, t):
				continue
			var score := suits(w, id, t) * dice.randf_range(0.5, 1.5)
			if score > best_score:
				best = t
				best_score = score
		if best != null:
			put.call(best, id)
	for t in w.towns:
		while int(room[t.id]) > 0:
			var id := _pick(w, t, KINDS.keys(), count, dice)
			if id == "":
				break
			put.call(t, id)
	Fortunes.begin(w)  # step 42e


## One of "ids" that may stand in "t" and does not yet, by how well each suits it ("" if none may).
static func _pick(w: WorldState, t: Town, ids: Array, count: Dictionary, dice: RandomNumberGenerator) -> String:
	var weights := {}
	var total := 0.0
	for id in ids:
		if can_stand(id, t) and not t.facilities.has(id):
			weights[id] = suits(w, id, t) / (1.0 + AGAIN * int(count[id]))
			total += weights[id]
	var at := dice.randf() * total
	var last := ""
	for id in weights:
		last = id
		at -= weights[id]
		if at <= 0.0:
			return id
	return last


static func can_stand(id: String, t: Town) -> bool:
	return (KINDS[id]["in"] as Array).has(t.kind)


## How well a kind suits a settlement: its weight, times what the wares made there, the people, the region, the ways and the wealth add.
static func suits(w: WorldState, id: String, t: Town) -> float:
	var k: Dictionary = KINDS[id]
	var score := float(k["weight"])
	for ware in k.get("wares", {}):
		if Trade.makes(t, ware):
			score *= float(k["wares"][ware])
	score *= float(k.get("races", {}).get(t.favored_race, 1.0)) if t.kind != "castle" else 1.0
	score *= float(k.get("regions", {}).get(WorldNames.region_key(t.region), 1.0))
	if t.kind == "castle":
		score *= float(k.get("castle", 1.0))
	score *= 1.0 + float(k.get("ways", 0.0)) * ways(w, t) + float(k.get("wealth", 0.0)) * t.wealth
	return score


## The roads and tracks that leave a settlement, up to four.
static func ways(w: WorldState, t: Town) -> int:
	var n := 0
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
		if w.road.has(t.cell + d) or w.track.has(t.cell + d):
			n += 1
	return mini(n, 4)


static func first_wealth(w: WorldState, t: Town, dice: RandomNumberGenerator) -> int:
	var points := dice.randf() + PER_WAY * ways(w, t)
	var best := 0.0
	for a in t.attachments:
		best = maxf(best, float(WARE_WORTH.get(Attachments.ware_of(str(a["id"])), 0.0)))
	points += best
	var out := 0
	for i in WEALTH_FROM.size():
		if points >= float(WEALTH_FROM[i]):
			out = i
	return out


# ------------------------------------------------------------------ what stands there, and what the company knows of it

## Whether this kind of place stands in "t" and can be entered: the drawn ones, and the smith and the surgeon that some kinds always have.
static func has(t: Town, id: String) -> bool:
	match id:
		"smith":
			return Game.has_smith(t)
		"surgeon":
			return Game.has_surgeon(t)
	return t.facilities.has(id) and is_open(id)


static func is_open(id: String) -> bool:
	return id == "smith" or bool(KINDS.get(id, {}).get("open", false))


## The kinds one can ask the way to: those that are open, the smith first.
static func kinds_open() -> Array:
	return ["smith"] + KINDS.keys().filter(func(id): return is_open(id))


## What the company can go to in "t" besides the basics, in the order of the list.
static func here(t: Town) -> Array:
	return kinds_open().filter(func(id): return has(t, id))


## Has the company been there since it set out? What it has is then known.
static func visited(t: Town) -> bool:
	return t.seen_day >= 0


## Step 42e: the company sees what stands there, and how it fares: what it will know of it from then on.
static func remember(t: Town) -> void:
	t.seen_places = here(t)
	t.seen_wealth = t.wealth


## What the company knows to be in "t": what it saw there last (and has heard of since, Fortunes.heard), else what it was told in a tavern.
static func known(t: Town) -> Array:
	if visited(t) and t.seen_wealth >= 0:
		return kinds_open().filter(func(id): return t.seen_places.has(id))
	return here(t) if visited(t) else here(t).filter(func(id): return t.heard.has(id))


## The settlement nearest to "from" (not itself) with this kind of place, or null.
static func nearest(w: WorldState, from: Town, id: String) -> Town:
	var best: Town = null
	for t in w.towns:
		if t != from and has(t, id) and (best == null or Vector2(t.cell - from.cell).length() < Vector2(best.cell - from.cell).length()):
			best = t
	return best


## Asks the way in the tavern of "from": where the nearest is; the company remembers it (Town.heard).
static func ask_the_way(w: WorldState, from: Town, id: String) -> String:
	var t := nearest(w, from, id)
	if t == null:
		return Loc.t("Nobody here has ever heard of one.")
	if not t.heard.has(id):
		t.heard.append(id)
	if t.seen_wealth >= 0 and not t.seen_places.has(id):
		t.seen_places.append(id)  # step 42e: it has opened since
	return Loc.t("The nearest is in %s, %s.") % [t.display_name, Game.direction_text(w.cell_center(from.cell), w.cell_center(t.cell))]


# ------------------------------------------------------------------ the arms shops (step 42b)

## Whose trade a piece of gear is: "weaponsmith", "armourer", "leatherworker", "bowyer", "goldsmith" (the accessories), or "" (clothes: nobody's).
static func trade_of(id: String) -> String:
	if GameData.is_flask(id):
		return "alchemist"  # step 42c
	if GameData.WEAPONS.has(id):
		return "bowyer" if bool(GameData.WEAPONS[id].get("ranged", false)) or GameData.is_thrown(id) else "weaponsmith"
	if GameData.item_ammo(id) != "":
		return "bowyer"
	if GameData.is_centaur_gear(id):  # step 45a: shoes are the market's
		return "" if GameData.item_slot(id) == "hooves" else "armourer" if Trade.item_ware(id) == "iron" else "leatherworker"
	if GameData.armor_path(id) == "light_armor" or LEATHER_PIECES.has(id):
		return "leatherworker"
	match GameData.item_slot(id):
		"accessory":
			return "goldsmith"  # step 42d
		"usable", "":
			return ""
	return "armourer" if GameData.item_grade(id) != "" else ""


static func trade_ware(id: String) -> String:
	return str(TRADES[id]["ware"]) if TRADES.has(id) else ""


# ------------------------------------------------------------------ texts

## "t": the settlement it stands in, when that matters: each region has its own kind of church (Comforts).
static func name_of(id: String, t: Town = null) -> String:
	if id == "church" and t != null:
		return Comforts.church_name(t)
	return Loc.t("Smith") if id == "smith" else Loc.t(str(KINDS[id]["name"])) if KINDS.has(id) else id


static func tip(id: String) -> String:
	match id:
		"smith":
			return Loc.t("Smith: mends every worn piece of the company's gear, and sells nothing. In every town and city.")
		"surgeon":
			return Loc.t("Surgeon: shortens or heals injuries for gold. In every city, in castles for a company the house likes, and in some towns and villages.")
		"weaponsmith":
			return Loc.t("Weaponsmith: swords, axes, maces, daggers, spears and polearms, of Quality and better; the richer the settlement, the better. Mends nothing.")
		"armourer":
			return Loc.t("Armourer: mail, plate, helmets and shields, of Quality and better; the richer the settlement, the better. Heavy body armor in cities and castles only. Mends nothing.")
		"leatherworker":
			return Loc.t("Leatherworker: gambesons, leather armor, boots, gloves and leggings, Common and better; the richer the settlement, the better.")
		"bowyer":
			return Loc.t("Bowyer: bows, crossbows, javelins and throwing axes, Common and better, and always the great quivers; the richer the settlement, the better.")
	match id:  # step 42c
		"church":
			return Loc.t("Church, or whatever the region has in its place: a blessing before a battle, a mass for the company's fallen, and alms, which a settlement remembers.")
		"bathhouse":
			return Loc.t("Bathhouse: an evening of hot water for the whole company. It lifts everybody's mood, and nobody is short of sleep after it.")
		"alchemist":
			return Loc.t("Alchemist: flasks for the usable-item slot, each good for one use in battle: an oil for blades, pots of smoke and fire, waking salts. Pays double for the glands and the wax that beasts leave.")
	match id:  # step 42d
		"trophy_house":
			return Loc.t("Trophy house: buys whatever beasts leave, pelts, tusks, silk and glands, for half as much again as a market, and has orders for some of it at twice its worth.")
		"merchants_hall":
			return Loc.t("Merchants' hall: more kinds of trade goods than any market, bought and sold on better terms, and the prices of the settlements its carts go to.")
		"goldsmith":
			return Loc.t("Goldsmith: rings, amulets and medallions, Common and better; the richer the settlement, the better. Buys what people and the dead leave, silver, gold and stones, for half as much again as a market.")
		"stables":
			return Loc.t("Stables: the mule and the cart at any time, a pair of pack ponies, and the ox wagon, which carries most of all.")
		"training_ground":
			return Loc.t("Training ground: whoever lags behind stays some days and comes back a level higher; or somebody unlearns their skills, to choose anew.")
	if id == "fighting_pit":  # step 42f
		return Loc.t("Fighting pit: one of the company against one of the pit's for a wager, or one of its animals against a beast. Nobody dies of it.")
	if id == "kennel":
		return Loc.t("Kennel: war dogs, and in some regions a breed found nowhere else; and the catch-pole and cage it takes to bring a wild one home. It tends the company's animals too.")  # step 43a
	return name_of(id)


static func wealth_name(t: Town) -> String:
	return Loc.t(WEALTH_NAMES[clampi(t.wealth, 0, WEALTH_NAMES.size() - 1)])


static func wealth_tip() -> String:
	return Loc.t("The settlement's wealth: poor, getting by, well off or rich. It comes from the ways that meet there, what it makes and how it has fared, and a richer one has more places to go to.")


## The map's tooltip: what the company knows is there.
static func map_line(t: Town) -> String:
	var names := ", ".join(known(t).map(func(id): return name_of(id, t).to_lower()))
	if visited(t):
		var fares := Loc.t(WEALTH_NAMES[t.seen_wealth]) if t.seen_wealth >= 0 else wealth_name(t)  # step 42e: as it was then
		return Loc.t("%s. Besides the usual: %s") % [fares, names] if names != "" else Loc.t("%s. Nothing there but the usual.") % fares
	return Loc.t("Not visited yet. By what you were told, it has: %s") % names if names != "" else Loc.t("Not visited yet: ask in a tavern, or go and see what it has.")


## Every text of the tables, for the translation test.
static func all_texts() -> Array:
	return WEALTH_NAMES + KINDS.values().map(func(k): return k["name"]) + Comforts.all_texts() + Fortunes.all_texts()


# ------------------------------------------------------------------ saves

## A list of kinds from a save: those that exist, each once.
static func clean(list) -> Array:
	var out: Array = []
	if list is Array:
		for id in list:
			if (KINDS.has(str(id)) or str(id) == "smith") and not out.has(str(id)):
				out.append(str(id))
	return out
