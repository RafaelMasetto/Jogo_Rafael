class_name WorldSettings
extends RefCounted
## Settings of a new world, chosen on the new-campaign screen (see MainMenu).
## WorldState.generate() reads them; they are saved with the world.
##
## Percentages: water is a share of the whole map; snow, desert and mountains are shares
## of the land, and so are swamps; forest is a share of the open land left after hills and mountains.

## Map size in tiles.
const SIZES := {"small": Vector2i(56, 36), "medium": Vector2i(80, 50), "large": Vector2i(110, 70)}
const SIZE_NAMES := {"small": "Small", "medium": "Medium", "large": "Large"}
const SIZE_ORDER := ["small", "medium", "large"]

## How many settlements of each kind fit on each map size (the sliders stop there).
const MAX_COUNTS := {
	"small": {"cities": 2, "towns": 5, "villages": 9, "castles": 4, "houses": 3, "rivers": 4},
	"medium": {"cities": 4, "towns": 8, "villages": 16, "castles": 7, "houses": 5, "rivers": 7},
	"large": {"cities": 6, "towns": 12, "villages": 26, "castles": 11, "houses": 7, "rivers": 11},
}

## Slider limits for the percentages.
const PERCENT_LIMITS := {
	"water": Vector2i(0, 40), "snow": Vector2i(0, 60), "desert": Vector2i(0, 50),
	"forest": Vector2i(0, 60), "mountains": Vector2i(0, 25), "swamps": Vector2i(0, 12),
}

## Enemy density: 1 = few lairs and warbands, 2 = normal, 3 = many.
const DENSITY_NAMES := ["", "Low", "Normal", "High"]

## Presets: the size presets set everything for that size; the flavor presets
## start from a size and change a few values.
const PRESETS := {
	"small": {"name": "Small", "size": "small", "water": 10, "snow": 15, "desert": 12, "forest": 32,
		"mountains": 10, "swamps": 4, "rivers": 2, "cities": 1, "towns": 3, "villages": 5, "castles": 2, "houses": 2,
		"enemy_density": 2},
	"medium": {"name": "Medium", "size": "medium", "water": 12, "snow": 15, "desert": 12, "forest": 32,
		"mountains": 10, "swamps": 4, "rivers": 4, "cities": 2, "towns": 4, "villages": 9, "castles": 4, "houses": 3,
		"enemy_density": 2},
	"large": {"name": "Large", "size": "large", "water": 14, "snow": 15, "desert": 12, "forest": 32,
		"mountains": 10, "swamps": 4, "rivers": 7, "cities": 3, "towns": 7, "villages": 16, "castles": 7, "houses": 5,
		"enemy_density": 2},
	"frozen_north": {"name": "Frozen North", "size": "medium", "water": 14, "snow": 50, "desert": 0, "forest": 38,
		"mountains": 14, "swamps": 5, "rivers": 4, "cities": 1, "towns": 4, "villages": 8, "castles": 4, "houses": 3,
		"enemy_density": 2},
	"civilized": {"name": "Civilized", "size": "medium", "water": 12, "snow": 10, "desert": 8, "forest": 24,
		"mountains": 8, "swamps": 2, "rivers": 5, "cities": 4, "towns": 7, "villages": 14, "castles": 6, "houses": 4,
		"enemy_density": 1},
	"wild_lands": {"name": "Wild Lands", "size": "medium", "water": 12, "snow": 18, "desert": 15, "forest": 45,
		"mountains": 14, "swamps": 7, "rivers": 4, "cities": 1, "towns": 3, "villages": 6, "castles": 2, "houses": 2,
		"enemy_density": 3},
}
const PRESET_ORDER := ["small", "medium", "large", "frozen_north", "civilized", "wild_lands"]
## Step 21e: what each preset is, for its button's tooltip.
const PRESET_DESCS := {
	"small": "A small map (56×36): a few settlements close together, short marches.",
	"medium": "The usual map (80×50): settlements, houses and wilds in balance.",
	"large": "A large map (110×70): more of everything, and long marches between.",
	"frozen_north": "A cold land: half of it under snow, more forest and mountains, no desert, few cities.",
	"civilized": "A settled land: more cities and towns, less wild land, and fewer enemies.",
	"wild_lands": "A wild land: thick forests, few settlements far apart, and more enemies.",
}
## Step 21e: what each slider of the setup changes, for its tooltip.
const FIELD_DESCS := {
	"size": "How big the map is: small 56×36, medium 80×50, large 110×70 tiles. A bigger map holds more settlements.",
	"enemy_density": "How many lairs and warbands roam the map: low, normal or high.",
	"water": "Lakes, as a share of the whole map.",
	"snow": "Snowy land, as a share of the land: slower to cross.",
	"desert": "Desert, as a share of the land: slower to cross.",
	"forest": "Forest, as a share of the open land: slower to cross, and its battles crowded with trees.",
	"mountains": "Mountains, as a share of the land: they cannot be crossed.",
	"swamps": "Swamps, as a share of the land: low wet ground by lakes and rivers, the slowest to cross off a road. Their battles are fought in mud, among pools. None in the desert.",
	"rivers": "How many rivers cross the map: crossed only at bridges and fords.",
	"cities": "Cities: the biggest settlements, with the best markets, a smith, a surgeon and the most places to go to.",
	"towns": "Towns: a tavern, an inn, a market, a smith and a few places that differ from one to the next. The company starts in a city or a town.",
	"villages": "Villages: small, with a tavern, an inn and a small market; they post beast hunts and rescues.",
	"castles": "Castles: a noble house's seat and strongholds; work only for a company of renown. At least one per house.",
	"houses": "Noble houses: they hold the castles and the lands around them, with rivals and allies of their own.",
}

## Every saved field (also the sliders, in this order after "size").
const FIELDS := ["size", "water", "snow", "desert", "forest", "mountains", "swamps", "rivers",
	"cities", "towns", "villages", "castles", "houses", "enemy_density", "world_seed"]

var size := "medium"
var water := 12
var snow := 15
var desert := 12
var forest := 32
var mountains := 10
var swamps := 4  # step 41d
var rivers := 4
var cities := 2
var towns := 4
var villages := 9
var castles := 4
var houses := 3
var enemy_density := 2
## 0 = pick one at random when the campaign starts.
var world_seed := 0


static func from_preset(id: String) -> WorldSettings:
	var s := WorldSettings.new()
	s.apply_preset(id)
	return s


func apply_preset(id: String) -> void:
	var p: Dictionary = PRESETS.get(id, PRESETS["medium"])
	for key in p:
		if key != "name":
			set(key, p[key])
	clamp_values()


## The preset these settings match exactly ("" = custom).
func matching_preset() -> String:
	for id in PRESET_ORDER:
		var p: Dictionary = PRESETS[id]
		var same := true
		for key in p:
			if key != "name" and get(key) != p[key]:
				same = false
				break
		if same:
			return id
	return ""


func map_size() -> Vector2i:
	return SIZES.get(size, SIZES["medium"])


func max_count(field: String) -> int:
	return int(MAX_COUNTS.get(size, MAX_COUNTS["medium"]).get(field, 0))


## Keeps every value inside what the chosen map can hold:
## at least one city or town (the company starts there) and one castle per noble house.
func clamp_values() -> void:
	if not SIZES.has(size):
		size = "medium"
	for key in PERCENT_LIMITS:
		var lim: Vector2i = PERCENT_LIMITS[key]
		set(key, clampi(int(get(key)), lim.x, lim.y))
	# Snow and desert share the land: together they leave at least a fifth temperate.
	if snow + desert > 80:
		desert = maxi(0, 80 - snow)
	for key in ["cities", "towns", "villages", "castles", "houses", "rivers"]:
		set(key, clampi(int(get(key)), 0, max_count(key)))
	if cities + towns == 0:
		towns = 1
	castles = maxi(castles, houses)
	enemy_density = clampi(enemy_density, 1, 3)
	world_seed = maxi(world_seed, 0)


func to_dict() -> Dictionary:
	var d := {}
	for key in FIELDS:
		d[key] = get(key)
	return d


static func from_dict(d) -> WorldSettings:
	var s := WorldSettings.new()
	if d is Dictionary:
		if not d.has("swamps"):
			s.swamps = 0  # (a world from before step 41d has none)
		for key in FIELDS:
			if d.has(key):
				s.set(key, str(d[key]) if key == "size" else int(d[key]))
	s.clamp_values()
	return s


## The settings of the fixed world of saves from before version 7 (56x36, 5 towns).
static func legacy() -> WorldSettings:
	var s := WorldSettings.new()
	s.size = "small"
	s.water = 10
	s.snow = 0
	s.desert = 0
	s.forest = 32
	s.mountains = 9
	s.swamps = 0
	s.rivers = 0
	s.cities = 0
	s.towns = 5
	s.villages = 0
	s.castles = 0
	s.houses = 0
	return s
