class_name EnemyParty
extends RefCounted
## An enemy warband walking the world map: bandits, orcs, goblins, the undead or a beast pack
## (see GameData.FACTIONS). Wanders near its home (its lair, if it came from one) and chases
## the company when it comes close.

enum Mode { IDLE, WANDER, CHASE }

const DETECT_RANGE := 6.0    # in tiles
const GIVE_UP_RANGE := 10.0
const WANDER_SPEED := 9.0    # open-field tiles per day
const CHASE_SPEED := 16.0    # the company moves 18: it can escape, barely
const TIER_NAMES := ["Weak", "Medium", "Strong", "Very strong"]

var id := 0
var display_name := ""
var tier := 0
## Faction id (GameData.FACTIONS).
var faction := "bandits"
## The lair it came from (Lair.id), or -1.
var lair_id := -1
var army: Array = []         # class ids (see GameData.CLASSES)
var leader: Combatant        # used only for the token's look
var pos := Vector2.ZERO
var home := Vector2i.ZERO
var path: Array = []
var mode: int = Mode.IDLE
var idle_left := 0.0
var repath_left := 0.0


static func create(new_id: int, new_tier: int, rng: RandomNumberGenerator, new_faction := "bandits") -> EnemyParty:
	var p := EnemyParty.new()
	p.id = new_id
	p.faction = new_faction if GameData.FACTIONS.has(new_faction) else "bandits"
	p.tier = clampi(new_tier, 0, GameData.MAX_TIER)
	p.army = GameData.roll_army(p.faction, p.tier, rng)
	p.leader = Combatant.create(p.leader_class(), rng, true)
	# The name is written in the language being played when the warband appears, and stays so.
	var band := Loc.t(str(GameData.faction(p.faction)["band"]))
	# "Gorbag's warband": the chief's first name only.
	p.display_name = band % p.leader.display_name.get_slice(" ", 0) if band.contains("%s") else band
	p.idle_left = rng.randf_range(0.0, 0.4)
	return p


## The class whose look stands for the warband on the map: its chief if it has one, else the first.
func leader_class() -> String:
	for class_id in army:
		if GameData.CLASSES[class_id].get("leader", false):
			return class_id
	return army[0] if not army.is_empty() else "raider"


## The class of its chief (a fighter marked "leader" in GameData.CLASSES), or "" if it has none:
## beasts follow the strongest of the pack, and a band whose chief fell has none.
func chief_class() -> String:
	for class_id in army:
		if GameData.CLASSES[class_id].get("leader", false):
			return class_id
	return ""


func faction_name() -> String:
	return GameData.faction_name(faction)


func strength_name() -> String:
	return Loc.t(TIER_NAMES[tier])


## E.g. "3 Raiders, 1 Raider Archer" (exact: not shown to the player before a fight, see rough_army).
func army_summary() -> String:
	return summarize(army)


## What the player is told about the warband: "Few (Raiders, Raider Archers)", no numbers.
func rough_army() -> String:
	return rough_summary(army)


## A rough word for how many there are (GameData.size_word) and the kinds of fighters among them,
## without counting them: "Some (Orc Warriors, Orc Archers)".
static func rough_summary(classes: Array) -> String:
	var kinds: Array = []
	for class_id in classes:
		var plural := GameData.class_plural(class_id)
		if not kinds.has(plural):
			kinds.append(plural)
	return "%s (%s)" % [GameData.size_word(classes.size()), ", ".join(kinds)]


static func summarize(classes: Array) -> String:
	var counts := {}
	var order: Array = []
	for class_id in classes:
		if not counts.has(class_id):
			counts[class_id] = 0
			order.append(class_id)
		counts[class_id] += 1
	var parts: Array = []
	for class_id in order:
		var info: Dictionary = GameData.CLASSES[class_id]
		var n: int = counts[class_id]
		parts.append("%d %s" % [n, GameData.class_title(class_id) if n == 1 else GameData.class_plural(class_id)])
	return ", ".join(parts)


## "detect": how much farther than usual thieves (ContractTypes.THIEVES) notice the company: more while it
## carries a valuable cargo (Game.detect_factor).
func update(dd: float, world: WorldState, player_pos: Vector2, can_detect: bool, rng: RandomNumberGenerator, detect := 1.0) -> void:
	var dist := pos.distance_to(player_pos) / WorldState.TILE
	var keen := detect if ContractTypes.THIEVES.has(faction) else 1.0

	if mode == Mode.CHASE:
		if not can_detect or dist > GIVE_UP_RANGE * keen:
			mode = Mode.IDLE
			idle_left = 0.3
			path = []
		else:
			repath_left -= dd
			if repath_left <= 0.0 or path.is_empty():
				_path_to_player(world, player_pos)
	elif can_detect and dist <= DETECT_RANGE * keen:
		mode = Mode.CHASE
		_path_to_player(world, player_pos)

	if mode == Mode.IDLE:
		idle_left -= dd
		if idle_left <= 0.0:
			var target := home + Vector2i(rng.randi_range(-5, 5), rng.randi_range(-5, 5))
			if world.is_walkable(target):
				path = world.find_path(pos, target)
				mode = Mode.WANDER
			else:
				idle_left = 0.05
	elif mode == Mode.WANDER and path.is_empty():
		mode = Mode.IDLE
		idle_left = rng.randf_range(0.3, 0.8)

	if mode != Mode.IDLE:
		var speed := CHASE_SPEED if mode == Mode.CHASE else WANDER_SPEED
		pos = world.travel(pos, path, speed * dd)


func _path_to_player(world: WorldState, player_pos: Vector2) -> void:
	path = world.find_path(pos, world.world_to_cell(player_pos))
	path.append(player_pos)
	repath_left = 0.04


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	return {
		"id": id,
		"name": display_name,
		"tier": tier,
		"faction": faction,
		"lair_id": lair_id,
		"army": army.duplicate(),
		"leader": leader.to_dict(),
		"pos": SaveSystem.vec_to_array(pos),
		"home": SaveSystem.cell_to_array(home),
		"path": SaveSystem.points_to_array(path),
		"mode": mode,
		"idle_left": idle_left,
		"repath_left": repath_left,
	}


## Returns null if the saved warband has invalid data (it simply vanishes from the map).
static func from_dict(d: Dictionary) -> EnemyParty:
	var p := EnemyParty.new()
	p.id = int(d.get("id", 0))
	p.display_name = str(d.get("name", "Warband"))
	p.tier = clampi(int(d.get("tier", 0)), 0, TIER_NAMES.size() - 1)
	p.faction = str(d.get("faction", "bandits"))  # saves before version 8: every warband was bandits
	if not GameData.FACTIONS.has(p.faction):
		p.faction = "bandits"
	p.lair_id = int(d.get("lair_id", -1))
	for class_id in d.get("army", []):
		if GameData.CLASSES.has(str(class_id)):
			p.army.append(str(class_id))
	var leader_data = d.get("leader")
	if leader_data is Dictionary:
		p.leader = Combatant.from_dict(leader_data)
	if p.leader == null or p.army.is_empty():
		return null
	p.pos = SaveSystem.array_to_vec(d.get("pos"))
	p.home = SaveSystem.array_to_cell(d.get("home"))
	p.path = SaveSystem.array_to_points(d.get("path"))
	p.mode = clampi(int(d.get("mode", Mode.IDLE)), Mode.IDLE, Mode.CHASE)
	p.idle_left = float(d.get("idle_left", 0.0))
	p.repath_left = float(d.get("repath_left", 0.0))
	return p
