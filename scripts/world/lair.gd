class_name Lair
extends RefCounted
## An enemy lair on the world map: a bandit camp, orc warcamp, goblin den, undead barrow,
## wolf den or spider nest. It holds a garrison (one tier above the bands it sends out),
## sends warbands of its faction out to roam, and can be attacked: winning destroys it.

## "faction": who lives there (GameData.FACTIONS). "tier": the garrison's strength.
## "max_bands": how many of its warbands can roam at once. "terrain"/"climate"/"regions": where it
## likes to be (weights used by WorldState when placing it; 1 = indifferent).
const KINDS := {
	"bandit_camp": {"name": "Bandit camp", "faction": "bandits", "tier": 2, "max_bands": 2,
		"terrain": {WorldState.Terrain.FOREST: 2.0, WorldState.Terrain.GRASS: 1.2, WorldState.Terrain.HILLS: 1.0, WorldState.Terrain.SWAMP: 1.4},
		"climate": {}, "regions": {WorldState.Region.HEARTLANDS: 1.6}},
	"orc_warcamp": {"name": "Orc warcamp", "faction": "orcs", "tier": 3, "max_bands": 2,
		"terrain": {WorldState.Terrain.GRASS: 1.5, WorldState.Terrain.HILLS: 1.5, WorldState.Terrain.FOREST: 0.6, WorldState.Terrain.SWAMP: 0.3},
		"climate": {}, "regions": {WorldState.Region.EAST: 3.0, WorldState.Region.DESERT: 1.5, WorldState.Region.SOUTH: 1.2}},
	"goblin_den": {"name": "Goblin den", "faction": "goblins", "tier": 2, "max_bands": 2,
		"terrain": {WorldState.Terrain.HILLS: 3.0, WorldState.Terrain.FOREST: 0.8, WorldState.Terrain.GRASS: 0.4, WorldState.Terrain.SWAMP: 0.6},
		"climate": {}, "regions": {}, "near_mountains": 2.0},
	"undead_barrow": {"name": "Undead barrow", "faction": "undead", "tier": 2, "max_bands": 1,
		"terrain": {WorldState.Terrain.HILLS: 1.5, WorldState.Terrain.GRASS: 1.0, WorldState.Terrain.FOREST: 0.8, WorldState.Terrain.SWAMP: 2.5},
		"climate": {WorldState.Climate.SNOW: 2.0}, "regions": {WorldState.Region.NORTH: 3.0, WorldState.Region.HEARTLANDS: 0.4}},
	"wolf_den": {"name": "Wolf den", "faction": "wolves", "tier": 2, "max_bands": 2,
		"terrain": {WorldState.Terrain.FOREST: 3.0, WorldState.Terrain.HILLS: 1.0, WorldState.Terrain.GRASS: 0.5, WorldState.Terrain.SWAMP: 0.6},
		"climate": {WorldState.Climate.SNOW: 2.0, WorldState.Climate.DESERT: 0.2}, "regions": {WorldState.Region.NORTH: 1.5}},
	"spider_nest": {"name": "Spider nest", "faction": "spiders", "tier": 2, "max_bands": 1,
		"terrain": {WorldState.Terrain.FOREST: 4.0, WorldState.Terrain.HILLS: 0.6, WorldState.Terrain.GRASS: 0.2, WorldState.Terrain.SWAMP: 4.0},
		"climate": {WorldState.Climate.SNOW: 0.2}, "regions": {WorldState.Region.WEST: 1.5, WorldState.Region.SOUTH: 1.5}},
	"boar_wallow": {"name": "Boar wallow", "faction": "boars", "tier": 2, "max_bands": 2,  # step 26
		"terrain": {WorldState.Terrain.FOREST: 3.0, WorldState.Terrain.GRASS: 1.0, WorldState.Terrain.HILLS: 0.8, WorldState.Terrain.SWAMP: 3.0},
		"climate": {WorldState.Climate.SNOW: 0.3, WorldState.Climate.DESERT: 0.1},
		"regions": {WorldState.Region.HEARTLANDS: 1.5, WorldState.Region.WEST: 1.3, WorldState.Region.SOUTH: 1.3}},
	# Step 29: the gold ants' hill, in the warm dry lands; "hoard": times the usual gold a lair keeps (Game.LAIR_HOARD).
	"ant_hill": {"name": "Gold-ant hill", "faction": "ants", "tier": 2, "max_bands": 2, "hoard": 3,
		"terrain": {WorldState.Terrain.GRASS: 2.0, WorldState.Terrain.HILLS: 2.0, WorldState.Terrain.FOREST: 0.3, WorldState.Terrain.SWAMP: 0.05},
		"climate": {WorldState.Climate.DESERT: 4.0, WorldState.Climate.SNOW: 0.05},
		"regions": {WorldState.Region.SOUTH: 3.0, WorldState.Region.DESERT: 4.0, WorldState.Region.NORTH: 0.1, WorldState.Region.WEST: 0.2}},
	# Step 41i: the bronze birds' roost. Only in a swamp, one to a world, and not in KIND_ORDER: WorldState.add_roost() places it with dice of its own.
	"bronze_roost": {"name": "Bronze roost", "faction": "birds", "tier": 2, "max_bands": 2,
		"terrain": {WorldState.Terrain.SWAMP: 1.0}, "climate": {}, "regions": {WorldState.Region.SOUTH: 2.0}},
	# Step 41j: the mill-pond of a vodyanoy, beside a river or a lake; placed as the roost is. "ground": what its battle is fought on, in place of a lair's rocks.
	"mill_pond": {"name": "Black mill-pond", "faction": "drowned", "tier": 2, "max_bands": 1, "ground": "bog",
		"terrain": {WorldState.Terrain.SWAMP: 0.0}, "climate": {WorldState.Climate.DESERT: 0.1, WorldState.Climate.SNOW: 0.6}, "regions": {WorldState.Region.EAST: 4.0, WorldState.Region.HEARTLANDS: 1.6, WorldState.Region.NORTH: 0.6}},
}
const ROOST := "bronze_roost"
const POND := "mill_pond"
const KIND_ORDER := ["bandit_camp", "orc_warcamp", "goblin_den", "undead_barrow", "wolf_den", "spider_nest", "boar_wallow", "ant_hill"]
## Days between two warbands leaving the same lair.
const SPAWN_DAYS := Vector2(4.0, 7.0)

var id := 0
var kind := "bandit_camp"
var cell := Vector2i.ZERO
var display_name := ""
var tier := 2
## The garrison's list of class ids (GameData.KITS); how many there are now, against this company: fielded() and headcount() (step 44a, as
## EnemyParty's).
var garrison: Array = []
var size := "even"
var share := 1.0
var numbered := false
## Day when it may send out its next warband.
var next_band_day := 0.0
## Step 36d: until when it sleeps with one eye open, after an attack (NightWatch.ALERT_DAYS).
var on_guard_until := 0.0


static func create(new_id: int, new_kind: String, at: Vector2i, rng: RandomNumberGenerator) -> Lair:
	var l := Lair.new()
	l.id = new_id
	l.kind = new_kind if KINDS.has(new_kind) else "bandit_camp"
	l.cell = at
	var info: Dictionary = KINDS[l.kind]
	l.tier = int(info["tier"])
	l.display_name = info["name"]
	l.garrison = GameData.roll_garrison(info["faction"], l.tier, rng)  # step 33g: its own step's warband, more of them
	l.next_band_day = rng.randf_range(0.0, SPAWN_DAYS.y)
	return l


## Step 44a: its own size (BandSize.roll).
func set_size(rolled: Dictionary) -> void:
	size = str(rolled["size"])
	share = float(rolled["share"])
	numbered = false


## The strength its garrison fights at: a people's lair as the warband it sends (GameData.garrison_step).
func fight_tier() -> int:
	return GameData.garrison_step(faction(), tier)


func headcount() -> int:
	return garrison.size() if numbered else BandSize.count(garrison.size(), fight_tier(), Game.strength_in_numbers(), share)


func fielded() -> Array:
	return garrison.duplicate() if numbered else BandSize.field(garrison, headcount())


func paid_count() -> int:
	return garrison.size() if numbered else BandSize.paid_count(garrison.size(), fight_tier(), Game.strength_in_numbers(), share)


## After a fight the lair is held by whoever is left.
func left_with(who: Array) -> void:
	garrison = who
	numbered = true


func faction() -> String:
	return KINDS[kind]["faction"]


func kind_name() -> String:
	return Loc.t(KINDS[kind]["name"])


func max_bands() -> int:
	return int(KINDS[kind]["max_bands"])


func strength_name() -> String:
	return Loc.t(EnemyParty.TIER_NAMES[clampi(tier, 0, EnemyParty.TIER_NAMES.size() - 1)])


## E.g. "1 Orc Warlord, 5 Orc Warriors, 2 Orc Archers" (exact: not shown to the player, see rough_garrison).
func garrison_summary() -> String:
	return EnemyParty.summarize(fielded())


## What the player is told about the garrison: "Some (Orc Warlords, Orc Warriors, Orc Archers)".
func rough_garrison() -> String:
	return "%s, %s" % [EnemyParty.rough_summary(fielded()), BandSize.against_text(headcount(), Game.strength_in_numbers())]


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	return {
		"id": id,
		"kind": kind,
		"cell": SaveSystem.cell_to_array(cell),
		"name": display_name,
		"tier": tier,
		"garrison": garrison.duplicate(),
		"size": size,  # step 44a (save version 67)
		"share": share,
		"numbered": numbered,
		"next_band_day": next_band_day,
		"on_guard_until": on_guard_until,  # step 36d (save version 64)
	}


## Returns null if the saved lair is broken (it simply vanishes).
static func from_dict(d: Dictionary) -> Lair:
	var l := Lair.new()
	l.id = int(d.get("id", 0))
	l.kind = str(d.get("kind", ""))
	if not KINDS.has(l.kind):
		return null
	l.cell = SaveSystem.array_to_cell(d.get("cell"))
	l.display_name = str(d.get("name", KINDS[l.kind]["name"]))
	l.tier = clampi(int(d.get("tier", 2)), 0, GameData.MAX_TIER)
	for kit_id in d.get("garrison", []):
		if GameData.KITS.has(str(kit_id)):
			l.garrison.append(str(kit_id))
	if l.garrison.is_empty():
		return null
	var its_size := BandSize.clean(d)  # step 44a (version 67): an older save's garrison has the fighters it had
	l.set_size(its_size)
	l.numbered = its_size["numbered"]
	l.next_band_day = float(d.get("next_band_day", 0.0))
	l.on_guard_until = float(d.get("on_guard_until", 0.0))
	return l
