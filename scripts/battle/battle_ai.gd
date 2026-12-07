class_name BattleAI
extends RefCounted
## IA simples dos combates. Usada pelos inimigos, por quem está fugindo e, no modo
## --autoplay, também pela sua companhia.
##
## Em cada turno ela repete, enquanto tiver PA:
##   1. Se está fugindo, corre para a própria borda do mapa (e escapa se já estiver nela).
##   2. Se já pode atacar alguém daqui, ataca o melhor alvo.
##   3. Senão, procura uma casa alcançável de onde consiga atacar e vai para lá.
##   4. Senão, avança na direção do inimigo mais próximo (arqueiros mantêm distância).
## Os caminhos evitam sair de perto de inimigos (zona de controle) e, quando não dá,
## a IA pesa o risco de levar um ataque livre.
## Habilidades: grita (Grito de guerra) no começo se vários aliados por perto vacilam,
## e ergue a Parede de escudos no fim se sobrar PA e houver inimigo por perto.

## Distância (em casas) de um inimigo para valer a pena erguer a parede de escudos.
const SHIELD_WALL_THREAT := 4

var battle: Battle


func _init(owner_battle: Battle) -> void:
	battle = owner_battle


func take_turn(unit: BattleUnit) -> void:
	if not unit.is_fleeing() and _should_war_cry(unit):
		await battle.use_ability(unit, "grito")
	await _fight(unit)
	if battle.is_over() or not unit.is_alive() or not battle.units.has(unit) or unit.is_fleeing():
		return
	if battle.can_use_ability(unit, "parede") and _enemy_within(unit, SHIELD_WALL_THREAT):
		await battle.use_ability(unit, "parede")


func _should_war_cry(unit: BattleUnit) -> bool:
	if not battle.can_use_ability(unit, "grito"):
		return false
	var targets := battle.war_cry_targets(unit)
	return targets.size() >= 2 or targets.any(func(u): return u.is_fleeing())


func _enemy_within(unit: BattleUnit, distance: int) -> bool:
	for e in battle.enemies_of(unit):
		if e.is_alive() and not e.is_fleeing() and BattleGrid.manhattan(e.cell, unit.cell) <= distance:
			return true
	return false


## Ataca e anda enquanto tiver PA (passos 1 a 4 acima).
func _fight(unit: BattleUnit) -> void:
	var interrupted := false
	for _i in 6:
		if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
			return
		if unit.is_fleeing():
			await flee(unit)
			return
		var target := best_target(unit, unit.cell, unit.ap)
		if target != null:
			await battle.perform_attack(unit, target)
			await battle.get_tree().create_timer(0.2).timeout
			continue
		# Quem já foi parado por um ataque livre não tenta andar de novo neste turno.
		if interrupted:
			return
		var attack_path := path_to_attack_position(unit)
		if not attack_path.is_empty():
			await battle.perform_move(unit, attack_path)
			interrupted = unit.cell != attack_path[-1]
			continue
		var approach := path_to_approach(unit)
		if not approach.is_empty():
			await battle.perform_move(unit, approach)
		return


## Melhor alvo atacável a partir de "from_cell", ou null.
func best_target(unit: BattleUnit, from_cell: Vector2i, available_ap: int) -> BattleUnit:
	if available_ap < unit.data.attack_ap() or unit.is_fleeing():
		return null
	var best: BattleUnit = null
	var best_score := -INF
	for e in battle.enemies_of(unit):
		var enemy: BattleUnit = e
		if not battle.reaches(unit, enemy.cell, from_cell):
			continue
		var score := attack_score(unit, enemy, from_cell)
		if score > best_score:
			best_score = score
			best = enemy
	return best


## Dano esperado, com bônus por chance de derrubar o alvo.
func attack_score(unit: BattleUnit, target: BattleUnit, from_cell: Vector2i) -> float:
	var chance := battle.hit_chance(unit, target, from_cell) / 100.0
	var avg_dmg := battle.expected_damage(unit, target)
	var score := chance * avg_dmg
	if avg_dmg >= target.data.hp:
		score += 12.0 * chance
	if target.data.weapon()["ranged"]:
		score += 1.5  # arqueiros frágeis são alvos preferidos
	if target.is_fleeing():
		score *= 0.6  # quem foge já não ameaça ninguém
	return score


## Caminho até a melhor casa de onde dá para atacar ainda neste turno.
func path_to_attack_position(unit: BattleUnit) -> Array:
	var w := unit.data.weapon()
	var max_steps := floori((unit.ap - unit.data.attack_ap()) / float(GameData.MOVE_COST))
	if max_steps <= 0:
		return []
	var flood := battle.grid.flood(unit.cell, max_steps, battle.occupied_cells(unit), battle.zoc_cells(unit))
	var best_cell := unit.cell
	var best_score := -INF
	for c in flood:
		var cell: Vector2i = c
		if cell == unit.cell:
			continue
		var steps: int = flood[c]["dist"]
		var danger := _adjacent_enemies(unit, cell)
		var risk := _risk_of(unit, flood, cell)
		for e in battle.enemies_of(unit):
			var enemy: BattleUnit = e
			if not battle.reaches(unit, enemy.cell, cell):
				continue
			# Se um ataque livre parar o caminho no meio, o ataque planejado não acontece.
			var score: float = attack_score(unit, enemy, cell) * float(risk["p_pass"]) - float(risk["damage"]) * 0.7 - steps * 0.3
			if w["ranged"]:
				score -= danger * 4.0
			if score > best_score:
				best_score = score
				best_cell = cell
	if best_cell == unit.cell:
		return []
	return BattleGrid.path_to(flood, best_cell)


## Caminho para se aproximar dos inimigos.
func path_to_approach(unit: BattleUnit) -> Array:
	var max_steps := floori(unit.ap / float(GameData.MOVE_COST))
	if max_steps <= 0:
		return []
	var sources: Array = []
	for e in battle.enemies_of(unit):
		sources.append(e.cell)
	if sources.is_empty():
		return []
	var field := battle.grid.distance_field(sources)
	# Arqueiros param a ~4 casas; lanças ficam a 2 (atrás da linha de frente).
	var w := unit.data.weapon()
	var ideal: int = 4 if w["ranged"] else unit.data.max_range()
	var flood := battle.grid.flood(unit.cell, max_steps, battle.occupied_cells(unit), battle.zoc_cells(unit))
	var best_cell := unit.cell
	var best_score := _approach_score(field, unit.cell, ideal)
	for c in flood:
		var cell: Vector2i = c
		var steps: int = flood[c]["dist"]
		var risk := _risk_of(unit, flood, cell)
		var score := _approach_score(field, cell, ideal) + steps * 0.05
		score += float(risk["damage"]) * 0.3 + (1.0 - float(risk["p_pass"])) * 3.0
		if score < best_score - 0.001:
			best_score = score
			best_cell = cell
	if best_cell == unit.cell:
		return []
	return BattleGrid.path_to(flood, best_cell)


## Fuga: corre para a própria borda; quem começa o turno nela escapa da batalha.
func flee(unit: BattleUnit) -> void:
	var edge := battle.flee_edge_x(unit.team)
	if unit.cell.x == edge:
		await battle.escape(unit)
		return
	var max_steps := floori(unit.ap / float(GameData.MOVE_COST))
	if max_steps <= 0:
		return
	var flood := battle.grid.flood(unit.cell, max_steps, battle.occupied_cells(unit), battle.zoc_cells(unit))
	var best_cell := unit.cell
	var best_score := _flee_score(unit, unit.cell, edge, 0, 0)
	for c in flood:
		var cell: Vector2i = c
		var score := _flee_score(unit, cell, edge, flood[c]["dist"], int(flood[c].get("risk", 0)))
		if score < best_score - 0.001:
			best_score = score
			best_cell = cell
	if best_cell != unit.cell:
		await battle.perform_move(unit, BattleGrid.path_to(flood, best_cell))


func _flee_score(unit: BattleUnit, cell: Vector2i, edge: int, steps: int, risk: int) -> float:
	return absi(cell.x - edge) * 3.0 + risk * 4.0 + _adjacent_enemies(unit, cell) * 2.0 + steps * 0.05


## Risco do caminho até "cell" (só calcula de verdade se o caminho sair de zona de controle).
func _risk_of(unit: BattleUnit, flood: Dictionary, cell: Vector2i) -> Dictionary:
	if int(flood[cell].get("risk", 0)) == 0:
		return {"p_pass": 1.0, "damage": 0.0}
	return battle.path_risk(unit, BattleGrid.path_to(flood, cell))


func _approach_score(field: Dictionary, cell: Vector2i, ideal: int) -> float:
	if not field.has(cell):
		return INF
	var d: int = field[cell]
	return absf(float(d - ideal))


func _adjacent_enemies(unit: BattleUnit, cell: Vector2i) -> int:
	var n := 0
	for e in battle.enemies_of(unit):
		if BattleGrid.manhattan(e.cell, cell) == 1:
			n += 1
	return n
