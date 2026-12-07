class_name EnemyParty
extends RefCounted
## An enemy warband walking the world map.
## Wanders near its own camp and chases the company when it comes close.

enum Mode { IDLE, WANDER, CHASE }

const DETECT_RANGE := 6.0    # in tiles
const GIVE_UP_RANGE := 10.0
const WANDER_SPEED := 9.0    # open-field tiles per day
const CHASE_SPEED := 16.0    # the company moves 18: it can escape, barely
const TIER_NAMES := ["Weak", "Medium", "Strong"]

var id := 0
var display_name := ""
var tier := 0
var army: Array = []         # class ids (see GameData.CLASSES)
var leader: Combatant        # used only for the token's look
var pos := Vector2.ZERO
var home := Vector2i.ZERO
var path: Array = []
var mode: int = Mode.IDLE
var idle_left := 0.0
var repath_left := 0.0


static func create(new_id: int, new_tier: int, rng: RandomNumberGenerator) -> EnemyParty:
	var p := EnemyParty.new()
	p.id = new_id
	p.tier = clampi(new_tier, 0, 2)
	match p.tier:
		0:
			p.army = ["raider", "raider"]
			p.army.append("raider_archer" if rng.randf() < 0.5 else "raider")
		1:
			p.army = ["raider", "raider", "raider", "raider_archer"]
			if rng.randf() < 0.5:
				p.army.append("raider_archer")
		_:
			p.army = ["raider_chief", "raider", "raider", "raider", "raider_archer", "raider_archer"]
			if rng.randf() < 0.5:
				p.army.append("raider")
	p.leader = Combatant.create("raider_chief" if p.tier == 2 else "raider", rng, true)
	p.display_name = "%s's warband" % p.leader.display_name
	p.idle_left = rng.randf_range(0.0, 0.4)
	return p


func strength_name() -> String:
	return TIER_NAMES[tier]


## E.g. "3 Raiders, 1 Raider Archer"
func army_summary() -> String:
	var counts := {}
	var order: Array = []
	for class_id in army:
		if not counts.has(class_id):
			counts[class_id] = 0
			order.append(class_id)
		counts[class_id] += 1
	var parts: Array = []
	for class_id in order:
		var info: Dictionary = GameData.CLASSES[class_id]
		var n: int = counts[class_id]
		parts.append("%d %s" % [n, info["title"] if n == 1 else info["plural"]])
	return ", ".join(parts)


func update(dd: float, world: WorldState, player_pos: Vector2, can_detect: bool, rng: RandomNumberGenerator) -> void:
	var dist := pos.distance_to(player_pos) / WorldState.TILE

	if mode == Mode.CHASE:
		if not can_detect or dist > GIVE_UP_RANGE:
			mode = Mode.IDLE
			idle_left = 0.3
			path = []
		else:
			repath_left -= dd
			if repath_left <= 0.0 or path.is_empty():
				_path_to_player(world, player_pos)
	elif can_detect and dist <= DETECT_RANGE:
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
