class_name Battle
extends Node2D
## Controla uma batalha tática por turnos: rodadas, turnos, ações e fim de combate.
##
## Como funciona:
## - A cada rodada, todos agem uma vez, na ordem de Iniciativa (maior primeiro).
## - No seu turno, o combatente recebe 9 PA (pontos de ação).
##   Andar custa 2 PA por casa; atacar custa o valor da arma.
## - Chance de acerto = ataque do atacante - defesa do alvo + bônus da arma
##   (+10% para cada aliado cercando o alvo no corpo a corpo).
## - Dano = dano da arma - armadura do alvo (mínimo 1).
## - Zona de controle: sair de uma casa colada num inimigo de corpo a corpo dá a ele
##   um ataque livre; se acertar, o movimento para ali.
## - Linha de visão: árvores e pedras bloqueiam flechas (e lanças a 2 casas);
##   cada combatente no meio do caminho da flecha tira 10% de acerto.
## - Moral: golpes fortes e aliados caindo fazem testes de Determinação. Quem falha
##   fica abalado e, falhando de novo, foge para a própria borda do mapa.
## - Recuar: a companhia sai da luta (os inimigos colados ganham um ataque livre).
## - Quem cai pode sobreviver ferido (ver GameData.SURVIVE_CHANCE e INJURIES).
## - Escudo soma à defesa; Parede de escudos (habilidade) soma mais até o próximo turno.
##   O machado de guerra racha escudos: a defesa do escudo não conta contra ele.
## - Talentos mexem em várias regras (procure por has_talent).
##
## Dois modos:
## - Campanha: vem do mapa-mundo (Game.pending_battle) com a sua companhia de verdade;
##   o resultado (mortos, feridos, saque, XP) volta para o mapa.
## - Avulsa: rodando esta cena direto (F6 no editor), com exércitos de teste.
## Opções de depuração: ver scripts/autoload/game.gd.

enum State { BUSY, PLAYER_INPUT, ENDED }

const BOARD_ORIGIN := Vector2(32, 84)
const MAP_W := 12
const MAP_H := 8
const NO_CELL := Vector2i(-1000, -1000)

const PLAYER_ARMY := ["espadachim", "espadachim", "lanceiro", "lanceiro", "arqueiro"]
## Raça de cada um do PLAYER_ARMY (na batalha avulsa, para ver todas em ação).
const PLAYER_RACES := ["anao", "humano", "centauro", "alado", "elfo"]
const ENEMY_ARMY := ["saqueador", "saqueador", "saqueador", "atirador", "atirador", "chefe"]

var rng := RandomNumberGenerator.new()
var state := State.BUSY
var round_number := 0
var units: Array = []
var turn_queue: Array = []
var current: BattleUnit = null
var reachable: Dictionary = {}

var grid: BattleGrid
var board: Node2D
var entities: Node2D
var effects: Node2D
var hud: BattleHUD
var ai: BattleAI

var autoplay := false
var campaign := false
var _outcome: int = GameData.Outcome.DEFEAT
## O jogador mandou recuar (diferente de debandar: aí é a moral que manda).
var _retreating := false
var _player_start := 0
## Todos os combatentes de cada lado que entraram na luta.
var _player_roster: Array = []
var _enemy_roster: Array = []
## Quem fugiu pela borda do mapa (BattleUnit): sai da luta com vida.
var _escaped: Array = []
## XP ganha nesta batalha por cada combatente da companhia (Combatant -> int).
var _xp := {}
## Nomes de quem subiu de nível, de quem sobreviveu ferido e itens deixados pelos inimigos.
var _promoted: Array = []
var _injured: Array = []
var _loot_items: Array = []

## Chance de cada peça de um inimigo derrotado ficar para a companhia.
const ITEM_DROP_CHANCE := {"weapon": 0.2, "body": 0.1, "head": 0.1, "shield": 0.15}


func _ready() -> void:
	campaign = not Game.pending_battle.is_empty()
	autoplay = Game.autoplay
	if campaign:
		rng.seed = int(Game.pending_battle["battle_seed"])
	elif Game.debug_seed >= 0:
		rng.seed = Game.debug_seed
	else:
		rng.randomize()

	if campaign:
		_build_scene(Game.pending_battle.get("terrain", "campo"))
		_spawn_army(Game.company.filter(func(m): return m.hp > 0), GameData.TEAM_PLAYER)
		_enemy_roster = _create_army(Game.pending_battle["enemies"], true, int(Game.pending_battle.get("tier", 0)))
		_spawn_army(_enemy_roster, GameData.TEAM_ENEMY)
		hud.log_message("[color=#e0b060]Combate contra o %s![/color]" % Game.pending_battle["party_name"])
	else:
		_build_scene("campo")
		_spawn_army(_create_army(PLAYER_ARMY, false, 0, PLAYER_RACES), GameData.TEAM_PLAYER)
		_enemy_roster = _create_army(ENEMY_ARMY, true)
		_spawn_army(_enemy_roster, GameData.TEAM_ENEMY)
		hud.log_message("[color=#e0b060]Emboscada na estrada! Saqueadores bloqueiam o caminho da companhia.[/color]")
	for u in units:
		if u.team == GameData.TEAM_PLAYER:
			_player_roster.append(u.data)
	_player_start = _player_roster.size()
	_start_round()


## Chance de cada peça de um inimigo vir melhorada, conforme a força do bando.
const GEAR_UPGRADE_CHANCE := [0.0, 0.2, 0.4]


## "races": raça de cada um (na mesma ordem); faltando, é humano.
func _create_army(class_ids: Array, is_enemy: bool, tier := 0, races: Array = []) -> Array:
	var army: Array = []
	for i in class_ids.size():
		var race_id: String = races[i] if i < races.size() else "humano"
		var c := Combatant.create(class_ids[i], rng, is_enemy, race_id)
		if is_enemy:
			c.upgrade_gear(rng, GEAR_UPGRADE_CHANCE[clampi(tier, 0, GEAR_UPGRADE_CHANCE.size() - 1)])
		army.append(c)
	return army


# ------------------------------------------------------------------ montagem

func _build_scene(terrain_kind: String) -> void:
	board = Node2D.new()
	board.position = BOARD_ORIGIN
	add_child(board)

	grid = BattleGrid.new()
	board.add_child(grid)
	grid.generate(rng, MAP_W, MAP_H, terrain_kind)

	# Unidades e obstáculos ficam no mesmo nó com y_sort: quem está mais
	# abaixo na tela é desenhado na frente.
	entities = Node2D.new()
	entities.y_sort_enabled = true
	board.add_child(entities)

	effects = Node2D.new()
	board.add_child(effects)

	for c in grid.obstacles:
		var cell: Vector2i = c
		var s := Sprite2D.new()
		s.texture = PixelArt.obstacle_texture(grid.obstacles[c])
		s.centered = false
		var tex_size := s.texture.get_size()
		s.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)
		s.scale = Vector2(PixelArt.SCALE, PixelArt.SCALE)
		s.position = grid.cell_to_world(cell)
		entities.add_child(s)

	hud = BattleHUD.new()
	add_child(hud)
	hud.end_turn_requested.connect(_on_end_turn_requested)
	hud.wait_requested.connect(_on_wait_requested)
	hud.retreat_requested.connect(_on_retreat_requested)
	hud.ability_requested.connect(_on_ability_requested)
	hud.restart_requested.connect(_on_restart_requested)

	ai = BattleAI.new(self)


## Posiciona um exército: corpo a corpo na coluna da frente,
## lanças e arcos na coluna de trás (se uma coluna lotar, usa a outra).
func _spawn_army(combatants: Array, team: int) -> void:
	var front_col := 1 if team == GameData.TEAM_PLAYER else MAP_W - 2
	var back_col := 0 if team == GameData.TEAM_PLAYER else MAP_W - 1

	var rows: Array = []
	var keys := {}
	for r in MAP_H:
		rows.append(r)
		keys[r] = absf(r - (MAP_H - 1) / 2.0) + rng.randf() * 1.5
	rows.sort_custom(func(a, b): return keys[a] < keys[b])
	var front_rows := rows.duplicate()
	var back_rows := rows.duplicate()

	for c in combatants:
		var combatant: Combatant = c
		var in_back: bool = int(combatant.weapon()["max_range"]) > 1
		var options := [[back_col, back_rows], [front_col, front_rows]] if in_back else [[front_col, front_rows], [back_col, back_rows]]
		var cell := Vector2i(-1, -1)
		for option in options:
			var col: int = option[0]
			var row_list: Array = option[1]
			while cell.x < 0 and not row_list.is_empty():
				var row: int = row_list.pop_front()
				var candidate := Vector2i(col, row)
				if grid.is_walkable(candidate) and unit_at(candidate) == null:
					cell = candidate
			if cell.x >= 0:
				break
		if cell.x < 0:
			continue
		var u := BattleUnit.new()
		entities.add_child(u)
		u.setup(combatant, team, cell, grid.cell_to_world(cell))
		units.append(u)


func _draw() -> void:
	# Moldura ao redor do campo de batalha.
	var r := Rect2(BOARD_ORIGIN - Vector2(6, 6), Vector2(MAP_W * BattleGrid.TILE, MAP_H * BattleGrid.TILE) + Vector2(12, 12))
	draw_rect(r, Color(0.07, 0.055, 0.04), true)
	draw_rect(r, Color(0.48, 0.36, 0.2), false, 3.0)


# ------------------------------------------------------------------ turnos

func _start_round() -> void:
	round_number += 1
	turn_queue.clear()
	for u in units:
		u.has_waited = false
		u.round_initiative = u.data.current_initiative() + rng.randi_range(0, 10)
		turn_queue.append(u)
	turn_queue.sort_custom(func(a, b): return a.round_initiative > b.round_initiative)
	hud.set_round(round_number)
	hud.log_message("[color=#9a8a70]— Rodada %d —[/color]" % round_number)
	_next_turn()


func _next_turn() -> void:
	if _check_battle_end():
		return
	if turn_queue.is_empty():
		_start_round()
		return

	current = turn_queue.pop_front()
	current.ap = current.data.max_ap
	current.free_steps = gallop_steps(current)
	current.set_shield_wall(false)  # a parede dura só até o próximo turno de quem a fez
	current.set_active(true)
	grid.set_active_cell(current.cell)
	hud.update_queue(current, turn_queue)
	hud.show_unit(current)
	_try_rally(current)

	var ai_plays_company := autoplay or round_number <= Game.autoplay_rounds
	if current.team == GameData.TEAM_PLAYER and not ai_plays_company and not current.is_fleeing():
		state = State.PLAYER_INPUT
		hud.set_player_controls(true, _can_wait(current))
		_refresh_player_view()
		if Game.open_menu == "recuar":  # para capturas de tela
			Game.open_menu = ""
			hud.open_retreat_dialog()
	else:
		state = State.BUSY
		hud.set_player_controls(false, false)
		if current.team == GameData.TEAM_PLAYER and current.is_fleeing() and not ai_plays_company:
			hud.set_hint("%s está em pânico e não obedece: corre para a borda do mapa." % current.data.display_name)
		await get_tree().create_timer(0.4).timeout
		if state == State.ENDED:
			return
		if current.team == GameData.TEAM_PLAYER and Game.debug_retreat_round > 0 and round_number >= Game.debug_retreat_round:
			await _retreat()  # --retreat-round=N: testa o recuo no modo automático
			return
		await ai.take_turn(current)
		_end_turn()


func _end_turn() -> void:
	if state == State.ENDED:
		return
	if current != null:
		current.set_active(false)
	reachable = {}
	grid.clear_highlights()
	hud.set_tooltip("")
	_next_turn()


func _can_wait(u: BattleUnit) -> bool:
	# Só pode esperar quem ainda não agiu nesta rodada (nem andou de graça) e se houver alguém depois.
	return not u.has_waited and not turn_queue.is_empty() and u.ap == u.data.max_ap \
		and u.free_steps == gallop_steps(u)


func _can_still_act(u: BattleUnit) -> bool:
	if not u.is_alive() or u.is_fleeing() or not units.has(u):
		return false
	if can_pay_step(u) and move_flood(u, move_steps(u, u.ap)).size() > 1:
		return true
	for e in enemies_of(u):
		if can_attack(u, e, u.cell):
			return true
	for a in abilities_for(u):
		if can_use_ability(u, a["id"]):
			return true
	return false


# ------------------------------------------------------------------ entrada do jogador

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_board_click(_mouse_cell())
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			_on_end_turn_requested()
		elif event.keycode == KEY_W:
			_on_wait_requested()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_9 and state == State.PLAYER_INPUT:
			var list := abilities_for(current)
			var index: int = event.keycode - KEY_1
			if index < list.size():
				_on_ability_requested(list[index]["id"])


func _mouse_cell() -> Vector2i:
	if Game.screenshot_mouse.x >= 0.0:  # --mouse=X,Y (capturas de tela)
		return grid.world_to_cell(Game.screenshot_mouse - BOARD_ORIGIN)
	return grid.world_to_cell(grid.get_local_mouse_position())


func _on_board_click(cell: Vector2i) -> void:
	if state != State.PLAYER_INPUT or not grid.in_bounds(cell) or hud.is_dialog_open():
		return
	var target := unit_at(cell)
	if target != null and target.team != current.team:
		if can_attack(current, target, current.cell):
			state = State.BUSY
			await perform_attack(current, target)
			_after_player_action()
		return
	if target == null and reachable.has(cell) and cell != current.cell:
		state = State.BUSY
		await perform_move(current, BattleGrid.path_to(reachable, cell))
		_after_player_action()


func _after_player_action() -> void:
	if _check_battle_end():
		return
	if not _can_still_act(current):
		await get_tree().create_timer(0.25).timeout
		_end_turn()
		return
	state = State.PLAYER_INPUT
	hud.set_player_controls(true, _can_wait(current))
	_refresh_player_view()


func _on_end_turn_requested() -> void:
	if state != State.PLAYER_INPUT or hud.is_dialog_open():
		return
	state = State.BUSY
	_end_turn()


func _on_wait_requested() -> void:
	if state != State.PLAYER_INPUT or not _can_wait(current) or hud.is_dialog_open():
		return
	current.has_waited = true
	turn_queue.append(current)
	hud.log_message("%s aguarda o momento certo." % _name_bb(current))
	state = State.BUSY
	_end_turn()


## O jogador confirmou o recuo na janela da interface.
func _on_retreat_requested() -> void:
	if state != State.PLAYER_INPUT:
		return
	await _retreat()


## Botão de habilidade (ou tecla 1, 2...) no turno do jogador.
func _on_ability_requested(id: String) -> void:
	if state != State.PLAYER_INPUT or hud.is_dialog_open() or not can_use_ability(current, id):
		return
	state = State.BUSY
	await use_ability(current, id)
	_after_player_action()


func _on_restart_requested() -> void:
	if campaign:
		Game.finish_battle(_outcome, {
			"items": _loot_items,
			"promoted": _promoted,
			"injured": _injured,
			"enemies_left": _enemies_left(),
		})
	else:
		get_tree().reload_current_scene()


## Recalcula as casas azuis (movimento) e vermelhas (ataque) do turno atual.
func _refresh_player_view() -> void:
	var danger := zoc_cells(current)
	reachable = move_flood(current, move_steps(current, current.ap))
	var move_cells: Array = reachable.keys()
	move_cells.erase(current.cell)
	var attack_cells: Array = []
	for e in enemies_of(current):
		if can_attack(current, e, current.cell):
			attack_cells.append(e.cell)
	grid.set_highlights(move_cells, attack_cells, danger)
	grid.set_active_cell(current.cell)
	var abilities := abilities_for(current)
	for a in abilities:
		a["reason"] = ability_block_reason(current, a["id"])
	hud.set_abilities(abilities)
	hud.refresh()
	_update_hover()


func _update_hover() -> void:
	if grid == null:
		return
	var cell := _mouse_cell()
	if not grid.in_bounds(cell):
		grid.set_hover(Vector2i(-1, -1), [])
		hud.set_tooltip("")
		hud.show_unit(current)
		return

	var hovered := unit_at(cell)
	hud.show_unit(hovered if hovered != null else current)

	var tip := ""
	var path: Array = []
	var risky: Array = []
	if state == State.PLAYER_INPUT and current != null:
		if hovered != null and hovered.team != current.team:
			tip = _attack_tooltip(current, hovered)
		elif hovered == null and reachable.has(cell) and cell != current.cell:
			path = BattleGrid.path_to(reachable, cell)
			var cost := move_cost(current, path.size())
			var verb := "Voar" if current.data.can_fly() else "Andar"
			tip = "%s %d casa(s)\nCusto: %d PA (sobram %d)" % [verb, path.size(), cost, current.ap - cost]
			var free := mini(current.free_steps, path.size())
			if free > 0:
				tip += "\nGalope: %d casa(s) de graça" % free
			var risk := path_risk(current, path)
			risky = risk["risky"]
			if not risk["threats"].is_empty():
				var parts: Array = []
				for t in risk["threats"]:
					parts.append("%s (%d%%)" % [t[0].data.display_name, t[1]])
				tip += "\nAtaque livre de: %s\nSe acertar, o movimento é interrompido." %", ".join(parts)
	grid.set_hover(cell, path, risky)
	hud.set_tooltip(tip)


func _attack_tooltip(attacker: BattleUnit, target: BattleUnit) -> String:
	var w := attacker.data.weapon()
	var target_name := target.data.display_name
	var d := BattleGrid.manhattan(attacker.cell, target.cell)
	var ap_cost := attacker.data.attack_ap()
	if not in_range(attacker, target.cell, attacker.cell):
		return "%s\nFora de alcance (alcance %d-%d)" % [target_name, w["min_range"], attacker.data.max_range()]
	if not reaches(attacker, target.cell, attacker.cell):
		return "%s\nSem linha de visão (árvore ou pedra no caminho)" % target_name
	if attacker.ap < ap_cost:
		return "%s\nPA insuficientes (precisa de %d)" % [target_name, ap_cost]
	var ranged: bool = w["ranged"]
	var lines: Array = ["Atacar %s" % target_name]
	lines.append("Chance de acerto: %d%%" % hit_chance(attacker, target, attacker.cell))
	if ranged:
		var dist_penalty := distance_penalty(attacker, d)
		if dist_penalty > 0:
			lines.append("   (distância: −%d%%)" % dist_penalty)
		var cover := cover_count(attacker, target, attacker.cell, target.cell)
		if cover > 0:
			if attacker.data.has_talent("tiro_por_cima"):
				lines.append("   (tiro por cima: gente no caminho não atrapalha)")
			else:
				lines.append("   (gente no caminho: −%d%%)" % (cover * GameData.COVER_PENALTY))
	else:
		var bonus := surround_bonus(attacker, target)
		if bonus > 0:
			lines.append("   (cerco: +%d%%)" % bonus)
	if target.data.has_shield():
		if breaks_shield(attacker):
			lines.append("   (%s racha o escudo: a defesa dele não conta)" % w["name"].to_lower())
		else:
			lines.append("   (escudo dele: −%d%%)" % target.data.shield_defense(ranged))
			if target.shield_wall:
				lines.append("   (parede de escudos: −%d%%)" % GameData.SHIELD_WALL_BONUS)
	if attacker.morale == GameData.Morale.SHAKEN:
		lines.append("   (você está abalado: −%d%%)" % GameData.MORALE_HIT_PENALTY[attacker.morale])
	if target.morale != GameData.Morale.STEADY:
		lines.append("   (alvo %s: +%d%%)" % [GameData.MORALE_NAMES[target.morale].to_lower(), GameData.MORALE_DEFENSE_PENALTY[target.morale]])
	var dmg := damage_range(attacker, target)
	var dmg_line := "Dano: %d-%d  (vida dele: %d)" % [dmg.x, dmg.y, target.data.hp]
	if damage_mult(attacker, target) > 1.0:
		dmg_line += "  Executor!"
	lines.append(dmg_line)
	lines.append("Custo: %d PA" % ap_cost)
	return "\n".join(lines)


# ------------------------------------------------------------------ regras

func unit_at(cell: Vector2i) -> BattleUnit:
	for u in units:
		if u.cell == cell:
			return u
	return null


func enemies_of(unit: BattleUnit) -> Array:
	return units.filter(func(u): return u.team != unit.team)


func occupied_cells(except: BattleUnit = null) -> Dictionary:
	var occ := {}
	for u in units:
		if u != except:
			occ[u.cell] = true
	return occ


# --- movimento (galope e voo)

## Casas de graça no começo de cada turno (Galope dos centauros).
func gallop_steps(u: BattleUnit) -> int:
	return GameData.GALLOP_FREE_STEPS if u.data.has_trait("galope") else 0


## Quantas casas dá para andar com "ap_budget" PA (mais as casas grátis que sobram do galope).
func move_steps(u: BattleUnit, ap_budget: int) -> int:
	return u.free_steps + floori(maxi(0, ap_budget) / float(GameData.MOVE_COST))


## PA para andar "steps" casas (as primeiras saem de graça com o galope).
func move_cost(u: BattleUnit, steps: int) -> int:
	return maxi(0, steps - u.free_steps) * GameData.MOVE_COST


func can_pay_step(u: BattleUnit) -> bool:
	return u.free_steps > 0 or u.ap >= GameData.MOVE_COST


func _pay_step(u: BattleUnit) -> void:
	if u.free_steps > 0:
		u.free_steps -= 1
	else:
		u.ap -= GameData.MOVE_COST


## Casas aonde "u" chega com até "max_steps" passos (voando, se puder), desviando
## da zona de controle inimiga sempre que der. Ver BattleGrid.flood().
func move_flood(u: BattleUnit, max_steps: int) -> Dictionary:
	return grid.flood(u.cell, max_steps, occupied_cells(u), zoc_cells(u), u.data.can_fly())


## Dá para parar nesta casa? (Sem obstáculo e sem mais ninguém.)
func can_land(u: BattleUnit, cell: Vector2i) -> bool:
	if not grid.is_walkable(cell):
		return false
	for other in units:
		if other != u and other.cell == cell:
			return false
	return true


## Caminho de quem voa cortado para terminar numa casa de pouso que ele consiga pagar.
func _landing_path(u: BattleUnit, path: Array) -> Array:
	var cut := path.slice(0, mini(move_steps(u, u.ap), path.size()))
	while not cut.is_empty() and not can_land(u, cut[-1]):
		cut.pop_back()
	return cut


## Só a distância (sem olhar obstáculos).
func in_range(attacker: BattleUnit, target_cell: Vector2i, from_cell: Vector2i) -> bool:
	var w := attacker.data.weapon()
	var d := BattleGrid.manhattan(from_cell, target_cell)
	return d >= int(w["min_range"]) and d <= attacker.data.max_range()


## Alcança o alvo daqui? Distância certa e, a mais de 1 casa, sem árvore ou pedra no meio
## (Filho do bosque: árvores não atrapalham).
func reaches(attacker: BattleUnit, target_cell: Vector2i, from_cell: Vector2i) -> bool:
	if not in_range(attacker, target_cell, from_cell):
		return false
	return BattleGrid.manhattan(from_cell, target_cell) <= 1 \
		or grid.clear_line(from_cell, target_cell, attacker.data.has_trait("filho_do_bosque"))


func can_attack(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i) -> bool:
	if target == null or attacker.team == target.team or not target.is_alive():
		return false
	if attacker.is_fleeing() or attacker.ap < attacker.data.attack_ap():
		return false
	return reaches(attacker, target.cell, from_cell)


## +10% de acerto no corpo a corpo para cada outro aliado colado no alvo.
## "at_cell": onde o alvo está (ou estaria); por padrão, a casa dele.
func surround_bonus(attacker: BattleUnit, target: BattleUnit, at_cell := NO_CELL) -> int:
	var tcell := target.cell if at_cell == NO_CELL else at_cell
	var allies := 0
	for dir in BattleGrid.DIRS:
		var other := unit_at(tcell + dir)
		if other != null and other != attacker and other.team == attacker.team and not other.is_fleeing():
			allies += 1
	return allies * 10


## Quantos combatentes estão no caminho da flecha (sem contar quem atira e o alvo).
func cover_count(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i, target_cell: Vector2i) -> int:
	var n := 0
	for c in grid.line_cells(from_cell, target_cell):
		var u := unit_at(c)
		if u != null and u != attacker and u != target:
			n += 1
	return n


## Chance de acerto (5 a 95%). "at_cell": onde o alvo estaria (para a IA e as previsões).
## "free": é um ataque livre (zona de controle ou recuo), que tem talentos próprios.
func hit_chance(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i, at_cell := NO_CELL, free := false) -> int:
	var tcell := target.cell if at_cell == NO_CELL else at_cell
	var w := attacker.data.weapon()
	var ranged: bool = w["ranged"]
	var chance := int(w["hit_bonus"]) - target_defense(attacker, target, ranged)
	if ranged:
		chance += attacker.data.ranged_skill
		chance -= distance_penalty(attacker, BattleGrid.manhattan(from_cell, tcell))
		if not attacker.data.has_talent("tiro_por_cima"):
			chance -= cover_count(attacker, target, from_cell, tcell) * GameData.COVER_PENALTY
	else:
		chance += attacker.data.melee_skill
		chance += surround_bonus(attacker, target, tcell)
	if free:
		if target.data.has_talent("pes_ligeiros"):
			chance -= GameData.FREE_ATTACK_DODGE
		if attacker.data.has_talent("sentinela"):
			chance += GameData.FREE_ATTACK_SENTINEL
	chance -= GameData.MORALE_HIT_PENALTY[attacker.morale]
	chance += GameData.MORALE_DEFENSE_PENALTY[target.morale]
	return clampi(chance, 5, 95)


## A arma do atacante racha escudos (o escudo do alvo e a parede não contam)?
func breaks_shield(attacker: BattleUnit) -> bool:
	return bool(attacker.data.weapon().get("ignores_shield", false))


## Defesa do alvo contra este atacante: atributo + escudo (+ parede de escudos).
func target_defense(attacker: BattleUnit, target: BattleUnit, ranged: bool) -> int:
	var value := target.data.defense(ranged)
	if not target.data.has_shield():
		return value
	if breaks_shield(attacker):
		return value - target.data.shield_defense(ranged)
	if target.shield_wall:
		value += GameData.SHIELD_WALL_BONUS
	return value


## Flechas perdem 5% por casa além da 3ª (Olho de águia: metade disso).
func distance_penalty(attacker: BattleUnit, distance: int) -> int:
	var penalty := maxi(0, distance - 3) * 5
	if attacker.data.has_talent("olho_de_aguia"):
		penalty = int(penalty / 2.0)
	return penalty


## Multiplicador do dano bruto da arma (Executor: +30% contra quem tem menos da metade da vida).
func damage_mult(attacker: BattleUnit, target: BattleUnit) -> float:
	if attacker.data.has_talent("executor") and target.data.hp * 2 < target.data.max_hp:
		return 1.0 + GameData.EXECUTIONER_BONUS
	return 1.0


## Dano de um golpe (x = mínimo, y = máximo), já descontada a armadura.
func damage_range(attacker: BattleUnit, target: BattleUnit) -> Vector2i:
	var w := attacker.data.weapon()
	return Vector2i(_damage_after_armor(attacker, target, int(w["min_dmg"])),
		_damage_after_armor(attacker, target, int(w["max_dmg"])))


func _damage_after_armor(attacker: BattleUnit, target: BattleUnit, raw: int) -> int:
	return maxi(1, int(round(raw * damage_mult(attacker, target))) - target.data.total_armor())


## Dano médio de um golpe que acerta (já descontada a armadura).
func expected_damage(attacker: BattleUnit, target: BattleUnit) -> float:
	var r := damage_range(attacker, target)
	return (r.x + r.y) / 2.0


# --- zona de controle

## Exerce zona de controle: vivo, com arma de corpo a corpo e sem estar fugindo.
func exerts_zoc(u: BattleUnit) -> bool:
	return u.is_alive() and not u.is_fleeing() and not u.data.weapon()["ranged"]


## Inimigos que ganham um ataque livre se "unit" sair de "cell".
func zoc_threats(unit: BattleUnit, cell: Vector2i) -> Array:
	var list: Array = []
	for e in enemies_of(unit):
		if exerts_zoc(e) and BattleGrid.manhattan(e.cell, cell) == 1:
			list.append(e)
	return list


## Casas de onde sair provoca ataque livre contra "unit".
func zoc_cells(unit: BattleUnit) -> Dictionary:
	var cells := {}
	for e in enemies_of(unit):
		if exerts_zoc(e):
			for dir in BattleGrid.DIRS:
				cells[e.cell + dir] = true
	return cells


## Prevê os ataques livres de um caminho: chance de chegar ao fim sem ser parado ("p_pass"),
## dano esperado ("damage"), casas aonde se chega saindo de zona de controle ("risky")
## e quem ataca, com a chance ("threats": [[unidade, %], ...]).
func path_risk(unit: BattleUnit, path: Array) -> Dictionary:
	var from := unit.cell
	var p_pass := 1.0
	var damage := 0.0
	var risky: Array = []
	var threats: Array = []
	for step in path:
		var here := zoc_threats(unit, from)
		if not here.is_empty():
			risky.append(step)
		for e in here:
			var chance := hit_chance(e, unit, e.cell, from, true)
			threats.append([e, chance])
			damage += p_pass * chance / 100.0 * expected_damage(e, unit)
			p_pass *= 1.0 - chance / 100.0
		from = step
	return {"p_pass": p_pass, "damage": damage, "risky": risky, "threats": threats}


# --- moral

## Quantos de um lado ainda lutam (vivos, em campo e sem fugir).
func fighting_count(team: int) -> int:
	var n := 0
	for u in units:
		if u.team == team and u.is_alive() and not u.is_fleeing():
			n += 1
	return n


## Quem está ganhando no número fica mais corajoso (e vice-versa).
func morale_advantage(team: int) -> int:
	var other := GameData.TEAM_ENEMY if team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER
	var diff := fighting_count(team) - fighting_count(other)
	return clampi(diff * GameData.MORALE_PER_ADVANTAGE, -GameData.MORALE_ADVANTAGE_CAP, GameData.MORALE_ADVANTAGE_CAP)


## Chance de passar num teste de moral (5 a 95%).
func morale_chance(u: BattleUnit, bonus: int) -> int:
	var chance := u.data.resolve + bonus + morale_advantage(u.team)
	for dir in BattleGrid.DIRS:
		var other := unit_at(u.cell + dir)
		if other == null:
			continue
		if other.team != u.team:
			chance -= GameData.MORALE_PER_ADJACENT
		elif not other.is_fleeing():
			chance += GameData.MORALE_PER_ADJACENT
	return clampi(chance, 5, 95)


## Teste de moral: se falhar, piora um passo (firme → abalado → fugindo).
## Destemido nunca passa de abalado.
func morale_check(u: BattleUnit, bonus: int) -> void:
	if not u.is_alive() or u.is_fleeing() or not units.has(u) or state == State.ENDED:
		return
	if u.morale == GameData.Morale.SHAKEN and u.data.has_talent("destemido"):
		return
	if rng.randi_range(1, 100) <= morale_chance(u, bonus):
		return
	u.set_morale(u.morale + 1)
	if u.is_fleeing():
		_float_text(u, "Fugindo!", Color(0.96, 0.95, 0.88), 26.0)
		hud.log_message("%s [color=#f0e0a0]perde a coragem e foge![/color]" % _name_bb(u))
	else:
		_float_text(u, "Abalado!", Color(0.96, 0.72, 0.22), 26.0)
		hud.log_message("%s fica [color=#f0c060]abalado[/color]." % _name_bb(u))
	hud.refresh()


## No começo do turno, quem está abalado ou fugindo (e sem inimigo colado) tenta se recompor.
func _try_rally(u: BattleUnit) -> void:
	if u.morale == GameData.Morale.STEADY or not _adjacent_enemies(u, u.cell).is_empty():
		return
	var chance := clampi(u.data.resolve / 2 + morale_advantage(u.team), 5, 95)
	if rng.randi_range(1, 100) > chance:
		return
	u.set_morale(u.morale - 1)
	var text := "Recuperou a coragem!" if u.morale == GameData.Morale.STEADY else "Parou de fugir!"
	_float_text(u, text, Color(0.6, 0.9, 0.55), 26.0)
	hud.log_message("%s [color=#a0e090]%s[/color]" % [_name_bb(u), text.to_lower()])
	hud.refresh()


func _adjacent_enemies(u: BattleUnit, cell: Vector2i) -> Array:
	return enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, cell) == 1)


## Depois de uma morte: aliados do morto por perto testam a moral (se era o chefe,
## o bando todo testa); inimigos abalados por perto podem recuperar a coragem.
func _morale_after_death(dead: BattleUnit) -> void:
	var leader: bool = GameData.CLASSES[dead.data.class_id].get("leader", false)
	if leader:
		hud.log_message("[color=#f0c060]O chefe caiu! O bando vacila.[/color]")
	for u in units.duplicate():
		if not u.is_alive():
			continue
		var near := BattleGrid.manhattan(u.cell, dead.cell) <= GameData.MORALE_RANGE
		if u.team == dead.team:
			if leader:
				morale_check(u, GameData.MORALE_BONUS_LEADER_DIED)
			elif near:
				morale_check(u, GameData.MORALE_BONUS_ALLY_DIED)
		elif near and u.morale == GameData.Morale.SHAKEN:
			if rng.randi_range(1, 100) <= clampi(u.data.resolve + morale_advantage(u.team), 5, 95):
				u.set_morale(GameData.Morale.STEADY)
				_float_text(u, "Recuperou a coragem!", Color(0.6, 0.9, 0.55), 26.0)


## Borda do mapa por onde cada lado foge.
func flee_edge_x(team: int) -> int:
	return 0 if team == GameData.TEAM_PLAYER else MAP_W - 1


# ------------------------------------------------------------------ ações

## Anda casa por casa. Sair de perto de um inimigo de corpo a corpo dá a ele um
## ataque livre; se acertar, o movimento para ali (só se paga pelos passos dados).
## Galope: as primeiras casas do turno saem de graça.
## Voo: passa por cima de obstáculos e de gente; se um ataque livre acertar lá no alto,
## segue só até a próxima casa onde dá para pousar.
func perform_move(unit: BattleUnit, path: Array) -> void:
	if path.is_empty():
		return
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	var flying := unit.data.can_fly()
	if flying:
		path = _landing_path(unit, path)
		if path.is_empty():
			return
		await unit.take_off()
	var stopped := false
	for step in path:
		var next_cell: Vector2i = step
		if not can_pay_step(unit) or (not flying and unit_at(next_cell) != null):
			break
		if not stopped:
			for e in zoc_threats(unit, unit.cell):
				if not unit.is_alive():
					break
				if await free_attack(e, unit):
					stopped = true
					break
		if not unit.is_alive() or (stopped and can_land(unit, unit.cell)):
			break
		_pay_step(unit)
		await unit.move_along([next_cell], grid, flying)
	if flying and unit.is_alive():
		await unit.land()
	if unit == current and unit.is_alive():
		grid.set_active_cell(unit.cell)
	hud.refresh()


func perform_attack(attacker: BattleUnit, target: BattleUnit) -> void:
	attacker.ap -= attacker.data.attack_ap()
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	grid.set_active_cell(attacker.cell)
	hud.set_tooltip("")
	await _resolve_attack(attacker, target)


## Ataque livre (zona de controle ou recuo): não gasta PA de quem ataca.
## Devolve true se acertou.
func free_attack(attacker: BattleUnit, target: BattleUnit) -> bool:
	_float_text(attacker, "Ataque livre!", Color(1.0, 0.78, 0.35), 26.0)
	hud.log_message("%s aproveita a guarda aberta de %s." % [_name_bb(attacker), _name_bb(target)])
	return await _resolve_attack(attacker, target, true)


## Rola o acerto, anima, aplica dano, XP e moral. Devolve true se acertou.
func _resolve_attack(attacker: BattleUnit, target: BattleUnit, free := false) -> bool:
	var w := attacker.data.weapon()
	var chance := hit_chance(attacker, target, attacker.cell, NO_CELL, free)
	var hit := rng.randi_range(1, 100) <= chance

	if w["ranged"]:
		attacker.face_towards(target.position)
		await _shoot_arrow(attacker, target)
	else:
		await attacker.lunge(target.position)
		attacker.recover()

	var who := _name_bb(attacker)
	var whom := _name_bb(target)
	if hit:
		var dmg := _damage_after_armor(attacker, target, rng.randi_range(int(w["min_dmg"]), int(w["max_dmg"])))
		var dealt := mini(dmg, target.data.hp)
		target.data.hp = maxi(0, target.data.hp - dmg)
		if attacker.team == GameData.TEAM_PLAYER:
			_add_xp(attacker.data, dealt * GameData.XP_PER_DAMAGE)
			if target.data.hp <= 0:
				_add_xp(attacker.data, GameData.XP_PER_KILL)
		_float_text(target, "-%d" % dmg, Color(1.0, 0.42, 0.35))
		hud.log_message("%s acerta %s (%d%%): [color=#ff8a70]%d de dano[/color]." % [who, whom, chance, dmg])
		if target.data.hp <= 0:
			hud.log_message("%s [color=#ff8a70]caiu![/color]" % whom)
			await _kill_unit(target)
		else:
			await target.play_hurt()
			if target.data.hp * 2 < target.data.max_hp:
				morale_check(target, GameData.MORALE_BONUS_WOUNDED)
	else:
		_float_text(target, "Errou!", Color(0.85, 0.85, 0.85))
		hud.log_message("%s erra %s (%d%%)." % [who, whom, chance])
		await target.play_dodge()
	hud.refresh()
	return hit


## Tira do campo quem caiu. O nó fica (invisível) até o fim da batalha,
## para ninguém tropeçar numa referência apagada.
func _kill_unit(u: BattleUnit) -> void:
	units.erase(u)
	turn_queue.erase(u)
	hud.update_queue(current, turn_queue)
	await u.play_death()
	_morale_after_death(u)


## Quem está fugindo e chegou à própria borda sai da batalha (com vida).
func escape(u: BattleUnit) -> void:
	units.erase(u)
	turn_queue.erase(u)
	_escaped.append(u)
	hud.update_queue(current, turn_queue)
	hud.log_message("%s [color=#f0e0a0]escapou do campo de batalha.[/color]" % _name_bb(u))
	await u.play_escape(-1.0 if u.team == GameData.TEAM_PLAYER else 1.0)


## Recuo: os inimigos colados na companhia ganham um ataque livre cada; depois, todos saem.
func _retreat() -> void:
	state = State.BUSY
	_retreating = true
	hud.set_player_controls(false, false)
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	hud.log_message("[color=#e0b060]A companhia bate em retirada![/color]")
	var used: Array = []
	for u in units.duplicate():
		if u.team != GameData.TEAM_PLAYER or not u.is_alive():
			continue
		for e in zoc_threats(u, u.cell):
			if used.has(e) or not u.is_alive() or not e.is_alive():
				continue
			used.append(e)
			await free_attack(e, u)
	_check_battle_end()


# --- habilidades

## Habilidades que a unidade tem (usáveis agora ou não), na ordem dos botões e das teclas 1, 2...
## Cada uma: {"id", "name", "ap", "desc"}.
func abilities_for(u: BattleUnit) -> Array:
	var list: Array = []
	if u == null:
		return list
	if u.data.has_shield():
		list.append({"id": "parede", "name": "Parede de escudos", "short": "Parede", "ap": shield_wall_ap(u),
			"desc": "+%d%% de defesa (perto e à distância) até o próximo turno dele." % GameData.SHIELD_WALL_BONUS})
	if u.data.has_talent("grito_de_guerra"):
		list.append({"id": "grito", "name": "Grito de guerra", "short": "Grito", "ap": GameData.WAR_CRY_AP,
			"desc": "Ele e os aliados a até %d casas melhoram um passo na moral. Uma vez por batalha." % GameData.WAR_CRY_RANGE})
	return list


func shield_wall_ap(u: BattleUnit) -> int:
	return GameData.SHIELD_WALL_AP - (2 if u.data.has_talent("escudeiro") else 0)


## Por que a habilidade não pode ser usada agora ("" = pode).
func ability_block_reason(u: BattleUnit, id: String) -> String:
	if u == null or u.is_fleeing():
		return "Quem está fugindo não obedece."
	match id:
		"parede":
			if not u.data.has_shield():
				return "Precisa de escudo."
			if u.shield_wall:
				return "A parede já está de pé."
			if u.ap < shield_wall_ap(u):
				return "PA insuficientes (precisa de %d)." % shield_wall_ap(u)
		"grito":
			if not u.data.has_talent("grito_de_guerra"):
				return "Precisa do talento Grito de guerra."
			if u.cried:
				return "Já gritou nesta batalha."
			if u.ap < GameData.WAR_CRY_AP:
				return "PA insuficientes (precisa de %d)." % GameData.WAR_CRY_AP
			if war_cry_targets(u).is_empty():
				return "Ninguém por perto está abalado ou fugindo."
		_:
			return "Habilidade desconhecida."
	return ""


func can_use_ability(u: BattleUnit, id: String) -> bool:
	return ability_block_reason(u, id) == ""


## Quem o grito de guerra alcança: ele mesmo e os aliados a até WAR_CRY_RANGE casas sem moral firme.
func war_cry_targets(u: BattleUnit) -> Array:
	return units.filter(func(o): return o.team == u.team and o.is_alive() \
		and o.morale != GameData.Morale.STEADY \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.WAR_CRY_RANGE)


func use_ability(u: BattleUnit, id: String) -> void:
	if not can_use_ability(u, id):
		return
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	match id:
		"parede":
			u.ap -= shield_wall_ap(u)
			u.set_shield_wall(true)
			_float_text(u, "Parede de escudos!", Color(0.7, 0.85, 1.0), 26.0)
			hud.log_message("%s ergue o escudo e firma os pés (+%d%% de defesa)." % [_name_bb(u), GameData.SHIELD_WALL_BONUS])
		"grito":
			u.ap -= GameData.WAR_CRY_AP
			u.cried = true
			_float_text(u, "Grito de guerra!", Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message("%s solta um [color=#f0d070]grito de guerra[/color]!" % _name_bb(u))
			for o in war_cry_targets(u):
				o.set_morale(o.morale - 1)
				if o != u:
					_float_text(o, "Coragem!", Color(0.6, 0.9, 0.55), 26.0)
				hud.log_message("%s [color=#a0e090]fica %s[/color]." % [_name_bb(o), GameData.MORALE_NAMES[o.morale].to_lower()])
	hud.refresh()
	await get_tree().create_timer(0.35).timeout


func _shoot_arrow(from: BattleUnit, to: BattleUnit) -> void:
	var arrow := Sprite2D.new()
	arrow.texture = PixelArt.arrow_texture()
	arrow.scale = Vector2(3, 3)
	var start := from.position + Vector2(0, -44)
	var finish := to.position + Vector2(0, -40)
	arrow.position = start
	arrow.rotation = (finish - start).angle()
	effects.add_child(arrow)
	var duration := clampf(start.distance_to(finish) / 900.0, 0.12, 0.45)
	var t := create_tween()
	t.tween_property(arrow, "position", finish, duration)
	await t.finished
	arrow.queue_free()


## Texto que sobe e some sobre a unidade. "drop" desce o ponto de partida
## (para não encavalar com o número de dano).
func _float_text(target: BattleUnit, text: String, color: Color, drop := 0.0) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.03))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(240, 30)
	l.position = target.position + Vector2(-120, -128 + drop)
	effects.add_child(l)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 30.0, 0.9)
	t.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)


## Sorteia o que sobra do equipamento dos inimigos (armas, armaduras e elmos).
func _roll_item_loot() -> Array:
	var items: Array = []
	for e in _enemy_roster:
		var enemy: Combatant = e
		for slot in ITEM_DROP_CHANCE:
			var id := enemy.gear(slot)
			if id != "" and rng.randf() < float(ITEM_DROP_CHANCE[slot]):
				items.append(id)
	return items


func _add_xp(c: Combatant, amount: int) -> void:
	_xp[c] = int(_xp.get(c, 0)) + amount


func _name_bb(u: BattleUnit) -> String:
	var color := "#8fc0ff" if u.team == GameData.TEAM_PLAYER else "#ff9a7a"
	return "[color=%s]%s[/color]" % [color, u.data.display_name]


# ------------------------------------------------------------------ fim da batalha

func _count_team(team: int) -> int:
	var n := 0
	for u in units:
		if u.team == team:
			n += 1
	return n


func is_over() -> bool:
	return state == State.ENDED or _retreating \
		or fighting_count(GameData.TEAM_PLAYER) == 0 or fighting_count(GameData.TEAM_ENEMY) == 0


## Classes dos inimigos que saem vivos (ainda em campo ou fugidos): o bando continua com eles.
func _enemies_left() -> Array:
	var left: Array = []
	for u in units + _escaped:
		if u.team == GameData.TEAM_ENEMY and u.is_alive():
			left.append(u.data.class_id)
	return left


func _check_battle_end() -> bool:
	if state == State.ENDED:
		return true
	var players := fighting_count(GameData.TEAM_PLAYER)
	var enemies := fighting_count(GameData.TEAM_ENEMY)
	if not _retreating and players > 0 and enemies > 0:
		return false

	state = State.ENDED
	if current != null:
		current.set_active(false)
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	var survivors := _player_roster.filter(func(c): return c.hp > 0).size()
	if _retreating or players == 0:
		_outcome = GameData.Outcome.RETREAT if survivors > 0 else GameData.Outcome.DEFEAT
	else:
		_outcome = GameData.Outcome.VICTORY

	# Quem caiu pode ter sobrevivido, ferido (a chance depende de quem ficou com o campo).
	var fates: Array = []
	var dead := 0
	for c in _player_roster:
		var merc: Combatant = c
		if merc.hp > 0:
			continue
		if rng.randf() < float(GameData.SURVIVE_CHANCE[_outcome]):
			merc.hp = 1
			var injury := merc.add_random_injury(rng)
			_injured.append(merc.display_name)
			fates.append("%s sobreviveu: %s" % [merc.display_name, Combatant.injury_name(injury)])
		else:
			dead += 1
			fates.append("%s morreu" % merc.display_name)

	var body := ""
	var title := ""
	match _outcome:
		GameData.Outcome.VICTORY:
			title = "VITÓRIA!"
			body = "A companhia venceu em %d rodadas (%d de %d de pé)." % [round_number, players, _player_start]
			if _escaped.any(func(u): return u.team == GameData.TEAM_ENEMY) or enemies < _count_team(GameData.TEAM_ENEMY):
				body += "\nOs inimigos que restavam fugiram."
		GameData.Outcome.RETREAT:
			title = "RECUO"
			if _retreating:
				body = "A companhia recuou na rodada %d." % round_number
			else:
				body = "A companhia debandou na rodada %d." % round_number
		_:
			title = "DERROTA"
			body = "A companhia foi derrotada na rodada %d.\nOs saqueadores ficam com o seu ouro..." % round_number

	if _outcome != GameData.Outcome.DEFEAT:
		# XP: dano e abates contam sempre; quem está em campo numa vitória ganha o bônus.
		var lines: Array = []
		for c in _player_roster:
			var data: Combatant = c
			if data.hp <= 0:
				continue
			if _outcome == GameData.Outcome.VICTORY and units.any(func(u): return u.data == data):
				_add_xp(data, GameData.XP_VICTORY)
			var gained: int = _xp.get(data, 0)
			var levels := data.gain_xp(gained, rng)
			var line := "%s  +%d XP" % [data.display_name, data.xp_with_bonus(gained)]
			if levels > 0:
				line += "  ▲ nível %d!" % data.level
				_promoted.append(data.display_name)
			lines.append(line)
		body += "\n\n" + "\n".join(lines)
	if not fates.is_empty():
		body += "\n\nCaídos: " + ", ".join(fates)
	if campaign and _outcome == GameData.Outcome.VICTORY:
		_loot_items = _roll_item_loot()
		body += "\n\nSaque: %d de ouro" % int(Game.pending_battle.get("loot", 0))
		if not _loot_items.is_empty():
			var names: Array = _loot_items.map(func(id): return GameData.item_name(id))
			body += "\nItens: %s" % ", ".join(names)
	elif _outcome == GameData.Outcome.RETREAT:
		body += "\n\nSem saque desta vez."

	hud.refresh()  # a ficha ao lado mostra o nível novo
	hud.show_end(title, _outcome == GameData.Outcome.VICTORY, body, "Voltar ao mapa" if campaign else "Nova batalha")
	var fled_enemies := _escaped.filter(func(u): return u.team == GameData.TEAM_ENEMY).size()
	print("RESULTADO: %s | rodadas=%d | jogadores_vivos=%d | inimigos_vivos=%d | inimigos_fugiram=%d | feridos=%d | mortos=%d" % [
		["VITORIA", "RECUO", "DERROTA"][_outcome], round_number, survivors, _enemies_left().size(),
		fled_enemies + enemies_fleeing_on_field(), _injured.size(), dead])
	if campaign and autoplay:
		get_tree().create_timer(1.0).timeout.connect(_on_restart_requested)
	elif Game.quit_on_end:
		get_tree().create_timer(0.5, true, false, true).timeout.connect(get_tree().quit)
	return true


func enemies_fleeing_on_field() -> int:
	return units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_fleeing()).size()
