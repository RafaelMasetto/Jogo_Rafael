extends Node
## Automated test of the world generator (WorldState.generate with WorldSettings).
##
## For every preset and a few seeds it checks that:
## - the map has the chosen size and the terrain shares the settings ask for (within a tolerance);
## - every settlement of each kind was placed, stands on open ground and can be reached from the start;
## - towns[0] (where the company starts) is a city or town;
## - every noble house has a castle as its seat, lands on the map and at least one rival;
## - rivers can only be crossed at bridges and fords, and roads cross them only at bridges;
## - the same seed always gives the same world, and a saved world comes back the same;
## - an old world (save version 6 or earlier) loads as the old 56x36 temperate map;
## - a large map is generated quickly;
## - the land drawn over the tiles agrees with them (step 41b).
##
## Run:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/world_test.tscn

const SEEDS := [11, 2024, 777]
## Tolerances, in percentage points.
const SHARE_TOLERANCE := 3.0
const CLIMATE_TOLERANCE := 5.0
## Slowest acceptable generation of a large map (ms). Debug builds run slower than exports.
const LARGE_MAP_MS := 1000

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	Loc.set_language("en", false)  # the checks read English texts
	_test_settings()
	for preset in WorldSettings.PRESET_ORDER:
		for seed_value in SEEDS:
			_test_world(preset, seed_value)
	_test_extremes()
	_test_determinism()
	_test_save_roundtrip()
	_test_legacy_world()
	_test_speed()
	_test_preview()
	_test_place_pictures()
	_test_surgeon()
	_test_world_tips()
	_test_young_world()  # step 23g
	_test_supplies()  # step 30a
	_test_facilities()  # step 42a
	_test_fortunes()  # step 42e
	_test_trade()  # step 32a
	_test_carts()  # step 32b
	_test_place_trouble()  # step 32c
	_test_gifts()  # step 32d
	_test_season_trade()  # step 32e
	_test_goods()  # step 32f
	_test_hunger()  # step 30b
	_test_tools()  # step 30c
	_test_medicine()  # step 30d
	_test_carrying()  # step 30e
	_test_living_off_the_land()  # step 30f-1
	_test_supply_icons()  # step 30g
	_test_seasons()  # step 31a
	_test_seasons_land()  # step 31b
	_test_seasons_march()  # step 31c
	_test_seasons_world()  # step 31d
	_test_land_painter()  # step 41b
	_test_swamps()  # step 41d
	_test_settlement_art()  # step 41g
	if _failures.is_empty():
		print("WORLD TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("WORLD TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


## Step 41b (LandPainter): every land has its pieces; they stand where the tiles say, keep the ways, the water and the settlements clear, lie from
## the back to the front, and are the same each time the map is opened.
func _test_land_painter() -> void:
	var sheet_size := LandPainter.sheet().get_size()
	for land in LandPainter.LANDS.size():
		for name in ["range", "peak", "low", "slope", "stone", "hill", "fir", "fir_small", "broad", "broad_small", "lone", "mark", "small", "bank", "shallow", "shore_mark", "verge"] + (["fen", "fen_tree", "fen_mark"] if land != WorldState.Region.DESERT else []):
			var places := LandPainter.part(land, name)
			_check(not places.is_empty(), "%s has pieces for %s" % [LandPainter.LANDS[land], name])
			_check(places.all(func(r): return r.size.x > 0 and r.size.y > 0 and r.end.x <= sheet_size.x and r.end.y <= sheet_size.y), "%s: %s lies on the sheet" % [LandPainter.LANDS[land], name])
	for preset in ["small", "frozen_north", "large"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 2024
		var w := WorldState.new()
		w.generate(rng, WorldSettings.from_preset(preset))
		var before := Time.get_ticks_msec()
		var land := LandPainter.plan(w)
		var took := Time.get_ticks_msec() - before
		_check(took < 6000, "%s: the land is laid out in %d ms" % [preset, took])
		_check(land.feet.size() > w.width * w.height / 2, "%s: %d pieces" % [preset, land.feet.size()])
		_check(land.rects.size() == land.feet.size() and land.kinds.size() == land.feet.size() and land.lights.size() == land.feet.size(), "%s: each piece whole" % preset)
		var in_the_way: Array = []
		var astray := 0
		var upon := 0
		var back_to_front := true
		var last := -INF
		var rock := {}  # tiles a mountain's body covers
		for i in land.feet.size():
			var at := land.feet[i] / LandPainter.T
			var kind := land.kinds[i]
			var tile := Vector2i(clampi(int(at.x), 0, w.width - 1), clampi(int(at.y), 0, w.height - 1))
			if kind == "shallow":  # step 41f: these stand in the lake, near its shore
				var deep := land._at(land.lake, at.x, at.y)
				if deep < 0.05 or deep > 0.6:
					in_the_way.append(kind)
			elif land._way(land.road, at.x, at.y) > 0.05 or land._way(land.river, at.x, at.y) > 0.05 or land._at(land.lake, at.x, at.y) > 0.05:
				in_the_way.append(kind)
			var high := kind in ["giant", "range", "peak", "furred", "low"]
			if high or kind == "tree":
				var wanted := WorldState.Terrain.MOUNTAIN if high else WorldState.Terrain.FOREST
				var near := false
				for y in range(-1, 2):
					for x in range(-1, 2):
						near = near or w.terrain_at(tile + Vector2i(x, y)) == wanted
				astray += 0 if near else 1
			if high:
				var size := land.rects[i].size / LandPainter.T
				for y in range(int(at.y - size.y * 0.9), int(at.y) + 1):
					for x in range(int(at.x - size.x * 0.45), int(at.x + size.x * 0.45) + 1):
						rock[Vector2i(x, y)] = true
			for t in w.towns:
				if (at - Vector2(t.cell) - Vector2(0.5, 0.5)).length() < 0.6 and not high:
					upon += 1
			if kind != "field":
				back_to_front = back_to_front and land.feet[i].y >= last - 1.0
				last = land.feet[i].y
		_check(in_the_way.is_empty(), "%s: these stand in a road, a river or a lake: %s" % [preset, in_the_way])
		_check(astray == 0, "%s: %d mountains and trees far from their terrain" % [preset, astray])
		_check(upon == 0, "%s: %d pieces stand upon a settlement" % [preset, upon])
		_check(back_to_front, "%s: drawn from the back to the front" % preset)
		# Step 41f: shores and verges are dressed, and every crossing is left open to the eye.
		var hidden := 0
		for i in land.feet.size():
			if land.kinds[i] in ["bank", "shallow", "shore_mark"]:
				var c := Vector2i(land.feet[i] / LandPainter.T)
				hidden += 1 if w.fords.has(c) or w.bridges.has(c) else 0
		_check(hidden == 0, "%s: %d things of the shore upon a ford or a bridge" % [preset, hidden])
		for kind in ["bank", "shallow", "verge"]:
			_check(land.kinds.count(kind) > 5, "%s: %d of %s" % [preset, land.kinds.count(kind), kind])
		var bare := 0
		var mountains := 0
		for y in w.height:
			for x in w.width:
				if w.terrain_at(Vector2i(x, y)) == WorldState.Terrain.MOUNTAIN:
					mountains += 1
					bare += 0 if rock.has(Vector2i(x, y)) else 1
		_check(bare * 12 <= mountains, "%s: %d of %d mountain tiles without a mountain" % [preset, bare, mountains])
		if preset == "small":
			var again := LandPainter.new()
			again.world = w
			again._lay_out()
			_check(again.feet == land.feet and again.rects == land.rects and again.mirrored == land.mirrored, "the same land, the same pieces")
			_check(LandPainter.plan(w) == land, "laid out once, then kept")
			var key := LandPainter.picture_key(w)
			w.snow_cover = 0.5
			_check(LandPainter.picture_key(w) != key and LandPainter.plan(w) == land, "the snow is another picture of the same land")
			w.snow_cover = 0.0
			if not w.lairs.is_empty():
				var trampled := 0
				var middle: Vector2 = (Vector2(w.lairs[0].cell) + Vector2(0.5, 0.5)) * LandPainter.T
				for i in land.feet.size():
					if land.feet[i].distance_to(middle) < 10.0 and not land.in_clearing(i):
						trampled += 1
				_check(trampled == 0, "nothing stands on a lair")
				w.lairs.remove_at(0)
				_check(LandPainter.picture_key(w) != key, "a lair gone: the land is drawn again")


## Step 41g (SettlementArt): every settlement, attachment and lair has its picture; neighbours differ; the parts say what is true of the place, stand on dry open
## ground and off the roads, and change with its fortune; a castle flies its house's colours.
func _test_settlement_art() -> void:
	var sheet := LandPainter.sheet().get_size()
	var pictured := {}
	for name in SettlementArt.ATTACHMENTS:
		var places := LandPainter.places(name)
		_check(places.is_empty() or places.size() >= SettlementArt.ATTACHMENTS[name].size(), "%s: a picture for each" % name)
		for id in SettlementArt.ATTACHMENTS[name]:
			_check(Attachments.is_place(id) and not pictured.has(id), "%s is an attachment, painted once" % id)
			pictured[id] = true
	for id in Attachments.PLACES:
		_check(pictured.has(id), "%s is on a sheet" % id)
		var at := SettlementArt.attachment_place(id)
		_check(at.size.x > 8.0 and at.end.y <= sheet.y, "%s has a picture, its own or its ware's" % id)
	for land in LandPainter.LANDS:
		_check(LandPainter.places("settle_" + land).size() == 9 and SettlementArt.ROLES.has(land), "%s: its settlements" % land)
		var parts := LandPainter.places("parts_" + land)
		_check(parts.is_empty() or parts.size() == 25, "%s: its parts" % land)
	for kind in Lair.KIND_ORDER:
		_check(SettlementArt.LAIR_ROWS.has(kind), "%s has its row" % kind)
	var with_church := 0
	for run in [["medium", 7], ["large", 3], ["frozen_north", 11]]:
		var w := _generate(WorldSettings.from_preset(run[0]), run[1])
		var tag := "%s/%d" % run
		var land := LandPainter.plan(w)
		var twins := 0
		for t in w.towns:
			var look := SettlementArt.look(w, t)
			_check(SettlementArt.look(w, t) == look and SettlementArt.place(w, t).size.x > 30.0, "%s: %s keeps its look" % [tag, t.display_name])
			if not w._near_water(t.cell, 2):
				_check(not (SettlementArt.WET.get(look[0], []) as Array).has(look[1]), "%s: %s, no harbour on dry land" % [tag, t.display_name])
			for o in w.towns:
				if o.id > t.id and SettlementArt.look(w, o) == look and Vector2(o.cell - t.cell).length() < 10.0:
					twins += 1
			_check(twins <= 1, "%s: neighbours alike (%d)" % [tag, twins])
		var guests := SettlementArt.guests(land, 1)
		var standing: int = w.towns.size() + w.lairs.size()
		for t in w.towns:
			standing += t.attachments.size()
		_check(guests.size() > standing, "%s: parts stand round the settlements (%d)" % [tag, guests.size() - standing])
		var sorted := true
		var wet := 0
		for i in guests.size():
			sorted = sorted and (i == 0 or guests[i][0].y >= guests[i - 1][0].y)
			var place: Rect2 = guests[i][1]
			var part := ["heartlands", "north", "south"].any(func(l): return LandPainter.places("parts_" + l).has(place))
			var foot: Vector2 = guests[i][0] / LandPainter.T
			if part and (land._at(land.lake, foot.x, foot.y - 0.1) > 0.05 or land._way(land.road, foot.x, foot.y - 0.1) > 0.1):
				wet += 1
		_check(sorted and wet == 0, "%s: from the back to the front, none in the water or on a road (%d)" % [tag, wet])
		var again := SettlementArt.guests(land, 1)
		_check(again.map(func(g): return [g[0], g[1]]) == guests.map(func(g): return [g[0], g[1]]), "%s: the same each time" % tag)
		for t in w.towns:
			var where := SettlementArt.land_of(w, t.cell)
			if LandPainter.places("parts_" + where).is_empty():
				continue
			var roles: Dictionary = SettlementArt.ROLES[where]
			var had: Array = t.facilities
			var key := SettlementArt.state_key(w, 1)
			t.facilities = ["church"]
			t.sacked_until = -1
			with_church += 1 if SettlementArt.parts_of(w, t, 1, false).any(func(p): return p[0] == roles["church"]) else 0
			_check(SettlementArt.parts_of(w, t, 1, false).any(func(p): return p[0] == roles["church"]), "%s: a church beside %s" % [tag, t.display_name])
			t.sacked_until = 9
			_check(SettlementArt.parts_of(w, t, 1, false)[0][0] == roles["ruin"] and SettlementArt.state_key(w, 1) != key, "%s: %s sacked, a burnt house first" % [tag, t.display_name])
			t.sacked_until = -1
			t.facilities = had
		for t in w.towns.filter(func(o): return o.kind == "castle"):
			var img := SettlementArt.picture(w, t).get_image()
			var house := w.house_by_id(t.house_id)
			var markers := 0
			var theirs := 0
			for y in img.get_height():
				for x in img.get_width():
					var c := img.get_pixel(x, y)
					if c.a > 0.5:
						markers += 1 if WorldArt.BANNER_MARKERS.has(c.to_html(false)) else 0
						theirs += 1 if house != null and c.to_html(false) == house.color.to_html(false) else 0
			_check((markers == 0 or house == null or WorldArt.BANNER_MARKERS.has(house.color.to_html(false))) and (house == null or theirs > 8), "%s: %s flies its house's colours (%d)" % [tag, t.display_name, theirs])
		for l in w.lairs:
			_check(SettlementArt.lair_place(w, l).size.x > 30.0 and SettlementArt.lair_picture(w, l.kind, l) != null, "%s: a %s" % [tag, l.kind])
	_check(with_church > 5, "churches seen to (%d)" % with_church)


## Step 41d: a swamp is the slowest land there is, a road over it a causeway; it is fought in and hidden in as a swamp, hunted in, and worked;
## the settings and the save hold it, and a world from before it has none.
func _test_swamps() -> void:
	var w := _generate(WorldSettings.from_preset("wild_lands"), 2024)
	var bog := Vector2i(-1, -1)
	var causeway := Vector2i(-1, -1)
	for i in w.terrain.size():
		var c := Vector2i(i % w.width, i / w.width)
		if w.terrain[i] != WorldState.Terrain.SWAMP or w.river.has(c):
			continue
		if w.road.has(c) or w.track.has(c):
			causeway = c
		elif w.climate_at(c) == WorldState.Climate.TEMPERATE:
			bog = c
	_check(bog.x >= 0, "a temperate swamp to try")
	_check(w.is_walkable(bog) and is_equal_approx(w.travel_cost(bog), 2.4) and w.travel_cost(bog) > WorldState.TRAVEL_COST[WorldState.Terrain.HILLS], "slower than hills, and not shut")
	_check(w.terrain_description(bog) == "Swamp (slowest travel)" and w.battle_terrain(w.cell_center(bog)) == "bog", "its name, and its battlefield")
	if causeway.x < 0:
		causeway = bog + Vector2i(1, 0)
		w.terrain[causeway.y * w.width + causeway.x] = WorldState.Terrain.SWAMP
		w.road[causeway] = true
	_check(w.travel_cost(causeway) <= WorldState.TRACK_COST and w.terrain_description(causeway).begins_with("Causeway") and w.battle_terrain(w.cell_center(causeway)) == "field",
		"a road over it: a road's speed and a road's field")
	# The save, and the settings from before.
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	_check(back != null and back.terrain == w.terrain and back.settings.swamps == w.settings.swamps, "a saved swamp comes back")
	var old := WorldSettings.from_preset("medium").to_dict()
	old.erase("swamps")
	_check(WorldSettings.from_dict(old).swamps == 0 and WorldSettings.legacy().swamps == 0 and SaveSystem.SAVE_VERSION >= 81, "a world from before the swamps has none")
	var dry := WorldSettings.from_preset("medium")
	dry.swamps = 0
	_check(_generate(dry, 5).terrain.count(WorldState.Terrain.SWAMP) == 0, "0% swamps: none")
	# Who lies in wait, who hunts.
	Game.world = w
	w.player_pos = w.cell_center(bog)
	_check(Game.where_now()["ground"] == "bog", "the company stands in a swamp")
	var plain := {"ground": "bog", "road": false, "night": false}
	_check(int(Ambush.odds(plain, "bandits", 2, [])["base"]) >= 40 and int(Ambush.laid_odds(plain, "bandits", [])["chance"]) > 0, "an ambush can be laid there, by them and by us")
	_check(Ambush.ground_text("bog") == "a swamp" and Ambush.text("seen", {"eyes": [["Ana", "", 5]], "where": plain}).contains("reeds"), "and it is told so")
	# The people of the swamp stand by it.
	var by_it := 0
	var astray := 0
	for seed_value in 8:
		var v := _generate(WorldSettings.from_preset("wild_lands"), 300 + seed_value)
		for t in v.towns:
			for a in t.attachments:
				if Trade.BOG_PLACES.has(a["id"]) and Trade.land_around(v, t.cell)["bog"] > 0.0:
					by_it += 1
					astray += 0 if v._near_terrain(a["cell"], WorldState.Terrain.SWAMP, 1) else 1
	_check(by_it > 0 and astray * 4 <= by_it, "bog-cutters, bog-iron diggers and eel weirs by their swamp (%d, %d astray)" % [by_it, astray])
	for kind in Lair.KINDS:
		_check(Lair.KINDS[kind]["terrain"].has(WorldState.Terrain.SWAMP), "%s knows what it thinks of swamps" % kind)
	var land := LandPainter.plan(w)
	var in_bog := 0
	for i in land.feet.size():
		if land.kinds[i].begins_with("fen") and land._at(land.fen, land.feet[i].x / LandPainter.T, land.feet[i].y / LandPainter.T) > -0.4:
			in_bog += 1
	_check(in_bog > w.terrain.count(WorldState.Terrain.SWAMP), "reeds and drowned trees stand in it (%d)" % in_bog)


## Step 42e (Fortunes): wealth that moves: what is weighed, a step up and what it builds, a step down and what shuts, what is said of it and what the company knows.
func _test_fortunes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4205
	var w := WorldState.new()
	w.generate(rng, WorldSettings.from_preset("medium"))
	_check(w.towns.all(func(t): return t.roots == t.wealth and t.fortune.is_empty() and t.works.is_empty() and t.shut.is_empty()), "every settlement begins with what its land gave it")
	_check(w.towns.all(func(t): return t.fortune_day > 1 - Fortunes.LOOK_DAYS - 1 and t.fortune_day <= 1), "and is weighed within twenty days, not all at once")
	var t: Town = w.towns.filter(func(x): return x.kind == "town")[0]
	t.wealth = Facilities.Wealth.GETTING_BY
	t.roots = t.wealth
	t.facilities = ["weaponsmith", "kennel", "church"]
	t.fortune_day = 10
	# Not enough: half of it is kept for the next time.
	t.fortune = {"contract": 4.0}
	Fortunes.look(w, t, 30)
	_check(t.wealth == Facilities.Wealth.GETTING_BY and is_equal_approx(float(t.fortune["contract"]), 2.0) and t.fortune_day == 30, "not enough for a step: half is kept (%s)" % t.fortune)
	# Two contracts and a little luck: a step richer, a place being built.
	t.fortune = {}
	Fortunes.note(t, "contract", 2)
	Fortunes.note(t, "cart", 2)
	_check(Fortunes.trend(t) == 1 and Fortunes.wealth_text(t).contains("rising"), "rising: %s" % Fortunes.wealth_text(t))
	_check(Fortunes.wealth_tip(t, 40).contains("contracts done for it: +6") and Fortunes.wealth_tip(t, 40).contains("day 50"), "its tooltip says from what, and when: %s" % Fortunes.wealth_tip(t, 40))
	Fortunes.look(w, t, 50)
	_check(t.wealth == Facilities.Wealth.WELL_OFF and t.works.size() == 1 and t.works[0]["opens"] == 50 + Fortunes.BUILD_DAYS and t.facilities.size() == 3, "a step richer, and a new place on its way (%s)" % [t.works])
	var made := str(t.works[0]["id"])
	_check(Facilities.is_open(made) and Facilities.can_stand(made, t) and not t.facilities.has(made), "one that a town may have, and does not yet: %s" % made)
	_check(w.news.any(func(n): return n["what"] == "building" and n["town"] == t.id and n["place"] == made) and Trade.news_text(w, w.news[-1]).contains(t.display_name), "said on the road: %s" % Trade.news_text(w, w.news[-1]))
	_check(not Facilities.here(t).has(made), "nobody can go in yet")
	# What the company knows is what it saw last, and what it hears.
	t.seen_day = 50
	Facilities.remember(t)
	Fortunes._open_doors(w, t, 69)
	_check(not t.facilities.has(made), "not a day early")
	Fortunes._open_doors(w, t, 70)
	_check(t.facilities.has(made) and t.works.is_empty() and w.news.filter(func(n): return n["town"] == t.id and n["place"] == made).size() == 1 and w.news[-1]["what"] == "opened", "open on the day, and only the last news of it is told")
	_check(not Facilities.known(t).has(made), "the company has not heard")
	Fortunes.heard(t, w.news[-1])
	_check(Facilities.known(t).has(made), "now it has")
	var near: Town = w.towns.filter(func(x): return x != t)[0]
	_check(Trade.news_at(w, t, 70).has(w.news[-1]) and not Trade.news_at(w, t, 70 + Trade.NEWS_DAYS + 1).has(w.news[-1]), "told for a while, like the rest")
	# Poorer: the newest shuts, unless it is the last of its kind.
	for o in w.towns:
		if o != t:
			o.facilities = ["church", "kennel"]
	t.facilities = ["kennel", "church", "alchemist"]
	t.wealth = Facilities.Wealth.GETTING_BY
	t.fortune = {}
	Fortunes.note(t, "sack")
	_check(Fortunes.trend(t) == -1, "sinking")
	Fortunes.look(w, t, 90)
	_check(t.wealth == Facilities.Wealth.POOR and t.shut == ["church"] and t.facilities == ["kennel", "alchemist"], "the newest that stands elsewhere too has shut (%s)" % [t.shut])
	_check(w.news[-1]["what"] == "shut" and Trade.news_text(w, w.news[-1]).contains("Times are hard"), "and is talked of: %s" % Trade.news_text(w, w.news[-1]))
	t.seen_places = ["church", "kennel"]
	Fortunes.heard(t, w.news[-1])
	_check(t.seen_places == ["kennel"], "heard: nobody goes there for a blessing")
	_check(Fortunes.status(t, "church") == "Shuttered" and Fortunes.door_tip(t, "church").contains("times mend"), "its tile says so")
	# It mends: the same place opens again, soon.
	t.fortune = {"contract": 9.0}
	Fortunes.look(w, t, 110)
	_check(t.shut.is_empty() and t.works.size() == 1 and t.works[0]["id"] == "church" and t.works[0]["again"] and t.works[0]["opens"] == 110 + Fortunes.AGAIN_DAYS, "it opens again, in five days")
	_check(Fortunes.status(t, "church").contains("115") and Fortunes.door_tip(t, "church").contains("again"), "with the day on its tile")
	# Poorer again before it has: back behind its shutters.
	t.fortune = {"sack": -14.0}
	Fortunes.look(w, t, 112)
	_check(t.works.is_empty() and t.shut == ["church"], "what was not open yet does not open")
	# Bounds, and the pull of the land.
	t.wealth = Facilities.Wealth.RICH
	t.roots = Facilities.Wealth.POOR
	t.fortune = {"contract": 90.0}
	Fortunes.look(w, t, 130)
	_check(t.wealth == Facilities.Wealth.RICH and float(t.fortune["nature"]) < 0.0, "no richer than rich, and its land pulls it back")
	t.wealth = Facilities.Wealth.POOR
	t.roots = t.wealth
	t.fortune = {"sack": -20.0}
	Fortunes.look(w, t, 150)
	_check(t.wealth == Facilities.Wealth.POOR, "nor poorer than poor")
	var sacked: Town = near
	sacked.wealth = Facilities.Wealth.POOR
	sacked.sacked_until = 200
	sacked.fortune = {"contract": 30.0}
	Fortunes.look(w, sacked, 160)
	_check(sacked.wealth == Facilities.Wealth.POOR, "nobody builds in a sacked settlement")
	sacked.sacked_until = -1
	# What counts, by the world's own hand.
	near.fortune = {}
	Trade.sack(near)
	_check(float(near.fortune["sack"]) == Fortunes.COUNTS["sack"], "a sack")
	# Saved, and an older save.
	t.works = [{"id": "stables", "opens": 170, "again": false}]
	t.shut = ["church"]
	t.fortune = {"cart": 0.6}
	t.seen_wealth = 2
	t.seen_places = ["kennel"]
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	var same: Town = back.towns[t.id]
	_check([same.roots, same.fortune, same.fortune_day, same.works, same.shut, same.seen_places, same.seen_wealth] == [t.roots, t.fortune, t.fortune_day, t.works, t.shut, t.seen_places, t.seen_wealth], "saved")
	_check(back.news.map(func(n): return [n["what"], n["place"]]) == w.news.map(func(n): return [n["what"], n["place"]]), "and what is said of it")
	var d: Dictionary = JSON.parse_string(JSON.stringify(t.to_dict()))
	for key in ["roots", "fortune", "fortune_day", "works", "shut", "seen_places", "seen_wealth"]:
		d.erase(key)
	var old := Town.from_dict(d)
	_check(old.roots == old.wealth and old.fortune.is_empty() and old.works.is_empty() and old.seen_wealth == -1 and Facilities.known(old) == Facilities.here(old), "an older save begins from what stands there, all of it known")
	d["works"] = [{"id": "nonsense", "opens": 3}, {"id": str(t.facilities[0]), "opens": 3}, "x"]
	_check(Town.from_dict(d).works.is_empty(), "nothing unknown is built")
	# A hundred days of the whole world: every rule holds.
	var months := WorldState.new()
	rng.seed = 7
	months.generate(rng, WorldSettings.from_preset("small"))
	var kinds := {}
	for x in months.towns:
		for id in x.facilities:
			kinds[id] = true
	var fine := true
	var moved := 0
	for day in range(1, 101):
		var before := months.towns.map(func(x): return x.wealth)
		Trade.daily(months, day)
		Trade.move_carts(months, 1.0, day)
		if day % 5 == 0:
			Fortunes.note(months.towns[day % months.towns.size()], "contract" if day % 10 == 0 else "burnt", 2)
		Fortunes.daily(months, day)
		for x in months.towns:
			moved += absi(x.wealth - before[x.id])
			var all: Array = x.facilities + x.works.map(func(y): return y["id"]) + x.shut
			fine = fine and all.all(func(id): return all.count(id) == 1 and Facilities.can_stand(id, x)) and absi(x.wealth - before[x.id]) <= 1
	_check(fine and moved > 2, "a hundred days: a step at a time, and never a place twice (%d steps)" % moved)
	_check(kinds.keys().all(func(id): return months.towns.any(func(x): return x.facilities.has(id))), "and no kind has gone from the land")


## Step 42a (Facilities): each settlement's wealth and the places drawn for it: as many as it has room for, none twice, none where it may not stand;
## every kind somewhere, an arms maker where the campaign begins; the same for the same land, so for an older save too; what the company knows of
## them, and asking the way.
func _test_facilities() -> void:
	var wealth := [0, 0, 0, 0]
	var towns := 0
	var surgeons := 0
	var stands := {}
	var worlds := 0
	var missing := 0
	for preset in WorldSettings.PRESET_ORDER:
		for seed_value in SEEDS:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_value
			var w := WorldState.new()
			w.generate(rng, WorldSettings.from_preset(preset))
			worlds += 1
			var good := true
			var there := {}
			for t in w.towns:
				wealth[t.wealth] += 1
				if t.kind == "town":
					towns += 1
					surgeons += 1 if t.facilities.has("surgeon") else 0
				var once := {}
				for id in t.facilities:
					good = good and Facilities.can_stand(id, t) and not once.has(id)
					once[id] = true
					there[id] = true
					stands[id] = int(stands.get(id, 0)) + 1
				var room := int(Facilities.ROOM[t.kind][t.wealth])
				var may: int = Facilities.KINDS.keys().filter(func(id): return Facilities.can_stand(id, t)).size()
				good = good and t.facilities.size() == mini(room, may)
			_check(good, "%s %d: every settlement has as many places as it has room for, each once and where it may stand" % [preset, seed_value])
			_check(Facilities.AT_THE_START.any(func(id): return w.towns[0].facilities.has(id)), "%s %d: somebody makes arms or armor where the campaign begins" % [preset, seed_value])
			missing += Facilities.KINDS.size() - there.size()
			if seed_value == SEEDS[0]:
				# The same land again, and an older save of it: the same places.
				var d: Dictionary = JSON.parse_string(JSON.stringify(w.to_dict()))
				var same := WorldState.from_dict(d)
				_check(same.towns.all(func(t): return t.facilities == w.towns[t.id].facilities and t.wealth == w.towns[t.id].wealth), "%s: saved and loaded" % preset)
				for td in d["towns"]:
					for key in ["wealth", "facilities", "heard"]:
						td.erase(key)
				var old := WorldState.from_dict(d)
				_check(old.towns.all(func(t): return t.facilities == w.towns[t.id].facilities and t.wealth == w.towns[t.id].wealth), "%s: an older save draws the same from its land" % preset)
	var all: int = wealth.reduce(func(sum, n): return sum + n, 0)
	print("  places: %d worlds; wealth %s of %d; towns with a surgeon %d of %d; kinds missing %d; each: %s" % [worlds, wealth, all, surgeons, towns, missing, stands])
	for i in 4:
		_check(wealth[i] * 100 >= all * [8, 20, 15, 4][i], "%s: often enough (%d of %d)" % [Facilities.WEALTH_NAMES[i], wealth[i], all])
	_check(surgeons * 100 >= towns * 35 and surgeons * 100 <= towns * 85, "some towns have a surgeon, some have none (%d of %d)" % [surgeons, towns])
	_check(missing == 0, "every kind stands somewhere in every world (%d missing)" % missing)
	# What the company knows: nothing of a place it has not been to nor heard of; asking the way tells of the nearest.
	Game.debug_seed = 42
	Game.new_campaign()
	var home: Town = Game.world.towns[0]
	for t in Game.world.towns:
		t.facilities = t.facilities.filter(func(id): return id != "surgeon")
	var far: Town = null
	for t in Game.world.towns:
		if t.kind == "village" and (far == null or Vector2(t.cell - home.cell).length() < Vector2(far.cell - home.cell).length()):
			far = t
	far.facilities = ["surgeon", "fighting_pit"]
	far.attachments = []
	for t in Game.world.towns:
		if t != far and Game.has_surgeon(t):  # farther than the village, whatever the map
			t.cell += Vector2i(1000, 0) if t != home else Vector2i.ZERO
	_check(not Facilities.visited(far) and Facilities.known(far).is_empty() and Facilities.map_line(far).contains("Not visited"), "a place never seen: nothing is known of it")
	var way := Facilities.ask_the_way(Game.world, home, "surgeon")
	_check(way.contains(far.display_name) and far.heard == ["surgeon"] and Facilities.known(far) == ["surgeon"], "asking the way names the nearest: %s" % way)
	_check(Facilities.map_line(far).contains("surgeon") and not Facilities.map_line(far).to_lower().contains("fighting pit"), "and the map's tooltip says it from then on: %s" % Facilities.map_line(far))
	_check(Town.from_dict(far.to_dict()).heard == ["surgeon"], "what was heard is saved")
	far.remember_wares(3)
	_check(Facilities.visited(far) and Facilities.map_line(far).contains(Facilities.wealth_name(far)), "once there, its wealth and all it has")
	_check(Facilities.has(far, "fighting_pit") and Facilities.KINDS.keys().all(func(id): return Facilities.is_open(id)), "all fifteen kinds of places are in the game (step 42f)")
	_check(Facilities.clean(["smith", "surgeon", "surgeon", "casino", 4]) == ["smith", "surgeon"], "a broken list is cleaned")


## Step 20e: the surgeon: where there is one, a castle's only for a company its house likes, the prices (halve once, heal
## now at twice the day's price, by the standing), the treatment itself, the mood, an injury saved as treated.
func _test_surgeon() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept_world = Game.world
	var kept_gold := Game.gold
	var kept_house: Dictionary = Game.house_rep.duplicate()
	var kept_town: Dictionary = Game.town_rep.duplicate()
	Game.world = w
	var village: Town = null
	var town: Town = null
	for t in w.towns:
		if t.kind == "village" and village == null:
			village = t
		if (t.kind == "town" or t.kind == "city") and town == null:
			town = t
	village.facilities = []
	town.facilities = ["surgeon"]  # step 42a: a town's is drawn
	town.attachments = []  # (no gift of a healers' camp in the prices)
	var h = w.houses[0]
	var castle: Town = w.towns[h.seat]
	_check(not Game.has_surgeon(village) and Game.has_surgeon(town) and Game.has_surgeon(castle), "a surgeon where one was drawn, and in every castle")
	town.facilities = []
	_check(Game.has_surgeon(town) == (town.kind == "city"), "none in a town without one; always in a city")
	town.facilities = ["surgeon"]
	Game.house_rep[h.id] = 0
	_check(Game.surgeon_refusal(castle).contains("not for hire"), "a castle's surgeon turns away a company its house does not like")
	Game.house_rep[h.id] = 15  # Liked
	_check(Game.surgeon_refusal(castle) == "", "... and tends one it likes")
	Game.town_rep[town.id] = 0
	var m := Combatant.create_recruit("farmer", RandomNumberGenerator.new(), "human")
	m.injuries.clear()
	var attack := m.melee_skill
	m.add_injury("slashed_arm", "melee_skill", -10, 6.0)
	var mood := m.mood
	_check(Game.surgeon_cost(town, m, 0, false) == 3 * Game.SURGEON_DAY_PRICE, "halving 6 days saves 3: 45 gold (%d)" % Game.surgeon_cost(town, m, 0, false))
	_check(Game.surgeon_cost(town, m, 0, true) == 6 * Game.SURGEON_DAY_PRICE * 2, "healing it now: 6 days at twice the price, 180 gold")
	Game.gold = 1000
	_check(Game.treat_injury(town, m, 0, false) and is_equal_approx(float(m.injuries[0]["days_left"]), 3.0) and Game.gold == 1000 - 45,
		"halved: 3 days left, 45 gold paid")
	_check(Game.surgeon_cost(town, m, 0, false) == 0 and not Game.treat_injury(town, m, 0, false), "once only: then only healing it now")
	_check(Combatant.from_dict(m.to_dict()).injuries[0].get("treated", false), "saved as treated")
	_check(Game.treat_injury(town, m, 0, true) and m.injuries.is_empty() and m.melee_skill == attack, "healed now: gone, its penalty given back")
	_check(m.mood > mood, "treated, the mood rises")
	m.add_injury("bruised_arm", "melee_skill", -8, 4.0)
	Game.gold = 5
	_check(not Game.treat_injury(town, m, 0, true), "not without the gold")
	Game.world = kept_world
	Game.gold = kept_gold
	Game.house_rep = kept_house
	Game.town_rep = kept_town


## Step 30a: the supplies: a new company's start, the counters, what each market sells (by kind, region, sacked), the
## stand-in prices, buying and selling, spoiling days, the save (and an older save given the start), the windows.
func _test_supplies() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept_world = Game.world
	var kept_gold := Game.gold
	var kept_supplies: Array = Game.supplies.duplicate(true)
	var kept_town: Dictionary = Game.town_rep.duplicate()
	var kept_company: Array = Game.company.duplicate()
	var kept_contracts: Array = Game.contracts.duplicate()
	Game.world = w
	Game.contracts = []
	Game.company = [Combatant.create_recruit("farmer", RandomNumberGenerator.new(), "human"),
		Combatant.create_recruit("hunter", RandomNumberGenerator.new(), "human")]
	Game.start_supplies()
	_check(Game.supply_total("food") == 40 and Game.supply_total("tools") == 20 and Game.supply_total("medicine") == 10,
		"a company sets out with 40 food, 20 tools and 10 medicine (%d, %d, %d)" % [Game.supply_total("food"), Game.supply_total("tools"), Game.supply_total("medicine")])
	_check(Game.mouths() == 2 and Game.food_days() == 20, "the food in days: 40 units for two mouths, 20 days")
	var village: Town = null
	var city: Town = null
	for t in w.towns:
		if t.kind == "village" and village == null:
			village = t
		if t.kind == "city" and city == null:
			city = t
	if city == null:
		city = w.towns[0]
		city.kind = "city"
	Game.town_rep[village.id] = 0
	Game.town_rep[city.id] = 0
	var day := Game.day()
	for t in [village, city]:  # step 32a: enough of everything, whatever stands around them
		_stock(t, Trade.Level.ENOUGH)
	var v_sold := Supplies.sold_at(village, day)
	_check(v_sold.has("bread") and v_sold.has("grain") and not v_sold.has("hardtack") and not v_sold.has("game"), "a village sells bread and grain, no hardtack, never fresh meat (%s)" % str(v_sold))
	_check(Supplies.sold_at(city, day).has("surgeon_chest") and not Supplies.sold_at(city, day).has("grain"), "a city sells the surgeon's chest, not grain")
	# Step 32a: the prices follow the level of what a thing is made of.
	_check(v_sold.has("dried_fish"), "dried fish where there is enough fish")
	village.stores["fish"] = 3.0
	_check(not Supplies.sold_at(village, day).has("dried_fish"), "and not where fish is short")
	var season := 1.0  # (step 32e: the seasons work through what is made, not on the price)
	for l in 4:
		village.stores["grain"] = Trade.LEVEL_DAYS[l]
		_check(Trade.level(village, "grain") == l and is_equal_approx(Supplies.place_factor(village, "bread", day), Trade.PRICE[l] * season),
			"grain at level %d: bread times %.2f" % [l, Trade.PRICE[l] * season])
		_check(Supplies.sold_at(village, day).has("bread") == (l > 0), "bread on sale unless there is no grain (level %d)" % l)
	_check(Game.supply_price(village, "bread") == roundi(8 * Trade.PRICE[3] * season), "what is plenty is cheap")
	village.stores["meat"] = 0.0
	_check(Game.beast_price(village, "mule") == 0 and Game.beast_price(city, "cart") == 220, "no mule where there is no meat; the cart at its worth where there is enough timber")
	village.stores["meat"] = 13.0
	_check(Game.beast_price(village, "mule") == 63, "a mule for less where the herds are (%d)" % Game.beast_price(village, "mule"))
	var kept_sack := village.sacked_until
	village.sacked_until = day + 5
	_check(Supplies.sold_at(village, day).all(func(id): return Supplies.type_of(id) != "food"), "a sacked village sells no food")
	_check(is_equal_approx(Supplies.place_factor(village, "tool_roll", day), Supplies.SACKED_FACTOR), "and asks twice as much for the rest")
	village.sacked_until = kept_sack
	# Buying and selling.
	Game.gold = 1000
	var price := Game.supply_price(village, "grain")
	var before := Game.supply_total("food")
	_check(Game.buy_supply(village, "grain") and Game.gold == 1000 - price and Game.supply_total("food") == before + 30, "bought a sack of grain: 30 food, its price paid")
	_check(not Game.buy_supply(village, "hardtack"), "not what the market does not sell")
	var last: Dictionary = Game.supplies[-1]
	_check(Supplies.days_left(last, day) == 40 and Supplies.entry_text(last, day).contains("spoils in 40 days"), "the grain spoils in 40 days, and says so")
	_check(Supplies.days_left(Supplies.entry("tool_roll", day), day) == -1 and not Supplies.entry_text(Supplies.entry("tool_roll", day), day).contains("spoils"), "a tool roll keeps")
	last["units"] = 15
	var half := Game.supply_sell_price(village, Game.supplies.size() - 1)
	_check(half == roundi(22 * Supplies.place_factor(village, "grain", day) * 0.5 * 0.5), "half a sack sells for half of half its price (%d)" % half)
	var gold := Game.gold
	_check(Game.sell_supply(village, Game.supplies.size() - 1) and Game.gold == gold + half and Game.supply_total("food") == before, "sold: the gold in, the food out")
	Game.gold = 0
	_check(not Game.buy_supply(village, "bread"), "not without the gold")
	# The save: kept as it was; unknown kinds and empty entries dropped.
	_check(Supplies.clean({"kind": "nonsense", "units": 4}).is_empty() and Supplies.clean({"kind": "bread", "units": 0}).is_empty(), "unknown or empty entries are dropped")
	_check(Supplies.clean({"kind": "bread", "units": 99.0, "spoils": 7.0}) == {"kind": "bread", "units": 10, "spoils": 7}, "an entry read back: whole numbers, no more than it holds")
	var d := Game.to_save_dict()
	_check(d["supplies"] == Game.supplies, "the supplies go into the save")
	Game.supplies = []
	_check(Game.apply_save_dict(d) and Game.supply_total("food") == before, "and come back")
	d.erase("supplies")
	d["meta"] = {"version": 50}
	_check(Game.apply_save_dict(d) and Game.supply_total("food") == 40, "an older save's company is given a new one's supplies")
	# The windows: the top bar's counters and their tooltip, the market's Supplies section.
	_check(WorldHUD.supply_count_text("food") == "%d d" % Game.food_days() and WorldHUD.supply_count_text("tools") == str(Game.supply_total("tools")) and WorldHUD.supplies_tip().contains("a unit feeds one for a day"), "the top bar's counters and their tooltip")
	Game.gold = 1000
	var market := MarketView.new(village)
	_check(market.find_child("BuySupply_grain", true, false) != null and market.find_child("SellSupply_0", true, false) != null, "the market buys and sells supplies")
	var buy: Button = market.find_child("BuySupply_grain", true, false)
	_check(buy.tooltip_text.contains("Worth 22 gold"), "the price's tooltip says where it comes from")
	market.free()
	var screen := CompanyScreen.new()
	_check(screen.find_child("SuppliesRow", true, false) != null, "the Company screen shows the supplies with the stash")
	screen.free()
	Game.world = kept_world
	Game.gold = kept_gold
	Game.supplies = kept_supplies
	Game.town_rep = kept_town
	Game.company = kept_company
	Game.contracts = kept_contracts


## Step 32f (docs/trade.md): the trade goods and valuables: the tables, the prices (no market pays more than it asks), the stock,
## buying and selling, the glut, what a banner and a robbed grave do to the standing, what the beaten leave, the save, the rows.
func _test_goods() -> void:
	var w := _generate(WorldSettings.from_preset("large"), SEEDS[0])
	var kept := {"world": Game.world, "gold": Game.gold, "rep": Game.town_rep.duplicate(), "house": Game.house_rep.duplicate(), "supplies": Game.supplies.duplicate(true),
		"company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(), "events": Game.reputation_events.duplicate(true), "goods": Game.goods.duplicate(),
		"battle": Game.pending_battle.duplicate(), "over": Game.game_over, "days": Game.time_days, "beasts": Game.beasts.duplicate()}
	Game.world = w
	Game.contracts = []
	Game.goods = {}
	Game.supplies = []
	Game.beasts = []
	Game.gold = 100000
	Game.time_days = 80.5
	Game.company = [_plain_recruit("farmer")]
	w.parties.clear()
	# The tables.
	for id in Goods.GOODS:
		var g: Dictionary = Goods.GOODS[id]
		_check((g["made"] + g["wanted"]).all(func(k): return WorldNames.REGION_KEYS.has(k)) and not g["made"].any(func(k): return g["wanted"].has(k)), "%s: made and wanted in known, different regions" % id)
	for key in WorldNames.REGION_KEYS:
		_check(Goods.GOODS.keys().filter(func(id): return Goods.GOODS[id]["made"].has(key)).size() >= 3 and Goods.GOODS.keys().any(func(id): return Goods.GOODS[id]["wanted"].has(key)),
			"%s makes some goods and wants others" % key)
	for faction in GameData.FACTIONS:
		var tiers: Array = Goods.VALUABLES.keys().filter(func(id): return Goods.VALUABLES[id]["faction"] == faction).map(func(id): return Goods.VALUABLES[id]["tier"])
		_check(tiers == [0, 1, 3, 5], "%s leave four valuables, finer by strength (%s)" % [faction, str(tiers)])
	# No market pays more than it asks, whatever the standing; carried from where it is made to where it is wanted, a load pays.
	var never := true
	for t in w.towns:
		for id in Goods.GOODS:
			for standing in [0.9, 1.0, 1.08, 1.15, 1.25]:
				if Goods.sell_price(t, id, 80, standing) >= Goods.buy_price(t, id, 80, standing) + (1 if Goods.buy_price(t, id, 80, standing) < 25 else 0):
					never = false
	_check(never, "no market pays more than it asks")
	var pays := 0
	var tried := 0
	for id in Goods.GOODS:
		var from: Array = w.towns.filter(func(t): return Goods.here(t, id) == "made")
		var to: Array = w.towns.filter(func(t): return Goods.here(t, id) == "wanted")
		if not from.is_empty() and not to.is_empty():
			tried += 1
			var gain := Goods.sell_price(to[0], id, 80, 1.0) - Goods.buy_price(from[0], id, 80, 1.0)
			pays += 1 if gain > 0 and gain < int(Goods.GOODS[id]["worth"]) * 0.6 else 0
	_check(tried >= 8 and pays == tried, "a load carried to where it is wanted pays, but no fortune (%d of %d)" % [pays, tried])
	# The stock: what the region makes, the same for a settlement and a day, none in a castle.
	for t in w.towns:
		Goods.restock(t, 80)
		var home: Array = t.goods.keys().filter(func(id): return Goods.here(t, id) == "made")
		_check(home.size() == int(Goods.KINDS_SOLD[t.kind]) or home.size() == Goods.GOODS.keys().filter(func(id): return Goods.here(t, id) == "made").size(),
			"%s (%s) sells its region's goods (%d)" % [t.display_name, t.kind, home.size()])
		_check(t.kind != "castle" or t.goods.is_empty(), "no goods for sale in a castle")
		var had: Dictionary = t.goods.duplicate()
		t.goods_day = -100
		Goods.restock(t, 80)
		_check(t.goods == had, "the same stock for the same day")
	# Buying and selling; each load sold takes a little off the next, for some days.
	var town: Town = w.towns.filter(func(t): return t.kind == "town")[0]
	town.house_id = -1
	Game.town_rep[town.id] = 0
	var id: String = town.goods.keys()[0]
	var n := int(town.goods[id])
	var price := Goods.buy_price(town, id, 80, 1.0)
	_check(Game.buy_good(town, id) and Game.gold == 100000 - price and int(Game.goods[id]) == 1 and int(town.goods.get(id, 0)) == n - 1, "a load bought")
	_check(is_equal_approx(Game.carried_weight(), float(Goods.GOODS[id]["weight"])), "it weighs")
	Game.goods = {id: 4}
	var first := Goods.sell_price(town, id, 80, 1.0)
	for i in 3:
		Game.sell_good(town, id)
	_check(Goods.sell_price(town, id, 80, 1.0) < first and int(Game.goods[id]) == 1, "the fourth load pays less than the first")
	_check(Goods.sell_price(town, id, 90, 1.0) >= Goods.sell_price(town, id, 80, 1.0) and Goods.glut(town, id, 90) == 0.0, "in ten days the market has forgotten")
	Game.goods = {}
	_check(not Game.sell_good(town, id), "nothing to sell")
	# Valuables: the same everywhere, more to those who work with them; the banner; the robbed grave.
	town.attachments = [{"id": "farms", "cell": town.cell}]
	_check(Goods.sell_price(town, "wedding_chain", 80, 1.25) == 85 and Goods.sell_price(town, "wedding_chain", 80, 0.9) == 85, "a valuable is worth the same whatever the standing")
	var plain := Goods.sell_price(town, "silk_skein", 80, 1.0)
	town.attachments = [{"id": "weavers", "cell": town.cell}]
	_check(Goods.sell_price(town, "silk_skein", 80, 1.0) == roundi(plain * Goods.WANTED_MORE), "weavers pay more for spider silk")
	town.favored_race = "elf"
	Game.goods = {"old_coins": 1, "lords_banner": 2}
	Game.sell_good(town, "old_coins")
	_check(int(Game.town_rep[town.id]) == Goods.OFFENCE, "grave goods offend an elf town")
	Game.sell_good(town, "lords_banner")
	var house: NobleHouse = w.houses[0]
	town.house_id = house.id
	Game.house_rep[house.id] = 0
	Game.sell_good(town, "lords_banner")
	_check(int(Game.house_rep[house.id]) == 5 and Game.goods.is_empty(), "a banner back in noble hands pleases the house, and only there")
	# What the beaten leave: about what the gold was worth, finer things from stronger bands.
	for faction in GameData.FACTIONS:
		for tier in [0, 1, 3, 5]:
			var gold := 0
			var total := 0
			var pieces := 0
			var finest := 0
			for s in 60:
				var coin: int = [30, 80, 350, 900][[0, 1, 3, 5].find(tier)]
				var haul := Goods.loot(faction, tier, coin, s)
				gold += coin
				total += int(haul["gold"])
				for thing in haul["goods"]:
					if Goods.is_valuable(thing):
						total += int(Goods.VALUABLES[thing]["worth"]) * int(haul["goods"][thing])
						pieces += int(haul["goods"][thing])
						finest = maxi(finest, int(Goods.VALUABLES[thing]["tier"]))
						_check(int(Goods.VALUABLES[thing]["tier"]) <= tier and Goods.VALUABLES[thing]["faction"] == faction, "%s at strength %d leave their own" % [faction, tier])
			_check(total >= gold and total < gold * 1.1, "%s at strength %d: worth what it was (%d for %d)" % [faction, tier, total, gold])
			_check(finest == tier and pieces <= 60 * Goods.MOST_PIECES, "%s at strength %d: the finest their strength allows turns up" % [faction, tier])
	_check(Goods.loot("bandits", 3, 400, 7) == Goods.loot("bandits", 3, 400, 7), "the same battle, the same loot")
	_check(Trade.booty_goods({"hides": 13.0, "timber": 27.0, "grain": 13.0}) == {"hide_bundle": 1, "seasoned_timber": 2}, "a robbed cart's hides and timber come as loads")
	var battle := {"party_id": -1, "lair_id": -1, "tier": 3, "faction": "wolves", "enemies": [], "party_name": "wolves", "loot": 100, "battle_seed": 3}
	Game._set_valuables(battle)
	_check(int(battle["loot"]) < 100 and not battle["valuables"].is_empty(), "wolves leave pelts, and less gold")
	Game.pending_battle = battle
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Game.goods == battle["valuables"], "won: the company has them")
	# The save, the windows.
	var d := Game.to_save_dict()
	_check(d["goods"] == Game.goods and Goods.clean({"wine": 2.0, "nonsense": 1, "salt": 0}) == {"wine": 2}, "the goods go into the save, unknown ones dropped")
	var back := Town.from_dict(JSON.parse_string(JSON.stringify(town.to_dict(), "", false, true)))
	_check(back.goods == town.goods and back.goods_day == town.goods_day and back.glut == town.glut, "a market's goods come back from it")
	Game.goods = {"amber": 2, "wolf_pelts": 1}
	town.goods = {"wine": 3}
	var view := MarketView.new(town)
	_check(view.find_child("BuyGood_wine", true, false) != null and view.find_child("SellGood_amber", true, false) != null and view.find_child("SellGood_wolf_pelts", true, false) != null, "the market's rows")
	view.free()
	_check(Goods.tip("amber").contains("the North") and Goods.tip("silk_skein").contains("cloth") and Goods.tip("old_coins").contains("Dwarves"), "the tooltips say where a thing is worth taking")
	for thing in Goods.GOODS.keys() + Goods.RAW.keys() + Goods.VALUABLES.keys():
		var icon := Goods.icon(thing)
		_check(icon != null and not Goods.tip(thing).contains("%"), "%s has an icon and a whole tooltip" % thing)
		_check(Goods.icon_texture(thing) != null or str(Goods.VALUABLES.get(thing, {}).get("faction", "")) in ["birds", "drowned", "chudo"], "%s has its painted icon" % thing)  # (step 41i: the birds' four wait for bronze_birds_prompts.md)
		icon.free()
	Game.world = kept["world"]
	Game.gold = kept["gold"]
	Game.town_rep = kept["rep"]
	Game.house_rep = kept["house"]
	Game.supplies = kept["supplies"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.reputation_events = kept["events"]
	Game.goods = kept["goods"]
	Game.pending_battle = kept["battle"]
	Game.game_over = kept["over"]
	Game.time_days = kept["days"]
	Game.beasts = kept["beasts"]


## Step 32e (docs/trade.md): the seasons work through what is made: the harvest, the empty winter, the frozen fishery; the prices
## of a year; fewer caravans in winter; the words in the tooltips.
func _test_season_trade() -> void:
	var w := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	w.parties.clear()
	for ware in Trade.WARES:
		_check(Trade.SEASON_MADE[ware].size() == 4 and absf(Trade.SEASON_MADE[ware].reduce(func(a, b): return a + b) / 4.0 - 0.9) < 0.21,
			"%s: a year's making is near the usual" % ware)
	var village: Town = w.towns.filter(func(t): return t.kind == "village")[0]
	var here := {"id": "fishery", "cell": village.cell}
	_check(Trade.season_made(w, {"id": "farms", "cell": village.cell}, Seasons.Season.WINTER) == 0.0 and Trade.season_made(w, {"id": "farms", "cell": village.cell}, Seasons.Season.AUTUMN) > 2.0,
		"farms: the harvest, and nothing in winter")
	var was: int = w.climate[village.cell.y * w.width + village.cell.x]
	w.climate[village.cell.y * w.width + village.cell.x] = WorldState.Climate.SNOW
	_check(Trade.season_made(w, here, Seasons.Season.WINTER) == 0.0 and Trade.season_made(w, here, Seasons.Season.SUMMER) > 0.0, "a northern fishery freezes in winter")
	w.climate[village.cell.y * w.width + village.cell.x] = WorldState.Climate.TEMPERATE
	_check(Trade.season_made(w, here, Seasons.Season.WINTER) > 0.0, "one in a mild land does not")
	w.climate[village.cell.y * w.width + village.cell.x] = was
	# A year (and the spring before it): food dear in spring and winter, cheap in autumn, near step 31's prices.
	var price := [0.0, 0.0, 0.0, 0.0]
	var n := [0, 0, 0, 0]
	for d in range(1, 301):
		Trade.daily(w, d)
		for i in 4:
			Trade.move_carts(w, 0.25, d)
		if d <= 60:
			continue
		for t in w.towns:
			for ware in Trade.FOOD_WARES:
				price[Seasons.season(d)] += Trade.price_factor(t, ware)
				n[Seasons.season(d)] += 1
	for i in 4:
		price[i] /= n[i]
	_check(price[3] > price[1] + 0.05 and price[0] > price[1] + 0.05 and price[2] < price[1] - 0.05, "food: spring %.2f, summer %.2f, autumn %.2f, winter %.2f" % price)
	_check(price[2] > 0.69 and price[2] < 0.9 and price[3] > 1.05 and price[3] < 1.36, "the harvest cheap, the winter dear, nobody ruined")
	# The words.
	var kept_world = Game.world
	var kept_days := Game.time_days
	Game.world = w
	Game.time_days = 200.5
	_check(Attachments.tip("farms").contains("nothing until spring"), "the farms' tooltip in winter")
	_check(Seasons.land_line(200).contains("food grows dear") and MarketView.supply_price_tip(village, "bread", true).contains("Winter"), "and the day's and the market's")
	Game.time_days = 130.5
	_check(Attachments.tip("farms").contains("twice its usual") and not Attachments.tip("iron_mine").contains("Autumn"), "in autumn, and nothing said of what does not change")
	Game.world = kept_world
	Game.time_days = kept_days


## Step 32d (docs/trade.md): the gear's price and stock by its ware, and each people's gift: every one named, its text told in the
## tooltip, and what it does tried in a settlement that has it (and not in one whose place is burnt).
func _test_gifts() -> void:
	var w := _generate(WorldSettings.from_preset("small"), SEEDS[0])
	var kept := {"world": Game.world, "gold": Game.gold, "rep": Game.town_rep.duplicate(), "supplies": Game.supplies.duplicate(true), "stash": Game.stash.duplicate(),
		"company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(), "kit": Game.kit.duplicate(), "beasts": Game.beasts.duplicate(), "days": Game.time_days}
	Game.world = w
	Game.contracts = []
	Game.kit = []
	Game.beasts = []
	Game.supplies = []
	Game.stash = []
	Game.gold = 100000
	Game.time_days = 80.5  # summer: food at its usual price
	Game.company = [_plain_recruit("farmer")]
	w.parties.clear()
	var village: Town = w.towns.filter(func(t): return t.kind == "village")[0]
	Game.town_rep[village.id] = 0
	_stock(village, Trade.Level.ENOUGH)
	var give := func(place: String) -> void:
		village.attachments = [{"id": place, "cell": village.attachments[0]["cell"]}]
	var dice := RandomNumberGenerator.new()
	# Gear by its ware: every piece a market may sell follows one, but the accessories; gentle prices; the stock.
	give.call("farms")
	for id in GameData.WEAPONS.keys() + GameData.ARMORS.keys():
		if GameData.is_natural(id) or GameData.is_loot_only(id) or GameData.is_basic(id) or GameData.is_unique(id):
			continue
		var ware := Trade.item_ware(id)
		_check((ware == "") == (GameData.item_slot(id) == "accessory") and (ware == "" or Trade.WARES.has(ware)), "%s is made of %s" % [id, ware])
	_check(Trade.item_ware("bow") == "timber" and Trade.item_ware("sword") == "iron" and Trade.item_ware("gambeson") == "cloth" and Trade.item_ware("leather_armor") == "hides", "bows of timber, swords of iron")
	var usual := Game.buy_price(village, "sword")
	_check(usual == roundi(int(GameData.item("sword")["price"]) * GameData.buy_markup("sword")), "enough iron: the usual price")
	for l in 4:
		village.stores["iron"] = Trade.LEVEL_DAYS[l]
		_check(Game.buy_price(village, "sword") == roundi(int(GameData.item("sword")["price"]) * GameData.buy_markup("sword") * Trade.GEAR_PRICE[l])
			and Game.sell_price(village, "sword") == roundi(GameData.sell_price("sword") * Trade.GEAR_PRICE[l]), "iron at level %d: a sword bought and sold at x%.2f" % [l, Trade.GEAR_PRICE[l]])
	var seen := {}
	for l in [0, 3]:
		village.stores["iron"] = Trade.LEVEL_DAYS[l]
		var n := 0
		for i in 60:
			dice.seed = i
			village.refresh_market(dice, 80)
			n += village.market.filter(func(id): return Trade.item_ware(id) == "iron" and id != village.find).size()
		seen[l] = n
	_check(seen[0] == 0 and seen[3] > 20, "no iron, nothing made of it on sale; plenty, more of it (%d)" % seen[3])
	_check(MarketView.price_tip(village, "sword", true).contains("Iron here: plenty (×0.90 for gear)"), "the price's tooltip says so")
	_stock(village, Trade.Level.ENOUGH)
	# Every people's own place has a gift, no two texts alike, told in its tooltip.
	var texts := {}
	for id in Attachments.PLACES:
		_check(Gifts.GIFTS.has(id) == Attachments.PLACES[id].has("race"), "%s: a gift if and only if it is a people's own" % id)
		if Gifts.GIFTS.has(id):
			texts[Gifts.text(id)] = true
			_check(Attachments.tip(id).contains(Gifts.text(id)), "%s: its tooltip tells its gift" % id)
	_check(texts.size() == 32, "32 gifts, no two alike")
	# What they do: supplies sold only there, and not when the place is burnt.
	for id in Gifts.GIFTS:
		for kind in Gifts.GIFTS[id].get("sells", []):
			give.call("farms")
			_check(not Supplies.sold_at(village, 80).has(kind), "%s is not sold elsewhere" % kind)
			give.call(id)
			_check(Supplies.sold_at(village, 80).has(kind) and Game.buy_supply(village, kind), "%s sells %s" % [id, kind])
			village.attachments[0]["burnt_until"] = 90
			_check(not Supplies.sold_at(village, 80).has(kind), "%s burnt: no %s" % [id, kind])
	# Prices.
	give.call("farms")
	var plain := {"grain": Game.supply_price(village, "grain"), "mule": Game.beast_price(village, "mule"), "gambeson": Game.buy_price(village, "gambeson"),
		"shield": Game.buy_price(village, "wooden_shield"), "mail": Game.buy_price(village, "ring_jerkin"), "arrows": Game.buy_price(village, "arrow_quiver")}
	give.call("trampled_acres")
	_check(Game.supply_price(village, "grain") < plain["grain"] and MarketView.supply_price_tip(village, "grain", true).contains("Trampled acres"), "the double sack: cheaper grain, and the tooltip says why")
	give.call("great_herd")
	_check(Game.beast_price(village, "mule") == roundi(90 * 0.7) and plain["mule"] == 90, "the great herd: a cheaper mule")
	give.call("nettle_looms")
	_check(Game.buy_price(village, "gambeson") < plain["gambeson"] and Game.buy_price(village, "sword") == usual, "the nettle looms: cheaper cloth armor, nothing else")
	give.call("prop_yard")
	village.refresh_market(dice, 80)
	_check(Game.buy_price(village, "wooden_shield") < plain["shield"] and village.market.filter(func(id): return Gifts.in_group(id, "shields")).size() >= 2, "the prop-yard: shields, and cheaper")
	give.call("sky_mine")
	_check(Game.buy_price(village, "ring_jerkin") < plain["mail"], "the sky-mine: cheaper mail")
	give.call("crown_cutters")
	village.refresh_market(dice, 80)
	_check(Game.buy_price(village, "arrow_quiver") < plain["arrows"] and village.market.has("great_quiver"), "the crown-cutters: arrows for half, great quivers in a village")
	give.call("farms")
	village.stores["grain"] = 8.0
	for i in 20:
		Trade._make_and_use(village, w, 200)
	var lean := Trade.level(village, "grain")
	give.call("cellar_fields")
	village.stores["grain"] = 8.0
	for i in 20:
		Trade._make_and_use(village, w, 200)
	_check(lean == Trade.Level.SHORT and Trade.level(village, "grain") == Trade.Level.PLENTY, "the cellar fields: grain in the dead of winter")
	_stock(village, Trade.Level.ENOUGH)
	# Food and herbs that keep.
	give.call("moon_sown_meadow")
	_check(int(Gifts.kept(village, Supplies.entry("bread", 80), 80)["spoils"]) - 80 == 2 * (int(Supplies.entry("bread", 80)["spoils"]) - 80), "the moon-sown meadow: bread keeps twice as long")
	give.call("blind_fish_pools")
	Game.supplies = []
	_check(Game.buy_supply(village, "dried_fish") and int(Game.supplies[-1]["spoils"]) == -1, "the blind fish never spoils")
	give.call("old_grove")
	_check(Game.buy_supply(village, "herbs") and int(Game.supplies[-1]["spoils"]) == -1, "nor do the old grove's herbs")
	# Better gear, more of it, the blade.
	for pair in [["high_loom", "light"], ["singing_wood", "bows"], ["deep_forge", "metal"]]:
		give.call(pair[0])
		village.refresh_market(dice, 80)
		_check(village.market.any(func(id): return Gifts.in_group(id, pair[1]) and GameData.item_grade(id) == "quality"), "%s: a Quality piece in a village's market" % pair[0])
	give.call("lance_makers")
	village.refresh_market(dice, 80)
	_check(village.market.filter(func(id): return Gifts.in_group(id, "poles")).size() >= 3, "the lance-makers: three more spears or polearms")
	give.call("star_iron_hollow")
	village.refresh_market(dice, 80, 0)
	var blade := Gifts.season_blade(village, 80)
	_check(not village.market.has(blade), "no star-iron blade in the early days")
	village.refresh_market(dice, 80, 1)
	_check(village.market.has(blade) and GameData.item_grade(blade) == "masterwork", "the star-iron blade of the season (%s)" % blade)
	_check(Game.buy_item(village, village.market.find(blade)), "bought")
	village.refresh_market(dice, 83, 1)
	_check(not village.market.has(blade), "one a season")
	village.refresh_market(dice, 80 + Seasons.LENGTH, 1)
	_check(village.market.has(Gifts.season_blade(village, 80 + Seasons.LENGTH)), "another the next")
	# Services in a village.
	give.call("farms")
	village.facilities = []  # step 42a
	_check(not Game.has_smith(village) and not Game.has_surgeon(village), "no smith nor surgeon in a village")
	var m: Combatant = Game.company[0]
	m.add_injury("bruised_arm", "melee_skill", -8, 6.0)
	give.call("healers_camp")
	_check(Game.has_surgeon(village) and Game.surgeon_cost(village, m, 0, false) == ceili(3 * Game.SURGEON_DAY_PRICE * 0.5), "but for the healers' camp, at half the price")
	give.call("boiling_vats")
	m.set_gear("chest", "chainmail")
	m.armor_wear = {"chest": 40}
	_check(Game.has_smith(village) and absi(Game.smith_cost(village) * 2 - Game.smith_cost()) <= 1 and Game.mend_at_smith(village), "and the boiling vats' armorers")
	# Stores: the cliff granary's settlement, and the ford nets' neighbours.
	give.call("cliff_granary")
	village.stores["grain"] = 0.0
	var other: Town = w.towns.filter(func(t): return t != village and Vector2(t.cell).distance_to(Vector2(village.cell)) <= 14.0)[0]
	other.attachments = []
	other.stores["fish"] = 0.0
	Trade.daily(w, 81)
	_check(Trade.level(village, "grain") >= Trade.Level.ENOUGH, "the cliff granary: never short of grain")
	give.call("ford_nets")
	Trade.daily(w, 82)
	_check(Trade.level(other, "fish") >= Trade.Level.ENOUGH, "the ford nets: nor their neighbours of fish")
	# The kit: each piece on sale once, bought for good, and what it does.
	for place in Gifts.GIFTS:
		if not Gifts.GIFTS[place].has("kit"):
			continue
		var id := str(Gifts.GIFTS[place]["kit"])
		give.call(place)
		_check(Game.kit_for_sale(village) == id, "%s sells %s" % [place, id])
		var view := MarketView.new(village)
		_check(view.find_child("BuyKit_" + id, true, false) != null, "it is in the market")
		view.free()
		_check(Game.buy_kit(village, id) and Game.has_kit(id) and not Game.buy_kit(village, id) and Game.kit_for_sale(village) == "", "%s: bought once" % id)
	_check(Game.kit.size() == Gifts.KIT.size() - 2 and not Game.kit.has(Taming.POLE), "the whole kit but the kennels' catch-pole and the fiery finger (%d)" % Game.kit.size())
	Game.supplies = []
	Game.gain_supply("bread", 10, 80)
	_check(int(Game.supplies[0]["spoils"]) - 80 == ceili((int(Supplies.entry("bread", 80)["spoils"]) - 80) * 1.5), "in the wraps food keeps half as long again")
	Game.supplies = []
	Game.beasts = ["mule"]
	var limit := Game.carry_limit()
	var pace := Game.travel_pace()
	Game.time_days = 200.5
	var mood := m.mood
	Game._cold_night(200)
	_check(m.mood == mood, "no cold nights in the felt tent")
	var all_kit: Array = Game.kit
	Game.kit = []
	_check(limit - Game.carry_limit() == 20 and is_equal_approx(pace / Game.travel_pace(), 1.05), "the harness carries more, the soles march faster")
	Game._cold_night(200)
	_check(m.mood < mood, "without the tent the night is cold")
	_check(Gifts.poison_turns(4) == 4, "poison runs its course without the flask")
	var at := w.player_pos
	for y in w.height:
		for x in w.width:
			if w.climate_at(Vector2i(x, y)) == WorldState.Climate.SNOW:
				w.player_pos = w.cell_center(Vector2i(x, y))
	var on_snow := Game.travel_pace()
	Game.kit = ["fur_cloaks", "lichen_flask"]
	_check(is_equal_approx(Game.travel_pace() / on_snow, Gifts.CLOAKS_PACE), "the fur cloaks march faster over snow")
	_check(Gifts.poison_turns(4) == 2 and Gifts.poison_turns(1) == 1, "with the flask, half as long, a turn at least")
	w.player_pos = w.cell_center(village.cell)
	Game.world.climate[village.cell.y * w.width + village.cell.x] = WorldState.Climate.TEMPERATE
	Game.time_days = 80.5
	_check(is_equal_approx(Game.travel_pace(), on_snow), "and no faster elsewhere")
	w.player_pos = at
	Game.kit = []
	# The trout lifts the mood of the night.
	m.mood = 50
	Game.food_log = [["bread", "grain"], ["bread", "grain"], ["bread", "grain"]]
	Game.supplies = [Supplies.entry("smoked_trout", 200)]
	Game._eat(200)
	var with_trout := m.mood
	m.mood = 50
	Game.food_log = [["bread", "grain"], ["bread", "grain"], ["bread", "grain"]]
	Game.supplies = [Supplies.entry("dried_fish", 200)]
	Game._eat(200)
	_check(with_trout > m.mood, "a supper of smoked trout (%d against %d)" % [with_trout, m.mood])
	Game.kit = all_kit
	var d := Game.to_save_dict()
	_check(d["kit"] == all_kit, "the kit goes into the save")
	Game.world = kept["world"]
	Game.gold = kept["gold"]
	Game.town_rep = kept["rep"]
	Game.supplies = kept["supplies"]
	Game.stash = kept["stash"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.kit = kept["kit"]
	Game.beasts = kept["beasts"]
	Game.time_days = kept["days"]


## Step 32c (docs/trade.md): bands that burn or hold what stands around the settlements: they go there, their time, what it
## does to the ware; saved or freed by the company; the news, as it travels; the two contracts, from the board to the pay; the save.
func _test_place_trouble() -> void:
	var w := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	var kept := {"world": Game.world, "gold": Game.gold, "rep": Game.town_rep.duplicate(), "house": Game.house_rep.duplicate(),
		"supplies": Game.supplies.duplicate(true), "company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(),
		"events": Game.reputation_events.duplicate(true), "battle": Game.pending_battle.duplicate(), "over": Game.game_over, "glory": Game.glory,
		"days": Game.time_days, "log": Game.log_lines.duplicate()}
	Game.world = w
	Game.contracts = []
	Game.supplies = []
	Game.glory = 0
	Game.time_days = 100.5
	Game.company = [_plain_recruit("farmer")]
	w.parties.clear()
	for t in w.towns:
		_stock(t, Trade.Level.PLENTY)
	var town: Town = null
	for t in w.towns:
		if t.kind == "village" and Trade.BRING_UNITS.has(Attachments.ware_of(t.attachments[0]["id"])):
			town = t
			break
	var a: Dictionary = town.attachments[0]
	var ware := Attachments.ware_of(a["id"])
	Game.town_rep[town.id] = 0
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	var far := Vector2(-99999, -99999)
	var new_band := func(id: int, deed: String, tier := 1) -> EnemyParty:
		var b := EnemyParty.create(id, tier, dice, "bandits")
		b.pos = w.cell_center(a["cell"]) + Vector2(70, 0)
		w.parties.append(b)
		Trade.send_to_place(w, b, town.id, 0, deed)
		return b
	var arrive := func(b: EnemyParty) -> void:
		for i in 200:
			if b.at_place:
				return
			b.update(0.05, w, far, false, dice, 1.0, 100.5)
	# Burning: on its way nothing has happened; there, half a day of fire; then nothing is made for ten days.
	var band: EnemyParty = new_band.call(801, "burn")
	_check(Trade.place_state(w, a, 100) == "" and Trade.place_band(w, a) == band, "a band on its way: the place still works")
	arrive.call(band)
	_check(band.at_place and Trade.place_state(w, a, 100) == "burning" and w.cart_news[-1]["what"] == "burning" and w.news.is_empty(), "there, it sets fire to it; no news yet")
	_check(Trade.place_state_text(w, a, 100).contains(band.display_name), "the tooltip says who")
	band.update(0.1, w, band.pos, true, dice, 1.0, 100.6)
	_check(band.mode != EnemyParty.Mode.CHASE and band.at_place, "busy, it does not turn on the company")
	band.update(Trade.BURN_DAYS, w, far, false, dice, 1.0, 101.1)
	_check(Trade.place_state(w, a, 101) == "burnt" and int(a["burnt_until"]) == 101 + Trade.BURNT_DAYS and band.place_town < 0 and not band.is_free(101.2), "burnt, for ten days; the band rests")
	_check(Trade.level(town, ware) == Trade.Level.NONE and Trade.price_factor(town, ware) == Trade.PRICE[0], "the settlement has hardly any left")
	for d in 5:
		Trade._make_and_use(town, w, 102 + d)
	_check(Trade.level(town, ware) == Trade.Level.NONE, "and it does not come back by itself while it is burnt")
	Trade._make_and_use(town, w, 111)
	_check(Trade.place_state(w, a, 111) == "" and Trade.level(town, ware) >= Trade.Level.ENOUGH, "built again, it works")
	# The news: it travels, is told once, and is forgotten when it no longer holds.
	_check(w.news.size() == 1 and Trade.news_at(w, town, 101).size() == 1, "at home it is known at once")
	var distant: Town = town
	for t in w.towns:
		if Vector2(t.cell).distance_to(Vector2(town.cell)) > Vector2(distant.cell).distance_to(Vector2(town.cell)):
			distant = t
	var tiles := Vector2(distant.cell).distance_to(Vector2(town.cell))
	_check(tiles > Trade.NEWS_SPEED and Trade.news_at(w, distant, 101).is_empty() and Trade.news_at(w, distant, 101 + ceili(tiles / Trade.NEWS_SPEED)).size() == 1,
		"far away it is heard some days later (%d tiles)" % tiles)
	Game.time_days = 105.5
	Game._hear_news(town)
	var told: String = Game.log_lines[-1]
	Game._hear_news(town)
	_check(told.contains(town.display_name) and w.news[0]["told"] and Game.log_lines.count(told) == 1, "the journal tells it once")
	Game.time_days = 110.5
	_check(Game.road_talk(town).is_empty() and Game.road_talk(distant).size() == 1 and Trade.news_at(w, town, 112).is_empty(), "other settlements' windows repeat it while it holds")
	Game.time_days = 105.5
	# Beaten while it burns: saved, and the settlement thinks better of the company.
	w.parties.clear()
	a.erase("burnt_until")
	band = new_band.call(802, "burn")
	arrive.call(band)
	Game.pending_battle = {"party_id": band.id, "tier": 1, "faction": "bandits", "enemies": [], "party_name": band.display_name, "loot": 0,
		"place": [band.place_town, band.place_index, band.place_deed]}
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Trade.place_state(w, a, 105) == "" and not a.has("held_by") and int(Game.town_rep[town.id]) == Trade.SAVED_STANDING, "beaten in time: it is saved")
	# Held: it makes nothing, the store runs dry; the board asks for help on top of its usual work.
	_stock(town, Trade.Level.PLENTY)
	band = new_band.call(803, "hold")
	arrive.call(band)
	_check(Trade.place_state(w, a, 105) == "held" and w.news.any(func(n): return n["what"] == "held"), "held, and it is news")
	for d in 4:
		Trade._make_and_use(town, w, 106 + d)
	_check(Trade.level(town, ware) == Trade.Level.NONE, "what was left is gone in days")
	town.contract_offers = []
	Game._refresh_contract_offers(town)
	var clears: Array = town.contract_offers.filter(func(o): return o["type"] == "clear")
	var brings: Array = town.contract_offers.filter(func(o): return o["type"] == "bring")
	_check(clears.size() == 1 and int(clears[0]["party_id"]) == band.id and clears[0]["place"] == a["id"], "the board asks to drive them out")
	_check(brings.size() == 1 and brings[0]["ware"] == ware and int(brings[0]["units"]) == int(Trade.BRING_UNITS[ware]), "and to bring what it lacks")
	_check(int(brings[0]["reward"]) > int(brings[0]["units"]) / float(Supplies.kind(Trade.BOOTY[ware])["units"]) * int(Supplies.kind(Trade.BOOTY[ware])["price"]) * 2,
		"for well over the price (%d gold)" % int(brings[0]["reward"]))
	for o in clears + brings:
		_check(Game.accept_refusal(o) == "" and not Game.contract_offer_text(town, o).contains("%") and not Game.offer_where_text(o).contains("%")
			and Game.contract_deed(o) != "", "%s: the offer reads whole" % o["type"])
	var before: int = town.contract_offers.size()
	Game._refresh_contract_offers(town)
	_check(town.contract_offers.size() == before, "not twice on the same board")
	# Driven out under contract: it works again, and the pay waits.
	_check(Game.accept_contract(town, town.contract_offers.find(clears[0])), "taken")
	var c: Dictionary = Game.contracts[0]
	var rep := Game.town_reputation(town)
	Game.pending_battle = {"party_id": band.id, "tier": 1, "faction": "bandits", "enemies": [], "party_name": band.display_name, "loot": 0,
		"place": [band.place_town, band.place_index, band.place_deed]}
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(c.get("done", false) and Trade.place_state(w, a, 105) == "" and Game.town_reputation(town) == rep, "driven out: the contract is done, its standing comes with the pay")
	_check(Game.claim_contract(town, int(c["id"])) == int(c["reward"]), "and is paid")
	# Goods brought: not before the company has them all; then the settlement has them.
	_check(Game.accept_contract(town, town.contract_offers.find(brings[0])), "the goods' contract is taken")
	c = Game.contracts[0]
	var kind := str(Trade.BOOTY[ware])
	Game.gain_supply(kind, int(c["units"]) - 1)
	_check(not Game.hand_over(town, int(c["id"])) and Game.ware_units(ware) == int(c["units"]) - 1, "one short: nothing is handed over")
	_check(not c.get("done", false) and Game.contract_target_pos(c) == w.cell_center(town.cell), "its marker is on the settlement")
	Game.gain_supply(kind, 6)
	_check(Game.hand_over(town, int(c["id"])) and Game.ware_units(ware) == 5 and c["done"], "handed over, the rest kept")
	_check(Trade.level(town, ware) == Trade.Level.PLENTY, "the settlement has plenty of it now")
	_check(Game.claim_contract(town, int(c["id"])) == int(c["reward"]) and Game.contracts.is_empty(), "and pays")
	# The world does it by itself, never more than its share at a time, never in the first days.
	var free := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	free.parties.clear()
	for i in 12:
		var b := EnemyParty.create(900 + i, 1, dice, "bandits")
		var t: Town = free.towns[i % free.towns.size()]
		b.pos = free.cell_center(t.cell) + Vector2(60, 0)
		free.parties.append(b)
	for d in range(1, Trade.TROUBLE_FROM):
		Trade.trouble(free, d)
	_check(free.parties.all(func(p): return p.place_town < 0), "no trouble in the first days")
	var most := maxi(1, roundi(free.towns.size() / Trade.TROUBLE_PER_TOWNS))
	for d in range(20, 60):
		Trade.trouble(free, d)
	var bound := free.parties.filter(func(p): return p.place_town >= 0).size()
	_check(bound == most, "then a few at a time (%d of %d)" % [bound, most])
	# The save, with a place burnt, another held, and the news.
	w.parties.clear()
	var other: Town = w.towns.filter(func(t): return t != town)[0]
	other.attachments[0]["burnt_until"] = 120
	band = new_band.call(804, "hold", 2)
	arrive.call(band)
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", false, true)))
	_check(Trade.place_state(back, back.towns[town.id].attachments[0], 106) == "held" and Trade.place_state(back, back.towns[other.id].attachments[0], 106) == "burnt"
		and back.news == w.news and back.parties[0].to_dict() == band.to_dict(), "it all comes back from the save")
	var row := WorldHUD.attachments_row(town)
	_check((row.get_child(1) as Label).tooltip_text.contains(band.display_name), "the settlement's window says who holds it")
	row.free()
	_check(MarketView.wares_row(town).find_child("Ware_" + ware, true, false).tooltip_text.contains(band.display_name), "and the market why there is so little")
	Game.world = kept["world"]
	Game.gold = kept["gold"]
	Game.town_rep = kept["rep"]
	Game.house_rep = kept["house"]
	Game.supplies = kept["supplies"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.reputation_events = kept["events"]
	Game.pending_battle = kept["battle"]
	Game.game_over = kept["over"]
	Game.glory = kept["glory"]
	Game.time_days = kept["days"]
	Game.log_lines = kept["log"]


## Step 32b (docs/trade.md): the carts cross the map and trade on arrival; robbers see one, fall on it, and take its load or are
## driven off; the company saves it (its people as allies, the pay, the standing) or loses it; the booty of a beaten band; the
## caravan contract's cart; the save.
func _test_carts() -> void:
	var w := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	var kept := {"world": Game.world, "gold": Game.gold, "rep": Game.town_rep.duplicate(), "house": Game.house_rep.duplicate(),
		"supplies": Game.supplies.duplicate(true), "company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(),
		"events": Game.reputation_events.duplicate(true), "battle": Game.pending_battle.duplicate(), "over": Game.game_over}
	Game.world = w
	Game.contracts = []
	w.parties.clear()
	for t in w.towns:
		_stock(t, Trade.Level.ENOUGH)
	Trade.make_carts(w)
	var c: TradeCart = w.carts[0]
	var home: Town = w.towns[c.home]
	var near: Array = w.towns.filter(func(t): return t != home and Trade.cart_days(w, home, t) <= Trade.CART_REACH)
	_check(not near.is_empty() and c.merchant != "" and c.merchant == c.people(w)[0].display_name, "a cart has a merchant, always the same (%s)" % c.merchant)
	_check(c.people(w).size() == 1 + c.guards(w) and c.people(w)[1].display_name == c.people(w)[1].display_name, "and guards")
	# A trip: it sets out from the settlement with plenty, is on the road, and the stores change when it arrives.
	home.stores["iron"] = 20.0
	near[0].stores["iron"] = 2.0
	near[0].stores["fish"] = 20.0
	home.stores["fish"] = 2.0
	Trade.send_out(w, 200)
	_check(c.dest >= 0 and c.load.has("iron") and c.on_road() and home.stores["iron"] < 20.0, "it sets out with what home has plenty of")
	var dest: Town = w.towns[c.dest]
	var iron: float = dest.stores["iron"]
	Trade.move_carts(w, 0.05, 200)
	_check(c.pos.distance_to(w.cell_center(home.cell)) > 1.0 and dest.stores["iron"] == iron, "on the road, nothing has arrived yet")
	for i in 400:
		if c.turned:
			break
		Trade.move_carts(w, 0.05, 200)
	_check(c.turned and dest.stores["iron"] > iron, "arrived: the iron is in the other market")
	for i in 400:
		if c.dest < 0:
			break
		Trade.move_carts(w, 0.05, 200)
	_check(c.dest < 0 and c.rest_until == 200 + int(Trade.CART_REST[Seasons.season(200)]) and int(Trade.CART_REST[3]) > int(Trade.CART_REST[1]),
		"home again, resting longer in winter")
	# Robbers: they see it, run it down, and stand on it while it lasts.
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var far := Vector2(-99999, -99999)
	var set_up := func(tier: int, faction := "bandits") -> EnemyParty:
		w.parties.clear()
		w.cart_news.clear()
		c.dest = dest.id
		c.turned = false
		c.attacker = -1
		c.load = {"grain": 14.0, "iron": 13.0, "hides": 13.0}
		c.path = w.find_path(w.cell_center(home.cell), dest.cell)
		c.pos = c.path[c.path.size() / 2]
		c.path = c.path.slice(c.path.size() / 2)
		var p := EnemyParty.create(900 + tier, tier, dice, faction)
		p.pos = c.pos + Vector2(40, 0)
		w.parties.append(p)
		return p
	var wolves: EnemyParty = set_up.call(1, "wolves")
	wolves.update(0.05, w, far, false, dice, 1.0, 200.0)
	_check(wolves.prey < 0 and c.attacker < 0, "wolves leave the carts alone")
	var band: EnemyParty = set_up.call(5)
	c.pos = w.cell_center(home.cell)
	band.pos = c.pos + Vector2(20, 0)
	_check(not c.can_be_hunted(w), "nobody robs it at the walls")
	band = set_up.call(5)
	for i in 40:
		if c.attacker >= 0:
			break
		band.update(0.02, w, far, false, dice, 1.0, 200.0)
	_check(c.attacker == band.id and w.cart_news.size() == 1 and w.cart_news[0]["what"] == "attacked", "bandits run it down")
	var at := c.pos
	Trade.move_carts(w, 0.2, 200)
	_check(c.pos == at and Game.cart_under(band) == c, "it stands still under them")
	band.update(0.02, w, band.pos, true, dice, 1.0, 200.0)
	_check(band.mode != EnemyParty.Mode.CHASE, "and they do not turn on the company meanwhile")
	_check(Trade.cart_tip(w, c).contains("Under attack") and Trade.cart_tip(w, c).contains(band.display_name), "the cart's tooltip says so")
	band.update(Trade.ATTACK_DAYS, w, far, false, dice, 1.0, 200.5)
	_check(c.attacker < 0 and c.load.is_empty() and c.turned and band.booty == {"grain": 14.0, "iron": 13.0, "hides": 13.0}, "nobody came: a legendary band takes everything")
	_check(band.sated_until > 200.5 and Trade.prey_for(w, band.pos) == null, "and leaves the carts alone for a while")
	# Weak robbers are sometimes driven off, with one fewer.
	var off := 0
	for i in 60:
		band = set_up.call(0)
		var size := band.army.size()
		Trade.attack(w, c, band)
		Trade.finish_attack(w, c, band, 200.0 + i * 0.37)
		if c.attacker < 0 and not c.load.is_empty():
			off += 1
			_check(band.army.size() == maxi(1, size - 1) and band.booty.is_empty(), "driven off: one robber fewer, nothing taken")
	_check(off > 15 and off < 55, "weak robbers are driven off about six times in ten (%d of 60)" % off)
	# The company comes: the cart's people are its allies; beaten robbers leave the cart, its pay and what they had robbed before.
	Game.company = [_plain_recruit("farmer")]
	Game.gold = 100
	Game.town_rep[home.id] = 0
	Game.town_rep[dest.id] = 0
	Game.supplies = []
	band = set_up.call(1)
	band.booty = {"grain": 13.333, "timber": 9.0}
	Trade.attack(w, c, band)
	var battle := {"party_id": band.id, "tier": 1, "faction": "bandits", "enemies": band.army.duplicate(), "party_name": band.display_name, "loot": 0}
	Game._add_cart(battle, band)
	_check(battle["cart"] == c.id and battle["allies"].size() == 1 + c.guards(w) and battle["allies"][0] == battle["cart_merchant"], "the merchant and the guards fight beside the company")
	Game.pending_battle = battle
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(c.attacker < 0 and c.load.has("iron") and not c.turned, "saved, the cart goes on with its load")
	_check(Game.gold == 100 + Trade.RESCUE_GOLD + Trade.RESCUE_GOLD_PER_TIER and int(Game.town_rep[home.id]) == Trade.RESCUE_STANDING
		and int(Game.town_rep[dest.id]) == Trade.RESCUE_STANDING_OTHER, "the merchant pays, and two settlements hear of it (%d gold)" % Game.gold)
	_check(Game.supplies.any(func(e): return e["kind"] == "grain" and int(e["units"]) == 30), "the grain the band had robbed before is the company's")
	# A merchant who falls pays nothing, and another takes over; a retreat leaves the cart to the robbers.
	band = set_up.call(1)
	Trade.attack(w, c, band)
	battle = {"party_id": band.id, "tier": 1, "faction": "bandits", "enemies": band.army.duplicate(), "party_name": band.display_name, "loot": 0}
	Game._add_cart(battle, band)
	battle["cart_merchant"].hp = 0
	Game.pending_battle = battle
	var gold := Game.gold
	var merchant := c.merchant
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Game.gold == gold and c.buried == 1 and c.merchant != "" and (c.merchant != merchant or c.people(w)[0].display_name == c.merchant), "a fallen merchant pays nothing, and another takes the reins")
	band = set_up.call(1)
	Trade.attack(w, c, band)
	battle = {"party_id": band.id, "tier": 1, "faction": "bandits", "enemies": band.army.duplicate(), "party_name": band.display_name, "loot": 0}
	Game._add_cart(battle, band)
	Game.pending_battle = battle
	Game.finish_battle(GameData.Outcome.RETREAT, {"enemies_left": band.army.duplicate()}, false)
	_check(c.load.is_empty() and c.turned and band.booty.has("iron") and band.prey < 0, "the company withdrew: they take the load")
	# The news: only of what the company could see.
	w.player_pos = c.pos
	_check(Game.tell_cart_news().contains(c.merchant) and w.cart_news.is_empty(), "what befalls a cart nearby is told")
	w.cart_news.append({"what": "robbed", "cart": c.id, "party": "X", "pos": c.pos + Vector2(9999, 0)})
	_check(Game.tell_cart_news() == "" and w.cart_news.is_empty(), "not what happens far away")
	# The save, with a cart under attack and a band with its booty.
	band = set_up.call(2)
	band.booty = {"fish": 5.5}
	band.prey = c.id
	Trade.attack(w, c, band)
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", false, true)))
	_check(back.carts[0].to_dict() == c.to_dict() and back.parties[0].booty == band.booty and back.parties[0].prey == c.id, "a robbery comes back from the save")
	var d: Dictionary = w.to_dict()
	d["carts"] = w.carts.map(func(x): return {"home": x.home, "to": 1, "load": {}})
	_check(WorldState.from_dict(d).carts.all(func(x): return x.dest < 0 and x.merchant != ""), "a save of version 58: every cart starts at home")
	# The caravan contract takes one of the settlement's carts; brought in, it trades there and goes home; lost, it is built again.
	w.parties.clear()
	Trade._ready_at_home(w, c, 0)
	for t in w.towns:
		_stock(t, Trade.Level.ENOUGH)
	home.stores["cloth"] = 20.0
	dest.stores["cloth"] = 2.0
	var hired := Trade.hire(w, home, dest, 77)
	_check(hired != null and hired.home == home.id and hired.load.has("cloth") and not hired.on_road(), "the caravan is a cart of the town, off the map beside the company")
	var cloth: float = dest.stores["cloth"]
	Trade.deliver(w, 77, 200)
	_check(dest.stores["cloth"] > cloth and hired.contract < 0 and hired.turned and hired.on_road(), "brought in: its cloth is in the market, and it goes home by itself")
	Trade._ready_at_home(w, hired, 0)
	hired = Trade.hire(w, home, dest, 78)
	Game._move_carts(0.01)
	_check(hired.dest < 0 and hired.rest_until == Game.day() + Trade.LOST_DAYS, "the contract gone, the cart is lost, and built again in some days")
	Game.world = kept["world"]
	Game.gold = kept["gold"]
	Game.town_rep = kept["rep"]
	Game.house_rep = kept["house"]
	Game.supplies = kept["supplies"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.reputation_events = kept["events"]
	Game.pending_battle = kept["battle"]
	Game.game_over = kept["over"]


## Step 32a: puts a settlement at one level of every ware.
func _stock(t: Town, level: int) -> void:
	for ware in Trade.WARES:
		t.stores[ware] = float(Trade.LEVEL_DAYS[level]) + 0.5


## Step 32a (docs/trade.md): the attachments from the land, their varieties, the stores and their levels, the carts, the
## sack, the save (and an older save given its own), the windows and the map's tooltips.
func _test_trade() -> void:
	# The catalogue: every ware an ordinary place, two of regions, one for each people; known races and regions.
	var races := GameData.RACES.keys()
	for ware in Trade.WARES:
		var all: Array = Attachments.PLACES.keys().filter(func(id): return Attachments.ware_of(id) == ware)
		_check(all.size() == 7 and all.filter(func(id): return Attachments.PLACES[id].has("race")).size() == 4, "%s: seven varieties, four of the peoples" % ware)
		_check(Trade.WARE_NAMES.has(ware) and Trade.WARE_USES.has(ware) and PixelArt.ATTACHMENT_DRAWINGS.has(ware), "%s has a name, a use and a drawing" % ware)
		var dwarves := Attachments.varieties(ware, "dwarf", "north")
		_check(str(Attachments.PLACES[dwarves[0]].get("race", "")) == "dwarf" and dwarves.all(func(id): return ["", "dwarf"].has(str(Attachments.PLACES[id].get("race", "")))),
			"%s in a dwarf town: the dwarves' own first, no other people's" % ware)
	for id in Attachments.PLACES:
		var pl: Dictionary = Attachments.PLACES[id]
		_check(not pl.has("race") or races.has(pl["race"]), "%s: a known people" % id)
		_check((pl.get("regions", []) as Array).all(func(x): return WorldNames.REGION_KEYS.has(x)), "%s: known regions" % id)
	for id in Supplies.KINDS.keys() + Supplies.BEASTS.keys():
		_check(Trade.WARES.has(Supplies.ware_of(id)), "%s is made of a ware" % id)
	# The worlds: as many attachments as each kind of settlement holds, no ware twice in a place, on free tiles close by; the same
	# map, the same attachments.
	for preset in WorldSettings.PRESET_ORDER:
		var w := _generate(WorldSettings.from_preset(preset), SEEDS[0])
		var cells := {}
		for t in w.towns:
			_check(t.attachments.size() == int(Trade.PLACES[t.kind]), "%s: %s (%s) has its attachments (%d)" % [preset, t.display_name, t.kind, t.attachments.size()])
			var wares := {}
			for a in t.attachments:
				var ware := Attachments.ware_of(a["id"])
				_check(not wares.has(ware) and Trade.can_make(t.kind, ware), "%s: %s makes %s once, as its kind can" % [preset, t.display_name, ware])
				wares[ware] = true
				_check(not cells.has(a["cell"]) and w.is_walkable(a["cell"]) and Vector2(a["cell"]).distance_to(Vector2(t.cell)) <= Trade.RADIUS + 0.5,
					"%s: %s stands on a free tile by %s" % [preset, a["id"], t.display_name])
				cells[a["cell"]] = true
				var race := str(Attachments.PLACES[a["id"]].get("race", ""))
				_check(race == "" or (race == t.favored_race and t.kind != "castle"), "%s: %s is of the people of %s" % [preset, a["id"], t.display_name])
		var before := w.towns.map(func(t): return t.attachments.duplicate(true))
		Trade.assign(w)
		_check(before == w.towns.map(func(t): return t.attachments), "%s: the same map gives the same attachments" % preset)
	# The days: a month of trade, no store out of bounds, some of every level but None, the carts out.
	var w := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	var alone := _generate(WorldSettings.from_preset("medium"), SEEDS[0])
	Trade.run_in(w, 1)
	var with_carts := 0
	var without := 0
	for i in Trade.RUN_IN_DAYS:
		for t in alone.towns:
			Trade._make_and_use(t)
	for i in w.towns.size():
		for ware in Trade.WARES:
			var s: float = w.towns[i].stores[ware]
			_check(s >= Trade.LEVEL_DAYS[1] and s <= Trade.MOST_DAYS, "%s: %s in store within bounds (%.2f)" % [w.towns[i].display_name, ware, s])
			with_carts += 1 if Trade.level(w.towns[i], ware) > Trade.Level.SHORT else 0
			without += 1 if Trade.level(alone.towns[i], ware) > Trade.Level.SHORT else 0
	_check(with_carts > without, "the carts bring what places lack (%d wares not short, %d without them)" % [with_carts, without])
	var carts := 0
	for t in w.towns:
		carts += int(Trade.CARTS[t.kind])
	_check(w.carts.size() == carts and w.carts.any(func(c): return c.dest >= 0), "a cart a town, two a city, some on the road")
	# A cart's goods leave one store and reach the other.
	var a: Town = w.towns[0]
	var b: Town = w.towns[1]
	_stock(a, Trade.Level.SHORT)
	_stock(b, Trade.Level.SHORT)
	a.stores["iron"] = 18.0
	var cargo := Trade._cargo(a, b)
	var load := Trade._take(a, cargo)
	_check(cargo == ["iron"] and is_equal_approx(18.0 - a.stores["iron"], snappedf(load["iron"] / Trade.USES[a.kind], 0.0001)) or absf(18.0 - a.stores["iron"] - load["iron"] / Trade.USES[a.kind]) < 0.01,
		"a cart takes what one has and the other lacks")
	var had: float = b.stores["iron"]
	Trade._unload(b, load)
	_check(b.stores["iron"] > had and Trade._cargo(a, a).is_empty(), "and the other has it when it arrives")
	# A sack: no food, the rest short; it comes back to Short by itself in some days.
	_stock(b, Trade.Level.PLENTY)
	b.attachments = []
	Trade.sack(b)
	_check(Trade.level(b, "grain") == Trade.Level.NONE and Trade.level(b, "iron") == Trade.Level.SHORT, "sacked: no food, little of the rest")
	for i in 8:
		Trade._make_and_use(b)
	_check(Trade.level(b, "grain") == Trade.Level.SHORT, "eight days later the food is only short")
	# The save: the stores, the carts and what was seen come back; an older save gets its attachments from the map.
	a.remember_wares(9)
	var d: Dictionary = JSON.parse_string(JSON.stringify(w.to_dict(), "", false, true))
	var back := WorldState.from_dict(d)
	_check(back.towns.map(func(t): return [t.stores, t.seen, t.seen_day]) == w.towns.map(func(t): return [t.stores, t.seen, t.seen_day]), "the stores and what was seen come back from the save")
	_check(back.towns[2].attachments == w.towns[2].attachments and back.carts.map(func(c): return c.to_dict()) == w.carts.map(func(c): return c.to_dict()), "and the attachments and the carts")
	for td in d["towns"]:
		for key in ["attachments", "stores", "seen", "seen_day"]:
			td.erase(key)
	d.erase("carts")
	var old := WorldState.from_dict(d)
	_check(old.towns.all(func(t): return t.attachments.size() == int(Trade.PLACES[t.kind]) and t.stores.size() == Trade.WARES.size() and t.seen_day == -1)
		and not old.carts.is_empty(), "an older save's settlements get attachments, stores and carts")
	_check(Trade.clean_carts(w, [{"home": 99}]).is_empty() and Trade.clean_attachments([{"id": "nonsense"}]).is_empty() and Trade.clean_stores({"grain": 2}).is_empty(), "broken entries are dropped")
	# The windows.
	var kept_world = Game.world
	Game.world = w
	_stock(a, Trade.Level.ENOUGH)
	a.stores["iron"] = 13.0
	var row := MarketView.wares_row(a)
	_check(row.get_child_count() == 8 and (row.find_child("Ware_iron", true, false) as Label).text == "Iron: plenty"
		and (row.find_child("Ware_iron", true, false) as Label).tooltip_text.contains("cheap"), "the market says how much there is of each ware, and what it does")
	row.free()
	var around := WorldHUD.attachments_row(a)
	_check(around.get_child_count() == 1 + a.attachments.size() and (around.get_child(1) as Label).tooltip_text.contains("Makes"), "the settlement's window lists what stands around it")
	around.free()
	_check(MarketView.supply_price_tip(a, "tool_roll", true).contains("Iron here: plenty (×0.70)"), "a price's tooltip names the ware behind it")
	_check(Trade.seen_text({"grain": 3, "iron": 3, "fish": 0, "cloth": 1, "meat": 2}) == "plenty of grain, iron; short of cloth; no fish", "what was seen, in a line")
	Game.world = kept_world


## Step 30b: eating at midnight (one each, spoiling first, kinds shared out), the variety's mood, spoiling, the warnings,
## hunger's stages (mood, no healing, tired, wasting, death and desertion), the save, the tooltips.
func _test_hunger() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept := {"world": Game.world, "company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(),
		"supplies": Game.supplies.duplicate(true), "stash": Game.stash.duplicate(), "log": Game.log_lines.duplicate(),
		"time": Game.time_days, "over": Game.game_over}
	Game.world = w
	Game.contracts = []
	Game.time_days = 10.25
	var a := _plain_recruit("farmer")
	var b := _plain_recruit("hunter")
	Game.company = [a, b]
	Game.start_supplies()
	Game.supplies = [Supplies.entry("grain", 10), Supplies.entry("bread", 10), Supplies.entry("salt_pork", 10)]
	var food := Game.supply_total("food")
	Game._eat(11)
	_check(Game.supply_total("food") == food - 2 and a.hungry_days == 0 and b.hungry_days == 0, "two mouths eat two units, and are fed")
	_check(Game.food_log.size() == 1 and Game.food_log[0].size() == 2 and Game.food_log[0].has("bread") and Game.food_log[0].has("grain"),
		"a kind each, the soonest to spoil first: bread, then grain (%s)" % str(Game.food_log))
	# Variety over the last three nights moves the mood of those who ate.
	_check(Supplies.variety_mood(1) < 0 and Supplies.variety_mood(2) == 0 and Supplies.variety_mood(3) > 0
		and Supplies.variety_mood(5) > Supplies.variety_mood(4) and Supplies.variety_mood(9) == Supplies.variety_mood(5), "one kind lowers the mood; the more kinds, the more it lifts")
	Game.food_log = []
	Game.supplies = [Supplies.entry("grain", 10)]
	a.mood = 60
	Game._eat(11)
	_check(a.mood == 60 + Supplies.variety_mood(1), "porridge alone: the mood falls (%d)" % a.mood)
	Game.food_log = [["bread", "grain"], ["salt_pork", "hardtack"]]
	a.mood = 60
	Game._eat(11)
	_check(Game.food_kinds_lately() == 4 and a.mood == 60 + Supplies.variety_mood(4), "four kinds in three nights: the mood rises (%d)" % a.mood)
	# Spoiling: food is good through its day, thrown out at the midnight after.
	Game.supplies = [Supplies.entry("grain", 10), Supplies.entry("bread", 6)]  # the bread spoils on day 11
	Game._eat(11)
	_check(Game.supplies.any(func(e): return e["kind"] == "bread"), "good through its day")
	Game._eat(12)
	_check(not Game.supplies.any(func(e): return e["kind"] == "bread") and _logged("spoiled and was thrown out"), "thrown out the night after, and the journal says so")
	# The warnings, and hunger.
	Game.food_log = []
	Game.food_warning = 0
	Game.supplies = [Supplies.entry("grain", 10, 3)]
	Game._eat(13)
	_check(Game.food_warning == 1 and _logged("less than two days"), "the journal warns when the food runs low")
	a.mood = 60
	b.mood = 60
	Game._eat(14)
	_check(a.hungry_days == 0 and b.hungry_days == 1 and Game.supply_total("food") == 0, "one unit for two: the first is fed, the second goes hungry")
	_check(b.mood == 60 + Supplies.HUNGRY_MOOD and _logged("No food for"), "a night hungry: the mood falls as on a missed payday")
	_check(Game.food_warning == 2 and _logged("The food is gone"), "the journal says when the food is gone")
	b.hp = b.max_hp - 10
	var hp := b.hp
	Game.advance_time(0.4, true)
	_check(b.hp == hp, "the hungry do not heal")
	_check(Supplies.hunger_fatigue(1) == 0.0 and Supplies.hunger_fatigue(Supplies.TIRED_FROM) > 0.0, "from the second night, to battle already tired")
	b.hungry_days = Supplies.WASTING_FROM - 1
	b.hp = b.max_hp
	Game._eat(15)
	_check(b.hp == b.max_hp - ceili(b.max_hp * Supplies.WASTING_SHARE), "the fourth night: wasting away")
	_check(Combatant.from_dict(b.to_dict()).hungry_days == b.hungry_days, "the hungry nights are saved")
	var tip := WorldHUD.supplies_tip()
	_check(tip.contains(b.display_name) and Supplies.hunger_text(b.hungry_days).contains("Wasting away"), "the tooltips name the hungry and what hunger does")
	# A week in: one Ready to quit slips away; one at 1 health may die, their gear left to the company.
	b.hungry_days = Supplies.DEADLY_FROM
	b.mood = 5
	b.hp = b.max_hp
	Game._eat(16)
	_check(not Game.company.has(b) and _logged("too hungry to stay"), "starving and Ready to quit: deserts in the night")
	a.hungry_days = Supplies.DEADLY_FROM
	a.mood = 60
	a.hp = 1
	var c := _plain_recruit("miller")
	Game.company = [c, a]
	c.hungry_days = 0
	var stash := Game.stash.size()
	for night in 60:
		if not Game.company.has(a):
			break
		a.hp = 1
		a.mood = 60
		Game.supplies = [Supplies.entry("grain", 17, 1)]  # one unit: the first, c, eats
		Game._eat(17 + night)
	_check(not Game.company.has(a) and _logged("starved to death") and Game.stash.size() > stash, "at 1 health a week in: dies in the night, the gear to the stash")
	var d := Game.to_save_dict()
	_check(d["food_log"] == Game.food_log and d.has("food_warning"), "the nights' kinds and the warning are saved")
	Game.world = kept["world"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.supplies = kept["supplies"]
	Game.stash = kept["stash"]
	Game.log_lines = kept["log"]
	Game.time_days = kept["time"]
	Game.game_over = kept["over"]
	Game.food_log = []
	Game.food_warning = 0


## Step 30c: mending on the road spends tools, a unit for every Supplies.TOOL_POINTS points (twice as many with a
## Blacksmith); fewer tools mend less, none mend nothing (and the journal says so once); the smallest entries go first.
func _test_tools() -> void:
	var kept := {"company": Game.company.duplicate(), "supplies": Game.supplies.duplicate(true), "stash": Game.stash.duplicate(),
		"wear": Game.stash_wear.duplicate(true), "log": Game.log_lines.duplicate(), "flags": Game.flags.duplicate()}
	var a := _plain_recruit("farmer")
	var b := _plain_recruit("miller")
	Game.company = [a, b]
	Game.stash = []
	Game.stash_wear = {}
	var armor := ""
	for id in GameData.ARMORS:
		if GameData.item_points(id) >= 30 and not GameData.is_unique(id):
			armor = id
			break
	var wear := func():
		Game.stash = [armor, armor, armor]
		Game.stash_wear = {armor: [GameData.item_points(armor), GameData.item_points(armor), GameData.item_points(armor)]}
	wear.call()
	var worn := Game._mend_need(1000)
	_check(worn > 0, "worn gear to mend (%d points)" % worn)
	Game.supplies = [Supplies.entry("tool_roll", 1), Supplies.entry("scrap_iron", 1)]
	var need := Game._mend_need(3)
	var tools := Game.supply_total("tools")
	_check(Game.mend_with_tools(3) == need and Game.supply_total("tools") == tools - ceili(need / float(Supplies.TOOL_POINTS)),
		"a day's mending: a unit of tools for every %d points (%d points)" % [Supplies.TOOL_POINTS, need])
	Game.supplies = [Supplies.entry("tool_roll", 1), Supplies.entry("scrap_iron", 1)]
	_check(Game.spend_supply("tools", 3) == 3 and int(Game.supplies[0]["units"]) == 10 and int(Game.supplies[1]["units"]) == 2,
		"the smallest entries are spent first: the scrap iron before the tool roll")
	wear.call()
	Game.supplies = [Supplies.entry("scrap_iron", 1, 1)]
	var mended := Game.mend_with_tools(1000)
	_check(mended > 0 and mended <= Supplies.TOOL_POINTS and Game.supply_total("tools") == 0, "one unit mends no more than %d points (%d)" % [Supplies.TOOL_POINTS, mended])
	_check(_logged("The tools are used up"), "and the journal says the tools are used up")
	var left := Game._mend_need(1000)
	_check(Game.mend_with_tools(1000) == 0 and Game._mend_need(1000) == left and _logged("No tools: the worn gear"), "no tools: nothing mends, and the journal says so")
	var lines := Game.log_lines.size()
	Game.mend_with_tools(1000)
	_check(Game.log_lines.size() == lines, "... once")
	_check(Game.tool_points() == Supplies.TOOL_POINTS, "a unit mends %d points" % Supplies.TOOL_POINTS)
	b.background_id = "blacksmith"
	_check(Game.tool_points() == 2 * Supplies.TOOL_POINTS, "twice as many with a Blacksmith in the company")
	_check(WorldHUD.supplies_tip().contains("a unit for every %d points" % (2 * Supplies.TOOL_POINTS)), "the counter's tooltip says what a unit mends")
	Game.supplies = [Supplies.entry("tool_roll", 1)]
	Game.flags.erase("no_tools_told")
	Game.time_days = floorf(Game.time_days) + 0.9
	var before := Game._mend_need(1000)
	Game.advance_time(0.2, true)
	_check(Game._mend_need(1000) < before and Game.supply_total("tools") < 10, "a night in camp mends, spending tools")
	Game.company = kept["company"]
	Game.supplies = kept["supplies"]
	Game.stash = kept["stash"]
	Game.stash_wear = kept["wear"]
	Game.log_lines = kept["log"]
	Game.flags = kept["flags"]


## Step 30d: healing on the road and in camp spends medicine (a unit for every 10 Health, a unit a day for each injury);
## without it, wounds heal at half speed and injuries only at the inn; a Herbalist makes it go twice as far.
func _test_medicine() -> void:
	var kept := {"company": Game.company.duplicate(), "supplies": Game.supplies.duplicate(true), "contracts": Game.contracts.duplicate(),
		"log": Game.log_lines.duplicate(), "flags": Game.flags.duplicate(), "time": Game.time_days}
	var a := _plain_recruit("farmer")
	var b := _plain_recruit("miller")
	Game.company = [a, b]
	Game.watch_auto = false  # step 36d: nobody on watch, who would heal only by day
	Game.watch = []
	Game.contracts = []
	Game.flags.erase("no_medicine_told")
	var hurt := func():
		Game.time_days = floorf(Game.time_days) + 0.1  # no midnight in the next 0.8 days
		Game.medicine_owed = 0.0
		a.hp = 1
		a.heal_buffer = 0.0
		b.injuries = []
		b.add_injury("wounded_arm", "melee_skill", -10, 5.0)
	hurt.call()
	Game.supplies = [Supplies.entry("surgeon_chest", 1)]
	Game.advance_time(0.8, true)
	var gained := a.hp - 1
	var spent := 30 - Game.supply_total("medicine")
	_check(gained == floori(a.max_hp * Game.HEAL_PER_DAY_CAMPING * 0.8), "with medicine, wounds heal at the full pace (%d Health)" % gained)
	_check(spent == floori(gained / float(Supplies.MEDICINE_HEALTH) + 0.8 / Supplies.MEDICINE_INJURY_DAYS),
		"a unit of medicine for every %d Health and a day of each injury (%d spent)" % [Supplies.MEDICINE_HEALTH, spent])
	_check(is_equal_approx(float(b.injuries[0]["days_left"]), 5.0 - 1.6), "and the injury heals, twice as fast in camp")
	hurt.call()
	Game.supplies = []
	Game.advance_time(0.8, true)
	_check(a.hp - 1 == floori(a.max_hp * Game.HEAL_PER_DAY_CAMPING * Supplies.NO_MEDICINE_PACE * 0.8), "without medicine, wounds heal at half speed (%d)" % (a.hp - 1))
	_check(is_equal_approx(float(b.injuries[0]["days_left"]), 5.0), "and the injury does not heal on the road")
	_check(_logged("No medicine: wounds heal at half speed"), "the journal says there is no medicine")
	var lines := Game.log_lines.size()
	Game.advance_time(0.05, true)
	_check(Game.log_lines.size() == lines, "... once")
	Game.advance_time(0.1, true, true)
	_check(float(b.injuries[0]["days_left"]) < 5.0, "at the inn the injury heals without medicine")
	Game.supplies = [Supplies.entry("bandages", 1, 1)]
	Game.use_medicine(1.5)
	_check(Game.supply_total("medicine") == 0 and _logged("The medicine is used up"), "the journal says when the medicine is used up")
	_check(Game.medicine_health() == Supplies.MEDICINE_HEALTH and Game.medicine_injury_days() == Supplies.MEDICINE_INJURY_DAYS, "a unit heals %d Health" % Supplies.MEDICINE_HEALTH)
	b.background_id = "herbalist"
	_check(Game.medicine_health() == 2 * Supplies.MEDICINE_HEALTH and Game.medicine_injury_days() == 2 * Supplies.MEDICINE_INJURY_DAYS,
		"twice as far with a Herbalist in the company")
	_check(WorldHUD.supplies_tip().contains("for every %d Health" % (2 * Supplies.MEDICINE_HEALTH)), "the counter's tooltip says what a unit heals")
	Game.leave_watch_to_company()
	Game.company = kept["company"]
	Game.supplies = kept["supplies"]
	Game.contracts = kept["contracts"]
	Game.log_lines = kept["log"]
	Game.flags = kept["flags"]
	Game.time_days = kept["time"]
	Game.medicine_owed = 0.0


## Step 30e: carrying: the supplies' weights, the limit by company size and beasts, the slower march, the mule and the
## cart (bought, sold, fed, lost in a retreat, saved), the windows.
func _test_carrying() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept := {"world": Game.world, "gold": Game.gold, "supplies": Game.supplies.duplicate(true), "town": Game.town_rep.duplicate(),
		"company": Game.company.duplicate(), "contracts": Game.contracts.duplicate(), "beasts": Game.beasts.duplicate(),
		"log": Game.log_lines.duplicate(), "food_log": Game.food_log.duplicate(true), "flags": Game.flags.duplicate()}
	Game.world = w
	Game.contracts = []
	Game.flags = {}  # no pilgrims walking along
	Game.company = [_plain_recruit("farmer"), _plain_recruit("hunter")]
	Game.start_supplies()
	_check(Game.beasts.is_empty() and Game.carry_limit() == 2 * Supplies.CARRY_PER_MEMBER, "a company of two carries %d, no beasts" % (2 * Supplies.CARRY_PER_MEMBER))
	_check(is_equal_approx(Game.carried_weight(), 30.0) and not Game.overloaded() and is_equal_approx(Game.load_pace(), 1.0),
		"a new company's supplies weigh 30: at the limit, full pace (%.1f)" % Game.carried_weight())
	_check(is_equal_approx(Supplies.weight({"kind": "grain", "units": 15, "spoils": -1}), 7.5), "a half-empty sack of grain weighs half")
	_check(is_equal_approx(Supplies.load_pace(33.0, 30.0), 0.9) and is_equal_approx(Supplies.load_pace(100.0, 30.0), Supplies.OVERLOAD_PACE),
		"10% over the limit, 10% slower; at most half pace")
	Game.supplies.append(Supplies.entry("smith_kit", Game.day()))
	_check(Game.overloaded() and is_equal_approx(Game.load_pace(), 0.5) and is_equal_approx(Game.travel_pace(), Game.load_pace()),
		"overloaded (45 of 30): the march slows (%.2f)" % Game.travel_pace())
	_check(WorldHUD.supply_count_text("load") == "45/30" and WorldHUD.load_tip().contains("Overloaded"), "the top bar's load and its tooltip")
	var village: Town = null
	var city: Town = null
	for t in w.towns:
		if t.kind == "village" and village == null:
			village = t
		if t.kind == "city" and city == null:
			city = t
	if city == null:
		city = w.towns[0]
		city.kind = "city"
	Game.town_rep[village.id] = 0
	Game.town_rep[city.id] = 0
	Game.gold = 1000
	var mule := Game.beast_price(village, "mule")
	_check(mule > 0 and Game.beast_price(village, "cart") == 0 and Game.beast_price(city, "cart") > 0, "a village sells the mule, a city the cart")
	_check(Game.buy_beast(village, "mule") and Game.gold == 1000 - mule and Game.beasts == ["mule"] and not Game.buy_beast(village, "mule"),
		"the mule bought, once")
	_check(Game.carry_limit() == 2 * Supplies.CARRY_PER_MEMBER + 40 and not Game.overloaded(), "it carries 40 more: no longer overloaded")
	_check(Game.food_days() == Game.supply_total("food") / 3, "it eats: the days of food count it")
	var market := MarketView.new(village)
	_check(market.find_child("BuyBeast_mule", true, false) == null and market.find_child("SellBeast_mule", true, false) != null, "the market sells the beast back, and no second one")
	market.free()
	var screen := CompanyScreen.new()
	var load: Label = screen.find_child("LoadLabel", true, false)
	_check(load != null and load.text.contains("/ %d" % Game.carry_limit()) and load.text.contains(Supplies.beast_name("mule").to_lower()), "the Company screen shows the load and the mule")
	screen.free()
	var food := Game.supply_total("food")
	Game.food_log = []
	Game._eat(Game.day() + 1)
	_check(Game.supply_total("food") == food - 3, "a night: two members and the mule eat 3 units")
	var d := Game.to_save_dict()
	Game.beasts = []
	_check(Game.apply_save_dict(d) and Game.beasts == ["mule"], "the beasts are saved")
	d.erase("beasts")
	_check(Game.apply_save_dict(d) and Game.beasts.is_empty(), "an older save has none")
	Game.gold = 0
	Game.beasts = ["mule"]
	_check(Game.sell_beast(village, "mule") and Game.gold == Game.beast_sell_price(village, "mule") and Game.beasts.is_empty(), "the mule sold for half")
	var lost := {"mule": 0, "cart": 0}
	Game.rng.seed = 30
	for i in 200:
		Game.beasts = ["mule", "cart"]
		for id in Game.lose_beasts_in_retreat():
			lost[id] += 1
	_check(lost["cart"] > 70 and lost["cart"] < 130 and lost["mule"] > 25 and lost["mule"] < 75, "a retreat leaves the cart behind half the time, the mule a quarter (%s of 200)" % str(lost))
	_check(_logged("In the retreat the company left"), "and the journal says so")
	Game.world = kept["world"]
	Game.gold = kept["gold"]
	Game.supplies = kept["supplies"]
	Game.town_rep = kept["town"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.beasts = kept["beasts"]
	Game.log_lines = kept["log"]
	Game.food_log = kept["food_log"]
	Game.flags = kept["flags"]


## Step 30f-1: a won battle's supplies, by faction; hunting and foraging at camp, by the land and the hunters.
func _test_living_off_the_land() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept := {"world": Game.world, "supplies": Game.supplies.duplicate(true), "company": Game.company.duplicate(),
		"log": Game.log_lines.duplicate(), "time": Game.time_days, "contracts": Game.contracts.duplicate(), "pos": w.player_pos}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var haul := Supplies.loot("bandits", 6, rng)
	_check(int(haul.get("bread", 0)) >= 4 and int(haul.get("bread", 0)) <= 9 and haul.has("salt_pork"), "bandits leave bread and salt pork, by their number (%s)" % str(haul))
	_check(Supplies.loot("undead", 8, rng).is_empty() and Supplies.loot("spiders", 8, rng).is_empty(), "the undead and the spiders leave nothing")
	_check(Supplies.loot("orcs", 6, rng).has("game") and Supplies.loot("goblins", 6, rng).has("scrap_iron"), "orcs leave meat, goblins scrap iron")
	var parts := Supplies.entries_of("game", 25, 3)
	_check(parts.size() == 2 and int(parts[0]["units"]) == 15 and int(parts[1]["units"]) == 10 and int(parts[0]["spoils"]) == 6, "25 fresh meat: a whole one and 10, spoiling in 3 days")
	Game.world = w
	Game.contracts = []
	Game.supplies = []
	Game.company = [_plain_recruit("farmer")]
	var got := Game.take_battle_supplies("boars", 4)
	_check(Game.supply_total("food") == int(got.get("game", 0)) and Game.supply_total("food") > 0 and _logged("Supplies taken"), "a won battle's supplies go into the stash, and the journal says so")
	var forest := Vector2i(-1, -1)
	var desert := Vector2i(-1, -1)
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			if w.road.has(c) or w.track.has(c):
				continue
			if forest.x < 0 and w.terrain_at(c) == WorldState.Terrain.FOREST and w.climate_at(c) == WorldState.Climate.TEMPERATE:
				forest = c
			if desert.x < 0 and w.climate_at(c) == WorldState.Climate.DESERT and w.terrain_at(c) == WorldState.Terrain.GRASS:
				desert = c
	_check(forest.x >= 0, "a temperate forest to camp in")
	w.player_pos = w.cell_center(forest)
	var season_forage: Array = Seasons.forage(Game.day())
	_check(int(Game.land_yield()["game"]) == 0 and int(Game.land_yield()["forage"]) == int(season_forage[1]), "a forest with no hunter: roots and berries only")
	Game.company.append(_plain_recruit("hunter"))
	Game.company.append(_plain_recruit("trapper"))
	Game.company.append(_plain_recruit("hunter"))
	var hunt := Supplies.HUNT_MOST * Seasons.hunt_units(Game.day())
	_check(int(Game.land_yield()["game"]) == hunt, "with hunters, fresh meat: %d (two hunt at most)" % hunt)
	_check(WorldHUD.land_tip().contains("%d fresh meat" % hunt), "the camp's tooltip says what the land brings")
	Game.supplies = []
	Game._live_off_the_land(Game.day())
	_check(Supplies.total(Game.supplies.filter(func(e): return e["kind"] == "game"), "food") == hunt
		and Game.supplies.any(func(e): return e["kind"] == "forage" and int(e["units"]) >= int(season_forage[0])) and _logged("From the land around the camp"),
		"a night in camp: meat from the hunt and roots and berries, in the journal")
	if desert.x >= 0:
		w.player_pos = w.cell_center(desert)
		_check(int(Game.land_yield()["game"]) == 0 and int(Game.land_yield()["forage"]) == 0 and WorldHUD.land_tip().contains("Nothing to forage"), "the desert gives nothing")
	w.player_pos = w.cell_center(forest)
	Game.supplies = [Supplies.entry("hardtack", Game.day())]
	Game.time_days = floorf(Game.time_days) + 0.9
	Game.advance_time(0.2, true)
	_check(Game.supplies.any(func(e): return e["kind"] == "game"), "camping through the night brings the hunt in")
	Game.world = kept["world"]
	w.player_pos = kept["pos"]
	Game.supplies = kept["supplies"]
	Game.company = kept["company"]
	Game.log_lines = kept["log"]
	Game.time_days = kept["time"]
	Game.contracts = kept["contracts"]


## Step 30g: the supplies' icons: a painted one where it is in assets/ui/supply_icons/, else the drawn one; every
## name the prompts ask for is one the game shows.
func _test_supply_icons() -> void:
	var names: Array = Supplies.KINDS.keys() + Supplies.TYPES + ["load"] + Supplies.BEASTS.keys() + Gifts.KIT.keys()
	# Step 32d: the peoples' own supplies and the kit, sheet D of the prompts (painted 2026-12-22).
	var sheet_d: Array = Supplies.KINDS.keys().filter(func(id): return Supplies.KINDS[id].has("gift")) + Gifts.KIT.keys()
	_check(names.size() == 35 and sheet_d.size() == 14, "35 supply icons, as the prompts list (%d, %d of them new)" % [names.size(), sheet_d.size()])
	var painted := 0
	for id in names:
		var tex := Supplies.icon_texture(id)
		var icon := Supplies.icon(id, 32)
		if tex != null:
			painted += 1
			_check(icon is TextureRect and (icon as TextureRect).texture == tex, "the painted icon of %s is shown" % id)
		else:
			_check(not icon is TextureRect and icon.custom_minimum_size == Vector2(32, 32), "no picture of %s yet: the drawn one" % id)
		icon.free()
	if DirAccess.dir_exists_absolute(Supplies.ICON_DIR):
		for file in DirAccess.get_files_at(Supplies.ICON_DIR):
			if file.ends_with(".png"):
				_check(names.has(file.get_basename()), "the supply icon %s is one the game asks for" % file)
	_check(names.all(func(id): return Supplies.icon_texture(id) != null or id == Kalinov.FINGER), "every icon of the four sheets is painted (%d of %d)" % [painted, names.size()])


## Step 31a: the calendar (four seasons of 60 days from early spring), winter's snow creeping south over the temperate
## land and melting back, battles on it fought on snow, the journal's new season.
func _test_seasons() -> void:
	_check(Seasons.season(1) == Seasons.Season.SPRING and Seasons.season(61) == Seasons.Season.SUMMER
		and Seasons.season(121) == Seasons.Season.AUTUMN and Seasons.season(181) == Seasons.Season.WINTER
		and Seasons.season(241) == Seasons.Season.SPRING and Seasons.year(241) == 2 and Seasons.year(240) == 1,
		"four seasons of 60 days from day 1, spring first; the second year on day 241")
	_check(Seasons.part_name(1) == "early spring" and Seasons.part_name(21) == "mid-spring" and Seasons.part_name(60) == "late spring"
		and Seasons.part_name(210) == "midwinter", "each in thirds: early, middle, late")
	_check(Seasons.days_left(1) == 60 and Seasons.days_left(60) == 1 and Seasons.next_name(60) == "Summer", "the days to the next season")
	_check(Seasons.snow_cover(1) == 0.0 and Seasons.snow_cover(180) == 0.0 and is_equal_approx(Seasons.snow_cover(181), 1.0 / 20.0)
		and Seasons.snow_cover(200) == 1.0 and Seasons.snow_cover(240) == 1.0 and is_equal_approx(Seasons.snow_cover(241), 0.95)
		and Seasons.snow_cover(260) == 0.0, "the snow comes through winter's first third and melts through spring's (none the first spring)")
	_check(Seasons.arrival(181).begins_with("Winter has come") and Seasons.arrival(1) == "" and Seasons.arrival(100) == "",
		"the journal's line on a season's first day")
	_check(Seasons.tip(210).contains("midwinter") and Seasons.tip(210).contains("fought on snow") and Seasons.tip(10).contains("Summer comes in 51 days"),
		"the day's tooltip says the season and what it does")
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var temperate: Array = []
	var near_snow := Vector2i(-1, -1)
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			if w.climate_at(c) != WorldState.Climate.TEMPERATE:
				continue
			temperate.append(c)
			if near_snow.x < 0:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if w.climate_at(c + d) == WorldState.Climate.SNOW and w.in_bounds(c + d):
						near_snow = c
	w.snow_cover = 0.0
	_check(not temperate.any(func(c): return w.snowed(c)), "no snow out of winter")
	w.snow_cover = 1.0
	_check(temperate.all(func(c): return w.snowed(c) and w.climate_now(c) == WorldState.Climate.SNOW), "midwinter: all the temperate land under snow")
	_check(w.battle_climate(w.cell_center(temperate[0])) == "snow", "and battles there are fought on snow")
	w.snow_cover = 0.3
	var white: int = temperate.filter(func(c): return w.snowed(c)).size()
	_check(white > 0 and white < temperate.size(), "early winter: part of it (%d of %d cells)" % [white, temperate.size()])
	if near_snow.x >= 0:
		_check(w.snowed(near_snow), "the snow comes first next to the North's")
	var desert: Array = []
	for y in w.height:
		for x in w.width:
			if w.climate_at(Vector2i(x, y)) == WorldState.Climate.DESERT:
				desert.append(Vector2i(x, y))
	w.snow_cover = 1.0
	_check(not desert.any(func(c): return w.snowed(c)), "never in the Desert")
	# The journal and the world's snow, as time passes into winter.
	var kept := {"time": Game.time_days, "log": Game.log_lines.duplicate(), "world": Game.world, "company": Game.company.duplicate(),
		"contracts": Game.contracts.duplicate(), "supplies": Game.supplies.duplicate(true)}
	Game.world = w
	w.snow_cover = 0.0
	Game.contracts = []
	Game.company = [_plain_recruit("farmer")]
	Game.supplies = Supplies.entries_of("hardtack", 100, 1)
	Game.time_days = 180.9
	Game.advance_time(0.2, false)
	_check(_logged("Winter has come") and w.snow_cover > 0.0, "day 181: the journal says winter has come, and the snow begins")
	Game.time_days = kept["time"]
	Game.log_lines = kept["log"]
	Game.world = kept["world"]
	Game.company = kept["company"]
	Game.contracts = kept["contracts"]
	Game.supplies = kept["supplies"]
	Game.update_season()


## Step 31b: the land and food by season: foraging and hunting (nothing in winter, nor where snow lies), fresh food
## keeping less in summer and longer in winter, food prices.
func _test_seasons_land() -> void:
	_check(Seasons.forage(1) == [1, 1] and Seasons.forage(61) == [1, 2] and Seasons.forage(121) == [2, 2] and Seasons.forage(181) == [0, 0],
		"foraging: 1 in spring, 1 or 2 in summer, 2 in autumn, none in winter")
	_check(Seasons.hunt_units(1) == Supplies.HUNT_UNITS and Seasons.hunt_units(121) == Supplies.HUNT_UNITS + 1 and Seasons.hunt_units(181) == 0,
		"hunting: more in autumn, none in winter")
	_check(Supplies.entry("bread", 61)["spoils"] == 61 + 4 and Supplies.entry("bread", 181)["spoils"] == 181 + 10
		and Supplies.entry("bread", 1)["spoils"] == 1 + 5 and Supplies.entry("game", 181)["spoils"] == 181 + 6
		and Supplies.entry("grain", 61)["spoils"] == 61 + 40 and Supplies.entry("tool_roll", 181)["spoils"] == -1,
		"fresh food keeps a day less in summer and twice as long in winter; the rest as ever")
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var town: Town = w.towns[0]
	var spring := Supplies.price(town, "salt_pork", 1, 1.0)
	var autumn := Supplies.price(town, "salt_pork", 121, 1.0)
	var winter := Supplies.price(town, "salt_pork", 181, 1.0)
	_check(spring == autumn and winter == spring, "the season itself moves no price: what is made does (step 32e, _test_season_trade)")
	_check(Seasons.land_line(181).contains("no foraging or hunting") and Seasons.land_line(121).contains("food is cheap"), "the season's line says so")
	# At camp: a forest with a hunter gives nothing in winter, nor under spring's last snow.
	var kept := {"world": Game.world, "company": Game.company.duplicate(), "time": Game.time_days, "pos": w.player_pos}
	Game.world = w
	Game.company = [_plain_recruit("hunter")]
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			if w.terrain_at(c) == WorldState.Terrain.FOREST and w.climate_at(c) == WorldState.Climate.TEMPERATE and not w.road.has(c):
				w.player_pos = w.cell_center(c)
	w.snow_cover = 0.0
	Game.time_days = 121.5
	_check(int(Game.land_yield()["game"]) == Supplies.HUNT_UNITS + 1 and int(Game.land_yield()["forage"]) == 2, "autumn in a forest: fat deer and nuts")
	Game.time_days = 200.5
	Game.update_season()
	_check(int(Game.land_yield()["game"]) == 0 and int(Game.land_yield()["forage"]) == 0 and WorldHUD.land_tip().contains("no foraging or hunting in winter"),
		"winter: nothing, and the camp's tooltip says why")
	Game.time_days = 241.5
	w.snow_cover = 1.0
	_check(int(Game.land_yield()["game"]) == 0, "nothing where the snow still lies in early spring")
	Game.world = kept["world"]
	Game.company = kept["company"]
	Game.time_days = kept["time"]
	w.player_pos = kept["pos"]
	Game.update_season()


## Step 31c: the march by season: spring's mud and high fords, the Desert's summer, winter's snow and the North's, the
## North's rivers frozen and crossed in winter (the pathfinding refreshed), whoever stood on the ice put ashore at the thaw.
func _test_seasons_march() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var grass := Vector2i(-1, -1)
	var north_river := Vector2i(-1, -1)
	var desert := Vector2i(-1, -1)
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			if w.road.has(c) or w.track.has(c) or w.bridges.has(c) or w.fords.has(c):
				continue
			if grass.x < 0 and w.terrain_at(c) == WorldState.Terrain.GRASS and w.climate_at(c) == WorldState.Climate.TEMPERATE and not w.river.has(c):
				grass = c
			if north_river.x < 0 and w.river.has(c) and w.climate_at(c) == WorldState.Climate.SNOW:
				north_river = c
			if desert.x < 0 and w.terrain_at(c) == WorldState.Terrain.GRASS and w.climate_at(c) == WorldState.Climate.DESERT:
				desert = c
	var set_season := func(day: int):
		w.snow_cover = Seasons.snow_cover(day)
		w.season = Seasons.season(day)
		w.refresh_travel()
	set_season.call(121)  # autumn: as ever
	var plain := w.travel_cost(grass)
	set_season.call(30)
	_check(is_equal_approx(w.travel_cost(grass), plain * Seasons.MUD) and w.season_note(grass).begins_with("Spring mud"), "spring: mud on open ground (%.2f)" % w.travel_cost(grass))
	if not w.fords.is_empty():
		var ford: Vector2i = w.fords.keys()[0]
		_check(is_equal_approx(w.travel_cost(ford), WorldState.FORD_COST * Seasons.FORD_SPRING), "and the fords run high")
	set_season.call(210)
	_check(is_equal_approx(w.travel_cost(grass), plain * WorldState.CLIMATE_COST[WorldState.Climate.SNOW]), "winter: the snowed land travels as snow")
	_check(is_equal_approx(w.astar.get_point_weight_scale(grass), w.travel_cost(grass)), "and the pathfinding knows it")
	if desert.x >= 0:
		set_season.call(90)
		_check(is_equal_approx(w.travel_cost(desert), WorldState.TRAVEL_COST[WorldState.Terrain.GRASS] * WorldState.CLIMATE_COST[WorldState.Climate.DESERT] * Seasons.SUMMER_HEAT),
			"summer: the Desert's heat")
	if north_river.x >= 0:
		set_season.call(121)
		_check(not w.is_walkable(north_river) and w.astar.is_point_solid(north_river), "a river of the North: impassable out of winter")
		set_season.call(210)
		_check(w.frozen(north_river) and w.is_walkable(north_river) and not w.astar.is_point_solid(north_river)
			and w.terrain_description(north_river).begins_with("Frozen river"), "frozen in winter: crossed anywhere")
		w.player_pos = w.cell_center(north_river)
		set_season.call(241)
		_check(not w.frozen(north_river) and w.is_walkable(w.world_to_cell(w.player_pos)), "at the thaw, whoever stood on the ice is put ashore")
	else:
		_check(true, "no river in the North on this map")
	_check(Seasons.march_line(30).contains("mud") and Seasons.march_line(210).contains("frozen") and Seasons.march_line(121) == "",
		"the day's tooltip says what the season does to the march")


## Step 31d: the world by season: lairs' bands sooner or later by faction, free wolf packs, events' seasons and weights,
## cold winter nights in camp (not the Winter-born).
func _test_seasons_world() -> void:
	_check(Seasons.band_pace("wolves", 200) > 1.0 and Seasons.band_pace("bandits", 200) < 1.0 and Seasons.band_pace("orcs", 200) < 1.0
		and Seasons.band_pace("undead", 200) > 1.0 and Seasons.band_pace("bandits", 90) > 1.0 and Seasons.band_pace("bandits", 1) == 1.0,
		"winter: fewer bandits and orcs, more wolves and undead; summer: more of everyone")
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var wolves := {"spring": 0, "winter": 0}
	for i in 400:
		if WorldState._free_faction(rng, 10) == "wolves":
			wolves["spring"] += 1
		if WorldState._free_faction(rng, 200) == "wolves":
			wolves["winter"] += 1
	_check(wolves["winter"] > wolves["spring"] + 40, "free bands: more wolf packs in winter (%s of 400)" % str(wolves))
	var kept := {"time": Game.time_days, "company": Game.company.duplicate(), "world": Game.world}
	Game.world = _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var farmer := _plain_recruit("farmer")
	Game.company = [farmer, _plain_recruit("miller")]
	Game.time_days = 30.5
	farmer.joined_day = 1
	_check(not Events.holds("camp_harvest_home", {}), "the harvest home: not in spring")
	Game.time_days = 130.5
	farmer.joined_day = 100
	_check(Events.holds("camp_harvest_home", {}), "... but in autumn")
	_check(is_equal_approx(Events.weight_now("camp_wolves"), 1.0), "the wolves at camp: as ever in autumn")
	Game.time_days = 200.5
	_check(is_equal_approx(Events.weight_now("camp_wolves"), 2.0) and Events.weight_now("town_hungry_village") > 1.0, "twice as likely in winter, and the hungry village")
	# A cold night in camp: everyone's mood falls, but not the Winter-born's.
	var cold := _plain_recruit("farmer")
	var born := _plain_recruit("farmer")
	born.traits = ["winter_born"]
	Game.company = [cold, born]
	cold.mood = 50
	born.mood = 50
	Game._cold_night(200)
	_check(cold.mood == 50 + Seasons.COLD_NIGHT and born.mood == 50, "a winter night in camp is cold (mood %d), not for the Winter-born" % Seasons.COLD_NIGHT)
	Game._cold_night(130)
	_check(cold.mood == 50 + Seasons.COLD_NIGHT, "an autumn night is not")
	_check(Seasons.tip(200).contains("cold") and Seasons.world_line(130) == "", "the day's tooltip says what the season does on the roads")
	Game.time_days = kept["time"]
	Game.company = kept["company"]
	Game.world = kept["world"]
	Game.update_season()


## A recruit with no traits, so the mood moves by the plain numbers.
func _plain_recruit(background: String) -> Combatant:
	var m := Combatant.create_recruit(background, RandomNumberGenerator.new(), "human")
	m.traits.clear()
	m.hungry_days = 0
	return m


func _logged(text: String) -> bool:
	return Game.log_lines.any(func(l): return str(l).contains(text))


## The painted pictures of the places (step 14b, PlacePictures): the 42 names they can have (40 before step 26), every picture in
## the folder is one of them and is a 3:1 strip, every settlement, place, warband and lair asks for one of them, and a
## picture not painted yet gives no picture (the window shows none).
func _test_place_pictures() -> void:
	var names := {"tavern": true, "market": true, "quartermaster": true, "game_over": true}
	for kind in Town.KINDS:
		for region in PlacePictures.REGIONS:
			names["%s_%s" % [kind, region]] = true
	for region in PlacePictures.REGIONS:  # a tavern and a market for every region (2026-12-24)
		names["tavern_" + region] = true
		names["market_" + region] = true
	for faction in GameData.FACTIONS:
		names["encounter_" + faction] = true
	for kind in Lair.KINDS:
		names["lair_" + kind] = true
	for id in ["inn", "smith", "surgeon", "kennel", "weaponsmith", "armourer", "leatherworker", "bowyer", "bathhouse", "alchemist", "trophy_house", "merchants_hall", "goldsmith", "stables", "training_ground", "fighting_pit", "church_heartlands", "church_north", "church_west", "church_east", "church_south", "church_desert"]:  # steps 42a, 43a, 42b to 42d: the places with a window of their own
		names["place_" + id] = true
	for id in Facilities.kinds_open():
		_check(names.has("place_" + id) or id == "church", "the %s has its picture" % id)
		_check(TownPages.icon(id) != null, "and its icon")
	_check(names.size() == 82, "82 place pictures in all, as the prompts list (%d)" % names.size())  # step 26: the boars' two; 29 the ants'
	var painted := 0
	for file in DirAccess.get_files_at(PlacePictures.DIR):
		if not file.ends_with(".jpg"):
			continue
		painted += 1
		var picture := file.get_basename()
		_check(names.has(picture), "the place picture %s is one the game asks for" % file)
		var tex: Texture2D = load(PlacePictures.path(picture)) if PlacePictures.path(picture) != "" else null
		_check(tex != null and is_equal_approx(float(tex.get_width()) / tex.get_height(), PlacePictures.ASPECT),
			"the place picture %s loads, a 3:1 strip" % file)
	# Step 29: the gold ants' two are prompted (places_prompts.md), not painted yet; their windows show no picture meanwhile.
	var unpainted := (["encounter_ants", "lair_ant_hill", "encounter_drowned", "lair_mill_pond"]).filter(func(p): return PlacePictures.path(p) == "")
	_check(painted + unpainted.size() == names.size(), "every place has its painted picture (%d of %d; waiting: %s)" % [painted, names.size(), unpainted])
	# The events' pictures (15f): each named after an event, a 3:1 strip.
	var event_pictures := 0
	for file in DirAccess.get_files_at(PlacePictures.EVENT_DIR):
		if not file.ends_with(".jpg"):
			continue
		event_pictures += 1
		var id := file.get_basename()
		_check(Events.all_pictures().has(id), "the event picture %s is named after an event, or one of its scenes" % file)
		var tex: Texture2D = load(PlacePictures.path(id, PlacePictures.EVENT_DIR)) if PlacePictures.path(id, PlacePictures.EVENT_DIR) != "" else null
		_check(tex != null and is_equal_approx(float(tex.get_width()) / tex.get_height(), PlacePictures.ASPECT),
			"the event picture %s loads, a 3:1 strip" % file)
	# Batch 1's twelve are painted; later events may show the stand-in until theirs is.
	var batch_1 := ["road_broken_axle", "road_fresh_tracks", "road_man_in_ditch", "camp_wolves", "camp_old_stories",
		"camp_stranger_at_fire", "town_beggar_child", "tavern_bully", "town_fair", "battle_dying_enemy",
		"battle_villagers_strip", "battle_trophy_banner"]
	_check(batch_1.all(func(id): return PlacePictures.path(id, PlacePictures.EVENT_DIR) != ""),
		"every event of batch 1 has its painted picture (%d event pictures)" % event_pictures)
	_check(PlacePictures.strip("tavern_bully", Vector2(620, 190), PlacePictures.EVENT_DIR) != null
		and PlacePictures.strip("no_such_event", Vector2(620, 190), PlacePictures.EVENT_DIR) == null,
		"an event shows its own picture, or none (the window's stand-in)")
	var w := _generate(WorldSettings.new(), 11)
	for town in w.towns:
		_check(names.has(PlacePictures.settlement(town)), "settlement %s asks for a known picture" % town.display_name)
	for kind in Lair.KINDS:
		var lair := Lair.create(0, kind, Vector2i.ZERO, RandomNumberGenerator.new())
		_check(names.has(PlacePictures.lair(lair)), "the %s asks for a known picture" % kind)
	for faction in GameData.FACTIONS:
		var party := EnemyParty.create(0, 1, RandomNumberGenerator.new(), faction)
		_check(PlacePictures.encounter(party) == "encounter_" + faction, "a %s warband asks for its picture" % faction)
	var castle := Town.new()
	castle.kind = "castle"
	_check(PlacePictures.market(castle) == "quartermaster", "a castle's market shows the quartermaster")
	var somewhere := Town.new()
	for i in PlacePictures.REGIONS.size():
		somewhere.region = i
		for what in ["tavern", "market"]:
			var own := "%s_%s" % [what, PlacePictures.REGIONS[i]]
			_check(PlacePictures.regional(what, somewhere) == (own if PlacePictures.path(own) != "" else what), "the %s of the %s is its own, or the plain one until it is painted" % [what, PlacePictures.REGIONS[i]])
	_check(PlacePictures.path("no_such_place") == "" and PlacePictures.strip("no_such_place", Vector2(10, 10)) == null,
		"a picture not painted yet gives none")
	var strip := PlacePictures.strip("tavern", Vector2(720, 100))
	_check(strip != null and strip.custom_minimum_size == Vector2(720, 100)
		and strip.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED
		and strip.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "the tavern's band covers its box, smoothly filtered")
	if strip != null:
		strip.free()


## Step 21c: the world's tooltips: the standing levels, the Glory tiers, a member on the side panel, the kinds of
## settlement, the market against what the company wears, the prices, a warband's strength, the contract kinds.
func _test_world_tips() -> void:
	var w := _generate(WorldSettings.from_preset(WorldSettings.PRESET_ORDER[0]), SEEDS[0])
	var kept_world = Game.world
	var kept_company: Array = Game.company.duplicate()
	Game.world = w
	var levels := Reputation.levels_tip().split("\n")
	_check(levels.size() == Reputation.LEVELS.size() + 2 and levels[0] == Glossary.tip("standing"), "the standing's tip: the term, each level, the deeds")
	_check(levels[1].contains("no work offered") and levels[2].contains("no work offered") and not levels[3].contains("no work"),
		"Hated and Hostile offer no work, Distrusted does")
	_check(levels[Reputation.LIKED + 1].contains("militia") and levels[Reputation.TRUSTED + 1].contains("one more contract"), "Liked: the militia; Trusted: one more offer")
	var tiers := Glory.tiers_tip(80).split("\n")
	_check(tiers.size() == Glory.TIERS.size() + 2 and tiers[Glory.tier(80) + 1].begins_with("▸ "), "the Glory tiers, the company's marked")
	var m := Combatant.create_recruit(GameData.BACKGROUNDS.keys()[0], Game.rng)
	m.add_injury("wounded_arm", "melee_skill", -10, 4.0)
	var tip := WorldHUD._member_tip(m)
	_check(tip.contains("%d gold a day" % m.wage) and tip.contains("Health %d of %d" % [m.hp, m.max_hp]) and tip.contains(m.injury_text(m.injuries[0])),
		"a member on the side panel: wage, Health, injuries")
	var kinds := {}
	for t in w.towns:
		kinds[WorldHUD.kind_tip(t)] = true
	_check(kinds.size() == 3, "three kinds of settlement, each explained")
	# The market: one line for each thing worn in the slot, naming who wears it.
	var a := Combatant.create_recruit(GameData.BACKGROUNDS.keys()[0], Game.rng)
	var b := Combatant.create_recruit(GameData.BACKGROUNDS.keys()[0], Game.rng)
	a.set_gear("right_hand", "sword")
	b.set_gear("right_hand", "spear")
	Game.company = [a, b]
	var lines := MarketView.company_compare("axe").split("\n")
	_check(lines.size() == 2 and lines[0].begins_with(a.display_name.get_slice(" ", 0) + ": Against Sword") and lines[1].contains("Against Spear"),
		"the market: the axe against each one's weapon (%s)" % str(lines))
	b.set_gear("right_hand", "sword")
	_check(MarketView.company_compare("axe").split("\n").size() == 1, "the same weapon: one line, both names")
	var town: Town = w.towns[0]
	_check(MarketView.price_tip(town, "axe", true).contains(str(int(GameData.item("axe")["price"]))), "a price says the item's worth")
	_check(WorldMap.strength_line(2).begins_with("Strength 3 of 6"), "a warband's strength in numbers")
	_check(ContractTypes.TYPES.keys().all(func(k): return ContractTypes.type_desc(k) != ""), "every kind of contract says what it asks")
	Game.company = kept_company
	Game.world = kept_world

func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


## Step 23g: a young company's world: rabble and small packs at first, each people on its day.
func _test_young_world() -> void:
	_check(WorldState.faction_open("bandits", 0.0, 0) and WorldState.faction_open("wolves", 0.0, 0)
		and not WorldState.faction_open("orcs", 10.0, 0) and not WorldState.faction_open("goblins", 11.0, 0)
		and WorldState.faction_open("goblins", 12.0, 0) and WorldState.faction_open("orcs", 24.0, 0),
		"bandits and wolves roam from the start, goblins from day 12, orcs from day 24")
	_check(WorldState.faction_open("orcs", 2.0, int(Glory.TIERS[Glory.ON_THE_ROADS][0])), "... and every people once Hard times come by Glory")
	_check(WorldState.open_factions(["bandits", "orcs", "goblins"], 1.0, 0) == ["bandits"]
		and WorldState.open_factions(["orcs"], 1.0, 0) == ["bandits"], "early raiders and road watchers: bandits only")
	for seed_value in SEEDS:
		var w := _generate(WorldSettings.from_preset("medium"), seed_value)
		var wrong: Array = []
		for p in w.parties:
			var party: EnemyParty = p
			if party.tier > 1 or not WorldState.faction_open(party.faction, 0.0, 0):
				wrong.append("%s %d" % [party.faction, party.tier])
		_check(wrong.is_empty() and not w.parties.is_empty(), "seed %d: day one's warbands are rabble and small packs (%s)" % [seed_value, wrong])
		# Days 2 to 11: no orc, goblin or undead band leaves its lair; nothing stronger than Medium.
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		for d in range(2, 12):
			w.update_spawns(float(d), rng, 0)
		var early: Array = w.parties.filter(func(p): return ["orcs", "goblins", "undead"].has(p.faction) or p.tier > 1)
		_check(early.is_empty(), "seed %d: the first ten days bring no orcs, goblins, undead nor strong bands (%s)" % [seed_value, early.map(func(p): return "%s %d" % [p.faction, p.tier])])
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var tiers := {}
	for i in 200:
		tiers[WorldState.band_tier(0, 4.0, dice)] = true
	_check(tiers.keys().all(func(t): return t <= 1), "the first days roll rabble and weak bands only (%s)" % [tiers.keys()])
	_check(WorldState.stage_tip(1.0, 0).contains("orcs from day 24"), "the day's tooltip says when each people comes")


func _generate(settings: WorldSettings, seed_value: int) -> WorldState:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var w := WorldState.new()
	w.generate(rng, settings)
	return w


# ------------------------------------------------------------------ settings

func _test_settings() -> void:
	for id in WorldSettings.PRESET_ORDER:
		var s := WorldSettings.from_preset(id)
		_check(s.matching_preset() == id, "preset %s is recognised after being applied" % id)
		var copy := WorldSettings.from_dict(s.to_dict())
		_check(copy.to_dict() == s.to_dict(), "preset %s survives to_dict/from_dict" % id)
	var s := WorldSettings.from_preset("medium")
	s.water = 7
	_check(s.matching_preset() == "", "a changed slider means custom settings")
	# Clamping: values outside the limits come back inside them.
	s = WorldSettings.new()
	s.size = "small"
	s.water = 99
	s.snow = 60
	s.desert = 50
	s.cities = 0
	s.towns = 0
	s.villages = 500
	s.houses = 3
	s.castles = 0
	s.enemy_density = 9
	s.world_seed = -5
	s.clamp_values()
	_check(s.water == WorldSettings.PERCENT_LIMITS["water"].y, "water is clamped to its limit")
	_check(s.snow + s.desert <= 80, "snow and desert leave a fifth of the land temperate")
	_check(s.cities + s.towns >= 1, "there is always a city or town to start from")
	_check(s.villages == s.max_count("villages"), "villages are clamped to what a small map holds")
	_check(s.castles >= s.houses, "every noble house gets a castle")
	_check(s.enemy_density == 3 and s.world_seed == 0, "density and seed are clamped")
	s = WorldSettings.new()
	s.size = "huge"
	s.clamp_values()
	_check(s.size == "medium", "an unknown size falls back to medium")
	var legacy := WorldSettings.legacy()
	_check(legacy.map_size() == WorldState.LEGACY_SIZE and legacy.houses == 0 and legacy.towns == 5,
		"legacy settings are the old 56x36 map with 5 towns")


# ------------------------------------------------------------------ one world

func _test_world(preset: String, seed_value: int) -> void:
	var s := WorldSettings.from_preset(preset)
	var w := _generate(s, seed_value)
	var tag := "%s/%d" % [preset, seed_value]
	var n := w.width * w.height
	_check(Vector2i(w.width, w.height) == s.map_size(), "map size (%s)" % tag)
	_check(w.terrain.size() == n and w.climate.size() == n and w.region.size() == n and w.domain.size() == n,
		"every layer covers the map (%s)" % tag)

	# Terrain shares.
	var counts := {}
	var land := 0
	var snow := 0
	var desert := 0
	for i in n:
		var t: int = w.terrain[i]
		counts[t] = int(counts.get(t, 0)) + 1
		if t != WorldState.Terrain.WATER:
			land += 1
			if w.climate[i] == WorldState.Climate.SNOW:
				snow += 1
			elif w.climate[i] == WorldState.Climate.DESERT:
				desert += 1
	var water_pct := 100.0 * int(counts.get(WorldState.Terrain.WATER, 0)) / n
	var mountain_pct := 100.0 * int(counts.get(WorldState.Terrain.MOUNTAIN, 0)) / land
	var snow_pct := 100.0 * snow / land
	var desert_pct := 100.0 * desert / land
	_check(absf(water_pct - s.water) <= SHARE_TOLERANCE, "water %.1f%% vs %d%% (%s)" % [water_pct, s.water, tag])
	_check(absf(mountain_pct - s.mountains) <= SHARE_TOLERANCE,
		"mountains %.1f%% vs %d%% (%s)" % [mountain_pct, s.mountains, tag])
	_check(absf(snow_pct - s.snow) <= CLIMATE_TOLERANCE, "snow %.1f%% vs %d%% (%s)" % [snow_pct, s.snow, tag])
	# Snow wins where both would fall, so the desert can come out a little smaller.
	_check(desert_pct <= s.desert + CLIMATE_TOLERANCE and desert_pct >= s.desert - 2.0 * CLIMATE_TOLERANCE,
		"desert %.1f%% vs %d%% (%s)" % [desert_pct, s.desert, tag])
	# Step 41d: as much swamp as asked for, or less where there is little wet land; whole ones, by water, never in the desert nor under a town.
	var swamp_pct := 100.0 * int(counts.get(WorldState.Terrain.SWAMP, 0)) / land
	_check(swamp_pct <= s.swamps + 0.5 and swamp_pct >= s.swamps * 0.5, "swamps %.1f%% vs %d%% (%s)" % [swamp_pct, s.swamps, tag])
	var misplaced := 0
	for i in n:
		if w.terrain[i] != WorldState.Terrain.SWAMP:
			continue
		var c := Vector2i(i % w.width, i / w.width)
		var near := 0
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			near += 1 if w.in_bounds(c + d) and w.terrain_at(c + d) == WorldState.Terrain.SWAMP else 0
		if near == 0 or w.climate[i] == WorldState.Climate.DESERT or not w._near_water(c, WorldState.SWAMP_WATER):
			misplaced += 1
	_check(misplaced == 0, "%d tiles of swamp out of place (%s)" % [misplaced, tag])
	_check(w.towns.all(func(t): return w.terrain_at(t.cell) != WorldState.Terrain.SWAMP and (t.kind in ["village", "castle"] or not w._near_terrain(t.cell, WorldState.Terrain.SWAMP, WorldState.SWAMP_TOWN_GAP))),
		"no settlement in a swamp, no town beside one (%s)" % tag)
	_check(int(counts.get(WorldState.Terrain.FOREST, 0)) > 0 or s.forest == 0, "there are forests (%s)" % tag)
	# The snow is in the north and the desert in the south (the lore compass).
	if snow > 0 and desert > 0:
		_check(_mean_row(w, WorldState.Climate.SNOW) < _mean_row(w, WorldState.Climate.DESERT),
			"snow lies north of the desert (%s)" % tag)

	# Settlements.
	var by_kind := {}
	var names := {}
	var all_open := true
	for t in w.towns:
		by_kind[t.kind] = int(by_kind.get(t.kind, 0)) + 1
		names[t.display_name] = true
		if not w.is_walkable(t.cell) or w.river.has(t.cell):
			all_open = false
	_check(int(by_kind.get("city", 0)) == s.cities, "cities %d vs %d (%s)" % [by_kind.get("city", 0), s.cities, tag])
	_check(int(by_kind.get("town", 0)) == s.towns, "towns %d vs %d (%s)" % [by_kind.get("town", 0), s.towns, tag])
	_check(int(by_kind.get("village", 0)) == s.villages, "villages %d vs %d (%s)" % [by_kind.get("village", 0), s.villages, tag])
	_check(int(by_kind.get("castle", 0)) == s.castles, "castles %d vs %d (%s)" % [by_kind.get("castle", 0), s.castles, tag])
	_check(names.size() == w.towns.size(), "every settlement has its own name (%s)" % tag)
	_check(all_open, "settlements stand on open ground (%s)" % tag)
	_check(w.towns[0].kind == "city" or w.towns[0].kind == "town", "the company starts in a city or town (%s)" % tag)
	if w.towns.any(func(t): return (t.kind == "city" or t.kind == "town") and t.region == WorldState.Region.HEARTLANDS):
		_check(w.towns[0].region == WorldState.Region.HEARTLANDS, "the company starts in the Heartlands (%s)" % tag)
	_check(w.towns.all(func(t): return w.towns[t.id] == t), "every settlement's id is its index (%s)" % tag)
	_check(w.player_pos == w.cell_center(w.towns[0].cell), "the company starts at towns[0] (%s)" % tag)
	var reachable := true
	for t in w.towns.slice(1):
		if w.astar.get_id_path(w.towns[0].cell, t.cell).is_empty():
			reachable = false
			_failures.append("%s %s can't be reached (%s)" % [t.kind_name(), t.display_name, tag])
	_check(reachable, "every settlement can be reached from the start (%s)" % tag)
	_check(w.towns.all(func(t): return t.kind == "castle" or t.favored_race != ""),
		"villages, towns and cities have a people (%s)" % tag)

	# Rivers, bridges and fords.
	var rivers_ok := true
	for c in w.river:
		if w.is_walkable(c) != (w.bridges.has(c) or w.fords.has(c)):
			rivers_ok = false
		if w.road.has(c) and not w.bridges.has(c):
			rivers_ok = false
	_check(rivers_ok, "rivers are crossed only at bridges and fords (%s)" % tag)
	# 2026-12-13: the map draws them with Pixel Engine pictures, laid along the crossing road or track.
	# 2026-12-26: each land's own bridge, for the four ways a road can run, never turned.
	var land_bridges := 0
	for of_land in SettlementArt.LANDS:
		for way in 4:
			land_bridges += int(WorldMap.bridge_place(of_land, way).size.x > 20.0)
	_check(land_bridges == SettlementArt.LANDS.size() * 4, "every land has a bridge for each of the four ways (%d) (%s)" % [land_bridges, tag])
	_check([Vector2(1, 0.1), Vector2(2, -1), Vector2(0.1, 1), Vector2(2, 1)].map(WorldMap.bridge_way) == [0, 1, 2, 3], "a road takes the bridge that lies its way (%s)" % tag)
	_check(SettlementArt.lair_picture(w, Lair.ROOST) != null and not SettlementArt.LAIR_BORROWS.has(Lair.ROOST), "the bronze roost has pictures of its own (%s)" % tag)
	var bridge := WorldArt.icon("bridge")
	var ford := WorldArt.icon("ford")
	_check(bridge != null and bridge.get_width() > bridge.get_height() and ford != null,
		"the bridge (planks running left to right) and the ford have pictures (%s)" % tag)
	# Every step of every road and track can be walked (no slipping between river tiles).
	var routes_ok := true
	for line in w.road_lines + w.track_lines:
		for k in range(1, line.size()):
			var a := w.world_to_cell(line[k - 1])
			var b := w.world_to_cell(line[k])
			if not w.is_walkable(a) or not w.is_walkable(b):
				routes_ok = false
			elif a.x != b.x and a.y != b.y and not w.is_walkable(Vector2i(b.x, a.y)) and not w.is_walkable(Vector2i(a.x, b.y)):
				routes_ok = false
	_check(routes_ok, "every step of the roads and tracks can be walked (%s)" % tag)
	if s.rivers > 0:
		_check(not w.river.is_empty(), "there are rivers (%s)" % tag)

	# Noble houses.
	_check(w.houses.size() == s.houses, "houses %d vs %d (%s)" % [w.houses.size(), s.houses, tag])
	for h in w.houses:
		var seat: Town = w.towns[h.seat]
		_check(seat.kind == "castle" and seat.house_id == h.id, "%s sits in its own castle (%s)" % [h.display_name, tag])
		var lands := 0
		for i in n:
			if w.domain[i] == h.id:
				lands += 1
		_check(lands > 0, "%s has lands on the map (%s)" % [h.display_name, tag])
		if w.houses.size() >= 2:
			_check(not h.rivals().is_empty(), "%s has a rival (%s)" % [h.display_name, tag])
		for other_id in h.relations:
			var other := w.house_by_id(int(other_id))
			_check(other != null and other.relation_with(h.id) == h.relation_with(int(other_id)),
				"relations are mutual (%s)" % tag)
	_check(w.towns.all(func(t): return t.kind != "castle" or t.house_id >= 0 or w.houses.is_empty()),
		"every castle serves a house (%s)" % tag)
	_check(w.towns.all(func(t): return t.kind == "village" or t.house_id >= 0 or w.houses.is_empty()),
		"only villages can be free (%s)" % tag)

	# Warbands.
	_check(w.parties.size() == w.party_target(), "warbands %d vs %d (%s)" % [w.parties.size(), w.party_target(), tag])


## Average row of the land tiles with this climate.
func _mean_row(w: WorldState, cl: int) -> float:
	var total := 0.0
	var count := 0
	for y in w.height:
		for x in w.width:
			var i := y * w.width + x
			if w.climate[i] == cl and w.terrain[i] != WorldState.Terrain.WATER:
				total += y
				count += 1
	return total / maxi(count, 1)


## Settings at the ends of the sliders still give a playable world.
func _test_extremes() -> void:
	var cases := {
		"no water, snow, desert or rivers": {"water": 0, "snow": 0, "desert": 0, "rivers": 0},
		"everything at the top": {"size": "large", "water": 40, "snow": 60, "desert": 50, "forest": 60,
			"mountains": 25, "rivers": 11, "cities": 6, "towns": 12, "villages": 26, "castles": 11, "houses": 7},
		"one town, no houses": {"size": "small", "cities": 0, "towns": 1, "villages": 0, "castles": 0, "houses": 0},
	}
	for label in cases:
		var s := WorldSettings.from_preset("medium")
		for key in cases[label]:
			s.set(key, cases[label][key])
		s.clamp_values()
		var w := _generate(s, 99)
		_check(not w.towns.is_empty() and (w.towns[0].kind == "city" or w.towns[0].kind == "town"),
			"a start town exists (%s)" % label)
		var reachable := w.towns.slice(1).all(func(t): return not w.astar.get_id_path(w.towns[0].cell, t.cell).is_empty())
		_check(reachable, "every settlement can be reached (%s)" % label)
		_check(w.houses.size() <= s.houses, "no more houses than asked (%s)" % label)
	var none := WorldSettings.from_preset("small")
	none.water = 0
	none.snow = 0
	none.desert = 0
	none.clamp_values()
	var w := _generate(none, 5)
	_check(w.climate.count(WorldState.Climate.TEMPERATE) == w.width * w.height, "0% snow and desert: all temperate")
	_check(w.terrain.count(WorldState.Terrain.WATER) == 0, "0% water: no lakes or sea")
	var no_houses := WorldSettings.from_preset("small")
	no_houses.houses = 0
	w = _generate(no_houses, 5)
	_check(w.houses.is_empty() and w.towns.all(func(t): return t.house_id == -1), "0 houses: every settlement is free")


# ------------------------------------------------------------------ same seed, saves

func _test_determinism() -> void:
	for preset in ["small", "large", "wild_lands"]:
		var a := _generate(WorldSettings.from_preset(preset), 4242)
		var b := _generate(WorldSettings.from_preset(preset), 4242)
		_check(JSON.stringify(a.to_dict()) == JSON.stringify(b.to_dict()), "the same seed gives the same world (%s)" % preset)
		var c := _generate(WorldSettings.from_preset(preset), 4243)
		_check(c.terrain != a.terrain, "another seed gives another world (%s)" % preset)


func _test_save_roundtrip() -> void:
	var w := _generate(WorldSettings.from_preset("large"), 31337)
	var text := JSON.stringify(w.to_dict())
	var parsed = JSON.parse_string(text)
	_check(parsed is Dictionary, "the saved world is valid JSON")
	var loaded := WorldState.from_dict(parsed)
	_check(loaded != null, "the saved world loads")
	if loaded == null:
		return
	_check(JSON.stringify(loaded.to_dict()) == text, "the loaded world saves the same")
	_check(loaded.region == w.region and loaded.domain == w.domain, "regions and house lands are rebuilt the same")
	_check(loaded.settings.to_dict() == w.settings.to_dict(), "the settings are kept")
	var houses_kept := loaded.houses.size() == w.houses.size()
	if houses_kept:
		for i in w.houses.size():
			var a: NobleHouse = w.houses[i]
			var b: NobleHouse = loaded.houses[i]
			if a.display_name != b.display_name or a.relations != b.relations or a.sigil != b.sigil \
					or a.seat != b.seat or not a.color.is_equal_approx(b.color):
				houses_kept = false
	_check(houses_kept, "the houses are kept (names, sigils, colours, seats, relations)")
	var towns_kept := loaded.towns.size() == w.towns.size()
	if towns_kept:
		for i in w.towns.size():
			if loaded.towns[i].kind != w.towns[i].kind or loaded.towns[i].house_id != w.towns[i].house_id \
					or loaded.towns[i].id != i:
				towns_kept = false
	_check(towns_kept, "each settlement's kind and house are kept")
	var path_a: Array = w.find_path(w.player_pos, w.towns[-1].cell)
	var path_b: Array = loaded.find_path(loaded.player_pos, loaded.towns[-1].cell)
	_check(path_a == path_b, "the loaded world finds the same paths")
	var broken: Dictionary = parsed.duplicate()
	broken["width"] = 3
	_check(WorldState.from_dict(broken) == null, "a world with a broken size is refused")
	broken = parsed.duplicate()
	broken["terrain"] = "AAAA"
	_check(WorldState.from_dict(broken) == null, "a world whose terrain doesn't fit is refused")


## A world saved before version 7: no size, settings, climate, rivers, tracks or houses,
## and towns without kind or house.
func _test_legacy_world() -> void:
	var w := _generate(WorldSettings.legacy(), 8)
	_check(Vector2i(w.width, w.height) == WorldState.LEGACY_SIZE, "legacy settings give a 56x36 map")
	var d := w.to_dict()
	for key in ["width", "height", "settings", "climate", "river", "river_lines", "bridges", "fords",
			"track", "track_lines", "houses"]:
		d.erase(key)
	var old_towns: Array = []
	for td in d["towns"]:
		var old: Dictionary = td.duplicate()
		old.erase("kind")
		old.erase("region")
		old.erase("house_id")
		old_towns.append(old)
	d["towns"] = old_towns
	var loaded := WorldState.from_dict(JSON.parse_string(JSON.stringify(d)))
	_check(loaded != null, "an old world loads")
	if loaded == null:
		return
	_check(Vector2i(loaded.width, loaded.height) == WorldState.LEGACY_SIZE, "an old world is 56x36")
	_check(loaded.climate.count(WorldState.Climate.TEMPERATE) == loaded.width * loaded.height, "an old world is all temperate")
	_check(loaded.houses.is_empty() and loaded.towns.all(func(t): return t.kind == "town" and t.house_id == -1),
		"an old world's towns are free towns")
	_check(loaded.region.size() == loaded.width * loaded.height, "an old world gets regions")
	_check(loaded.settings.to_dict() == WorldSettings.legacy().to_dict(), "an old world gets the legacy settings")
	_check(loaded.towns.all(func(t): return t.favored_race == w.towns[t.id].favored_race), "an old world keeps the towns' people")
	_check(not loaded.find_path(loaded.player_pos, loaded.towns[-1].cell).is_empty(), "an old world's roads still work")
	var resaved := WorldState.from_dict(JSON.parse_string(JSON.stringify(loaded.to_dict())))
	_check(resaved != null and resaved.width == loaded.width and resaved.towns.size() == loaded.towns.size(),
		"an old world saves again in the new format")


# ------------------------------------------------------------------ speed, preview

func _test_speed() -> void:
	var best := 1 << 30
	for i in 2:
		var started := Time.get_ticks_msec()
		_generate(WorldSettings.from_preset("large"), 500 + i)
		best = mini(best, Time.get_ticks_msec() - started)
	print("  large map generated in %d ms" % best)
	_check(best <= LARGE_MAP_MS, "a large map is generated in %d ms (limit %d)" % [best, LARGE_MAP_MS])


func _test_preview() -> void:
	var w := _generate(WorldSettings.from_preset("small"), 3)
	var img := MainMenu.world_preview(w, 3)
	_check(img.get_width() == w.width * 3 and img.get_height() == w.height * 3, "the setup preview has 3 pixels per tile")
