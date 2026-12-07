class_name Combatant
extends RefCounted
## Ficha de um combatente (mercenário da companhia ou inimigo):
## atributos, equipamento, experiência e salário.
##
## Fica separada da cena de batalha de propósito: a mesma ficha é usada no
## mapa-mundo, no recrutamento, na tela da companhia e na batalha.

var display_name := ""
var class_id := ""
## Raça (id de GameData.RACES): mexe nos atributos, no preço, no visual e dá um traço.
var race_id := "humano"
var max_hp := 1
var hp := 1
var melee_skill := 0
var ranged_skill := 0
var melee_defense := 0
var ranged_defense := 0
## Iniciativa "pelada", sem o peso do equipamento (ver current_initiative()).
var initiative := 0
## Determinação: resistência ao medo nos testes de moral da batalha.
var resolve := 0
var max_ap := GameData.MAX_AP
var hair_color := Color("5a3a22")

## Equipamento (ids de GameData.WEAPONS / GameData.ARMORS). "" = nada.
var weapon_id := ""
var body_id := ""
var head_id := ""
## Escudo: só com arma de uma mão (ver can_equip()).
var shield_id := ""

var level := 1
var xp := 0
## Níveis ganhos que o jogador ainda não distribuiu (ver apply_level_up()).
var level_ups := 0
## Talentos aprendidos (ids de GameData.TALENTS) e pontos ainda por gastar (1 por nível).
var talents: Array = []
var talent_points := 0
## Aumento sorteado para cada atributo na próxima subida de nível.
## Fica salvo: recarregar o jogo não muda o sorteio.
var level_rolls := {}

## Preço para contratar e salário diário (só para quem pode ser recrutado).
var hire_price := 0
var wage := 0
## Acumula a cura "quebrada" entre um ponto de vida e outro durante a viagem.
var heal_buffer := 0.0
## Ferimentos ainda não curados: [{"id", "stat", "amount", "days_left"}].
## O "amount" já está descontado do atributo; ao sarar, ele é devolvido.
var injuries: Array = []


## Cria um combatente da classe (e raça) indicada, com pequenas variações nos atributos.
static func create(new_class_id: String, rng: RandomNumberGenerator, is_enemy: bool, new_race_id := "humano") -> Combatant:
	var c: Dictionary = GameData.CLASSES[new_class_id]
	var m := Combatant.new()
	m.class_id = new_class_id
	m.race_id = new_race_id if GameData.RACES.has(new_race_id) else "humano"
	var r := GameData.race(m.race_id)
	m.weapon_id = c["weapon"]
	m.body_id = c.get("body", "")
	m.head_id = c.get("head", "")
	m.shield_id = c.get("shield", "")
	if c.has("shield_chance") and rng.randf() < float(c["shield_chance"]):
		m.shield_id = "escudo"
	if GameData.is_two_handed(m.weapon_id):
		m.shield_id = ""
	# Alados trocam a armadura pesada da classe por couro, para poder voar.
	if m.has_trait("voo") and int(GameData.item(m.body_id).get("weight", 0)) > GameData.FLIGHT_MAX_ARMOR_WEIGHT:
		m.body_id = "couro"
	for t in c.get("talents", []):
		if GameData.TALENTS.has(t):
			m.talents.append(t)
	# Atributos da classe mais os da raça (antes da variação de cada um).
	var base := {
		"max_hp": int(c["hp"]), "melee_skill": int(c["melee"]), "ranged_skill": int(c["ranged"]),
		"melee_defense": int(c["defense"]), "ranged_defense": int(c["ranged_defense"]),
		"initiative": int(c["initiative"]), "resolve": int(c.get("resolve", 40)),
	}
	var mods: Dictionary = r.get("mods", {})
	for stat in mods:
		if base.has(stat):
			base[stat] = int(base[stat]) + int(mods[stat])
	m.max_hp = _vary(base["max_hp"], rng)
	m.hp = m.max_hp
	m.melee_skill = _vary(base["melee_skill"], rng)
	m.ranged_skill = _vary(base["ranged_skill"], rng)
	m.melee_defense = _vary(base["melee_defense"], rng)
	m.ranged_defense = _vary(base["ranged_defense"], rng)
	m.initiative = _vary(base["initiative"], rng)
	m.resolve = _vary(base["resolve"], rng)
	var hair_hex: String = _pick(r.get("hair", GameData.HAIR_COLORS), rng)
	m.hair_color = Color(hair_hex)
	if is_enemy and m.race_id == "humano":
		m.display_name = _pick(GameData.ENEMY_NAMES, rng)
	else:
		m.display_name = "%s %s" % [_pick(r.get("first_names", GameData.FIRST_NAMES), rng),
			_pick(r.get("epithets", GameData.EPITHETS), rng)]
	if c.has("price"):
		# Quem nasceu com atributos melhores cobra mais caro; raças raras custam mais.
		var base_total: int = base["max_hp"] + base["melee_skill"] + base["ranged_skill"] + base["melee_defense"] + base["ranged_defense"]
		var total := m.max_hp + m.melee_skill + m.ranged_skill + m.melee_defense + m.ranged_defense
		m.hire_price = maxi(40, base_price(new_class_id, m.race_id) + (total - base_total) * 4)
		m.wage = maxi(4, int(round(m.hire_price / 10.0)))
	return m


## Preço de tabela de um recruta desta classe e raça (antes do ajuste pelos atributos sorteados).
static func base_price(for_class: String, for_race: String) -> int:
	var price := int(GameData.CLASSES[for_class].get("price", 0))
	return int(round(price * float(GameData.race(for_race).get("price_mult", 1.0))))


## Variação de ±10% para que cada recruta seja um pouco diferente.
static func _vary(value: int, rng: RandomNumberGenerator) -> int:
	return int(round(value * rng.randf_range(0.9, 1.1)))


static func _pick(list: Array, rng: RandomNumberGenerator) -> String:
	return list[rng.randi() % list.size()]


func weapon() -> Dictionary:
	return GameData.WEAPONS[weapon_id]


func class_title() -> String:
	return GameData.CLASSES[class_id]["title"]


## Ofício e raça: "Espadachim anão", "Arqueiro elfo" (humanos: só o ofício).
func full_title() -> String:
	var adjective: String = GameData.race(race_id).get("adjective", "")
	if adjective == "":
		return class_title()
	return "%s %s" % [class_title(), adjective]


func race_name() -> String:
	return GameData.race(race_id)["name"]


## Tem o traço da raça (ex.: "voo", "galope")?
func has_trait(id: String) -> bool:
	return GameData.race(race_id).get("trait", "") == id


## Alados voam se a armadura de corpo for leve (gibão, couro ou nenhuma).
func can_fly() -> bool:
	return has_trait("voo") and int(GameData.item(body_id).get("weight", 0)) <= GameData.FLIGHT_MAX_ARMOR_WEIGHT


func is_alive() -> bool:
	return hp > 0


# ------------------------------------------------------------------ equipamento

## Armadura total (corpo + elmo + couro grosso dos anões): descontada de cada golpe recebido.
func total_armor() -> int:
	var natural := GameData.THICK_SKIN_ARMOR if has_trait("couro_grosso") else 0
	return int(GameData.item(body_id).get("armor", 0)) + int(GameData.item(head_id).get("armor", 0)) + natural


## Peso da armadura, do elmo e do escudo (a arma não pesa na iniciativa).
func gear_weight() -> int:
	var total := 0
	for id in [body_id, head_id, shield_id]:
		total += int(GameData.item(id).get("weight", 0))
	return total


## Peso que de fato sai da iniciativa (Costas largas corta pela metade).
func weight_penalty() -> int:
	if has_talent("costas_largas"):
		return int(gear_weight() / 2.0)
	return gear_weight()


## Iniciativa usada na batalha: a base menos o peso do equipamento.
func current_initiative() -> int:
	return initiative - weight_penalty()


func has_shield() -> bool:
	return shield_id != ""


## Quanto o escudo soma à defesa (corpo a corpo ou à distância). Escudeiro: +50%.
func shield_defense(ranged: bool) -> int:
	if not has_shield():
		return 0
	var value := int(GameData.item(shield_id).get("ranged_defense" if ranged else "defense", 0))
	if has_talent("escudeiro"):
		value = int(round(value * 1.5))
	return value


## Defesa total contra um ataque: o atributo mais o escudo.
func defense(ranged: bool) -> int:
	return (ranged_defense if ranged else melee_defense) + shield_defense(ranged)


func is_two_handed() -> bool:
	return GameData.is_two_handed(weapon_id)


## PA de um ataque com a arma atual (Força bruta: duas mãos de corpo a corpo custam 1 a menos).
func attack_ap() -> int:
	var w := weapon()
	var ap := int(w["ap"])
	if has_talent("forca_bruta") and is_two_handed() and not w["ranged"]:
		ap -= 1
	return ap


## Alcance máximo da arma atual (Olho de águia: arcos alcançam 1 casa a mais).
func max_range() -> int:
	var w := weapon()
	var r := int(w["max_range"])
	if w["ranged"] and has_talent("olho_de_aguia"):
		r += 1
	return r


func gear(slot: String) -> String:
	match slot:
		"weapon":
			return weapon_id
		"body":
			return body_id
		"head":
			return head_id
		"shield":
			return shield_id
	return ""


## Pode usar o item agora? Escudo só com arma de uma mão.
## (Arma de duas mãos pode ser empunhada: o escudo sai junto, ver equip().)
func can_equip(item_id: String) -> bool:
	var slot := GameData.item_slot(item_id)
	if slot == "":
		return false
	if slot == "shield" and is_two_handed():
		return false
	return true


## Por que não dá para usar o item ("" se dá).
func equip_block_reason(item_id: String) -> String:
	if GameData.item_slot(item_id) == "shield" and is_two_handed():
		return "%s usa arma de duas mãos: não sobra mão para o escudo." % display_name
	return ""


## Veste/empunha um item e devolve o que estava naquele lugar ("" se nada).
## Empunhar arma de duas mãos tira o escudo: use shield_id antes para guardá-lo.
func equip(item_id: String) -> String:
	if not can_equip(item_id):
		return ""
	var slot := GameData.item_slot(item_id)
	var old := gear(slot)
	_set_gear(slot, item_id)
	if slot == "weapon" and is_two_handed():
		shield_id = ""
	return old


## Tira a armadura, o elmo ou o escudo e devolve o item. A arma não pode ficar vazia.
func unequip(slot: String) -> String:
	if slot == "weapon":
		return ""
	var old := gear(slot)
	_set_gear(slot, "")
	return old


func _set_gear(slot: String, item_id: String) -> void:
	match slot:
		"weapon":
			weapon_id = item_id
		"body":
			body_id = item_id
		"head":
			head_id = item_id
		"shield":
			shield_id = item_id


## Bandos fortes às vezes aparecem com equipamento melhor (e deixam isso de saque).
func upgrade_gear(rng: RandomNumberGenerator, chance: float) -> void:
	for slot in GameData.GEAR_SLOTS:
		var current := gear(slot)
		if GameData.UPGRADES.has(current) and rng.randf() < chance:
			_set_gear(slot, GameData.UPGRADES[current])
	if is_two_handed():
		shield_id = ""


# ------------------------------------------------------------------ experiência e níveis

func max_level() -> int:
	return GameData.XP_FOR_LEVEL.size() - 1


## XP total necessária para o próximo nível (ou -1 no nível máximo).
func next_level_xp() -> int:
	if level >= max_level():
		return -1
	return GameData.XP_FOR_LEVEL[level + 1]


## XP que de fato entra para um ganho (Aprendiz ganha 20% a mais; humanos, Versáteis, mais 10%).
func xp_with_bonus(amount: int) -> int:
	amount = maxi(0, amount)
	var bonus := 0.0
	if has_talent("aprendiz"):
		bonus += GameData.APPRENTICE_BONUS
	if has_trait("versatil"):
		bonus += GameData.VERSATILE_BONUS
	if bonus > 0.0:
		return int(round(amount * (1.0 + bonus)))
	return amount


## Soma XP e sobe de nível quantas vezes der. Devolve quantos níveis subiu.
## Cada nível dá uma escolha de atributos e 1 ponto de talento.
func gain_xp(amount: int, rng: RandomNumberGenerator) -> int:
	xp += xp_with_bonus(amount)
	var gained := 0
	while level < max_level() and xp >= next_level_xp():
		level += 1
		level_ups += 1
		talent_points += 1
		wage += GameData.WAGE_PER_LEVEL
		gained += 1
	if level_ups > 0 and level_rolls.is_empty():
		_roll_level_up(rng)
	return gained


func _roll_level_up(rng: RandomNumberGenerator) -> void:
	level_rolls = {}
	for stat in GameData.LEVEL_UP_STATS:
		level_rolls[stat[0]] = rng.randi_range(stat[2], stat[3])


## Distribui uma subida de nível: aplica os aumentos sorteados nos atributos escolhidos.
## Precisa de exatamente GameData.LEVEL_UP_PICKS atributos diferentes.
func apply_level_up(fields: Array, rng: RandomNumberGenerator) -> bool:
	if level_ups <= 0 or fields.size() != GameData.LEVEL_UP_PICKS:
		return false
	var unique := {}
	for f in fields:
		if not level_rolls.has(f):
			return false
		unique[f] = true
	if unique.size() != fields.size():
		return false
	for f in fields:
		var bonus: int = level_rolls[f]
		set(f, int(get(f)) + bonus)
		if f == "max_hp":
			hp += bonus  # a vida nova já vem curada
	level_ups -= 1
	level_rolls = {}
	if level_ups > 0:
		_roll_level_up(rng)
	return true


# ------------------------------------------------------------------ talentos

func has_talent(id: String) -> bool:
	return talents.has(id)


## Nível mínimo para aprender o talento.
static func talent_level(id: String) -> int:
	return int(GameData.TALENTS.get(id, {}).get("level", 99))


## Pode aprender agora? Precisa de ponto, do nível e de ainda não ter.
func can_learn_talent(id: String) -> bool:
	return GameData.TALENTS.has(id) and talent_points > 0 and not has_talent(id) \
		and level >= talent_level(id)


## Talentos que ainda não tem (na ordem de GameData.TALENTS), aprendíveis ou não.
func missing_talents() -> Array:
	return GameData.TALENTS.keys().filter(func(id): return not has_talent(id))


func learn_talent(id: String) -> bool:
	if not can_learn_talent(id):
		return false
	talent_points -= 1
	talents.append(id)
	_apply_talent(id)
	return true


## Efeitos permanentes na ficha (os outros talentos agem nas regras da batalha).
func _apply_talent(id: String) -> void:
	match id:
		"robusto":
			max_hp += 10
			hp += 10
		"destemido":
			resolve += 10


func talent_names() -> String:
	return ", ".join(talents.map(func(id): return GameData.talent_name(id)))


# ------------------------------------------------------------------ ferimentos

## Sorteia um ferimento (de preferência um que ainda não tenha) e aplica a penalidade.
## Devolve o id do ferimento.
func add_random_injury(rng: RandomNumberGenerator) -> String:
	var options: Array = GameData.INJURIES.keys().filter(func(id): return not has_injury(id))
	if options.is_empty():
		options = GameData.INJURIES.keys()
	var id: String = options[rng.randi() % options.size()]
	var info: Dictionary = GameData.INJURIES[id]
	add_injury(id, info["stat"], int(info["amount"]), float(rng.randi_range(info["days"][0], info["days"][1])))
	return id


func add_injury(id: String, stat: String, amount: int, days: float) -> void:
	if not GameData.INJURY_STATS.has(stat):
		return
	_change_stat(stat, amount)
	injuries.append({"id": id, "stat": stat, "amount": amount, "days_left": days})


func has_injury(id: String) -> bool:
	for inj in injuries:
		if inj["id"] == id:
			return true
	return false


## Passa o tempo para os ferimentos. Devolve os nomes dos que sararam agora.
func tick_injuries(days: float) -> Array:
	var healed: Array = []
	for inj in injuries.duplicate():
		inj["days_left"] = float(inj["days_left"]) - days
		if inj["days_left"] <= 0.0:
			_change_stat(inj["stat"], -int(inj["amount"]))
			injuries.erase(inj)
			healed.append(injury_name(inj["id"]))
	return healed


## Ex.: "Braço ferido (−10 Ataque, 4 dias)"
func injury_text(inj: Dictionary) -> String:
	return "%s (%d %s, %d %s)" % [injury_name(inj["id"]), int(inj["amount"]),
		GameData.STAT_NAMES.get(inj["stat"], inj["stat"]), ceili(float(inj["days_left"])),
		"dia" if ceili(float(inj["days_left"])) == 1 else "dias"]


func injury_names() -> String:
	return ", ".join(injuries.map(func(inj): return injury_name(inj["id"])))


static func injury_name(id: String) -> String:
	return GameData.INJURIES.get(id, {}).get("name", "Ferimento")


func _change_stat(stat: String, amount: int) -> void:
	set(stat, int(get(stat)) + amount)
	if stat == "max_hp":
		max_hp = maxi(1, max_hp)
		hp = clampi(hp, 0, max_hp)


# ------------------------------------------------------------------ salvar e carregar

## Campos simples gravados no save. Para guardar um atributo novo, basta incluí-lo aqui
## (saves antigos sem o campo continuam carregando, com o valor padrão).
const SAVE_FIELDS := [
	"display_name", "class_id", "race_id", "weapon_id", "body_id", "head_id", "shield_id", "max_hp", "hp",
	"melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve", "max_ap",
	"level", "xp", "level_ups", "talent_points", "hire_price", "wage", "heal_buffer",
]


func to_dict() -> Dictionary:
	var d := {}
	for field in SAVE_FIELDS:
		d[field] = get(field)
	d["hair_color"] = hair_color.to_html(false)
	d["level_rolls"] = level_rolls.duplicate()
	d["injuries"] = injuries.map(func(inj): return inj.duplicate())
	d["talents"] = talents.duplicate()
	return d


## Reconstrói um combatente salvo. Devolve null se a classe ou a arma não existirem mais.
static func from_dict(d: Dictionary) -> Combatant:
	var m := Combatant.new()
	for field in SAVE_FIELDS:
		if not d.has(field):
			continue
		# O JSON devolve todo número como float: converte para o tipo do campo.
		match typeof(m.get(field)):
			TYPE_INT:
				m.set(field, int(d[field]))
			TYPE_FLOAT:
				m.set(field, float(d[field]))
			_:
				m.set(field, str(d[field]))
	m.hair_color = Color.from_string(str(d.get("hair_color", "")), m.hair_color)
	var rolls = d.get("level_rolls", {})
	if rolls is Dictionary:
		for key in rolls:
			m.level_rolls[str(key)] = int(rolls[key])
	if not GameData.CLASSES.has(m.class_id) or not GameData.WEAPONS.has(m.weapon_id):
		return null
	# Saves sem raça (versão 4 ou anterior) ou com raça que não existe mais: humano.
	if not GameData.RACES.has(m.race_id):
		m.race_id = "humano"
	# Saves da versão 1 não tinham armadura/elmo: veste o equipamento padrão da classe
	# e devolve à iniciativa o peso que ele tira (a iniciativa antiga já vinha descontada).
	if not d.has("body_id") and not d.has("head_id"):
		var c: Dictionary = GameData.CLASSES[m.class_id]
		m.body_id = c.get("body", "")
		m.head_id = c.get("head", "")
		m.initiative += m.gear_weight()
	if GameData.item_slot(m.body_id) != "body":
		m.body_id = ""
	if GameData.item_slot(m.head_id) != "head":
		m.head_id = ""
	if GameData.item_slot(m.shield_id) != "shield" or m.is_two_handed():
		m.shield_id = ""
	# Saves sem escudos (versão 3 ou anterior): quem é de classe com escudo ganha o seu,
	# e a iniciativa base sobe o peso dele (a de batalha fica igual à de antes).
	if not d.has("shield_id"):
		var class_shield: String = GameData.CLASSES[m.class_id].get("shield", "")
		if class_shield != "" and not m.is_two_handed():
			m.shield_id = class_shield
			m.initiative += int(GameData.item(class_shield).get("weight", 0))
	# Talentos: só ids conhecidos, sem repetir. Saves sem talentos (versão 3 ou anterior)
	# ganham 1 ponto por nível já subido, para escolher agora.
	var saved_talents = d.get("talents", [])
	if saved_talents is Array:
		for id in saved_talents:
			if GameData.TALENTS.has(str(id)) and not m.talents.has(str(id)):
				m.talents.append(str(id))
	if not d.has("talent_points"):
		m.talent_points = maxi(0, m.level - 1 - m.talents.size())
	m.talent_points = maxi(0, m.talent_points)
	# Saves sem Determinação (versão 2 ou anterior): usa o valor da classe.
	if not d.has("resolve"):
		m.resolve = int(GameData.CLASSES[m.class_id].get("resolve", 40))
	# Ferimentos: a penalidade já está nos atributos salvos; aqui só se guarda a lista.
	var saved_injuries = d.get("injuries", [])
	if saved_injuries is Array:
		for inj in saved_injuries:
			if inj is Dictionary and GameData.INJURY_STATS.has(str(inj.get("stat", ""))):
				m.injuries.append({
					"id": str(inj.get("id", "")),
					"stat": str(inj["stat"]),
					"amount": int(inj.get("amount", 0)),
					"days_left": float(inj.get("days_left", 1.0)),
				})
	return m
