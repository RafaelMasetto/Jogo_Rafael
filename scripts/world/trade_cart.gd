class_name TradeCart
extends RefCounted
## Step 32b (docs/trade.md): a merchant's cart. It belongs to a town or a city, waits there until a trip is worth making
## (Trade.send_out), goes to another settlement with what that one lacks, and comes home with what its own lacks. While it
## is on the road it stands on the map (WorldMap), where warbands hunt it (EnemyParty) and the company can save it.

## Index in WorldState.carts.
var id := 0
## The settlement it belongs to and the one it goes to (Town.id; -1: it is at home).
var home := 0
var dest := -1
## On its way back (or, robbed, running for home).
var turned := false
## What it carries, {ware: how much} (Trade.WARES).
var load: Dictionary = {}
var pos := Vector2.ZERO
var path: Array = []
## It does not set out before this day (the season's rest between trips, a cart lost and built again).
var rest_until := 0
var merchant := ""
## How many merchants it has buried: a new one takes the reins.
var buried := 0
## The warband on it (EnemyParty.id, or -1) and how long until that is over, in days.
var attacker := -1
var attack_left := 0.0
## The caravan contract whose company walks with it (its "id", or -1): off the map, the merchant is with the company.
var contract := -1


func on_road() -> bool:
	return dest >= 0 and contract < 0


## Can a warband fall on it? Not at home, nor under the company's guard, nor within the walls, nor with one on it already.
func can_be_hunted(world: WorldState) -> bool:
	if not on_road() or attacker >= 0 or load.is_empty():
		return false
	for town_id in [home, dest]:
		if pos.distance_to(world.cell_center(world.towns[town_id].cell)) < Trade.SAFE_NEAR * WorldState.TILE:
			return false
	return true


## Where it is going now.
func heading() -> int:
	return home if turned else dest


## Its people, always the same ones: the merchant, and the guards for the size of the settlement it belongs to. They fight
## beside a company that comes to help.
func people(world: WorldState) -> Array:
	var town: Town = world.towns[home]
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([town.cell.x, town.cell.y, id, buried, "cart"])
	var out: Array = [Combatant.create("merchant", dice, false, town.roll_race(dice))]
	for i in guards(world):
		out.append(Combatant.create("caravan_guard", dice, false, town.roll_race(dice)))
	return out


## Its merchant fell: another takes over.
func bury_merchant(world: WorldState) -> void:
	buried += 1
	merchant = people(world)[0].display_name


func guards(world: WorldState) -> int:
	return int(Trade.CART_GUARDS.get(world.towns[home].kind, 2))


func to_dict() -> Dictionary:
	return {
		"home": home, "dest": dest, "turned": turned, "load": load.duplicate(),
		"pos": SaveSystem.vec_to_array(pos), "path": SaveSystem.points_to_array(path), "rest_until": rest_until,
		"merchant": merchant, "buried": buried, "attacker": attacker, "attack_left": attack_left, "contract": contract,
	}


## A cart read back from a save, or null when it makes no sense in a world of this many settlements. Saves of version 58
## (step 32a, the carts out of sight) have no place for it: it starts at home.
static func from_dict(d, towns: int) -> TradeCart:
	if not d is Dictionary or int(d.get("home", -1)) < 0 or int(d["home"]) >= towns or int(d.get("dest", -1)) >= towns:
		return null
	var c := TradeCart.new()
	c.home = int(d["home"])
	if not d.has("pos"):
		return c
	c.dest = int(d.get("dest", -1))
	c.turned = bool(d.get("turned", false))
	if d.get("load") is Dictionary:
		for ware in d["load"]:
			if Trade.WARES.has(str(ware)):
				c.load[str(ware)] = float(d["load"][ware])
	c.pos = SaveSystem.array_to_vec(d["pos"])
	c.path = SaveSystem.array_to_points(d.get("path"))
	c.rest_until = int(d.get("rest_until", 0))
	c.merchant = str(d.get("merchant", ""))
	c.buried = int(d.get("buried", 0))
	c.attacker = int(d.get("attacker", -1))
	c.attack_left = float(d.get("attack_left", 0.0))
	c.contract = int(d.get("contract", -1))
	return c
