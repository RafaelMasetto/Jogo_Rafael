class_name Town
extends RefCounted
## Uma cidade do mapa-mundo: recrutas na taverna e um contrato no quadro de avisos.

var display_name := ""
var cell := Vector2i.ZERO
## Raça mais comum na cidade além dos humanos (id de GameData.RACES; ver WorldState.assign_town_races()).
var favored_race := ""
var recruits: Array = []
var recruits_day := -100
## {party_id, party_name, reward, text} ou vazio.
var contract_offer: Dictionary = {}
## Itens à venda no mercado (ids de GameData.WEAPONS / ARMORS).
var market: Array = []
var market_day := -100


## Renova os mercenários disponíveis na taverna.
func refresh_recruits(rng: RandomNumberGenerator, day: int) -> void:
	recruits.clear()
	for i in rng.randi_range(2, 4):
		var class_id: String = GameData.PLAYER_CLASSES[rng.randi() % GameData.PLAYER_CLASSES.size()]
		recruits.append(Combatant.create(class_id, rng, false, roll_race(rng)))
	recruits_day = day


## Chance relativa de cada raça aparecer na taverna (a do povo da cidade vale mais).
func race_weights() -> Dictionary:
	var weights := {}
	for id in GameData.RACES:
		var w := int(GameData.RACES[id]["frequency"])
		if id == favored_race:
			w *= GameData.FAVORED_RACE_MULT
		weights[id] = w
	return weights


## Sorteia a raça de um recruta.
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
	return "humano"


## "Humanos e anões" (ou só "Humanos" se a cidade não tiver povo definido).
func people_text() -> String:
	if favored_race == "" or favored_race == "humano":
		return "Humanos"
	return "Humanos e %s" % str(GameData.race(favored_race)["plural"]).to_lower()


## Renova o estoque do mercado. Itens caros aparecem menos.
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


# ------------------------------------------------------------------ salvar e carregar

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
	t.display_name = str(d.get("name", "Cidade"))
	t.cell = SaveSystem.array_to_cell(d.get("cell"))
	# Saves sem povo (versão 4 ou anterior): WorldState.from_dict() escolhe pelo terreno.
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
	t.market_day = int(d.get("market_day", -100))  # saves antigos: o mercado abre na próxima visita
	return t
