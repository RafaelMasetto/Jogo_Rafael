class_name SettlementArt
extends RefCounted
## What stands on the map's land by people's hands (step 41g): every settlement its own, the attachments round it, and the lairs, cut from Gemini's
## sheets by tools/cut_world_map.py ("places" in pieces.json) and drawn into the land's one picture by LandPainter, in its light and its snow.
##
## A settlement is a **base** (a village, a town, a castle or a city of its land, or of the people who live in it) and a handful of **parts** round it: a
## smithy where there is a smith, a chapel where there is a church, a mill or a bridge by the water, the rich man's house where there is wealth,
## tents and burnt posts where there is none. The base never changes; the parts follow what becomes of the place. Everything is chosen from
## the land itself and the settlement's place on it, so a map always looks the same and nothing is saved.

## The sheet of a land's villages, towns and castles (three of each, in that order) and of its parts; in the order of LandPainter.LANDS.
const LANDS := LandPainter.LANDS
## Where a land's two cities are: [sheet, the first of them].
const CITIES := {"heartlands": ["cities_a", 0], "north": ["cities_a", 2], "west": ["cities_b", 0], "east": ["cities_b", 2], "south": ["cities_c", 0], "desert": ["cities_c", 2]}
## The bases painted with water of their own in them (an islet, a harbour, a river through the middle): only where there is water beside the settlement.
const WET := {"settle_heartlands": [3], "settle_north": [5, 8], "settle_west": [0], "settle_east": [1, 4, 8], "settle_south": [4], "cities_a": [0], "cities_b": [0, 2], "cities_c": [1]}
## The peoples' rows of settle_peoples: two villages and two towns each. One settlement in PEOPLE_SHARE of theirs is built their way.
const PEOPLES := ["dwarf", "elf", "winged", "centaur"]
const PEOPLE_SHARE := 3
## How many parts stand round a settlement.
const PARTS := {"village": Vector2i(1, 3), "town": Vector2i(4, 6), "city": Vector2i(7, 9), "castle": Vector2i(1, 2)}
## What the parts of each land's sheet are (parts_<land>, 5 by 5, counted from 0). "house", "gate", "work" and "faith": anybody's; "rich", "ruin", "camp": by the
## place's fortune; "water": only where there is water beside it; the rest: only with that place in it (WITH).
const ROLES := {
	"heartlands": {"house": [0, 1, 2, 3, 4], "gate": [5, 6, 7, 8], "work": [10, 12, 14], "faith": [16, 17, 18, 19], "rich": [20, 21], "ruin": 23, "camp": 24,
		"water": [11, 9], "smith": 13, "church": 15, "hall": 22},
	"north": {"house": [0, 1, 2, 4], "gate": [5, 6, 7, 8], "work": [10, 11, 12, 14], "faith": [16, 17, 18, 19], "rich": [20], "ruin": 23, "camp": 24,
		"water": [3, 9, 22], "smith": 13, "church": 15, "hall": 21},
	"west": {"house": [0, 1, 2, 4], "gate": [5, 6, 7, 8], "work": [10, 12, 14], "faith": [15, 16, 19], "rich": [20], "ruin": 23, "camp": 24,
		"water": [3, 9, 11, 13, 18], "church": 17, "herbs": 21, "beasts": 22},
	"east": {"house": [0, 1, 2, 3, 4], "gate": [5, 6, 7, 8], "work": [10, 11, 13, 14], "faith": [16, 17, 18, 19], "rich": [20], "ruin": 23, "camp": 24,
		"water": [9, 12], "church": 15, "hall": 21, "beasts": 22},
	"south": {"house": [0, 1, 2, 3, 4], "gate": [5, 6, 7, 8], "work": [10, 11, 12, 13, 14], "faith": [15, 17, 18, 19], "rich": [20, 22], "ruin": 23, "camp": 24,
		"water": [9], "church": 16, "hall": 21},
	"desert": {"house": [0, 1, 2, 3, 4], "gate": [5, 6, 7, 8, 9], "work": [10, 11, 12, 13, 14], "faith": [17, 18, 19], "rich": [20, 21], "ruin": 23, "camp": 24,
		"water": [], "church": 16, "hall": 22},
}
## The places (Facilities) that put a part of their own beside the settlement.
const WITH := {"smith": ["weaponsmith", "armourer"], "church": ["church"], "hall": ["merchants_hall"], "herbs": ["surgeon", "alchemist"], "beasts": ["kennel", "stables"]}

## The lairs' rows (lairs_a, then lairs_b): two in temperate land, one in the snow, one in the desert.
const LAIR_ROWS := ["bandit_camp", "orc_warcamp", "goblin_den", "undead_barrow", "wolf_den", "spider_nest", "boar_wallow", "ant_hill"]
## Which of a kind's two stands in a swamp: the sunken chapel, the web in the dead tree, the wallow.
const LAIR_IN_BOG := {"undead_barrow": 1, "spider_nest": 0, "boar_wallow": 0}
## Step 41i: a kind with no pictures of its own yet stands in another's (the mill-pond in the wallow).
const LAIR_BORROWS := {"mill_pond": "boar_wallow"}
## A kind with a sheet of its own, one row: two in temperate land, one in the snow, one in the desert.
const LAIR_SHEETS := {"bronze_roost": "lairs_c"}

## The attachments' sheets, in the order they are painted. One with no picture of its own yet shows its ware's ordinary one (attachments_a).
const ATTACHMENTS := {
	"attachments_a": ["farms", "herds", "fishery", "herb_garden", "weavers", "tannery", "woodcutters_camp", "iron_mine"],
	"attach_regions": ["tithe_barn", "terraced_fields", "acorn_woods", "smokehouse", "herring_sheds", "eel_weirs", "cloister_garden", "bog_cutters", "fulling_sheds", "dye_yards",
		"trappers_lodge", "saddlers_row", "bowyers_yews", "log_drive", "bog_iron_diggers", "old_empires_pits"],
	"attach_dwarf_elf": ["cellar_fields", "goat_ledges", "blind_fish_pools", "salve_kitchen", "stone_wool_pits", "boiling_vats", "prop_yard", "deep_forge",
		"moon_sown_meadow", "deer_park", "heron_stairs", "old_grove", "nettle_looms", "bark_tanners", "singing_wood", "star_iron_hollow"],
	"attach_winged_centaur": ["cliff_granary", "falcon_mews", "diving_perches", "crag_lichens", "high_loom", "eyrie_furriers", "crown_cutters", "sky_mine",
		"trampled_acres", "great_herd", "ford_nets", "healers_camp", "felt_tents", "harness_camp", "lance_makers", "nail_makers"],
}

static var _looks := {}      # town id -> [sheet, which]
static var _looks_key := 0
static var _pictures := {}   # a base in a house's colours


# ------------------------------------------------------------------ which picture

## The land a settlement is built in (its climate before its region: a town below the snow is no town of the snow).
static func land_of(w: WorldState, c: Vector2i) -> String:
	match w.climate_at(c):
		WorldState.Climate.SNOW:
			return "north"
		WorldState.Climate.DESERT:
			return "desert"
	var region := w.region_at(c)
	return LANDS[region] if region != WorldState.Region.NORTH and region != WorldState.Region.DESERT else "heartlands"


## Each settlement's base: [sheet, which], the one its land and kind has that is used least so far, so no two neighbours are alike while there are others.
static func look(w: WorldState, town: Town) -> Array:
	var key := hash([w.terrain, w.climate, w.region, w.towns.map(func(t): return [t.cell, t.kind, t.favored_race])])
	if key != _looks_key:
		_looks_key = key
		_looks = {}
		var used := {}
		for t in w.towns:
			var best: Array = []
			var best_score := INF
			for o in _choices(w, t):
				var near := 0.0
				for other in w.towns:
					if _looks.get(other.id, []) == o:
						near += 1.0 / Vector2(t.cell - other.cell).length()
				var score := float(used.get(o, 0)) + near + float(absi(hash([t.cell, o])) % 100) * 0.001
				if score < best_score:
					best_score = score
					best = o
			_looks[t.id] = best
			used[best] = int(used.get(best, 0)) + 1
	return _looks.get(town.id, ["settle_heartlands", 0])


static func _choices(w: WorldState, t: Town) -> Array:
	var all := _painted_for(w, t)
	if w._near_water(t.cell, 2):
		return all
	var dry := all.filter(func(o): return not (WET.get(o[0], []) as Array).has(o[1]))
	return dry if not dry.is_empty() else all


static func _painted_for(w: WorldState, t: Town) -> Array:
	var land := land_of(w, t.cell)
	if t.kind == "city":
		var at: Array = CITIES[land]
		if not LandPainter.places(at[0]).is_empty():
			return [[at[0], int(at[1])], [at[0], int(at[1]) + 1]]
	var row := PEOPLES.find(t.favored_race)
	if row >= 0 and t.kind in ["village", "town"] and absi(hash([t.cell, "built their way"])) % PEOPLE_SHARE == 0:
		var first := row * 4 + (0 if t.kind == "village" else 2)
		return [["settle_peoples", first], ["settle_peoples", first + 1]]
	var first := {"village": 0, "castle": 6}.get(t.kind, 3) as int  # (a city not painted yet: a town of its land)
	return [["settle_" + land, first], ["settle_" + land, first + 1], ["settle_" + land, first + 2]]


## Where a settlement's base lies on the pieces' sheet.
static func place(w: WorldState, town: Town) -> Rect2:
	var l := look(w, town)
	return LandPainter.places(l[0])[l[1]]


## A settlement's base as a picture of its own, a castle's flag in its house's colours (plain grey where no house holds it): for the map and the windows.
static func picture(w: WorldState, town: Town) -> Texture2D:
	var house := w.house_by_id(town.house_id)
	var field: Color = house.color if house != null else Color("55565a")
	var charge: Color = house.charge_color if house != null else Color("aba79c")
	var l := look(w, town)
	var key := "%s|%d|%s|%s" % [l[0], l[1], field.to_html(), charge.to_html()]
	if not _pictures.has(key):
		_pictures[key] = WorldArt.in_colours(piece(place(w, town)), field, charge)
	return _pictures[key]


## A piece of the sheet as a picture of its own.
static func piece(at: Rect2) -> Image:
	return LandPainter.sheet().get_image().get_region(Rect2i(at))


static func lair_place(w: WorldState, lair: Lair) -> Rect2:
	var kind: String = LAIR_BORROWS.get(lair.kind, lair.kind)
	var row := maxi(0, LAIR_ROWS.find(kind))
	var col := absi(hash([lair.cell, lair.id])) % 2
	match w.climate_at(lair.cell):
		WorldState.Climate.SNOW:
			col = 2
		WorldState.Climate.DESERT:
			col = 3
		_:
			if w.terrain_at(lair.cell) == WorldState.Terrain.SWAMP and LAIR_IN_BOG.has(kind):
				col = LAIR_IN_BOG[kind]
	if LAIR_SHEETS.has(kind):
		return LandPainter.places(LAIR_SHEETS[kind])[col]
	return LandPainter.places("lairs_a" if row < 4 else "lairs_b")[row % 4 * 4 + col]


## A lair as a picture of its own, for the windows: this one, or (with none, it is gone) one of its kind.
static func lair_picture(w: WorldState, kind: String, lair: Lair = null) -> Texture2D:
	kind = LAIR_BORROWS.get(kind, kind)
	var row := maxi(0, LAIR_ROWS.find(kind))
	var first: Rect2 = LandPainter.places(LAIR_SHEETS[kind])[0] if LAIR_SHEETS.has(kind) else LandPainter.places("lairs_a" if row < 4 else "lairs_b")[row % 4 * 4]
	var at := lair_place(w, lair) if lair != null else first
	return ImageTexture.create_from_image(piece(at))


## A merchant's cart on the road, facing right (the ninth of attachments_a).
static func cart_picture() -> Texture2D:
	if not _pictures.has("cart"):
		_pictures["cart"] = ImageTexture.create_from_image(piece(LandPainter.places("attachments_a")[8]))
	return _pictures["cart"]


static func attachment_place(id: String) -> Rect2:
	for sheet in ATTACHMENTS:
		var at: int = ATTACHMENTS[sheet].find(id)
		if at >= 0 and not LandPainter.places(sheet).is_empty():
			return LandPainter.places(sheet)[at]
	var ware := Attachments.ware_of(id)
	for i in ATTACHMENTS["attachments_a"].size():
		if Attachments.ware_of(ATTACHMENTS["attachments_a"][i]) == ware:
			return LandPainter.places("attachments_a")[i]
	return LandPainter.places("attachments_a")[0]


# ------------------------------------------------------------------ what stands round a settlement

## What changes the picture of the settlements, the attachments and the lairs: a place opened or shut, wealth won and lost, a sack, a fire, a new lord.
static func state_key(w: WorldState, day: int) -> int:
	var all: Array = []
	for t in w.towns:
		all.append([t.house_id, t.wealth, t.facilities, t.is_sacked(day)])
		for a in t.attachments:
			all.append(Trade.place_state(w, a, day) == "burnt")
	for l in w.lairs:
		all.append([l.kind, l.cell])
	return hash(all)


## The parts beside a settlement: [which of its land's sheet, whether it has to stand by the water], the ones that say what is true of it first.
static func parts_of(w: WorldState, town: Town, day: int, by_water: bool) -> Array:
	var land := land_of(w, town.cell)
	if LandPainter.places("parts_" + land).is_empty():
		return []  # not painted yet
	var roles: Dictionary = ROLES[land]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([town.cell, w.terrain.size(), "parts"])
	var span: Vector2i = PARTS.get(town.kind, PARTS["village"])
	var wanted := rng.randi_range(span.x, span.y)
	var out: Array = []
	var add := func(which: int, wet := false) -> void:
		if out.size() < wanted and not out.any(func(p): return p[0] == which):
			out.append([which, wet])
	if town.is_sacked(day):
		add.call(int(roles["ruin"]))
		add.call(int(roles["camp"]))
	for role in WITH:
		if roles.has(role) and WITH[role].any(func(id): return town.facilities.has(id)):
			add.call(int(roles[role]))
	var rich: Array = roles["rich"]
	if town.wealth == Facilities.Wealth.POOR and town.kind != "castle":
		add.call(int(roles["camp" if rng.randf() < 0.6 else "ruin"]))
	elif town.wealth >= Facilities.Wealth.WELL_OFF:
		for i in mini(rich.size(), town.wealth - Facilities.Wealth.GETTING_BY):
			add.call(int(rich[(i + rng.randi()) % rich.size()]))
	var water: Array = roles["water"]
	if by_water and not water.is_empty() and rng.randf() < 0.8:
		add.call(int(water[rng.randi() % water.size()]), true)
	# The rest: houses for the most, a gate or a tower at a town or a castle, something of its work and of its faith.
	var turn := 0
	for tries in 40:
		if out.size() >= wanted:
			break
		var kinds: Array = ["house", "work", "house", "faith"] if town.kind == "village" else (["gate", "house"] if town.kind == "castle" else ["gate", "house", "work", "house", "faith"])
		var list: Array = roles[kinds[turn % kinds.size()]]
		turn += 1
		add.call(int(list[rng.randi() % list.size()]))
	return out


## Everything that stands on the land by people's hands, for LandPainter to draw among its own pieces, from the back to the front:
## [the foot (pixels), its place on the sheet, a picture of its own or null, how dark its shadow, how light it is].
static func guests(plan: LandPainter, day: int) -> Array:
	var w := plan.world
	var out: Array = []
	var t := LandPainter.T
	var stands: Array = []  # [middle (tiles), half its width, half its height]: nothing is put on another
	for town: Town in w.towns:
		stands.append([Vector2(town.cell) + Vector2(0.5, 0.5), place(w, town).size.x / t / 2.0, place(w, town).size.y / t / 2.0])
		for a in town.attachments:
			var size := attachment_place(str(a["id"])).size / t
			stands.append([Vector2(a["cell"]) + Vector2(0.5, 0.5), size.x / 2.0, size.y / 2.0])
	for lair: Lair in w.lairs:
		stands.append([Vector2(lair.cell) + Vector2(0.5, 0.5), 0.9, 0.8])
	for town: Town in w.towns:
		var at := place(w, town)
		var middle := (Vector2(town.cell) + Vector2(0.5, 0.5)) * t
		out.append([Vector2(middle.x, roundf(middle.y + at.size.y / 2.0)), at, picture(w, town) if town.kind == "castle" else null, 0.22, 1.0])
		for a in town.attachments:
			var where := attachment_place(str(a["id"]))
			var c := (Vector2(a["cell"]) + Vector2(0.5, 0.5)) * t
			out.append([Vector2(c.x, roundf(c.y + where.size.y / 2.0)), where, null, 0.2, 0.36 if Trade.place_state(w, a, day) == "burnt" else 1.0])
		_put_parts(plan, town, day, stands, out)
	for lair: Lair in w.lairs:
		var where := lair_place(w, lair)
		var c := (Vector2(lair.cell) + Vector2(0.5, 0.5)) * t
		out.append([Vector2(c.x, roundf(c.y + where.size.y / 2.0)), where, null, 0.26, 0.96])
	out.sort_custom(func(a, b): return a[0].y < b[0].y if a[0].y != b[0].y else a[0].x < b[0].x)
	return out


## Each part in the best of a few places in a ring round the settlement: on open ground, off the roads, clear of its name, by the water if it is a thing of the water.
static func _put_parts(plan: LandPainter, town: Town, day: int, stands: Array, out: Array) -> void:
	var t := LandPainter.T
	var base := place(plan.world, town).size / t
	var middle := Vector2(town.cell) + Vector2(0.5, 0.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([town.cell, "round it"])
	var sheet := LandPainter.places("parts_" + land_of(plan.world, town.cell))
	for p in parts_of(plan.world, town, day, plan.world._near_water(town.cell, 2)):
		var at: Rect2 = sheet[p[0]]
		var size := at.size / t
		var best := Vector2.INF
		var best_score := INF
		for tries in 36:
			var way := Vector2.from_angle(rng.randf() * TAU)
			var out_by := rng.randf_range(0.02, 0.75)
			var c := middle + Vector2(way.x * (base.x / 2.0 + size.x / 2.0 + out_by), way.y * (base.y / 2.0 + size.y / 2.0 + out_by))
			if not stands.all(func(s): return absf(c.x - s[0].x) > (s[1] + size.x / 2.0) * 0.86 or absf(c.y - s[0].y) > (s[2] + size.y / 2.0) * 0.80):
				continue
			if not _dry(plan, c, size):
				continue
			var score := out_by + rng.randf() * 0.3
			if c.y > middle.y and absf(c.x - middle.x) < 1.6:
				score += 1.2  # its name stands there
			if p[1]:
				var shore := maxf(plan._at(plan.lake, c.x, c.y), plan._way(plan.river, c.x, c.y))
				for d in [Vector2(0.7, 0), Vector2(-0.7, 0), Vector2(0, 0.6), Vector2(0, -0.6)]:
					shore = maxf(shore, maxf(plan._at(plan.lake, c.x + d.x, c.y + d.y), plan._way(plan.river, c.x + d.x, c.y + d.y)))
				if shore < -0.15:
					continue  # a mill without water
			if score < best_score:
				best_score = score
				best = c
		if best == Vector2.INF:
			continue
		stands.append([best, size.x / 2.0, size.y / 2.0])
		out.append([Vector2(roundf(best.x * t), roundf((best.y + size.y / 2.0) * t)), at, null, 0.2, 1.0])


## Whether a thing this big may stand with its middle here: no water, no road under it, no mountain, no deep wood nor swamp.
static func _dry(plan: LandPainter, c: Vector2, size: Vector2) -> bool:
	if c.x < 0.5 or c.y < 0.6 or c.x > plan.width - 0.5 or c.y > plan.height - 0.5:
		return false
	for x: float in [-0.4, 0.0, 0.4]:
		for y: float in [0.0, 0.45]:
			var px := c.x + x * size.x
			var py := c.y + y * size.y
			if plan._at(plan.lake, px, py) > -0.06 or plan._way(plan.river, px, py) > -0.06 or plan._way(plan.road, px, py) > 0.0 \
					or plan._at(plan.mount, px, py) > -0.15 or plan._at(plan.wood, px, py) > 0.15 or plan._at(plan.fen, px, py) > 0.0:
				return false
	return true
