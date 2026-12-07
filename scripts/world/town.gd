class_name Town
extends RefCounted
## A town on the world map: recruits in the tavern and a contract on the notice board.

var display_name := ""
var cell := Vector2i.ZERO
## Most common race in the town besides humans (id from GameData.RACES; see WorldState.assign_town_races()).
var favored_race := ""
var recruits: Array = []
var recruits_day := -100
## {party_id, party_name, reward, text} or empty.
var contract_offer: Dictionary = {}
## Items for sale in the market (ids from GameData.WEAPONS / ARMORS).
var market: Array = []
var market_day := -100


## Refreshes the mercenaries available in the tavern.
func refresh_recruits(rng: RandomNumberGenerator, day: int) -> void:
	recruits.clear()
	for i in rng.randi_range(2, 4):
		var class_id: String = GameData.PLAYER_CLASSES[rng.randi() % GameData.PLAYER_CLASSES.size()]
		recruits.append(Combatant.create(class_id, rng, false, roll_race(rng)))
	recruits_day = day


## Relative chance of each race showing up in the tavern (the town's people weigh more).
func race_weights() -> Dictionary:
	var weights := {}
	for id in GameData.RACES:
		var w := int(GameData.RACES[id]["frequency"])
		if id == favored_race:
			w *= GameData.FAVORED_RACE_MULT
		weights[id] = w
	return weights


## Rolls a recruit's race.
func roll_race(rng: RandomNumberGenerator) -> String:
	var weights := race_weights()
	var total := 0
	for id in weights:
		total += int(weights[id])
	var roll := rng.randi_range(1, total)
	for id in weights:
		roll -= int(weights[id])
		if roll <= 0:
			return id
	return "human"


## "Humans and dwarves" (or just "Humans" if the town has no people set).
func people_text() -> String:
	if favored_race == "" or favored_race == "human":
		return "Humans"
	return "Humans and %s" % str(GameData.race(favored_race)["plural"]).to_lower()


## Refreshes the market stock. Expensive items show up less often.
func refresh_market(rng: RandomNumberGenerator, day: int) -> void:
	var catalog: Array = GameData.WEAPONS.keys() + GameData.ARMORS.keys()
	var weights: Array = []
	var total := 0
	for id in catalog:
		var price := int(GameData.item(id)["price"])
		var w := 4 if price <= 120 else (2 if price <= 300 else 1)
		weights.append(w)
		total += w
	market.clear()
	for i in rng.randi_range(4, 6):
		var roll := rng.randi_range(1, total)
		for j in catalog.size():
			roll -= int(weights[j])
			if roll <= 0:
				market.append(catalog[j])
				break
	market_day = day


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	var people: Array = []
	for r in recruits:
		people.append(r.to_dict())
	return {
		"name": display_name,
		"cell": SaveSystem.cell_to_array(cell),
		"favored_race": favored_race,
		"recruits": people,
		"recruits_day": recruits_day,
		"contract_offer": contract_offer.duplicate(),
		"market": market.duplicate(),
		"market_day": market_day,
	}


static func from_dict(d: Dictionary) -> Town:
	var t := Town.new()
	t.display_name = str(d.get("name", "Town"))
	t.cell = SaveSystem.array_to_cell(d.get("cell"))
	# Saves without people (version 4 or earlier): WorldState.from_dict() picks them from the terrain.
	t.favored_race = str(d.get("favored_race", ""))
	if not GameData.RACES.has(t.favored_race):
		t.favored_race = ""
	for r in d.get("recruits", []):
		if r is Dictionary:
			var recruit := Combatant.from_dict(r)
			if recruit != null:
				t.recruits.append(recruit)
	t.recruits_day = int(d.get("recruits_day", -100))
	t.contract_offer = SaveSystem.clean_offer(d.get("contract_offer"))
	for item_id in d.get("market", []):
		if GameData.item_slot(str(item_id)) != "":
			t.market.append(str(item_id))
	t.market_day = int(d.get("market_day", -100))  # old saves: the market opens on the next visit
	return t
