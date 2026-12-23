class_name EnemyParty
extends RefCounted
## An enemy warband walking the world map: bandits, orcs, goblins, the undead or a beast pack
## (see GameData.FACTIONS). Wanders near its home (its lair, if it came from one) and chases
## the company when it comes close.

## RAID: marching on a settlement (raid_cell) to arrive on raid_day (a defense contract).
enum Mode { IDLE, WANDER, CHASE, RAID }

const DETECT_RANGE := 6.0    # in tiles
const GIVE_UP_RANGE := 10.0
const WANDER_SPEED := 9.0    # open-field tiles per day
const CHASE_SPEED := 16.0    # the company moves 18: it can escape, barely
const TIER_NAMES := ["Weak", "Medium", "Strong", "Very strong", "Deadly", "Legendary"]

var id := 0
var display_name := ""
var tier := 0
## Faction id (GameData.FACTIONS).
var faction := "bandits"
## The lair it came from (Lair.id), or -1.
var lair_id := -1
## Its list of class ids (GameData.KITS): who they are, and how many for the company it was tuned for. How many there are now, against this
## company: fielded() and headcount() (step 44a, BandSize).
var army: Array = []
## Its own size (BandSize.KINDS), its share of the usual number, its own number if it does not scale (0: it does); and whether
## "army" is simply who is there: whoever is left after a fight, and the bands of older saves.
var size := "even"
var share := 1.0
var own := 0
var numbered := false
var leader: Combatant        # used only for the token's look
var pos := Vector2.ZERO
var home := Vector2i.ZERO
var path: Array = []
var mode: int = Mode.IDLE
var idle_left := 0.0
var repath_left := 0.0
## A raid: the settlement's cell it marches on (-1, -1 when it does not) and the day it means to arrive.
var raid_cell := Vector2i(-1, -1)
var raid_day := 0.0
## Step 32b: the cart it hunts or is robbing (TradeCart.id, or -1), the day until which it leaves the carts alone, and the
## wares it has robbed ({ware: how much}): whoever beats it takes them.
var prey := -1
var sated_until := 0.0
## Step 36e: until when it is on its guard against the company's ambush (Ambush.WARY_DAYS): it saw through one, or was let go by.
var wary_until := 0.0
var booty: Dictionary = {}
## Step 32c: the attachment it goes for or is upon (Trade.place_of): the settlement and the place in its list, or -1; what it
## means to do there ("burn" or "hold"), whether it has come, and how long it stays, in days.
var place_town := -1
var place_index := -1
var place_deed := ""
var place_left := 0.0
var at_place := false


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
	if GameData.faction(p.faction).has("bands"):  # step 33g: the kind of warband it is ("Raiders"; "Blood host, under Gorbag")
		p.display_name = GameData.band_name(p.faction, p.tier)
		if p.chief_class() != "":
			p.display_name = Loc.t("%s, under %s") % [p.display_name, p.leader.display_name.get_slice(" ", 0)]
	p.idle_left = rng.randf_range(0.0, 0.4)
	return p


## The class whose look stands for the warband on the map: its chief if it has one, else the first.
func leader_class() -> String:
	for kit_id in army:
		if GameData.KITS[kit_id].get("leader", false):
			return kit_id
	return army[0] if not army.is_empty() else "raider"


## The class of its chief (a fighter marked "leader" in GameData.KITS), or "" if it has none:
## beasts follow the strongest of the pack, and a band whose chief fell has none.
func chief_class() -> String:
	for kit_id in army:
		if GameData.KITS[kit_id].get("leader", false):
			return kit_id
	return ""


## Step 44a: its own size, rolled once (BandSize.roll).
func set_size(rolled: Dictionary) -> void:
	size = str(rolled["size"])
	share = float(rolled["share"])
	own = int(rolled["own"])


## How many of them this company would meet now.
func headcount() -> int:
	return army.size() if numbered else BandSize.count(army.size(), tier, Game.strength_in_numbers(), share, own)


## Who they would be: "army", with as many as there are now.
func fielded() -> Array:
	return army.duplicate() if numbered else BandSize.field(army, headcount())


## How many of them a contract pays for (BandSize.PAY_SHARE).
func paid_count() -> int:
	return army.size() if numbered else BandSize.paid_count(army.size(), tier, Game.strength_in_numbers(), share, own)


## After a fight they are whoever is left.
func left_with(who: Array) -> void:
	army = who
	numbered = true


## Its speed on the map: "tiles" a day, less for the largest bands.
func pace(tiles: float) -> float:
	return tiles * (1.0 if numbered else BandSize.pace(size, own))


func faction_name() -> String:
	return GameData.faction_name(faction)


func strength_name() -> String:
	return Loc.t(TIER_NAMES[tier])


## E.g. "3 Raiders, 1 Raider Archer" (exact: not shown to the player before a fight, see rough_army).
func army_summary() -> String:
	return summarize(fielded())


## What the player is told about the warband: "Few (Raiders, Raider Archers), fewer than the company", no numbers.
func rough_army() -> String:
	return "%s, %s" % [rough_summary(fielded()), BandSize.against_text(headcount(), Game.strength_in_numbers())]


## A rough word for how many there are (GameData.size_word) and the kinds of fighters among them,
## without counting them: "Some (Orc Warriors, Orc Archers)".
static func rough_summary(classes: Array) -> String:
	var kinds: Array = []
	for kit_id in classes:
		var plural := GameData.kit_plural(kit_id)
		if not kinds.has(plural):
			kinds.append(plural)
	return "%s (%s)" % [GameData.size_word(classes.size()), ", ".join(kinds)]


static func summarize(classes: Array) -> String:
	var counts := {}
	var order: Array = []
	for kit_id in classes:
		if not counts.has(kit_id):
			counts[kit_id] = 0
			order.append(kit_id)
		counts[kit_id] += 1
	var parts: Array = []
	for kit_id in order:
		var info: Dictionary = GameData.KITS[kit_id]
		var n: int = counts[kit_id]
		parts.append("%d %s" % [n, GameData.kit_title(kit_id) if n == 1 else GameData.kit_plural(kit_id)])
	return ", ".join(parts)


## "detect": how much farther than usual thieves (ContractTypes.THIEVES) notice the company: more while it
## carries a valuable cargo (Game.detect_factor). "now": the day (Game.time_days), for a raid's march.
func update(dd: float, world: WorldState, player_pos: Vector2, can_detect: bool, rng: RandomNumberGenerator, detect := 1.0, now := 0.0) -> void:
	if _robbing(dd, world, now) or _at_work(dd, world, now):  # step 32b: busy with a cart (or an attachment, 32c), it sees nothing else
		return
	var dist := pos.distance_to(player_pos) / WorldState.TILE
	var keen := detect if ContractTypes.THIEVES.has(faction) else 1.0

	if mode == Mode.CHASE:
		if not can_detect or dist > GIVE_UP_RANGE * keen:
			mode = Mode.IDLE
			idle_left = 0.3
			path = []
			if is_raiding():
				mode = Mode.RAID
		else:
			repath_left -= dd
			if repath_left <= 0.0 or path.is_empty():
				_path_to_player(world, player_pos)
	elif can_detect and dist <= DETECT_RANGE * keen:
		mode = Mode.CHASE
		_path_to_player(world, player_pos)

	if is_raiding() and mode != Mode.CHASE:
		_march(dd, world, now)
		return
	if _go_to_place(dd, world, now) or _hunt(dd, world, now):  # steps 32c and 32b
		return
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
		var speed := pace(CHASE_SPEED if mode == Mode.CHASE else WANDER_SPEED)
		pos = world.travel(pos, path, speed * dd)


## Step 32b: with a cart in its hands it stays there until it is done (Trade.finish_attack). True while it is.
func _robbing(dd: float, world: WorldState, now: float) -> bool:
	if prey < 0 or prey >= world.carts.size() or world.carts[prey].attacker != id:
		return false
	var cart: TradeCart = world.carts[prey]
	cart.attack_left -= dd
	if cart.attack_left > 0.0:
		return true
	Trade.finish_attack(world, cart, self, now)
	leave_carts(now)
	return true


## Step 32b: a band of robbers that sees a cart goes after it. True while it does.
func _hunt(dd: float, world: WorldState, now: float) -> bool:
	if mode == Mode.CHASE or not Trade.ROBBERS.has(faction) or now < sated_until:
		prey = -1
		return false
	var cart: TradeCart = Trade.prey_for(world, pos)
	if cart == null:
		if prey >= 0:  # it got away
			prey = -1
			path = []
			mode = Mode.IDLE
			idle_left = 0.2
		return false
	if cart.id != prey:
		prey = cart.id
		repath_left = 0.0
	if pos.distance_to(cart.pos) <= Trade.CART_REACHED * WorldState.TILE:
		path = []
		mode = Mode.IDLE
		Trade.attack(world, cart, self)
		return true
	repath_left -= dd
	if repath_left <= 0.0 or path.is_empty():
		path = world.find_path(pos, world.world_to_cell(cart.pos))
		path.append(cart.pos)
		repath_left = 0.04
	mode = Mode.WANDER
	pos = world.travel(pos, path, pace(CHASE_SPEED) * dd)
	return true


## Step 32c: nothing on its hands: not marching on a settlement, chasing, robbing, bound for an attachment nor resting from
## its last deed.
func is_free(now: float) -> bool:
	return not is_raiding() and mode != Mode.CHASE and prey < 0 and place_town < 0 and now >= sated_until


## Step 32c: upon an attachment it stays until its time is up (Trade.finish_at_place). True while it does.
func _at_work(dd: float, world: WorldState, now: float) -> bool:
	if not at_place:
		return false
	place_left -= dd
	if place_left > 0.0:
		return true
	Trade.finish_at_place(world, self, floori(now))
	leave_place(now)
	return true


## Step 32c: on its way to the attachment. True while it goes.
func _go_to_place(dd: float, world: WorldState, now: float) -> bool:
	if place_town < 0 or mode == Mode.CHASE:
		return false
	var place := Trade.place_of(world, self)
	if place.is_empty() or Trade.place_state(world, place, floori(now)) == "burnt":
		leave_place(now)
		return false
	var goal := world.cell_center(place["cell"])
	if path.is_empty() or path[-1] != goal:
		path = world.find_path(pos, place["cell"])
		path.append(goal)
	mode = Mode.WANDER
	pos = world.travel(pos, path, pace(WANDER_SPEED) * dd)
	if pos.distance_to(goal) < 2.0:
		path = []
		mode = Mode.IDLE
		Trade.begin_at_place(world, self, floori(now))
	return true


## Step 32c: done with the attachment, and at rest for a while.
func leave_place(now: float) -> void:
	place_town = -1
	place_index = -1
	place_deed = ""
	place_left = 0.0
	at_place = false
	leave_carts(now)


## Step 32b: done with the carts for a while.
func leave_carts(now: float) -> void:
	prey = -1
	sated_until = snappedf(now + Trade.SATED_DAYS, 0.01)
	mode = Mode.IDLE
	idle_left = 0.2
	path = []


func is_raiding() -> bool:
	return raid_cell.x >= 0


## A raid marches on its settlement at the pace that brings it there on raid_day (never faster than a
## chase, never slower than a crawl); a raid that is late hurries.
func _march(dd: float, world: WorldState, now: float) -> void:
	if mode != Mode.RAID or path.is_empty():
		mode = Mode.RAID
		path = world.find_path(pos, raid_cell)
		path.append(world.cell_center(raid_cell))
	var left := 0.0
	var prev := pos
	for p in path:
		left += prev.distance_to(p) / WorldState.TILE
		prev = p
	var speed := clampf(left / maxf(0.25, raid_day - now), 2.0, CHASE_SPEED)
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
		"size": size,  # step 44a (save version 67)
		"share": share,
		"own": own,
		"numbered": numbered,
		"leader": leader.to_dict(),
		"pos": SaveSystem.vec_to_array(pos),
		"home": SaveSystem.cell_to_array(home),
		"path": SaveSystem.points_to_array(path),
		"mode": mode,
		"idle_left": snappedf(idle_left, 0.0001),  # step 26: a long float came back from JSON a digit off
		"repath_left": repath_left,
		"raid_cell": SaveSystem.cell_to_array(raid_cell),
		"raid_day": raid_day,
		"prey": prey,
		"sated_until": sated_until,
		"wary_until": wary_until,  # step 36e (save version 65)
		"booty": booty.duplicate(),
		"place_town": place_town,
		"place_index": place_index,
		"place_deed": place_deed,
		"place_left": place_left,
		"at_place": at_place,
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
	for kit_id in d.get("army", []):
		if GameData.KITS.has(str(kit_id)):
			p.army.append(str(kit_id))
	var its_size := BandSize.clean(d)  # step 44a (version 67): an older save's band has the fighters it had
	p.set_size(its_size)
	p.numbered = its_size["numbered"]
	var leader_data = d.get("leader")
	if leader_data is Dictionary:
		p.leader = Combatant.from_dict(leader_data)
	if p.leader == null or p.army.is_empty():
		return null
	p.pos = SaveSystem.array_to_vec(d.get("pos"))
	p.home = SaveSystem.array_to_cell(d.get("home"))
	p.path = SaveSystem.array_to_points(d.get("path"))
	p.mode = clampi(int(d.get("mode", Mode.IDLE)), Mode.IDLE, Mode.RAID)
	p.idle_left = float(d.get("idle_left", 0.0))
	p.repath_left = float(d.get("repath_left", 0.0))
	if d.has("raid_cell"):  # saves before version 17 had no raids
		p.raid_cell = SaveSystem.array_to_cell(d["raid_cell"])
		p.raid_day = float(d.get("raid_day", 0.0))
	p.prey = int(d.get("prey", -1))  # step 32b (version 59)
	p.sated_until = float(d.get("sated_until", 0.0))
	p.wary_until = float(d.get("wary_until", 0.0))
	p.place_town = int(d.get("place_town", -1))  # step 32c (version 60)
	p.place_index = int(d.get("place_index", -1))
	p.place_deed = str(d.get("place_deed", ""))
	p.place_left = float(d.get("place_left", 0.0))
	p.at_place = bool(d.get("at_place", false))
	if d.get("booty") is Dictionary:
		for ware in d["booty"]:
			if Trade.WARES.has(str(ware)):
				p.booty[str(ware)] = float(d["booty"][ware])
	return p
