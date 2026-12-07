extends Node
## Estado da campanha.
##
## É um "autoload" (Projeto > Configurações > Globais): existe o tempo todo,
## mesmo quando a cena troca entre mapa-mundo e batalha. Por isso a companhia,
## o ouro e o mapa ficam guardados aqui. Use de qualquer script: Game.gold, Game.company...
##
## Opções de depuração (escreva depois de "--" na linha de comando):
##   --seed=N             campanha/batalha sempre iguais
##   --speed=N            acelera o tempo do jogo
##   --autoplay           a IA controla a sua companhia nas batalhas
##   --auto-travel        no mapa, a companhia caça sozinha o bando mais próximo
##   --open-town          abre a primeira cidade ao iniciar
##   --quit-on-end        (batalha avulsa) fecha quando a batalha termina
##   --quit-after=S       fecha depois de S segundos e imprime um resumo
##   --screenshot=ARQ     salva uma captura de tela (ver --screenshot-delay=S) e fecha
##   --new-game           pula o menu principal e começa uma campanha nova
##   --load=ESPAÇO        pula o menu principal e carrega um save (autosave, slot_1, slot_2, slot_3)
##   --save-dir=PASTA     usa outra pasta de saves (padrão: user://saves; com --auto-travel: user://saves_teste)
##   --open-menu=QUAL     abre uma janela ao iniciar (para capturas de tela): pausa, salvar,
##                        carregar, companhia ou mercado (este junto com --open-town)
##   --retreat-round=N    (com --autoplay) a companhia recua na rodada N de cada batalha
##   --battle-log         imprime no console o registro de combate (para testes)
##   --autoplay-rounds=N  a IA joga pela companhia só nas N primeiras rodadas (para capturas)
##   --mouse=X,Y          põe o mouse nesse ponto da tela antes da captura (ver --screenshot)

signal log_added(text: String)

const MENU_SCENE := "res://scenes/main_menu.tscn"
const WORLD_SCENE := "res://scenes/world_map.tscn"
const BATTLE_SCENE := "res://scenes/battle.tscn"
const MAX_COMPANY := 10
const START_GOLD := 350
const START_COMPANY := ["espadachim", "espadachim", "lanceiro", "arqueiro"]
## Fração da vida máxima recuperada por dia (viajando / acampado).
const HEAL_PER_DAY := 0.2
const HEAL_PER_DAY_CAMPING := 0.4
## Custo da estalagem por ferido.
const REST_COST_PER_WOUNDED := 6

var rng := RandomNumberGenerator.new()
var world: WorldState = null
var company: Array = []
## Bagagem: itens guardados (ids de GameData.WEAPONS / ARMORS) que ninguém está usando.
var stash: Array = []
var gold := 0
var time_days := 1.25
var contract: Dictionary = {}
var log_lines: Array = []
var pending_battle: Dictionary = {}
var encounter_grace := 0.0
var game_over := false
var battles_won := 0

var debug_seed := -1
var autoplay := false
var auto_travel := false
var open_town := false
var quit_on_end := false
var screenshot_path := ""
var screenshot_delay := 1.5
var start_new_game := false
var start_load_slot := ""
var open_menu := ""
var debug_retreat_round := 0
var print_battle_log := false
var autoplay_rounds := 0
## --mouse=X,Y: a batalha finge que o mouse está ali (para fotografar as dicas).
var screenshot_mouse := Vector2(-1, -1)


func _ready() -> void:
	var quit_after := 0.0
	var save_dir_given := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--autoplay":
			autoplay = true
		elif arg == "--auto-travel":
			auto_travel = true
		elif arg == "--open-town":
			open_town = true
		elif arg == "--quit-on-end":
			quit_on_end = true
		elif arg == "--new-game":
			start_new_game = true
		elif arg.begins_with("--load="):
			start_load_slot = arg.get_slice("=", 1)
		elif arg.begins_with("--open-menu="):
			open_menu = arg.get_slice("=", 1)
		elif arg.begins_with("--save-dir="):
			SaveSystem.save_dir = arg.get_slice("=", 1)
			save_dir_given = true
		elif arg.begins_with("--autoplay-rounds="):
			autoplay_rounds = int(arg.get_slice("=", 1))
		elif arg.begins_with("--mouse="):
			var xy := arg.get_slice("=", 1).split(",")
			if xy.size() == 2:
				screenshot_mouse = Vector2(float(xy[0]), float(xy[1]))
		elif arg == "--battle-log":
			print_battle_log = true
		elif arg.begins_with("--retreat-round="):
			debug_retreat_round = int(arg.get_slice("=", 1))
		elif arg.begins_with("--seed="):
			debug_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--speed="):
			Engine.time_scale = float(arg.get_slice("=", 1))
		elif arg.begins_with("--screenshot="):
			screenshot_path = arg.get_slice("=", 1)
		elif arg.begins_with("--screenshot-delay="):
			screenshot_delay = float(arg.get_slice("=", 1))
		elif arg.begins_with("--quit-after="):
			quit_after = float(arg.get_slice("=", 1))
	# O robô de testes não pode sobrescrever os saves de quem está jogando.
	if auto_travel and not save_dir_given:
		SaveSystem.save_dir = "user://saves_teste"
	if screenshot_path != "":
		_take_screenshot_later()
	if quit_after > 0.0:
		get_tree().create_timer(quit_after, true, false, true).timeout.connect(_quit_with_summary)


# ------------------------------------------------------------------ campanha

func new_campaign() -> void:
	if debug_seed >= 0:
		rng.seed = debug_seed
	else:
		rng.randomize()
	world = WorldState.new()
	world.generate(rng)
	company.clear()
	for class_id in START_COMPANY:
		company.append(Combatant.create(class_id, rng, false))
	stash.clear()
	gold = START_GOLD
	time_days = 1.25
	contract = {}
	log_lines.clear()
	pending_battle = {}
	encounter_grace = 0.0
	game_over = false
	battles_won = 0
	add_log("A companhia parte de %s em busca de fortuna." % world.towns[0].display_name)
	autosave()


func add_log(text: String) -> void:
	var line := "[color=#9a8a70]Dia %d[/color]  %s" % [day(), text]
	log_lines.append(line)
	if log_lines.size() > 200:
		log_lines.pop_front()
	log_added.emit(line)


func day() -> int:
	return floori(time_days)


func hour() -> int:
	return floori(fposmod(time_days, 1.0) * 24.0)


func period_name() -> String:
	var h := hour()
	if h < 5:
		return "madrugada"
	if h < 12:
		return "manhã"
	if h < 18:
		return "tarde"
	if h < 21:
		return "entardecer"
	return "noite"


func total_wages() -> int:
	var total := 0
	for m in company:
		total += m.wage
	return total


func wounded_count() -> int:
	var n := 0
	for m in company:
		if m.hp < m.max_hp:
			n += 1
	return n


## Faz o tempo passar: cura os feridos, paga salários a cada novo dia
## e deixa o mundo gerar novos bandos.
func advance_time(dd: float, camping: bool) -> void:
	var old_day := day()
	time_days += dd
	encounter_grace = maxf(0.0, encounter_grace - dd)
	var rate := HEAL_PER_DAY_CAMPING if camping else HEAL_PER_DAY
	for m in company:
		var merc: Combatant = m
		if merc.hp >= merc.max_hp:
			merc.heal_buffer = 0.0
			continue
		merc.heal_buffer += merc.max_hp * rate * dd
		var whole := floori(merc.heal_buffer)
		if whole > 0:
			merc.hp = mini(merc.max_hp, merc.hp + whole)
			merc.heal_buffer -= whole
	# Ferimentos saram com o tempo (acampado, em dobro).
	for m in company:
		var merc: Combatant = m
		for healed in merc.tick_injuries(dd * (2.0 if camping else 1.0)):
			add_log("%s se recuperou: %s." % [merc.display_name, healed])
	for d in range(old_day + 1, day() + 1):
		_pay_wages(d)
	if world != null:
		world.update_spawns(time_days, rng)
	if day() > old_day:
		autosave()


func _pay_wages(on_day: int) -> void:
	if company.is_empty():
		return
	var total := total_wages()
	if gold >= total:
		gold -= total
		add_log("Salários do dia %d pagos: %d de ouro." % [on_day, total])
		return
	gold = 0
	var deserter: Combatant = company[rng.randi() % company.size()]
	company.erase(deserter)
	add_log("[color=#ff8a70]Sem ouro para os salários! %s abandonou a companhia.[/color]" % deserter.display_name)
	if company.is_empty():
		game_over = true


# ------------------------------------------------------------------ cidades

func visit_town(town: Town) -> void:
	if day() - town.recruits_day >= 3:
		town.refresh_recruits(rng, day())
	if day() - town.market_day >= 3:
		town.refresh_market(rng, day())
	_refresh_contract_offer(town)
	autosave()


func hire(town: Town, index: int) -> void:
	if index < 0 or index >= town.recruits.size():
		return
	var recruit: Combatant = town.recruits[index]
	if gold < recruit.hire_price or company.size() >= MAX_COMPANY:
		return
	gold -= recruit.hire_price
	company.append(recruit)
	town.recruits.remove_at(index)
	add_log("%s (%s) entrou para a companhia por %d de ouro." % [recruit.display_name, recruit.class_title(), recruit.hire_price])


# ------------------------------------------------------------------ equipamento, níveis e mercado

## Veste um item da bagagem num mercenário; o que ele usava volta para a bagagem.
## Empunhar arma de duas mãos também manda o escudo para a bagagem.
func equip_from_stash(merc: Combatant, stash_index: int) -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	if not merc.can_equip(item_id):
		return false
	var old_shield := merc.shield_id
	stash.remove_at(stash_index)
	var old := merc.equip(item_id)
	if old != "":
		stash.append(old)
	if old_shield != "" and merc.shield_id == "" and GameData.item_slot(item_id) == "weapon":
		stash.append(old_shield)
		add_log("%s guardou o escudo: a nova arma pede as duas mãos." % merc.display_name)
	return true


## Tira a armadura, o elmo ou o escudo e guarda na bagagem.
func unequip_to_stash(merc: Combatant, slot: String) -> bool:
	var old := merc.unequip(slot)
	if old == "":
		return false
	stash.append(old)
	return true


func level_up(merc: Combatant, fields: Array) -> bool:
	if not merc.apply_level_up(fields, rng):
		return false
	add_log("%s ficou mais forte (nível %d)." % [merc.display_name, merc.level])
	return true


func learn_talent(merc: Combatant, talent_id: String) -> bool:
	if not merc.learn_talent(talent_id):
		return false
	add_log("%s aprendeu o talento %s." % [merc.display_name, GameData.talent_name(talent_id)])
	return true


func buy_item(town: Town, index: int) -> bool:
	if index < 0 or index >= town.market.size():
		return false
	var item_id: String = town.market[index]
	var price := int(GameData.item(item_id).get("price", 0))
	if gold < price:
		return false
	gold -= price
	town.market.remove_at(index)
	stash.append(item_id)
	add_log("Comprou %s por %d de ouro." % [GameData.item_name(item_id), price])
	return true


## Vende um item da bagagem (pela metade do preço). Ele fica à venda na cidade.
func sell_item(town: Town, stash_index: int) -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	var price := GameData.sell_price(item_id)
	stash.remove_at(stash_index)
	gold += price
	town.market.append(item_id)
	add_log("Vendeu %s por %d de ouro." % [GameData.item_name(item_id), price])
	return true


## Quantos mercenários têm níveis ou talentos para distribuir.
func pending_level_ups() -> int:
	var n := 0
	for m in company:
		if m.level_ups > 0 or m.talent_points > 0:
			n += 1
	return n


func rest_cost() -> int:
	return REST_COST_PER_WOUNDED * wounded_count()


## Uma noite na estalagem: cura todos e avança até as 7h do dia seguinte.
func rest() -> void:
	var cost := rest_cost()
	if cost <= 0 or gold < cost:
		return
	gold -= cost
	for m in company:
		m.hp = m.max_hp
		m.heal_buffer = 0.0
	add_log("A companhia descansou na estalagem (%d de ouro). Todos curados." % cost)
	var morning := floorf(time_days) + 1.0 + 7.0 / 24.0
	# Uma noite de cama conta como acampar para os ferimentos (saram em dobro).
	advance_time(morning - time_days, true)


func accept_contract(town: Town) -> void:
	if not contract.is_empty() or town.contract_offer.is_empty():
		return
	contract = town.contract_offer.duplicate()
	contract["town"] = town.display_name
	contract["done"] = false
	town.contract_offer = {}
	add_log("[color=#e0b060]Contrato aceito: dar cabo do %s (%d de ouro).[/color]" % [contract["party_name"], contract["reward"]])


func claim_contract(town: Town) -> void:
	if contract.is_empty() or not contract.get("done", false) or contract["town"] != town.display_name:
		return
	var reward: int = contract["reward"]
	gold += reward
	add_log("[color=#e0b060]Recompensa do contrato recebida: %d de ouro.[/color]" % reward)
	contract = {}


func contract_status() -> String:
	if contract.is_empty():
		return "Sem contrato"
	if contract.get("done", false):
		return "Contrato cumprido: receba %d de ouro em %s" % [contract["reward"], contract["town"]]
	return "Contrato: dar cabo do %s (%d de ouro)" % [contract["party_name"], contract["reward"]]


func _refresh_contract_offer(town: Town) -> void:
	var offer := town.contract_offer
	if not offer.is_empty():
		var still_exists := world.party_by_id(int(offer["party_id"])) != null
		var taken := not contract.is_empty() and int(contract["party_id"]) == int(offer["party_id"])
		if still_exists and not taken:
			return
	town.contract_offer = {}
	var town_pos := world.cell_center(town.cell)
	var best: EnemyParty = null
	var best_dist := INF
	for p in world.parties:
		var party: EnemyParty = p
		if not contract.is_empty() and party.id == int(contract["party_id"]):
			continue
		var d := party.pos.distance_to(town_pos)
		if d < best_dist:
			best_dist = d
			best = party
	if best == null:
		return
	var reward := 90 + 45 * best.army.size() + (100 if best.tier == 2 else 0)
	var leagues := maxi(1, int(round(best_dist / WorldState.TILE / 3.0)))
	town.contract_offer = {
		"party_id": best.id,
		"party_name": best.display_name,
		"reward": reward,
		"text": "O conselho de %s paga %d de ouro para dar cabo do %s (%s), visto a umas %d léguas a %s." % [
			town.display_name, reward, best.display_name, best.strength_name().to_lower(),
			leagues, _direction_name(best.pos - town_pos)],
	}


static func _direction_name(v: Vector2) -> String:
	var names := ["leste", "nordeste", "norte", "noroeste", "oeste", "sudoeste", "sul", "sudeste"]
	var angle := rad_to_deg(atan2(-v.y, v.x))
	return names[posmod(int(round(angle / 45.0)), 8)]


# ------------------------------------------------------------------ batalhas

func start_battle(party: EnemyParty) -> void:
	if not pending_battle.is_empty():
		return
	autosave()  # se o jogo fechar no meio da luta, volta-se para logo antes dela
	var loot := 0
	for class_id in party.army:
		var base: int = GameData.CLASSES[class_id].get("loot", 15)
		loot += base + rng.randi_range(0, int(base * 0.5))
	pending_battle = {
		"party_id": party.id,
		"party_name": party.display_name,
		"enemies": party.army.duplicate(),
		"tier": party.tier,
		"terrain": world.battle_terrain(party.pos),
		"loot": loot,
		"battle_seed": rng.randi(),
	}
	print("BATALHA: dia=%.2f | %s (%s) | inimigos=%d | companhia=%d" % [
		time_days, party.display_name, party.strength_name(), party.army.size(), company.size()])
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Dias sem encontros depois de recuar (para a companhia conseguir se afastar do bando).
const RETREAT_GRACE := 0.5


## Chamado pela batalha quando o jogador volta ao mapa. "outcome": GameData.Outcome.
## "report" pode trazer: "items" (equipamento recolhido), "promoted" (quem subiu de nível),
## "injured" (quem caiu e sobreviveu ferido) e "enemies_left" (classes dos inimigos que
## saíram vivos; num recuo, o bando continua no mapa só com eles).
## "go_to_map" = false só nos testes automáticos.
func finish_battle(outcome: int, report: Dictionary = {}, go_to_map := true) -> void:
	var items: Array = report.get("items", [])
	var promoted: Array = report.get("promoted", [])
	var injured: Array = report.get("injured", [])
	var fallen: Array = []
	for m in company.duplicate():
		var merc: Combatant = m
		if merc.hp <= 0:
			fallen.append(merc.display_name)
			company.erase(merc)
	var party_id: int = pending_battle.get("party_id", -1)
	var party_name: String = pending_battle.get("party_name", "bando")
	encounter_grace = 0.2
	match outcome:
		GameData.Outcome.VICTORY:
			battles_won += 1
			var loot: int = pending_battle.get("loot", 0)
			gold += loot
			world.remove_party(party_id)
			add_log("Vitória contra o %s! Saque: %d de ouro." % [party_name, loot])
			if not items.is_empty():
				stash.append_array(items)
				var names: Array = items.map(func(id): return GameData.item_name(id))
				add_log("Itens recolhidos: %s." % ", ".join(names))
			if not contract.is_empty() and int(contract["party_id"]) == party_id:
				contract["done"] = true
				add_log("[color=#e0b060]Contrato cumprido! Volte a %s para receber %d de ouro.[/color]" % [contract["town"], contract["reward"]])
		GameData.Outcome.RETREAT:
			var party := world.party_by_id(party_id)
			if party != null:
				var left: Array = report.get("enemies_left", []).filter(func(id): return GameData.CLASSES.has(str(id)))
				if left.is_empty():
					world.remove_party(party_id)
				else:
					party.army = left
					party.mode = EnemyParty.Mode.IDLE
					party.idle_left = 0.6
					party.path = []
			add_log("[color=#e0b060]A companhia recuou diante do %s.[/color]" % party_name)
			encounter_grace = RETREAT_GRACE
	for m in company:
		if promoted.has(m.display_name):
			add_log("[color=#e0b060]%s subiu para o nível %d! Abra a Companhia [I] para escolher o que melhorar.[/color]" % [
				m.display_name, m.level])
		if injured.has(m.display_name):
			add_log("[color=#ff8a70]%s caiu, mas foi resgatado com vida: %s.[/color]" % [m.display_name, m.injury_names()])
	if not fallen.is_empty():
		add_log("[color=#ff8a70]Mortos em combate: %s.[/color]" % ", ".join(fallen))
	if company.is_empty():
		game_over = true
		add_log("[color=#ff8a70]A companhia foi aniquilada pelo %s.[/color]" % party_name)
	pending_battle = {}
	autosave()
	var top_level := 0
	for m in company:
		top_level = maxi(top_level, m.level)
	print("POS-BATALHA: resultado=%s | ouro=%d | companhia=%d | dia=%.2f | itens=%d | bagagem=%d | nivel_max=%d | subiram=%d | feridos=%d | mortos=%d" % [
		["VITORIA", "RECUO", "DERROTA"][outcome], gold, company.size(), time_days, items.size(), stash.size(),
		top_level, promoted.size(), injured.size(), fallen.size()])
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)


# ------------------------------------------------------------------ salvar e carregar

## Só dá para salvar no mapa-mundo, com a companhia viva e fora de batalha.
func can_save() -> bool:
	return world != null and not game_over and pending_battle.is_empty()


func save_game(slot: String) -> bool:
	if not can_save():
		return false
	var data := to_save_dict()
	data["meta"] = _save_meta()
	return SaveSystem.write(slot, data)


func autosave() -> void:
	if can_save():
		save_game(SaveSystem.AUTOSAVE)


## Carrega um save e (por padrão) abre o mapa-mundo. Se o save estiver quebrado,
## devolve false e não mexe em nada da campanha atual.
func load_game(slot: String, go_to_map := true) -> bool:
	var data := SaveSystem.read(slot)
	if data.is_empty() or not apply_save_dict(data):
		return false
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)
	return true


## Fotografia de toda a campanha, pronta para virar JSON.
func to_save_dict() -> Dictionary:
	var members: Array = []
	for m in company:
		members.append(m.to_dict())
	return {
		# O estado do sorteio vai junto: depois de carregar, o "acaso" continua de onde parou.
		# Vai como texto porque o JSON perderia precisão em números tão grandes.
		"rng_seed": str(rng.seed),
		"rng_state": str(rng.state),
		"world": world.to_dict(),
		"company": members,
		"gold": gold,
		"time_days": time_days,
		"contract": contract.duplicate(),
		"log_lines": log_lines.duplicate(),
		"encounter_grace": encounter_grace,
		"battles_won": battles_won,
		"stash": stash.duplicate(),
	}


func apply_save_dict(d: Dictionary) -> bool:
	var world_data = d.get("world")
	if not world_data is Dictionary:
		return false
	var new_world := WorldState.from_dict(world_data)
	if new_world == null:
		return false
	var new_company: Array = []
	for md in d.get("company", []):
		if md is Dictionary:
			var merc := Combatant.from_dict(md)
			if merc != null:
				new_company.append(merc)
	# Daqui em diante os dados já foram validados: pode substituir a campanha atual.
	world = new_world
	company = new_company
	rng.seed = str(d.get("rng_seed", "0")).to_int()  # o seed precisa vir antes do state
	rng.state = str(d.get("rng_state", "0")).to_int()
	gold = int(d.get("gold", 0))
	time_days = float(d.get("time_days", 1.25))
	contract = SaveSystem.clean_offer(d.get("contract"))
	log_lines.clear()
	for line in d.get("log_lines", []):
		log_lines.append(str(line))
	pending_battle = {}
	encounter_grace = float(d.get("encounter_grace", 0.0))
	battles_won = int(d.get("battles_won", 0))
	stash.clear()
	for item_id in d.get("stash", []):
		if GameData.item_slot(str(item_id)) != "":
			stash.append(str(item_id))
	game_over = company.is_empty()
	return true


## Resumo mostrado nas telas de carregar (não é usado para reconstruir a campanha).
func _save_meta() -> Dictionary:
	var now := Time.get_datetime_dict_from_system()
	var n := company.size()
	return {
		"version": SaveSystem.SAVE_VERSION,
		"saved_unix": Time.get_unix_time_from_system(),
		"saved_text": "%02d/%02d/%04d %02d:%02d" % [now["day"], now["month"], now["year"], now["hour"], now["minute"]],
		"summary": "Dia %d · %d de ouro · %d %s" % [day(), gold, n, "mercenário" if n == 1 else "mercenários"],
		"leader": company[0].display_name if n > 0 else "",
	}


## Volta ao menu principal (salvando antes).
func leave_to_menu() -> void:
	autosave()
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)
	# Só depois da troca de cena: até lá o mapa ainda pode desenhar mais um quadro.
	_clear_campaign.call_deferred()


func _clear_campaign() -> void:
	world = null
	company.clear()
	pending_battle = {}


func quit_game() -> void:
	autosave()
	get_tree().quit()


func _notification(what: int) -> void:
	# Fechar a janela no "X" também salva.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()


# ------------------------------------------------------------------ depuração

func _take_screenshot_later() -> void:
	await get_tree().create_timer(screenshot_delay, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(screenshot_path)
	print("Captura salva em: ", screenshot_path)
	get_tree().quit()


func _quit_with_summary() -> void:
	print("RESUMO: dia=%.2f | ouro=%d | companhia=%d | vitorias=%d | fim_de_jogo=%s" % [
		time_days, gold, company.size(), battles_won, game_over])
	get_tree().quit()
