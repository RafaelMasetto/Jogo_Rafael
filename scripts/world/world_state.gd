class_name WorldState
extends RefCounted
## World map data: terrain, climate, rivers, settlements, roads, noble houses and enemy warbands.
## Kept in the Game autoload, so it survives going to battle and back.
## (The map is drawn in world_map.gd; here there are only the data and the rules.)
##
## The world is generated from WorldSettings (size, water, snow, desert, settlements...),
## following the lore compass: snow grows from the north, desert from the south, and the land
## is split into six regions (see docs/world_lore.md).

enum Terrain { GRASS, FOREST, HILLS, MOUNTAIN, WATER, SWAMP }  # (SWAMP: step 41d; the number is what a save holds)
enum Climate { TEMPERATE, SNOW, DESERT }
enum Region { HEARTLANDS, NORTH, WEST, EAST, SOUTH, DESERT }

const REGION_NAMES := ["the Heartlands", "the North", "the West", "the East", "the South", "the Desert"]
const TILE := 32
## Size of saves from before version 7.
const LEGACY_SIZE := Vector2i(56, 36)

## How much each terrain slows travel down (1.0 = open field).
const TRAVEL_COST := {Terrain.GRASS: 1.0, Terrain.FOREST: 1.7, Terrain.HILLS: 2.0, Terrain.SWAMP: 2.4}
const CLIMATE_COST := {Climate.TEMPERATE: 1.0, Climate.SNOW: 1.3, Climate.DESERT: 1.2}
const ROAD_COST := 0.6
const TRACK_COST := 0.8
const FORD_COST := 2.2
## Step 41d: a swamp lies within this many tiles of a lake or a river, and no city or town within SWAMP_TOWN_GAP tiles of one.
const SWAMP_WATER := 4
const SWAMP_TOWN_GAP := 1
const SWAMP_SIZE := Vector2i(10, 30)
## Settlements keep at least the sum of both kinds' spacing (in tiles) between them.
const SPACING := {"city": 5.5, "town": 4.5, "castle": 4.5, "village": 2.6}
## How far (in tiles) a settlement's lands reach on the house map.
const DOMAIN_RADIUS := 6
## A village farther than this (in tiles) from every castle stays free of any house.
const FREE_VILLAGE_RANGE := 20.0
## Warbands on the map for a small map at normal enemy density.
const BASE_PARTY_TARGET := 7
## Lairs on a map the size of the old one (56x36) at normal enemy density.
const BASE_LAIR_TARGET := 3.0
## Lairs keep this far (in tiles) from settlements, from each other and from the company.
const LAIR_SETTLEMENT_GAP := 8.0
const LAIR_GAP := 7.0
const LAIR_PLAYER_GAP := 12.0
## Warbands that roam without a lair (bandits, lone wolf packs): at least this many.
const MIN_FREE_PARTIES := 3
## Step 23a: the campaign's three stages (early, middle, late). A stage comes with the days or with the company's
## Glory, whichever is first: the middle from day STAGE_DAYS[1] or Known on the roads, the late from day
## STAGE_DAYS[2] or Sung in the halls. The warbands that roam grow with it, and so do the lairs' garrisons.
const STAGE_DAYS := [0.0, 30.0, 70.0]
const STAGE_GLORY := [0, Glory.ON_THE_ROADS, Glory.IN_THE_HALLS]
const STAGE_NAMES := ["Early days", "Hard times", "Dark times"]
## The strengths a new warband rolls from in each stage (one entry picked at random). The first stage keeps the
## old rule: Weak or Medium in the first EARLY_EASY_DAYS days, then Medium or Strong.
const EARLY_EASY_DAYS := 10.0
## Step 23g, a young company's world (the owner, 2026-12-15: "Small packs of early beasts only, really rabble like bandits,
## and then slowly build up"): the first EARLY_EASY_DAYS are rabble and small packs (EARLY_EASY_TIERS), the rest of the
## early days mostly weak and medium bands.
const EARLY_EASY_TIERS := [0, 0, 1]
const STAGE_BAND_TIERS := [[0, 1, 1, 2], [1, 2, 2, 3], [2, 3, 3, 4, 4, 5]]
## Step 23g: the day each faction's warbands start to roam (their lairs keep their garrisons till then, send no band out and
## take no contract against them); every faction from Hard times on, whether they come by the days or by Glory.
const FACTION_OPEN_DAYS := {"bandits": 0.0, "wolves": 0.0, "boars": 0.0, "spiders": 6.0, "ants": 6.0, "birds": 6.0, "drowned": 12.0, "goblins": 12.0, "undead": 18.0, "orcs": 24.0}
## The warbands roaming when the world is made: rabble and small packs (step 23g; were up to Strong).
const START_BAND_TIERS := [0, 0, 0, 0, 1, 1, 1]
## How many tiers a lair's garrison has grown over its kind's own in each stage.
const STAGE_LAIR_GROWTH := [0, 1, 2]

var width := LEGACY_SIZE.x
var height := LEGACY_SIZE.y
var settings: WorldSettings = WorldSettings.legacy()
var terrain := PackedByteArray()
var climate := PackedByteArray()
var region := PackedByteArray()        # Region per tile (not saved: rebuilt from the map)
## Step 31a: how far winter's snow has come over the temperate land, 0 to 1 (Seasons.snow_cover of the day; set by
## Game, not saved), and each cell's place in that advance (0 next to the North's snow, 1 the farthest; built on use).
var snow_cover := 0.0
var _snow_rank := PackedFloat32Array()
## Step 31c: the season the march goes by (Seasons.Season; -1: none, while the world is made), set by Game with the snow.
var season := -1
var domain := PackedInt32Array()       # owning house per tile, -1 free, -2 nobody (not saved)
var river := {}             # Vector2i -> true (impassable except at bridges and fords)
var river_lines: Array = [] # PackedVector2Array per river (for drawing)
var bridges := {}           # Vector2i -> true (a road over a river)
var fords := {}             # Vector2i -> true (shallow water: slow but passable)
var road := {}              # Vector2i -> true
var road_lines: Array = []  # PackedVector2Array per road (for drawing)
var track := {}             # Vector2i -> true (village tracks: a bit slower than roads)
var track_lines: Array = []
var towns: Array = []       # Town: every settlement (villages, towns, cities, castles); towns[0] is where the company starts
var houses: Array = []      # NobleHouse
var parties: Array = []     # EnemyParty
var player_pos := Vector2.ZERO
var player_path: Array = [] # points (Vector2) still to travel
var astar := AStarGrid2D.new()
var next_party_id := 1
var next_spawn_day := 4.0
var lairs: Array = []       # Lair
var next_lair_id := 1
## Day when a new lair may appear (replacing destroyed ones).
var next_lair_day := 12.0
## Step 32b (Trade): the merchants' carts (TradeCart). Not saved: how many days a cart takes between two settlements, and what
## has just befallen the carts, for the map to tell if the company is near ({"what", "cart", "party", "pos"}).
var carts: Array = []
var cart_ways := {}
var cart_news: Array = []
## Step 32c: attachments burnt or held, as news that travels from settlement to settlement ({"what", "town", "place", "party",
## "day", "told"}: told, already in the company's journal).
var news: Array = []

# Generation scratch data (not saved).
var _elev := PackedFloat32Array()
var _moist := PackedFloat32Array()


func generate(rng: RandomNumberGenerator, new_settings: WorldSettings = null) -> void:
	_snow_rank = PackedFloat32Array()  # step 31a: built again for the new map
	settings = new_settings if new_settings != null else WorldSettings.from_preset("medium")
	settings.clamp_values()
	width = settings.map_size().x
	height = settings.map_size().y
	for attempt in 30:
		_generate_terrain(rng)
		_generate_climate(rng)
		compute_regions()
		_generate_rivers(rng)
		_generate_swamps()
		_clear_routes()
		if _place_settlements(rng, attempt == 29):
			break
	if towns.is_empty():
		_place_fallback_town()
	_build_roads(rng)
	_add_fords(rng)
	_build_astar()
	_found_houses(rng)
	compute_domains()
	assign_town_races()
	_elev = PackedFloat32Array()
	_moist = PackedFloat32Array()
	player_pos = cell_center(towns[0].cell)
	player_path = []
	parties.clear()
	next_party_id = 1
	next_spawn_day = 4.0
	_place_lairs(rng)
	Trade.assign(self)  # step 32a
	Facilities.draw(self)  # step 42a
	# Each lair whose people roam from the first day starts with one band of rabble out (step 23g: the others wait for their
	# day); free bandits and wolf packs fill up the rest.
	for lair in lairs:
		rng.randi_range(0, 1)  # the strength it used to roll (kept, so the dice of a seeded world move as before)
		if faction_open(lair.faction(), 0.0, 0):
			spawn_party(rng, 0, lair.faction(), lair)
	var tiers: Array = START_BAND_TIERS.duplicate()
	var extra := party_target() - tiers.size()
	for i in extra:
		tiers.append(i % 2)
	var free := maxi(MIN_FREE_PARTIES, party_target() - parties.size())
	for i in mini(tiers.size(), free):
		spawn_party(rng, tiers[i], _free_faction(rng))


# ------------------------------------------------------------------ queries

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func terrain_at(c: Vector2i) -> int:
	if not in_bounds(c):
		return Terrain.MOUNTAIN
	return terrain[c.y * width + c.x]


## Step 31a: is this temperate cell under winter's snow? The snow comes from the North's snow first (the cells nearest
## it), a little ragged, and melts the other way.
func snowed(c: Vector2i) -> bool:
	if snow_cover <= 0.0 or climate_at(c) != Climate.TEMPERATE:
		return false
	if _snow_rank.size() != width * height:
		_build_snow_rank()
	return _snow_rank[c.y * width + c.x] < snow_cover


## The climate as the land looks and is fought on today: the cell's own, or snow where winter has covered it.
func climate_now(c: Vector2i) -> int:
	return Climate.SNOW if snowed(c) else climate_at(c)


## Each cell's distance from the North's snow (in steps), as a share of the farthest temperate cell's, with a little
## noise so the snow line is ragged. With no snow on the map, the snow comes from the top edge.
func _build_snow_rank() -> void:
	_snow_rank.resize(width * height)
	var dist := PackedInt32Array()
	dist.resize(width * height)
	dist.fill(-1)
	var queue: Array[Vector2i] = []
	for y in height:
		for x in width:
			if climate_at(Vector2i(x, y)) == Climate.SNOW:
				dist[y * width + x] = 0
				queue.append(Vector2i(x, y))
	if queue.is_empty():
		for x in width:
			dist[x] = 0
			queue.append(Vector2i(x, 0))
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= width or n.y >= height or dist[n.y * width + n.x] >= 0:
				continue
			dist[n.y * width + n.x] = dist[c.y * width + c.x] + 1
			queue.append(n)
	var most := 1
	for i in dist.size():
		if climate.size() != dist.size() or climate[i] == Climate.TEMPERATE:
			most = maxi(most, dist[i])
	for i in dist.size():
		var noise := float(absi(hash(Vector2i(i % width, i / width))) % 1000) / 1000.0
		_snow_rank[i] = clampf(float(dist[i]) / most * 0.9 + noise * 0.1, 0.0, 0.999)


func climate_at(c: Vector2i) -> int:
	if not in_bounds(c) or climate.size() != width * height:
		return Climate.TEMPERATE
	return climate[c.y * width + c.x]


func region_at(c: Vector2i) -> int:
	if not in_bounds(c) or region.size() != width * height:
		return Region.HEARTLANDS
	return region[c.y * width + c.x]


## House whose lands cover this tile (-1 free lands, -2 nobody's).
func domain_at(c: Vector2i) -> int:
	if not in_bounds(c) or domain.size() != width * height:
		return -2
	return domain[c.y * width + c.x]


func is_walkable(c: Vector2i) -> bool:
	var t := terrain_at(c)
	if t == Terrain.WATER or t == Terrain.MOUNTAIN:
		return false
	return not river.has(c) or bridges.has(c) or fords.has(c) or frozen(c)


## Step 31c: a river of the North in winter: frozen over, crossed anywhere.
func frozen(c: Vector2i) -> bool:
	return season == Seasons.Season.WINTER and river.has(c) and climate_at(c) == Climate.SNOW


func travel_cost(c: Vector2i) -> float:
	if road.has(c):
		return ROAD_COST
	if track.has(c):
		return TRACK_COST
	if fords.has(c):
		return FORD_COST * (Seasons.FORD_SPRING if season == Seasons.Season.SPRING else 1.0)  # step 31c: high water
	if frozen(c):
		return float(CLIMATE_COST[Climate.SNOW]) * Seasons.NORTH_WINTER
	return float(TRAVEL_COST.get(terrain_at(c), 1.0)) * float(CLIMATE_COST.get(climate_now(c), 1.0)) * season_factor(c)


## Step 31c: the season's share of a cell's cost off the roads: spring's mud on temperate grass and forest, the Desert's
## summer heat, the North's winter.
func season_factor(c: Vector2i) -> float:
	var cl := climate_at(c)
	var t := terrain_at(c)
	match season:
		Seasons.Season.SPRING:
			if cl == Climate.TEMPERATE and not snowed(c) and (t == Terrain.GRASS or t == Terrain.FOREST):
				return Seasons.MUD
		Seasons.Season.SUMMER:
			if cl == Climate.DESERT:
				return Seasons.SUMMER_HEAT
		Seasons.Season.WINTER:
			if cl == Climate.SNOW:
				return Seasons.NORTH_WINTER
	return 1.0


## The centre of the nearest walkable cell to "pos" (rings outward), or "pos" itself if none is near.
func _nearest_bank(pos: Vector2) -> Vector2:
	var c := world_to_cell(pos)
	for r in range(1, 6):
		var best := Vector2i(-1, -1)
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var n := c + Vector2i(dx, dy)
				if in_bounds(n) and is_walkable(n) and (best.x < 0 or cell_center(n).distance_to(pos) < cell_center(best).distance_to(pos)):
					best = n
		if best.x >= 0:
			return cell_center(best)
	return pos


## Step 31c: the season's word on a cell, for the map's hover ("" when the season changes nothing there).
func season_note(c: Vector2i) -> String:
	if road.has(c) or track.has(c):
		return ""
	if fords.has(c) and season == Seasons.Season.SPRING:
		return Loc.t("Spring: the ford runs high (x%.1f).") % Seasons.FORD_SPRING
	if frozen(c):
		return Loc.t("Winter: frozen over, it can be crossed.")
	var f := season_factor(c)
	if is_equal_approx(f, 1.0):
		return Loc.t("Winter: under snow.") if snowed(c) else ""
	match season:
		Seasons.Season.SPRING:
			return Loc.t("Spring mud (x%.2f).") % f
		Seasons.Season.SUMMER:
			return Loc.t("Summer heat (x%.1f).") % f
	return Loc.t("The North's winter (x%.1f).") % f


## Step 31c: the season changed, or the snow moved: the pathfinding takes the new costs and the frozen rivers. Whoever
## stood on the ice when it thawed is put on the nearest bank (their way is cleared, to be found again).
func refresh_travel() -> void:
	if astar.region.size == Vector2i.ZERO:
		return
	if not is_walkable(world_to_cell(player_pos)):
		player_pos = _nearest_bank(player_pos)
		player_path = []
	for p in parties:
		if not is_walkable(world_to_cell(p.pos)):
			p.pos = _nearest_bank(p.pos)
			p.path = []
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if is_walkable(c):
				astar.set_point_solid(c, false)
				astar.set_point_weight_scale(c, travel_cost(c))
			else:
				astar.set_point_solid(c, true)


func terrain_description(c: Vector2i) -> String:
	if bridges.has(c):
		return Loc.t("Bridge (fast travel)")
	if terrain_at(c) == Terrain.SWAMP and (road.has(c) or track.has(c)):
		return Loc.t("Causeway through the swamp (fast travel)")  # step 41d
	if road.has(c):
		return Loc.t("Road (fast travel)")
	if track.has(c):
		return Loc.t("Track (fast travel)")
	if fords.has(c):
		return Loc.t("Ford (slow crossing)")
	if frozen(c):
		return Loc.t("Frozen river (cross on the ice)")  # step 31c
	if river.has(c):
		return Loc.t("River (impassable: find a bridge or a ford)")
	var cl := climate_now(c)  # step 31a: a snowy forest in winter
	match terrain_at(c):
		Terrain.FOREST:
			return [Loc.t("Forest (slow travel)"), Loc.t("Snowy pine forest (slow travel)"),
				Loc.t("Scrub and palms (slow travel)")][cl]
		Terrain.HILLS:
			return [Loc.t("Hills (very slow travel)"), Loc.t("Snowy hills (very slow travel)"),
				Loc.t("Dunes (very slow travel)")][cl]
		Terrain.SWAMP:
			return Loc.t("Frozen swamp (slowest travel)") if cl == Climate.SNOW else Loc.t("Swamp (slowest travel)")
		Terrain.MOUNTAIN:
			return Loc.t("Mountains (impassable)")
		Terrain.WATER:
			return [Loc.t("Lake (impassable)"), Loc.t("Frozen lake (impassable)"), Loc.t("Oasis (impassable)")][cl]
	return [Loc.t("Open field"), Loc.t("Snowfield (slow travel)"), Loc.t("Desert sands (slow travel)")][cl]


## A region's name in the player's language ("the North").
static func region_name(region: int) -> String:
	return Loc.t(REGION_NAMES[clampi(region, 0, REGION_NAMES.size() - 1)])


## "of the North": goes after a settlement kind ("Village of the North").
static func region_of(region: int) -> String:
	var names := [Loc.t("of the Heartlands"), Loc.t("of the North"), Loc.t("of the West"), Loc.t("of the East"),
		Loc.t("of the South"), Loc.t("of the Desert")]
	return names[clampi(region, 0, names.size() - 1)]


## Kind of battlefield, by the terrain where the fight happens.
func battle_terrain(pos: Vector2) -> String:
	var c := world_to_cell(pos)
	if road.has(c) or track.has(c):
		return "field"
	match terrain_at(c):
		Terrain.FOREST:
			return "forest"
		Terrain.HILLS:
			return "hills"
		Terrain.SWAMP:
			return "bog"
	return "field"


## Climate of the battlefield: "temperate", "snow" or "desert".
func battle_climate(pos: Vector2) -> String:
	return ["temperate", "snow", "desert"][climate_now(world_to_cell(pos))]  # step 31a: winter's snow too


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func cell_center(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + TILE / 2.0)


func party_by_id(id: int) -> EnemyParty:
	for p in parties:
		if p.id == id:
			return p
	return null


func remove_party(id: int) -> void:
	var p := party_by_id(id)
	if p != null:
		parties.erase(p)


func house_by_id(id: int) -> NobleHouse:
	for h in houses:
		if h.id == id:
			return h
	return null


## How many warbands roam the map: grows with the map's size and the enemy density.
func party_target() -> int:
	var area := float(width * height) / float(LEGACY_SIZE.x * LEGACY_SIZE.y)
	var density: float = [0.0, 0.7, 1.0, 1.4][clampi(settings.enemy_density, 1, 3)]
	return maxi(3, roundi(BASE_PARTY_TARGET * area * density))


# ------------------------------------------------------------------ travel

## Path (list of points) from "from" to the center of tile "to_cell".
func find_path(from: Vector2, to_cell: Vector2i) -> Array:
	var from_cell := world_to_cell(from)
	if not is_walkable(to_cell) or not is_walkable(from_cell):
		return []
	var points := astar.get_point_path(from_cell, to_cell)
	var path: Array = []
	for p in points:
		path.append(p)
	if path.size() > 1:
		path.remove_at(0)  # the center of the tile we are already on
	return path


## Walks along "path" spending "tiles" tiles of movement.
## Rough terrain costs more. Removes the points reached from the path.
func travel(pos: Vector2, path: Array, tiles: float) -> Vector2:
	var budget := tiles * TILE
	while budget > 0.001 and not path.is_empty():
		var target: Vector2 = path[0]
		var cost := travel_cost(world_to_cell(pos))
		var reach := budget / cost
		var d := pos.distance_to(target)
		if d <= reach:
			pos = target
			path.pop_front()
			budget -= d * cost
		else:
			pos = pos.move_toward(target, reach)
			budget = 0.0
	return pos


# ------------------------------------------------------------------ warbands

## A new warband. With a lair, it leaves from the lair and roams around it; without one,
## it shows up somewhere far from the company and from the settlements.
func spawn_party(rng: RandomNumberGenerator, tier: int, faction := "bandits", lair: Lair = null, time_days := 0.0) -> EnemyParty:
	var at := Vector2i(-1, -1)
	if lair != null:
		# A lair's band steps out a little, so its token does not hide the lair.
		at = _cell_near(rng, lair.cell, 2, 3)
	else:
		for tries in 400:
			var c := Vector2i(rng.randi_range(1, width - 2), rng.randi_range(1, height - 2))
			if not is_walkable(c):
				continue
			# Stronger warbands spawn farther from the company.
			if Vector2(c).distance_to(player_pos / TILE) < 10.0 + tier * 6.0:
				continue
			var near_town := false
			for t in towns:
				if Vector2(c).distance_to(Vector2(t.cell)) < 7.0:
					near_town = true
					break
			if near_town or astar.get_id_path(towns[0].cell, c).is_empty():
				continue
			at = c
			break
	if at.x < 0:
		return null
	var p := EnemyParty.create(next_party_id, tier, rng, lair.faction() if lair != null else faction)
	next_party_id += 1
	p.home = at
	p.pos = cell_center(at)
	if lair != null:
		p.lair_id = lair.id
		p.home = lair.cell
	p.set_size(BandSize.roll(_size_dice(rng, p.id), p.tier, p.army.size(), time_days >= BandSize.HOST_DAY and _far_from_start(p.home)))  # step 44a
	parties.append(p)
	return p


## Step 44a: dice of its own for a band's or a garrison's size, so the world's dice go on as they did.
static func _size_dice(rng: RandomNumberGenerator, id: int) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([rng.state, id, "size"])
	return dice


## Is this far enough from the settlement where the campaign began (the first of the list) for a host?
func _far_from_start(cell: Vector2i) -> bool:
	return towns.is_empty() or Vector2(cell).distance_to(Vector2(towns[0].cell)) >= BandSize.HOST_GAP


## A warband of a faction placed near a cell (a walkable one that can reach it), roaming around it:
## the warband sent to waylay an escort on its road.
func spawn_party_near(rng: RandomNumberGenerator, tier: int, faction: String, cell: Vector2i) -> EnemyParty:
	var at := _cell_near(rng, cell, 0, 2)
	if not is_walkable(at):
		return null
	var p := EnemyParty.create(next_party_id, tier, rng, faction)
	next_party_id += 1
	p.home = at
	p.pos = cell_center(at)
	parties.append(p)
	return p


## A walkable cell min_d to max_d tiles from center that can reach it (center itself if none).
func _cell_near(rng: RandomNumberGenerator, center: Vector2i, min_d: int, max_d: int) -> Vector2i:
	for tries in 40:
		var c := center + Vector2i(rng.randi_range(-max_d, max_d), rng.randi_range(-max_d, max_d))
		var d := maxi(absi(c.x - center.x), absi(c.y - center.y))
		if d < min_d or not is_walkable(c):
			continue
		if astar.get_id_path(center, c).is_empty():
			continue
		return c
	return center


## Who roams without a lair: mostly bandits, sometimes a lone wolf pack.
static func _free_faction(rng: RandomNumberGenerator, day := 1) -> String:
	return "wolves" if rng.randf() < float(Seasons.FREE_WOLVES[Seasons.season(day)]) else "bandits"  # step 31d: by season


## Warbands of this lair still roaming.
func bands_of(lair: Lair) -> int:
	var n := 0
	for p in parties:
		if p.lair_id == lair.id:
			n += 1
	return n


## Every so often new warbands show up (stronger as the days go by): lairs send out their own,
## free bandits and wolf packs wander in, and new lairs appear where old ones were destroyed.
func update_spawns(time_days: float, rng: RandomNumberGenerator, glory := 0) -> void:
	var now := stage(time_days, glory)
	var tier := band_tier(now, time_days, rng)
	_grow_lairs(now)
	for lair in lairs:
		if time_days < lair.next_band_day or parties.size() >= party_target():
			continue
		if bands_of(lair) >= lair.max_bands():
			continue
		if not faction_open(lair.faction(), time_days, glory):
			continue  # step 23g: its people do not roam yet
		# Not while the company stands at the door.
		if Vector2(lair.cell).distance_to(player_pos / TILE) < 6.0:
			continue
		# Step 31d: by the season, some peoples come out more often (wolves in winter) and some less (bandits).
		lair.next_band_day = time_days + rng.randf_range(Lair.SPAWN_DAYS.x, Lair.SPAWN_DAYS.y) / Seasons.band_pace(lair.faction(), floori(time_days))
		spawn_party(rng, mini(tier, lair.tier - 1), lair.faction(), lair, time_days)
	if time_days >= next_lair_day:
		next_lair_day = time_days + rng.randf_range(8.0, 14.0)
		if lairs.filter(func(l): return Lair.KIND_ORDER.has(l.kind)).size() < lair_target():  # (the roost and the mill-pond come on top)
			var kind: String = Lair.KIND_ORDER[rng.randi() % Lair.KIND_ORDER.size()]
			add_lair(rng, kind, LAIR_PLAYER_GAP + 6.0)
		for special in [Lair.ROOST, Lair.POND]:  # step 41i: another flock finds the empty nests; 41j: another master the pond
			if absi(hash([floori(time_days), "roost" if special == Lair.ROOST else special])) % 4 == 0:
				add_special(special, LAIR_PLAYER_GAP + 6.0, floori(time_days))
	if time_days < next_spawn_day:
		return
	next_spawn_day = time_days + 2.5
	var free := parties.filter(func(p): return p.lair_id < 0 or lair_by_id(p.lair_id) == null).size()
	if parties.size() >= party_target() and free >= MIN_FREE_PARTIES:
		return
	spawn_party(rng, tier, _free_faction(rng, floori(time_days)), null, time_days)


## Step 23a: the campaign's stage (0 early, 1 middle, 2 late) on this day for a company this famous.
static func stage(time_days: float, glory: int) -> int:
	var fame := Glory.tier(glory)
	var found := 0
	for i in STAGE_DAYS.size():
		if time_days >= float(STAGE_DAYS[i]) or fame >= int(STAGE_GLORY[i]):
			found = i
	return found


## Step 23g: whether a faction's warbands roam on this day (FACTION_OPEN_DAYS), for a company this famous.
static func faction_open(faction: String, time_days: float, glory: int) -> bool:
	return time_days >= float(FACTION_OPEN_DAYS.get(faction, 0.0)) or stage(time_days, glory) >= 1


## Step 23g: the factions of a list (raiders, road watchers) that roam on this day; ["bandits"] if none.
static func open_factions(list: Array, time_days: float, glory: int) -> Array:
	var open := list.filter(func(f): return faction_open(str(f), time_days, glory))
	return open if not open.is_empty() else ["bandits"]


static func stage_name(s: int) -> String:
	return Loc.t(STAGE_NAMES[clampi(s, 0, STAGE_NAMES.size() - 1)])


## What each stage brings, and when the next comes, for the tooltips (the top bar's day).
static func stage_tip(time_days: float, glory: int) -> String:
	var s := stage(time_days, glory)
	var lines: Array = [Loc.t("The land's danger: %s.") % stage_name(s)]
	lines.append(Loc.t("Early days: rabble bandits and small packs of beasts at first, then weak to strong warbands; spiders roam from day 6, goblins from day 12, the undead from day 18 and orcs from day 24 (their lairs send nobody out before). Hard times: strong and very strong ones too, and the lairs' garrisons grow. Dark times: deadly and legendary warbands, led by robber barons, warchiefs, overseers and barrow kings."))
	if s + 1 < STAGE_DAYS.size():
		lines.append(Loc.t("%s come on day %d, or sooner when the company is %s.") % [stage_name(s + 1), int(STAGE_DAYS[s + 1]), Loc.t(Glory.TIERS[int(STAGE_GLORY[s + 1])][1])])
	return "\n".join(lines)


## The strength of a new warband in this stage.
static func band_tier(s: int, time_days: float, rng: RandomNumberGenerator) -> int:
	if s == 0 and time_days < EARLY_EASY_DAYS:
		return int(EARLY_EASY_TIERS[rng.randi() % EARLY_EASY_TIERS.size()])  # step 23g: mostly rabble
	var choices: Array = STAGE_BAND_TIERS[clampi(s, 0, STAGE_BAND_TIERS.size() - 1)]
	return int(choices[rng.randi() % choices.size()])


## The strength a lair of this kind holds in this stage.
static func lair_tier(kind: String, s: int) -> int:
	return mini(GameData.MAX_TIER, int(Lair.KINDS[kind]["tier"]) + int(STAGE_LAIR_GROWTH[clampi(s, 0, STAGE_LAIR_GROWTH.size() - 1)]))


## A lair behind its stage takes in fighters: its garrison is rolled again a tier stronger (never while the company
## stands at its door).
func _grow_lairs(s: int) -> void:
	for lair in lairs:
		var want := lair_tier(lair.kind, s)
		if lair.tier >= want or Vector2(lair.cell).distance_to(player_pos / TILE) < 6.0:
			continue
		lair.tier += 1
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([lair.id, lair.tier])
		lair.garrison = GameData.roll_garrison(lair.faction(), lair.tier, dice)
		lair.numbered = false  # step 44a: its ranks are full again


# ------------------------------------------------------------------ lairs

## How many lairs the map holds: grows with its size and the enemy density.
func lair_target() -> int:
	var area := float(width * height) / float(LEGACY_SIZE.x * LEGACY_SIZE.y)
	var density: float = [0.0, 0.6, 1.0, 1.5][clampi(settings.enemy_density, 1, 3)]
	return maxi(2, roundi(BASE_LAIR_TARGET * area * density))


func lair_by_id(id: int) -> Lair:
	for l in lairs:
		if l.id == id:
			return l
	return null


func remove_lair(id: int) -> void:
	var l := lair_by_id(id)
	if l != null:
		lairs.erase(l)


## The first lairs: one of each kind (as far as they fit), then random kinds.
func _place_lairs(rng: RandomNumberGenerator) -> void:
	lairs.clear()
	next_lair_id = 1
	var kinds: Array = Lair.KIND_ORDER.duplicate()
	_shuffle(kinds, rng)
	var target := lair_target()
	for i in target:
		var kind: String = kinds[i] if i < kinds.size() else kinds[rng.randi() % kinds.size()]
		add_lair(rng, kind, LAIR_PLAYER_GAP)
	add_special(Lair.ROOST, LAIR_PLAYER_GAP, 0)
	add_special(Lair.POND, LAIR_PLAYER_GAP, 0)


## Where a special lair may stand: the bronze birds' roost in a swamp (step 41i), a mill-pond on dry land beside a river or a lake (41j).
func fits_special(kind: String, c: Vector2i) -> bool:
	if kind == Lair.ROOST:
		return terrain_at(c) == Terrain.SWAMP
	return terrain_at(c) != Terrain.SWAMP and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(d): \
		return Rect2i(0, 0, width, height).has_point(c + d) and (river.has(c + d) or terrain_at(c + d) == Terrain.WATER))


## Steps 41i and 41j: a lair of a kind there is one of in a world, where there is a place for it (fits_special) and none yet: over the lairs it would have anyway, with
## dice of its own, so that nothing else in the world moves for it. "salt": the day, for one that comes back.
func add_special(kind: String, player_gap: float, salt: int) -> Lair:
	if lairs.any(func(l): return l.kind == kind):
		return null
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([settings.world_seed, width, height, towns[0].cell, "roost" if kind == Lair.ROOST else kind, salt])
	var info: Dictionary = Lair.KINDS[kind]
	var best := Vector2i(-1, -1)
	var best_score := 0.0
	for y in range(2, height - 2):
		for x in range(2, width - 2):
			var c := Vector2i(x, y)
			if not fits_special(kind, c) or not is_walkable(c) or river.has(c) or road.has(c) or track.has(c) or Vector2(c).distance_to(player_pos / TILE) < player_gap \
					or towns.any(func(t): return Vector2(c).distance_to(Vector2(t.cell)) < LAIR_SETTLEMENT_GAP) or lairs.any(func(l): return Vector2(c).distance_to(Vector2(l.cell)) < LAIR_GAP):
				continue
			var score := float(info["regions"].get(region_at(c), 1.0)) * float(info["climate"].get(climate_at(c), 1.0)) * dice.randf_range(0.6, 1.4)
			if score > best_score and not astar.get_id_path(towns[0].cell, c).is_empty():
				best_score = score
				best = c
	if best.x < 0:
		return null
	var lair := Lair.create(next_lair_id, kind, best, dice)
	lair.set_size(BandSize.roll(_size_dice(dice, lair.id), lair.fight_tier(), lair.garrison.size(), _far_from_start(best), true))
	next_lair_id += 1
	lairs.append(lair)
	return lair


## Places a lair of this kind where it fits best. Returns null if there is no room.
func add_lair(rng: RandomNumberGenerator, kind: String, player_gap: float) -> Lair:
	var site := _pick_lair_site(rng, kind, player_gap)
	if site.x < 0:
		return null
	var lair := Lair.create(next_lair_id, kind, site, rng)
	lair.set_size(BandSize.roll(_size_dice(rng, lair.id), lair.fight_tier(), lair.garrison.size(), _far_from_start(site), true))  # step 44a
	next_lair_id += 1
	lairs.append(lair)
	return lair


## The best of a few dozen random sites for a lair: open ground away from settlements, other lairs,
## roads and the company, reachable on foot, scored by how much its kind likes the terrain,
## the climate and the region (goblins in the hills, draugr in the north, spiders in the woods...).
func _pick_lair_site(rng: RandomNumberGenerator, kind: String, player_gap: float) -> Vector2i:
	var info: Dictionary = Lair.KINDS[kind]
	var best := Vector2i(-1, -1)
	var best_score := 0.0
	var found := 0
	var player_cell := player_pos / TILE
	for tries in 700:
		if found >= 60:
			break
		var c := Vector2i(rng.randi_range(2, width - 3), rng.randi_range(2, height - 3))
		if not is_walkable(c) or river.has(c) or road.has(c) or track.has(c):
			continue
		if Vector2(c).distance_to(player_cell) < player_gap:
			continue
		var ok := true
		for t in towns:
			if Vector2(c).distance_to(Vector2(t.cell)) < LAIR_SETTLEMENT_GAP:
				ok = false
				break
		for l in lairs:
			if ok and Vector2(c).distance_to(Vector2(l.cell)) < LAIR_GAP:
				ok = false
		if not ok or astar.get_id_path(towns[0].cell, c).is_empty():
			continue
		found += 1
		var score: float = float(info["terrain"].get(terrain_at(c), 1.0))
		score *= float(info["climate"].get(climate_at(c), 1.0))
		score *= float(info["regions"].get(region_at(c), 1.0))
		if info.has("near_mountains") and _near_terrain(c, Terrain.MOUNTAIN, 2):
			score *= float(info["near_mountains"])
		score *= rng.randf_range(0.6, 1.4)
		if score > best_score:
			best_score = score
			best = c
	return best


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	var town_list: Array = []
	for t in towns:
		town_list.append(t.to_dict())
	var house_list: Array = []
	for h in houses:
		house_list.append(h.to_dict())
	var party_list: Array = []
	for p in parties:
		party_list.append(p.to_dict())
	return {
		"width": width,
		"height": height,
		"settings": settings.to_dict(),
		"terrain": Marshalls.raw_to_base64(terrain),  # width*height bytes, one per tile
		"climate": Marshalls.raw_to_base64(climate),
		"river": _cells_to_array(river),
		"river_lines": _lines_to_array(river_lines),
		"bridges": _cells_to_array(bridges),
		"fords": _cells_to_array(fords),
		"road": _cells_to_array(road),
		"road_lines": _lines_to_array(road_lines),
		"track": _cells_to_array(track),
		"track_lines": _lines_to_array(track_lines),
		"towns": town_list,
		"houses": house_list,
		"parties": party_list,
		"player_pos": SaveSystem.vec_to_array(player_pos),
		"player_path": SaveSystem.points_to_array(player_path),
		"next_party_id": next_party_id,
		"next_spawn_day": next_spawn_day,
		"lairs": lairs.map(func(l): return l.to_dict()),
		"next_lair_id": next_lair_id,
		"next_lair_day": next_lair_day,
		"carts": carts.map(func(c): return c.to_dict()),
		"news": news.duplicate(true),
	}


func _load_cells(d: Dictionary, key: String, into: Dictionary) -> void:
	for c in d.get(key, []):
		into[SaveSystem.array_to_cell(c)] = true


## Rebuilds the saved world. Returns null if the data is broken.
## Saves from before version 7 have no size, climate, rivers or houses: they load as the old
## 56x36 temperate map, with every town free of any house.
static func from_dict(d: Dictionary) -> WorldState:
	var w := WorldState.new()
	w.width = int(d.get("width", LEGACY_SIZE.x))
	w.height = int(d.get("height", LEGACY_SIZE.y))
	if w.width < 8 or w.height < 8 or w.width > 400 or w.height > 400:
		return null
	w.settings = WorldSettings.from_dict(d["settings"]) if d.get("settings") is Dictionary else WorldSettings.legacy()
	var raw := Marshalls.base64_to_raw(str(d.get("terrain", "")))
	if raw.size() != w.width * w.height:
		return null
	w.terrain = raw
	var cl := Marshalls.base64_to_raw(str(d.get("climate", "")))
	if cl.size() != w.width * w.height:
		cl = PackedByteArray()
		cl.resize(w.width * w.height)  # old saves: all temperate
		cl.fill(Climate.TEMPERATE)
	w.climate = cl
	w._load_cells(d, "river", w.river)
	w._load_cells(d, "bridges", w.bridges)
	w._load_cells(d, "fords", w.fords)
	w._load_cells(d, "road", w.road)
	w._load_cells(d, "track", w.track)
	w.river_lines = _array_to_lines(d.get("river_lines", []))
	w.road_lines = _array_to_lines(d.get("road_lines", []))
	w.track_lines = _array_to_lines(d.get("track_lines", []))
	var index := 0
	for td in d.get("towns", []):
		if td is Dictionary:
			var town := Town.from_dict(td)
			town.id = index
			w.towns.append(town)
			index += 1
	if w.towns.is_empty():
		return null
	for hd in d.get("houses", []):
		if hd is Dictionary:
			var house := NobleHouse.from_dict(hd)
			if house.seat >= 0 and house.seat < w.towns.size():
				w.houses.append(house)
	for t in w.towns:
		if t.house_id >= 0 and w.house_by_id(t.house_id) == null:
			t.house_id = -1
	for pd in d.get("parties", []):
		if pd is Dictionary:
			var party := EnemyParty.from_dict(pd)
			if party != null:
				w.parties.append(party)
	w.player_pos = SaveSystem.array_to_vec(d.get("player_pos"))
	w.player_path = SaveSystem.array_to_points(d.get("player_path"))
	w.next_party_id = int(d.get("next_party_id", 1))
	w.next_spawn_day = float(d.get("next_spawn_day", 4.0))
	for ld in d.get("lairs", []):
		if ld is Dictionary:
			var lair := Lair.from_dict(ld)
			if lair != null and w.in_bounds(lair.cell):
				w.lairs.append(lair)
	w.next_lair_id = int(d.get("next_lair_id", 1))
	for lair in w.lairs:
		w.next_lair_id = maxi(w.next_lair_id, lair.id + 1)
	w.next_lair_day = float(d.get("next_lair_day", 12.0))
	w._build_astar()  # the pathfinding map is not saved: it is rebuilt from the terrain
	w.compute_regions()
	w.compute_domains()
	if w.towns.any(func(t): return t.kind != "castle" and t.favored_race == ""):
		w.assign_town_races()  # saves from version 4 or earlier: picks the people by the terrain
	if not d.has("lairs"):
		# Saves before version 8 had no lairs: they appear now (always the same ones for the same world).
		var lair_rng := RandomNumberGenerator.new()
		lair_rng.seed = hash(str(d.get("terrain", "")))
		w._place_lairs(lair_rng)
	w.carts = Trade.clean_carts(w, d.get("carts"))
	w.news = Trade.clean_news(d.get("news"), w.towns.size())
	# Step 32a (save version 58): an older save's settlements get their attachments from the map, and a month of trade.
	if w.towns.any(func(t): return t.stores.is_empty()):
		w.carts = []
		Trade.assign(w)
		Trade.run_in(w, 1)
	if w.towns.any(func(t): return t.wealth < 0):  # step 42a (save version 68)
		Facilities.draw(w)
	return w


static func _cells_to_array(cells: Dictionary) -> Array:
	var out: Array = []
	for c in cells.keys():
		out.append(SaveSystem.cell_to_array(c))
	return out


static func _lines_to_array(lines: Array) -> Array:
	var out: Array = []
	for line in lines:
		out.append(SaveSystem.points_to_array(line))
	return out


static func _array_to_lines(a) -> Array:
	var out: Array = []
	if a is Array:
		for line in a:
			out.append(PackedVector2Array(SaveSystem.array_to_points(line)))
	return out


# ------------------------------------------------------------------ generation: land

func _generate_terrain(rng: RandomNumberGenerator) -> void:
	var elevation := FastNoiseLite.new()
	elevation.seed = rng.randi()
	elevation.frequency = 0.055
	elevation.fractal_octaves = 4
	var moisture := FastNoiseLite.new()
	moisture.seed = rng.randi()
	moisture.frequency = 0.08

	var n := width * height
	_elev.resize(n)
	_moist.resize(n)
	# Much water: the low land near the borders becomes sea (a coast all around).
	var coast := clampf((settings.water - 16) / 24.0, 0.0, 1.0) * 0.7
	for y in height:
		for x in width:
			var e := elevation.get_noise_2d(x, y)
			if coast > 0.0:
				var edge := minf(minf(x, width - 1 - x) / (width * 0.5), minf(y, height - 1 - y) / (height * 0.5))
				e -= coast * clampf(1.0 - edge / 0.3, 0.0, 1.0)
			_elev[y * width + x] = e
			_moist[y * width + x] = moisture.get_noise_2d(x, y)

	# Thresholds by percentage: this way every map has the proportions the settings ask for.
	var water_level := -9.0 if settings.water <= 0 else _quantile(_elev, settings.water / 100.0)
	var land_elev := PackedFloat32Array()
	for i in n:
		if _elev[i] > water_level:
			land_elev.append(_elev[i])
	var mountain_share := settings.mountains / 100.0
	var hill_share := maxf(0.04, mountain_share * 1.2)
	var mountain_level := 9.0 if settings.mountains <= 0 else _quantile(land_elev, 1.0 - mountain_share)
	var hill_level := _quantile(land_elev, 1.0 - mountain_share - hill_share)

	var open_moist := PackedFloat32Array()
	for i in n:
		if _elev[i] > water_level and _elev[i] < hill_level:
			open_moist.append(_moist[i])
	var forest_level := 9.0 if settings.forest <= 0 else _quantile(open_moist, 1.0 - settings.forest / 100.0)

	terrain.resize(n)
	for i in n:
		var t := Terrain.GRASS
		if _elev[i] <= water_level:
			t = Terrain.WATER
		elif _elev[i] >= mountain_level:
			t = Terrain.MOUNTAIN
		elif _elev[i] >= hill_level:
			t = Terrain.HILLS
		elif _moist[i] >= forest_level:
			t = Terrain.FOREST
		terrain[i] = t


## Snow from the north and desert from the south (the lore compass), with ragged edges.
func _generate_climate(rng: RandomNumberGenerator) -> void:
	var temp_noise := FastNoiseLite.new()
	temp_noise.seed = rng.randi()
	temp_noise.frequency = 0.07
	var dry_noise := FastNoiseLite.new()
	dry_noise.seed = rng.randi()
	dry_noise.frequency = 0.05
	var n := width * height
	var temp := PackedFloat32Array()
	var dry := PackedFloat32Array()
	temp.resize(n)
	dry.resize(n)
	var land_temp := PackedFloat32Array()
	var land_dry := PackedFloat32Array()
	for y in height:
		for x in width:
			var i := y * width + x
			temp[i] = float(y) / float(height - 1) + temp_noise.get_noise_2d(x, y) * 0.18
			dry[i] = temp[i] + dry_noise.get_noise_2d(x, y) * 0.16
			if terrain[i] != Terrain.WATER:
				land_temp.append(temp[i])
				land_dry.append(dry[i])
	var snow_level := -9.0 if settings.snow <= 0 else _quantile(land_temp, settings.snow / 100.0)
	var desert_level := 9.0 if settings.desert <= 0 else _quantile(land_dry, 1.0 - settings.desert / 100.0)
	climate.resize(n)
	for i in n:
		var cl := Climate.TEMPERATE
		if temp[i] <= snow_level:
			cl = Climate.SNOW
		elif dry[i] >= desert_level:
			cl = Climate.DESERT
		climate[i] = cl
		# The desert has few trees: only the wettest spots keep them (oases).
		if cl == Climate.DESERT and terrain[i] == Terrain.FOREST and _moist[i] < 0.35:
			terrain[i] = Terrain.GRASS


## Region of every tile: the Heartlands in the middle, the four compass regions around them,
## and the Desert wherever the climate is desert. Deterministic (old saves get the same regions).
func compute_regions() -> void:
	var warp := FastNoiseLite.new()
	warp.seed = 7919
	warp.frequency = 0.06
	region.resize(width * height)
	for y in height:
		for x in width:
			var i := y * width + x
			if climate.size() == width * height and climate[i] == Climate.DESERT:
				region[i] = Region.DESERT
				continue
			var nx := (x - (width - 1) / 2.0) / (width / 2.0) + warp.get_noise_2d(x, y) * 0.22
			var ny := (y - (height - 1) / 2.0) / (height / 2.0) + warp.get_noise_2d(x + 500, y + 500) * 0.22
			var r := Region.HEARTLANDS
			if nx * nx + ny * ny > 0.45 * 0.45:
				if absf(ny) > absf(nx):
					r = Region.NORTH if ny < 0.0 else Region.SOUTH
				else:
					r = Region.EAST if nx > 0.0 else Region.WEST
			region[i] = r


static func _quantile(values: PackedFloat32Array, q: float) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[clampi(int(q * (sorted.size() - 1)), 0, sorted.size() - 1)]


## Rivers start in the hills and run downhill until they reach water or the map's edge.
func _generate_rivers(rng: RandomNumberGenerator) -> void:
	river.clear()
	river_lines.clear()
	if settings.rivers <= 0:
		return
	var sources: Array = []
	for y in range(2, height - 2):
		for x in range(2, width - 2):
			var c := Vector2i(x, y)
			if terrain_at(c) == Terrain.HILLS:
				sources.append(c)
	_shuffle(sources, rng)
	var made := 0
	for source in sources:
		if made >= settings.rivers:
			break
		var line := _trace_river(source, rng)
		if line.is_empty():
			continue
		var points := PackedVector2Array()
		for c in line:
			if terrain_at(c) != Terrain.WATER and in_bounds(c):
				river[c] = true
			points.append(cell_center(c))
		river_lines.append(points)
		made += 1


## Step 41d: the lowest, wettest open land beside lakes and rivers turns to swamp, as much of the land as the settings ask for (less where
## there is not enough of it), each in one body of SWAMP_SIZE tiles; never in the desert. A little wood drowns with it. No dice: it comes
## from the land.
func _generate_swamps() -> void:
	if settings.swamps <= 0:
		return
	var n := width * height
	# How far each tile is from water, up to SWAMP_WATER.
	var far := PackedInt32Array()
	far.resize(n)
	far.fill(SWAMP_WATER + 1)
	var edge: Array[Vector2i] = []
	var land := 0
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if terrain[y * width + x] == Terrain.WATER or river.has(c):
				far[y * width + x] = 0
				edge.append(c)
			if terrain[y * width + x] != Terrain.WATER:
				land += 1
	var head := 0
	while head < edge.size():
		var c := edge[head]
		head += 1
		var d := far[c.y * width + c.x]
		if d >= SWAMP_WATER:
			continue
		for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var nb: Vector2i = c + way
			if in_bounds(nb) and far[nb.y * width + nb.x] > d + 1:
				far[nb.y * width + nb.x] = d + 1
				edge.append(nb)
	var fits := {}  # tile -> how wet it is
	for i in n:
		if (terrain[i] == Terrain.GRASS or terrain[i] == Terrain.FOREST) and climate[i] != Climate.DESERT and far[i] <= SWAMP_WATER:
			fits[i] = _moist[i] * 0.6 - _elev[i] - far[i] * 0.06 - (0.15 if terrain[i] == Terrain.FOREST else 0.0)
	var hearts: Array = fits.keys()
	hearts.sort_custom(func(a, b): return fits[a] > fits[b] if fits[a] != fits[b] else a < b)
	var left := roundi(land * settings.swamps / 100.0)
	var taken := {}  # the swamps, and the ring kept dry round each
	for heart in hearts:
		if left < SWAMP_SIZE.x:
			break
		if taken.has(heart):
			continue
		# From its wettest spot a swamp grows as one body, the wettest neighbour first, and not far from its heart.
		var at := Vector2i(heart % width, heart / width)
		var wanted := mini(left, SWAMP_SIZE.x + absi(hash(at)) % (SWAMP_SIZE.y - SWAMP_SIZE.x + 1))
		var body: Array = []
		var rim := {heart: true}
		while body.size() < wanted and not rim.is_empty():
			var best := -1
			var best_fit := -INF
			for i in rim:
				var fit: float = fits[i] - Vector2(i % width - at.x, i / width - at.y).length() * 0.09
				if fit > best_fit:
					best_fit = fit
					best = i
			rim.erase(best)
			body.append(best)
			taken[best] = true
			var c := Vector2i(best % width, best / width)
			for way in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nb: Vector2i = c + way
				var j := nb.y * width + nb.x
				if in_bounds(nb) and fits.has(j) and not taken.has(j):
					rim[j] = true
		if body.size() < SWAMP_SIZE.x:
			continue  # too narrow a place for one
		left -= body.size()
		for i in body:
			terrain[i] = Terrain.SWAMP
			for dy in range(-3, 4):
				for dx in range(-3, 4):
					var c := Vector2i(i % width + dx, i / width + dy)
					if in_bounds(c):
						taken[c.y * width + c.x] = true


## The tiles of one river from "source", or [] if it does not reach water or the edge.
func _trace_river(source: Vector2i, rng: RandomNumberGenerator) -> Array:
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	# Not right next to another river (rivers should stand apart).
	for d in [Vector2i.ZERO] + dirs:
		if river.has(source + d * 2) or river.has(source + d):
			return []
	var path: Array = [source]
	var seen := {source: true}
	var cur := source
	for step in width + height:
		var best := Vector2i(-1, -1)
		var best_e := INF
		for d in dirs:
			var nb: Vector2i = cur + d
			if not in_bounds(nb):
				path.append(nb)  # reaches the edge: the river flows off the map
				return path if path.size() >= 8 else []
			if seen.has(nb) or terrain_at(nb) == Terrain.MOUNTAIN:
				continue
			if terrain_at(nb) == Terrain.WATER or river.has(nb):
				path.append(nb)  # flows into a lake, the sea or another river
				return path if path.size() >= 8 else []
			var e := _elev[nb.y * width + nb.x] + rng.randf() * 0.02
			if e < best_e:
				best_e = e
				best = nb
		if best.x < 0:
			return []
		path.append(best)
		seen[best] = true
		cur = best
	return []


## The largest piece of land the company can walk across (rivers count as crossable:
## roads will bridge them). 1 per tile of it.
func _main_land() -> PackedByteArray:
	var n := width * height
	var label := PackedInt32Array()
	label.resize(n)
	label.fill(-1)
	var best_label := -1
	var best_size := 0
	var next := 0
	for start in n:
		if label[start] != -1 or terrain[start] == Terrain.WATER or terrain[start] == Terrain.MOUNTAIN:
			continue
		var size := 0
		var stack: Array = [start]
		label[start] = next
		while not stack.is_empty():
			var i: int = stack.pop_back()
			size += 1
			var x := i % width
			var y := i / width
			for nb in [i - 1 if x > 0 else -1, i + 1 if x < width - 1 else -1, i - width if y > 0 else -1, i + width if y < height - 1 else -1]:
				if nb >= 0 and label[nb] == -1 and terrain[nb] != Terrain.WATER and terrain[nb] != Terrain.MOUNTAIN:
					label[nb] = next
					stack.append(nb)
		if size > best_size:
			best_size = size
			best_label = next
		next += 1
	var mask := PackedByteArray()
	mask.resize(n)
	for i in n:
		mask[i] = 1 if label[i] == best_label else 0
	return mask


# ------------------------------------------------------------------ generation: settlements

func _clear_routes() -> void:
	road.clear()
	road_lines.clear()
	track.clear()
	track_lines.clear()
	bridges.clear()
	fords.clear()


## Places castles, cities, towns and villages. Returns false if not all of them fit
## (unless "accept_partial": then it is enough to have a town or city to start from).
func _place_settlements(rng: RandomNumberGenerator, accept_partial: bool) -> bool:
	towns.clear()
	var land := _main_land()
	var land_count := 0
	var all_land := 0
	for i in width * height:
		land_count += land[i]
		if terrain[i] != Terrain.WATER:
			all_land += 1
	if land_count < all_land * 0.5:
		return false
	var used_names := {}
	var all_placed := true
	for kind_count in [["city", settings.cities], ["town", settings.towns], ["castle", settings.castles], ["village", settings.villages]]:
		var kind: String = kind_count[0]
		for i in int(kind_count[1]):
			var c := _pick_site(rng, kind, land)
			if c.x < 0:
				all_placed = false
				continue
			var t := Town.new()
			t.kind = kind
			t.cell = c
			t.region = region_at(c)
			var base := WorldNames.settlement_name(t.region, rng, used_names)
			t.display_name = Loc.t("%s Castle") % base if kind == "castle" else base  # a name: kept in the language it was made in
			towns.append(t)
	# The company starts in the city or town closest to the middle of the map, in the Heartlands
	# if any stands there; otherwise at least on temperate land (not in the snow or the desert).
	var start := -1
	var best_score := INF
	var center := Vector2(width / 2.0, height / 2.0)
	for i in towns.size():
		if towns[i].kind == "city" or towns[i].kind == "town":
			var score := Vector2(towns[i].cell).distance_to(center)
			if towns[i].region != Region.HEARTLANDS:
				score += 1000.0
			if climate_at(towns[i].cell) != Climate.TEMPERATE:
				score += 500.0
			if score < best_score:
				best_score = score
				start = i
	if start < 0:
		return false
	var first: Town = towns[start]
	towns.remove_at(start)
	towns.push_front(first)
	for i in towns.size():
		towns[i].id = i
	return all_placed or accept_partial


## Last resort (a map with almost no land): one town on the first open tile near the middle.
func _place_fallback_town() -> void:
	var center := Vector2i(width / 2, height / 2)
	var best := center
	var best_d := INF
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if is_walkable(c) and Vector2(c).distance_to(Vector2(center)) < best_d:
				best_d = Vector2(c).distance_to(Vector2(center))
				best = c
	if terrain_at(best) == Terrain.WATER or terrain_at(best) == Terrain.MOUNTAIN:
		terrain[best.y * width + best.x] = Terrain.GRASS
	var t := Town.new()
	t.kind = "town"
	t.cell = best
	t.region = region_at(best)
	t.display_name = WorldNames.settlement_name(t.region, RandomNumberGenerator.new(), {})
	towns.append(t)


## The best of a few dozen random sites for a settlement of this kind, or (-1, -1).
func _pick_site(rng: RandomNumberGenerator, kind: String, land: PackedByteArray) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_score := -INF
	var found := 0
	# The company starts in a city or town of the Heartlands: the first one goes there if it can.
	var want_heartlands := kind == "city" or kind == "town"
	for o in towns:
		if (o.kind == "city" or o.kind == "town") and o.region == Region.HEARTLANDS:
			want_heartlands = false
	for tries in 900:
		if found >= 50:
			break
		var c := Vector2i(rng.randi_range(2, width - 3), rng.randi_range(2, height - 3))
		var i := c.y * width + c.x
		if land[i] == 0 or river.has(c):
			continue
		var t := terrain[i]
		if t == Terrain.WATER or t == Terrain.MOUNTAIN or t == Terrain.SWAMP:
			continue
		if (kind == "city" or kind == "town") and _near_terrain(c, Terrain.SWAMP, SWAMP_TOWN_GAP):
			continue
		if kind == "city" and t != Terrain.GRASS:
			continue
		if kind == "town" and t == Terrain.FOREST:
			continue
		if kind == "village" and t == Terrain.HILLS:
			continue
		var nearest := INF
		var nearest_big := INF
		var ok := true
		for other in towns:
			var d := Vector2(c).distance_to(Vector2(other.cell))
			if d < float(SPACING[kind]) + float(SPACING[other.kind]):
				ok = false
				break
			nearest = minf(nearest, d)
			if other.kind != "village":
				nearest_big = minf(nearest_big, d)
		if not ok:
			continue
		found += 1
		var score := minf(nearest, 14.0) + rng.randf() * 2.0
		match kind:
			"castle":
				if t == Terrain.HILLS:
					score += 4.0
			"city":
				if _near_water(c, 3):
					score += 4.0
			"village":
				# Villages gather around towns and castles, but not on top of them.
				score = rng.randf() * 3.0 + (4.0 if nearest_big >= 4.0 and nearest_big <= 9.0 else 0.0)
				if t == Terrain.FOREST or _near_terrain(c, Terrain.FOREST, 1):
					score += 1.0
		if want_heartlands and region_at(c) == Region.HEARTLANDS:
			score += 30.0
		if score > best_score:
			best_score = score
			best = c
	return best


func _near_water(c: Vector2i, radius: int) -> bool:
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			var nb := c + Vector2i(dx, dy)
			if terrain_at(nb) == Terrain.WATER or river.has(nb):
				return true
	return false


func _near_terrain(c: Vector2i, kind: int, radius: int) -> bool:
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			if terrain_at(c + Vector2i(dx, dy)) == kind:
				return true
	return false


# ------------------------------------------------------------------ generation: roads

## Roads join the cities, towns and castles (a spanning tree plus a few loops);
## each village gets a track to its nearest neighbour. Where a road crosses a river there is a bridge.
func _build_roads(rng: RandomNumberGenerator) -> void:
	_clear_routes()
	var planner := AStarGrid2D.new()
	planner.region = Rect2i(0, 0, width, height)
	planner.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	planner.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	planner.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	planner.update()
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			var t := terrain_at(c)
			if t == Terrain.WATER or t == Terrain.MOUNTAIN:
				planner.set_point_solid(c, true)
			elif river.has(c):
				planner.set_point_weight_scale(c, 5.0)  # bridges are expensive: few crossings
			else:
				planner.set_point_weight_scale(c, float(TRAVEL_COST.get(t, 1.0)) * float(CLIMATE_COST.get(climate_at(c), 1.0)))

	var major: Array = towns.filter(func(t): return t.kind != "village")
	var links: Array = []  # [Town, Town]
	if major.size() > 1:
		var connected: Array = [major[0]]
		var rest: Array = major.slice(1)
		while not rest.is_empty():
			var pick_a: Town = null
			var pick_b: Town = null
			var pick_d := INF
			for a in connected:
				for b in rest:
					var d := Vector2(a.cell).distance_to(Vector2(b.cell))
					if d < pick_d:
						pick_d = d
						pick_a = a
						pick_b = b
			links.append([pick_a, pick_b])
			connected.append(pick_b)
			rest.erase(pick_b)
		# A few extra links make loops, so there is more than one way around.
		for a in major:
			var nearest: Town = null
			var nearest_d := INF
			for b in major:
				if b == a or _linked(links, a, b):
					continue
				var d := Vector2(a.cell).distance_to(Vector2(b.cell))
				if d < nearest_d:
					nearest_d = d
					nearest = b
			if nearest != null and nearest_d < 22.0 and rng.randf() < 0.45:
				links.append([a, nearest])
	for link in links:
		var cells := _close_river_gaps(planner.get_id_path(link[0].cell, link[1].cell))
		if cells.is_empty():
			continue
		var line := PackedVector2Array()
		for c in cells:
			road[c] = true
			planner.set_point_weight_scale(c, ROAD_COST)  # later roads join the existing ones
			line.append(cell_center(c))
		road_lines.append(line)
	for t in towns:
		if t.kind != "village":
			continue
		var target: Town = null
		var target_d := INF
		for other in towns:
			if other == t or (other.kind == "village" and not track.has(other.cell)):
				continue
			var d := Vector2(t.cell).distance_to(Vector2(other.cell))
			if d < target_d:
				target_d = d
				target = other
		if target == null:
			continue
		var cells := _close_river_gaps(planner.get_id_path(t.cell, target.cell))
		var line := PackedVector2Array()
		for c in cells:
			if not road.has(c):
				track[c] = true
				planner.set_point_weight_scale(c, TRACK_COST)
			line.append(cell_center(c))
		if not line.is_empty():
			track_lines.append(line)
	for c in road.keys() + track.keys():
		if river.has(c):
			bridges[c] = true


## A route may step diagonally between two river tiles that touch at a corner (the planner
## lets it, since rivers can be bridged), but travel can't squeeze between them. There the
## route also crosses one of those tiles, which becomes a bridge.
func _close_river_gaps(cells: Array) -> Array:
	var out: Array = []
	for k in cells.size():
		var c: Vector2i = cells[k]
		if k > 0:
			var prev: Vector2i = cells[k - 1]
			if prev.x != c.x and prev.y != c.y:
				var side_a := Vector2i(c.x, prev.y)
				var side_b := Vector2i(prev.x, c.y)
				if river.has(side_a) and river.has(side_b):
					out.append(side_a)
		out.append(c)
	return out


static func _linked(links: Array, a: Town, b: Town) -> bool:
	for l in links:
		if (l[0] == a and l[1] == b) or (l[0] == b and l[1] == a):
			return true
	return false


## One or two shallow fords on every river, away from bridges.
func _add_fords(rng: RandomNumberGenerator) -> void:
	for line in river_lines:
		var cells: Array = []
		for p in line:
			var c := world_to_cell(p)
			if river.has(c) and not bridges.has(c):
				cells.append(c)
		if cells.size() < 6:
			continue
		for k in rng.randi_range(1, 2):
			for tries in 12:
				var c: Vector2i = cells[rng.randi_range(2, cells.size() - 3)]
				var near_crossing := false
				for other in bridges.keys() + fords.keys():
					if Vector2(other).distance_to(Vector2(c)) < 5.0:
						near_crossing = true
						break
				if not near_crossing:
					fords[c] = true
					break


func _build_astar() -> void:
	astar.region = Rect2i(0, 0, width, height)
	astar.cell_size = Vector2(TILE, TILE)
	astar.offset = Vector2(TILE / 2.0, TILE / 2.0)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if is_walkable(c):
				astar.set_point_weight_scale(c, travel_cost(c))
			else:
				astar.set_point_solid(c, true)


# ------------------------------------------------------------------ generation: noble houses

## Founds the noble houses: each gets a castle as its seat (spread across the map),
## a name from its region, colours, a sigil, and friends and rivals among the others.
## Extra castles serve the nearest house; every other settlement belongs to the house of the
## nearest castle (villages far from any castle stay free).
func _found_houses(rng: RandomNumberGenerator) -> void:
	houses.clear()
	for t in towns:
		t.house_id = -1
	var castles: Array = towns.filter(func(t): return t.kind == "castle")
	var count := mini(settings.houses, castles.size())
	if count <= 0:
		return
	var seats: Array = [castles[rng.randi() % castles.size()]]
	while seats.size() < count:
		var far: Town = null
		var far_d := -1.0
		for c in castles:
			if c in seats:
				continue
			var d := INF
			for s in seats:
				d = minf(d, Vector2(c.cell).distance_to(Vector2(s.cell)))
			if d > far_d:
				far_d = d
				far = c
		seats.append(far)
	var colors: Array = range(NobleHouse.COLORS.size())
	_shuffle(colors, rng)
	var sigils: Array = NobleHouse.SIGILS.duplicate()
	_shuffle(sigils, rng)
	var used := {}
	for i in count:
		var seat: Town = seats[i]
		var h := NobleHouse.new()
		h.id = i
		h.display_name = Loc.t("House %s") % WorldNames.house_name(seat.region, rng, used)
		var pair: Array = NobleHouse.COLORS[colors[i % colors.size()]]
		h.color = Color(pair[0])
		h.charge_color = Color(pair[1])
		h.sigil = sigils[i % sigils.size()]
		h.seat = seat.id
		seat.house_id = i
		houses.append(h)
	# Vassal castles serve the nearest seat.
	for c in castles:
		if c.house_id < 0:
			c.house_id = _nearest(c, seats).house_id
	# Every other settlement belongs to the house of the nearest castle.
	for t in towns:
		if t.kind == "castle":
			continue
		var castle := _nearest(t, castles)
		if t.kind == "village" and Vector2(t.cell).distance_to(Vector2(castle.cell)) > FREE_VILLAGE_RANGE:
			continue
		t.house_id = castle.house_id
	_set_relations(rng)


static func _nearest(t: Town, candidates: Array) -> Town:
	var best: Town = null
	var best_d := INF
	for c in candidates:
		var d := Vector2(t.cell).distance_to(Vector2(c.cell))
		if d < best_d:
			best_d = d
			best = c
	return best


## Neighbouring houses are often rivals; distant ones are sometimes allies.
## Every house gets at least one rival.
func _set_relations(rng: RandomNumberGenerator) -> void:
	for h in houses:
		h.relations.clear()
	for i in houses.size():
		for j in range(i + 1, houses.size()):
			var a: NobleHouse = houses[i]
			var b: NobleHouse = houses[j]
			var neighbours: bool = b.id in _nearest_houses(a, 2) or a.id in _nearest_houses(b, 2)
			var roll := rng.randf()
			var rel := NobleHouse.NEUTRAL
			if neighbours:
				rel = NobleHouse.RIVAL if roll < 0.55 else (NobleHouse.ALLY if roll < 0.7 else NobleHouse.NEUTRAL)
			else:
				rel = NobleHouse.RIVAL if roll < 0.15 else (NobleHouse.ALLY if roll < 0.4 else NobleHouse.NEUTRAL)
			a.relations[b.id] = rel
			b.relations[a.id] = rel
	if houses.size() < 2:
		return
	for h in houses:
		if h.rivals().is_empty():
			var other: NobleHouse = house_by_id(_nearest_houses(h, 1)[0])
			h.relations[other.id] = NobleHouse.RIVAL
			other.relations[h.id] = NobleHouse.RIVAL


## Ids of the "count" houses whose seats are closest to this house's seat.
func _nearest_houses(h: NobleHouse, count: int) -> Array:
	var others: Array = houses.filter(func(o): return o != h)
	var seat_cell: Vector2 = Vector2(towns[h.seat].cell)
	others.sort_custom(func(a, b): return seat_cell.distance_to(Vector2(towns[a.seat].cell)) < seat_cell.distance_to(Vector2(towns[b.seat].cell)))
	return others.slice(0, count).map(func(o): return o.id)


## The lands of each settlement (for the house map): spreads out from every settlement over land,
## up to DOMAIN_RADIUS tiles; the closest settlement claims each tile.
func compute_domains() -> void:
	var n := width * height
	domain.resize(n)
	domain.fill(-2)
	var dist := PackedInt32Array()
	dist.resize(n)
	dist.fill(1 << 30)
	var queue: Array = []
	for t in towns:
		if not in_bounds(t.cell):
			continue
		var i: int = t.cell.y * width + t.cell.x
		domain[i] = t.house_id
		dist[i] = 0
		queue.append(i)
	var head := 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		if dist[i] >= DOMAIN_RADIUS:
			continue
		var x := i % width
		var y := i / width
		for nb in [i - 1 if x > 0 else -1, i + 1 if x < width - 1 else -1, i - width if y > 0 else -1, i + width if y < height - 1 else -1]:
			if nb < 0 or dist[nb] <= dist[i] + 1 or terrain[nb] == Terrain.WATER:
				continue
			dist[nb] = dist[i] + 1
			domain[nb] = domain[i]
			queue.append(nb)


# ------------------------------------------------------------------ settlements' people

## Radius (in tiles) around the town that counts when deciding its people.
const PEOPLE_RADIUS := 5
## How much each nearby terrain draws each race (mountain: dwarves; forest: elves;
## hills: winged; open field: centaurs).
const RACE_TERRAIN := {
	"dwarf": {Terrain.MOUNTAIN: 1.0, Terrain.HILLS: 0.4},
	"elf": {Terrain.FOREST: 1.0},
	"winged": {Terrain.HILLS: 1.0, Terrain.MOUNTAIN: 0.4},
	"centaur": {Terrain.GRASS: 0.35},
}


## Picks each settlement's people (besides humans) by the surrounding terrain. Castles have none.
## Every race gets at least one settlement; the leftover ones get the race that fits them best.
## Nothing is random: the same map always gives the same result (good for old saves).
func assign_town_races() -> void:
	var peopled: Array = towns.filter(func(t): return t.kind != "castle")
	var scores := {}  # Town -> {race: points}
	for t in peopled:
		var town: Town = t
		var s := {}
		for race_id in RACE_TERRAIN:
			s[race_id] = 0.0
		for dy in range(-PEOPLE_RADIUS, PEOPLE_RADIUS + 1):
			for dx in range(-PEOPLE_RADIUS, PEOPLE_RADIUS + 1):
				if dx * dx + dy * dy > PEOPLE_RADIUS * PEOPLE_RADIUS:
					continue
				var kind := terrain_at(town.cell + Vector2i(dx, dy))
				for race_id in RACE_TERRAIN:
					s[race_id] = float(s[race_id]) + float(RACE_TERRAIN[race_id].get(kind, 0.0))
		scores[town] = s
	var free_towns: Array = peopled.duplicate()
	var free_races: Array = RACE_TERRAIN.keys()
	# First, each race gets the settlement that fits it best (the best pair each time).
	while not free_towns.is_empty() and not free_races.is_empty():
		var best_town: Town = null
		var best_race := ""
		var best_score := -1.0
		for t in free_towns:
			for race_id in free_races:
				var score: float = scores[t][race_id]
				if score > best_score:
					best_score = score
					best_town = t
					best_race = race_id
		best_town.favored_race = best_race
		free_towns.erase(best_town)
		free_races.erase(best_race)
	# The leftover settlements get the race that best fits their terrain.
	for t in free_towns:
		var rest_town: Town = t
		var pick := ""
		var pick_score := -1.0
		for race_id in RACE_TERRAIN:
			var value: float = scores[rest_town][race_id]
			if value > pick_score:
				pick_score = value
				pick = race_id
		rest_town.favored_race = pick


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
