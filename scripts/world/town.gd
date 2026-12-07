class_name Town
extends RefCounted
## Uma cidade do mapa-mundo: recrutas na taverna e um contrato no quadro de avisos.

var display_name := ""
var cell := Vector2i.ZERO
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
		recruits.append(Combatant.create(class_id, rng, false))
	recruits_day = day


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
