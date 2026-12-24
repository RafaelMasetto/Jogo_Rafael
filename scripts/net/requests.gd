class_name Requests
extends RefCounted
## Step 40f (docs/coop.md): what the players do in the windows of the campaign that a friend may do too, each with a name and plain values:
## the gear and the levels of a fighter, trade and mending. The windows ask for it here (ask). On the captain's PC, and for whoever plays
## alone, it is carried out at once, as ever; from a friend's it goes to the captain's (CampaignLink), which looks at it again and does it if
## it still can: the last loaf goes to whoever asked first. What it changes comes back as any change of the campaign does.
##
## Whatever else changes the campaign (the road, hiring, contracts, the inn, the surgeon, who keeps watch) is the captain's.

## Of one's own fighters. "who" and "name": the fighter's place in the company, and their name to be sure of it.
const GEAR := ["equip", "unequip", "wear_to_bag", "stash_to_bag", "bag_to_stash", "bag_swap", "level_up", "learn", "lead_pet", "rest_pet"]
## Anybody's, in the settlement the company is in ("town").
const TRADE := ["buy_item", "sell_item", "buy_supply", "sell_supply", "buy_beast", "sell_beast", "buy_kit", "buy_good", "sell_good", "fill_order", "mend", "buy_pet", "sell_pet", "mend_pets", "dress_pet", "sell_wild"]


## Whether a player may do this; "m": the fighter it is about. "" is anything that is the captain's.
static func may(player: int, kind: String, m: Combatant = null) -> bool:
	if GEAR.has(kind):
		return m != null and m.player == player
	return TRADE.has(kind) or player == 0


## Why it cannot be done at this PC, in the player's words ("" = it can). The captain keeps out of the fighters of a friend who is there.
static func not_here(kind: String, m: Combatant = null) -> String:
	if Game.borrowed:
		if may(Game.net.seat, kind, m):
			return ""
		return Loc.t("%s plays this fighter, and decides their gear and levels.") % Players.name_of(m.player) if GEAR.has(kind) and m != null \
			else Loc.t("The captain decides this: you see it as it is.")
	if GEAR.has(kind) and m != null and m.player != 0 and Game.net.is_host() and Game.net.seats_taken().has(m.player):
		return Loc.t("%s plays this fighter, and decides their gear and levels.") % Players.name_of(m.player) + " " + Loc.t("Hand them over to yourself to change it.")
	return ""


## Asks for it. True if it has been done here and now; from a friend's PC it is only asked, and shows when it has been done.
static func ask(kind: String, values: Dictionary) -> bool:
	if Game.borrowed:
		Game.net.campaign.request(kind, values)
		return false
	return carry_out(kind, values)


## A friend's request, on the captain's PC: whose it is and where the company stands are looked at first. False: it cannot be done, or not any more.
static func carry_out_for(player: int, kind: String, values: Dictionary) -> bool:
	if Game.world == null or Game.borrowed or Game.game_over or not Game.pending_battle.is_empty():
		return false
	if GEAR.has(kind):
		return may(player, kind, _fighter(values)) and carry_out(kind, values)
	if TRADE.has(kind):
		var town := _town(values)
		return town != null and Game.world.player_pos.distance_to(Game.world.cell_center(town.cell)) < 4.0 and carry_out(kind, values)
	return false


static func carry_out(kind: String, v: Dictionary) -> bool:
	var m := _fighter(v) if GEAR.has(kind) else null
	var town := _town(v) if TRADE.has(kind) else null
	if m == null and town == null:
		return false
	var id := str(v.get("id", ""))
	match kind:
		"equip":
			var slot := str(v.get("slot", ""))
			return slot in ["", "left_hand"] and Game.equip_from_stash(m, _place(Game.stash, v), slot)
		"unequip":
			return m.gear_slots().has(id) and id != "right_hand" and Game.unequip_to_stash(m, id)
		"wear_to_bag":
			return m.gear_slots().has(id) and id != "right_hand" and Game.wear_to_bag(m, id)
		"stash_to_bag":
			return Game.stash_to_bag(m, _place(Game.stash, v))
		"bag_to_stash":
			return Game.bag_to_stash(m, _place(m.bag_ids(), v))
		"bag_swap":
			var at := _place(m.bag_ids(), v)
			return at >= 0 and m.bag_swap_block_reason(at) == "" and Game.bag_swap(m, at)
		"level_up":
			return v.get("fields") is Array and Game.level_up(m, v["fields"].map(func(f): return str(f)))
		"learn":
			var who: Combatant = m.second_pet if v.get("second", false) == true else m.pet if v.get("pet", false) == true else m  # step 43c: the animal they lead
			return who != null and Game.learn_skill(who, id)
		"lead_pet":  # step 43a
			return Game.lead_pet(m, _place(Game.pets.map(func(p): return p.display_name), v), v.get("second", false) == true)
		"rest_pet":
			return Game.rest_pet(m, v.get("second", false) == true)
		"sell_wild":  # step 43d: the caged one, or one of the young
			return Taming.sell(town, id)
		"buy_item":
			var shop := str(v.get("shop", ""))  # step 42b
			return (shop == "" or Facilities.has(town, shop)) and Game.buy_item(town, _place(town.wares_of(shop), v), shop)
		"sell_item":
			return Game.sell_item(town, _place(Game.stash, v), str(v.get("shop", "")))
		"buy_supply":
			return Supplies.is_kind(id) and Game.buy_supply(town, id)
		"sell_supply":
			return Game.sell_supply(town, _place(Game.supplies.map(func(e): return str(e["kind"])), v))
		"buy_beast":
			return Supplies.BEASTS.has(id) and Game.buy_beast(town, id)
		"sell_beast":
			return Supplies.BEASTS.has(id) and Game.sell_beast(town, id)
		"buy_kit":
			return Game.buy_kit(town, id)
		"buy_good":
			return Game.buy_good(town, id, str(v.get("shop", "")))
		"fill_order":  # step 42d
			return Trophies.fill(town, _place(town.orders.map(func(o): return str(o["id"])), v))
		"sell_good":
			return Goods.is_known(id) and Game.sell_good(town, id, str(v.get("shop", "")))
		"mend":
			return Game.mend_at_smith(town)
		"buy_pet":  # step 43a
			return Game.buy_pet(town, _place(town.kennel.map(func(p): return p.display_name), v))
		"sell_pet":
			return Game.sell_pet(town, _place(Game.pets.map(func(p): return p.display_name), v))
		"mend_pets":
			return Game.mend_pets(town)
		"dress_pet":  # step 43b
			var whose := Game.all_pets().filter(func(p): return p.display_name == id)
			return not whose.is_empty() and Pets.GEAR.has(str(v.get("gear", ""))) and Game.dress_pet(town, whose[0], str(v["gear"]))
	return false


## The fighter a request names: where it says, or wherever they stand in the company by now (null: gone).
static func _fighter(v: Dictionary) -> Combatant:
	var at := int(Net._number(v.get("who", -1)))
	var name := str(v.get("name", ""))
	if at >= 0 and at < Game.company.size() and Game.company[at].display_name == name:
		return Game.company[at]
	for m in Game.company:
		if m.display_name == name:
			return m
	return null


static func _town(v: Dictionary) -> Town:
	var at := int(Net._number(v.get("town", -1)))
	return Game.world.towns[at] if Game.world != null and at >= 0 and at < Game.world.towns.size() else null


## Where the thing asked for ("id") is in a list: at its place ("i"), or wherever it has moved to since (-1: somebody was quicker).
static func _place(list: Array, v: Dictionary) -> int:
	var at := int(Net._number(v.get("i", -1)))
	return at if at >= 0 and at < list.size() and str(list[at]) == str(v.get("id", "")) else list.find(str(v.get("id", "")))
