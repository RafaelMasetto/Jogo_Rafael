extends Node
## Teste automático das regras de combate: linha de visão, zona de controle,
## moral, ferimentos, escudos e armas de duas mãos, talentos e o resultado de recuar
## (no mapa-mundo).
##
## Rodar (usa uma pasta de saves separada, nunca os saves de verdade):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/combat_test.tscn

var _failures: Array = []
var _checks := 0
var _rng := RandomNumberGenerator.new()
var _battles: Array = []


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	_rng.seed = 5
	_test_line_of_sight()
	_test_zone_of_control()
	_test_morale()
	_test_injuries()
	_test_shields()
	_test_talents()
	_test_races()
	_test_race_movement()
	_test_campaign_results()
	for b in _battles:
		b.free()
	if _failures.is_empty():
		print("TESTE COMBATE: PASSOU (%d verificações)" % _checks)
		get_tree().quit(0)
	else:
		print("TESTE COMBATE: FALHOU")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


## Campo vazio (12x8), sem cena: só para testar as regras.
func _make_battle(rocks: Array = []) -> Battle:
	var b := Battle.new()
	b.grid = BattleGrid.new()
	b.add_child(b.grid)
	b.grid.width = Battle.MAP_W
	b.grid.height = Battle.MAP_H
	for c in rocks:
		b.grid.blocked[c] = true
		b.grid.obstacles[c] = "pedra"
	_battles.append(b)
	return b


## Combatente com atributos fixos (sem a variação aleatória da classe).
func _add_unit(b: Battle, class_id: String, team: int, cell: Vector2i) -> BattleUnit:
	var c := Combatant.create(class_id, _rng, team == GameData.TEAM_ENEMY)
	c.melee_skill = 60
	c.ranged_skill = 70
	c.melee_defense = 10
	c.ranged_defense = 10
	c.resolve = 40
	c.max_hp = 40
	c.hp = 40
	var u := BattleUnit.new()
	b.add_child(u)
	u.setup(c, team, cell, Vector2.ZERO)
	b.units.append(u)
	return u


static func _sorted(cells: Array) -> Array:
	var copy := cells.duplicate()
	copy.sort_custom(func(a, b): return a.x < b.x or (a.x == b.x and a.y < b.y))
	return copy


# ------------------------------------------------------------------ linha de visão

func _test_line_of_sight() -> void:
	var b := _make_battle()
	var g := b.grid
	_check(g.line_cells(Vector2i(0, 0), Vector2i(4, 0)) == [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "linha reta passa pelas casas do meio")
	_check(g.line_cells(Vector2i(0, 0), Vector2i(2, 2)) == [Vector2i(1, 1)], "diagonal passa pela casa do meio")
	_check(g.line_cells(Vector2i(0, 0), Vector2i(1, 1)).is_empty(), "raspar o canto não conta")
	var symmetric := true
	for i in 60:
		var a := Vector2i(_rng.randi_range(0, 11), _rng.randi_range(0, 7))
		var c := Vector2i(_rng.randi_range(0, 11), _rng.randi_range(0, 7))
		if _sorted(g.line_cells(a, c)) != _sorted(g.line_cells(c, a)):
			symmetric = false
	_check(symmetric, "linha de visão é igual nos dois sentidos")

	var archer := _add_unit(b, "arqueiro", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var target := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(5, 3))
	_check(b.reaches(archer, target.cell, archer.cell), "arco alcança alvo a 3 casas com caminho livre")
	var base := b.hit_chance(archer, target, archer.cell)
	_check(base == 70 - 10 + 0, "chance base do arco (sem distância extra nem cobertura): %d" % base)
	var blocker := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(3, 3))
	_check(b.reaches(archer, target.cell, archer.cell), "gente no caminho não bloqueia a flecha")
	_check(b.hit_chance(archer, target, archer.cell) == base - GameData.COVER_PENALTY, "gente no caminho tira 10%")
	b.units.erase(blocker)
	b.grid.blocked[Vector2i(4, 3)] = true
	_check(not b.reaches(archer, target.cell, archer.cell), "pedra no caminho bloqueia a flecha")
	_check(not b.can_attack(archer, target, archer.cell), "sem linha de visão, sem ataque")
	var spear := _add_unit(b, "lanceiro", GameData.TEAM_PLAYER, Vector2i(6, 1))
	var foe := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(6, 3))
	_check(b.reaches(spear, foe.cell, spear.cell), "lança alcança 2 casas por cima de casa livre")
	b.grid.blocked[Vector2i(6, 2)] = true
	_check(not b.reaches(spear, foe.cell, spear.cell), "lança não atravessa pedra")


# ------------------------------------------------------------------ zona de controle

func _test_zone_of_control() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(5, 3))
	var axe := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(6, 3))
	var bow := _add_unit(b, "atirador", GameData.TEAM_ENEMY, Vector2i(5, 4))
	_check(b.zoc_threats(merc, merc.cell) == [axe], "só o inimigo de corpo a corpo colado ameaça (arco não)")
	var risk := b.path_risk(merc, [Vector2i(4, 3), Vector2i(3, 3)])
	var chance: int = b.hit_chance(axe, merc, axe.cell)
	_check(risk["threats"].size() == 1 and risk["threats"][0][0] == axe and risk["threats"][0][1] == chance, "previsão mostra quem ataca e a chance")
	_check(risk["risky"] == [Vector2i(4, 3)], "só o primeiro passo é arriscado")
	_check(absf(risk["p_pass"] - (1.0 - chance / 100.0)) < 0.0001, "chance de passar = 1 - chance de acerto")
	axe.set_morale(GameData.Morale.FLEEING)
	_check(b.zoc_threats(merc, merc.cell).is_empty(), "quem foge não tem zona de controle")
	axe.set_morale(GameData.Morale.STEADY)
	b.units.erase(bow)

	# Caminho que desvia: de (2,2) até (4,2) há um atalho colado no inimigo em (3,3).
	var b2 := _make_battle()
	var walker := _add_unit(b2, "espadachim", GameData.TEAM_PLAYER, Vector2i(2, 2))
	_add_unit(b2, "saqueador", GameData.TEAM_ENEMY, Vector2i(3, 3))
	var danger := b2.zoc_cells(walker)
	var plain := b2.grid.flood(walker.cell, 4, b2.occupied_cells(walker))
	var safe := b2.grid.flood(walker.cell, 4, b2.occupied_cells(walker), danger)
	_check(plain[Vector2i(4, 2)]["dist"] == 2, "sem desviar, o caminho tem 2 passos")
	_check(safe[Vector2i(4, 2)]["risk"] == 0 and safe[Vector2i(4, 2)]["dist"] == 4, "desviando, 4 passos sem ataque livre")
	var path := BattleGrid.path_to(safe, Vector2i(4, 2))
	_check(path.size() == 4 and path[-1] == Vector2i(4, 2) and b2.path_risk(walker, path)["threats"].is_empty(), "o caminho desviado não passa por zona de controle")
	var short := b2.grid.flood(walker.cell, 2, b2.occupied_cells(walker), danger)
	_check(short[Vector2i(4, 2)]["risk"] == 1 and short[Vector2i(4, 2)]["dist"] == 2, "sem PA para desviar, o atalho tem risco 1")
	var ok_path := true
	for c in safe:
		var p := BattleGrid.path_to(safe, c)
		if p.size() != int(safe[c]["dist"]):
			ok_path = false
		for i in p.size():
			var prev: Vector2i = walker.cell if i == 0 else p[i - 1]
			if BattleGrid.manhattan(prev, p[i]) != 1:
				ok_path = false
	_check(ok_path, "todos os caminhos desviados andam casa a casa")


# ------------------------------------------------------------------ moral

func _test_morale() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(2, 2))
	var foe := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(8, 5))
	_check(b.morale_chance(merc, 30) == 70, "moral: Determinação 40 + 30 = 70%")
	foe.cell = Vector2i(3, 2)
	_check(b.morale_chance(merc, 30) == 65, "inimigo colado: -5")
	var friend := _add_unit(b, "lanceiro", GameData.TEAM_PLAYER, Vector2i(2, 3))
	# Agora são 2 contra 1: +5 de vantagem e +5 do aliado colado.
	_check(b.morale_chance(merc, 30) == 75, "aliado colado e vantagem numérica ajudam: %d" % b.morale_chance(merc, 30))
	_check(b.morale_chance(foe, 30) == 70 - 5 - 5, "o lado em desvantagem tem moral pior")

	var base_attack := b.hit_chance(merc, foe, merc.cell)
	merc.set_morale(GameData.Morale.SHAKEN)
	_check(b.hit_chance(merc, foe, merc.cell) == base_attack - 10, "abalado acerta 10% menos")
	merc.set_morale(GameData.Morale.STEADY)
	foe.set_morale(GameData.Morale.FLEEING)
	_check(b.hit_chance(merc, foe, merc.cell) == base_attack + 20, "quem foge é acertado 20% mais fácil")
	_check(b.fighting_count(GameData.TEAM_ENEMY) == 0 and b.is_over(), "inimigos todos fugindo encerram a luta")
	_check(not b.can_attack(foe, merc, foe.cell), "quem foge não ataca")
	foe.set_morale(GameData.Morale.STEADY)
	friend.cell = Vector2i(3, 3)  # colado no inimigo: ajuda no cerco
	_check(b.surround_bonus(merc, foe) == 10, "aliado colado no alvo dá cerco")
	friend.set_morale(GameData.Morale.FLEEING)
	_check(b.surround_bonus(merc, foe) == 0 and b.fighting_count(GameData.TEAM_PLAYER) == 1, "aliado fugindo não ajuda nem conta como lutando")
	_check(b.flee_edge_x(GameData.TEAM_PLAYER) == 0 and b.flee_edge_x(GameData.TEAM_ENEMY) == Battle.MAP_W - 1, "cada lado foge pela sua borda")


# ------------------------------------------------------------------ ferimentos

func _test_injuries() -> void:
	var m := Combatant.create("espadachim", _rng, false)
	var attack := m.melee_skill
	m.add_injury("braco", "melee_skill", -10, 3.0)
	_check(m.melee_skill == attack - 10 and m.has_injury("braco"), "braço ferido tira 10 de Ataque")
	_check(m.tick_injuries(2.0).is_empty() and m.melee_skill == attack - 10, "ainda não sarou")
	var healed := m.tick_injuries(1.5)
	_check(healed == ["Braço ferido"] and m.melee_skill == attack and m.injuries.is_empty(), "sarou e devolveu o Ataque")

	var full := m.max_hp
	m.hp = full
	m.add_injury("costelas", "max_hp", -8, 1.0)
	_check(m.max_hp == full - 8 and m.hp == full - 8, "costelas: vida máxima cai e a vida acompanha")
	m.tick_injuries(1.0)
	_check(m.max_hp == full and m.hp == full - 8, "ao sarar, a vida máxima volta (a vida se cura com o tempo)")

	m.add_injury("x", "display_name", -5, 2.0)
	_check(m.injuries.is_empty(), "ferimento em atributo não permitido é ignorado")

	var ids := {}
	for i in GameData.INJURIES.size():
		ids[m.add_random_injury(_rng)] = true
	_check(ids.size() == GameData.INJURIES.size(), "ferimentos sorteados não se repetem enquanto houver outros")

	var d := m.to_dict()
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(d)))
	_check(loaded != null and loaded.injuries.size() == m.injuries.size() and loaded.melee_skill == m.melee_skill, "ferimentos vão e voltam do save")
	_check(loaded.resolve == m.resolve, "Determinação vai e volta do save")
	loaded.tick_injuries(99.0)
	m.tick_injuries(99.0)
	_check(loaded.to_dict() == m.to_dict(), "carregado e original saram igual")

	var old := m.to_dict()
	old.erase("resolve")
	old.erase("injuries")
	var migrated := Combatant.from_dict(old)
	_check(migrated.resolve == int(GameData.CLASSES["espadachim"]["resolve"]), "save antigo sem Determinação usa a da classe")
	var bad := m.to_dict()
	bad["injuries"] = [{"id": "braco", "stat": "hire_price", "amount": -10, "days_left": 3}, "lixo"]
	_check(Combatant.from_dict(bad).injuries.is_empty(), "ferimento inválido no save é descartado")


# ------------------------------------------------------------------ escudos e duas mãos

func _test_shields() -> void:
	# Equipar: escudo só com arma de uma mão; arma de duas mãos manda o escudo para a bagagem.
	Game.debug_seed = 31
	Game.new_campaign()
	var m: Combatant = Game.company[0]  # espadachim
	_check(m.shield_id == "escudo", "espadachim começa com escudo")
	_check(m.defense(false) == m.melee_defense + 10 and m.defense(true) == m.ranged_defense + 10, "escudo de madeira: +10 nas duas defesas")
	Game.stash.clear()
	Game.stash.append("espadao")
	_check(Game.equip_from_stash(m, 0), "empunhar o espadão")
	_check(m.weapon_id == "espadao" and not m.has_shield() and Game.stash.has("escudo") and Game.stash.has("espada"),
		"arma de duas mãos manda o escudo para a bagagem")
	_check(not m.can_equip("escudo") and not Game.equip_from_stash(m, Game.stash.find("escudo")) and Game.stash.has("escudo"),
		"sem mão livre para o escudo")
	_check(m.equip_block_reason("escudo") != "" and m.equip_block_reason("cota") == "", "motivo aparece só para o escudo")
	_check(Game.equip_from_stash(m, Game.stash.find("espada")) and Game.equip_from_stash(m, Game.stash.find("escudo")) and m.shield_id == "escudo",
		"de volta à espada, o escudo volta")
	_check(Game.unequip_to_stash(m, "shield") and not m.has_shield() and Game.stash.has("escudo"), "tirar o escudo")
	_check(GameData.item_summary("escudo").begins_with("defesa +10") and GameData.item_summary("espadao").ends_with("duas mãos"),
		"resumo do escudo e da arma de duas mãos")

	# Na batalha: escudo, parede de escudos e o machado de guerra que racha escudos.
	var b := _make_battle()
	var guard := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(4, 3))
	var foe := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(5, 3))
	foe.data.shield_id = ""
	foe.data.weapon_id = "machado"
	var with_shield := b.hit_chance(foe, guard, foe.cell)
	guard.data.shield_id = ""
	var no_shield := b.hit_chance(foe, guard, foe.cell)
	_check(no_shield - with_shield == 10, "escudo tira 10%% do acerto inimigo (%d vs %d)" % [with_shield, no_shield])
	_check(b.abilities_for(guard).is_empty(), "sem escudo, sem parede")
	guard.data.shield_id = "escudo"
	_check(b.abilities_for(guard).size() == 1 and b.can_use_ability(guard, "parede"), "com escudo, pode erguer a parede")
	guard.set_shield_wall(true)
	_check(b.hit_chance(foe, guard, foe.cell) == with_shield - GameData.SHIELD_WALL_BONUS, "parede de escudos: mais 15%")
	_check(not b.can_use_ability(guard, "parede"), "a parede não sobe duas vezes")
	foe.data.weapon_id = "machado_guerra"
	var cracked := b.hit_chance(foe, guard, foe.cell)
	guard.data.shield_id = ""
	guard.set_shield_wall(false)
	_check(cracked == b.hit_chance(foe, guard, foe.cell), "machado de guerra: escudo e parede não contam")
	guard.data.shield_id = "escudo"
	guard.ap = 3
	_check(not b.can_use_ability(guard, "parede"), "sem PA, sem parede")
	guard.data.talents.append("escudeiro")
	_check(b.shield_wall_ap(guard) == GameData.SHIELD_WALL_AP - 2 and b.can_use_ability(guard, "parede"), "escudeiro: parede mais barata")
	_check(guard.data.shield_defense(false) == 15 and guard.data.shield_defense(true) == 15, "escudeiro: escudo defende 50% mais")
	guard.set_shield_wall(true)
	guard.set_morale(GameData.Morale.FLEEING)
	_check(not guard.shield_wall and not b.can_use_ability(guard, "parede"), "quem foge larga a parede")

	# Peso do escudo e PA das armas de duas mãos.
	var c := Combatant.create("espadachim", _rng, false)
	var initiative := c.current_initiative()
	c.unequip("shield")
	_check(c.current_initiative() == initiative + 4, "o escudo de madeira pesa 4 na iniciativa")
	c.weapon_id = "machado_guerra"
	c.talents.append("forca_bruta")
	_check(c.attack_ap() == int(GameData.WEAPONS["machado_guerra"]["ap"]) - 1, "força bruta: duas mãos custam 1 PA a menos")
	c.weapon_id = "machado"
	_check(c.attack_ap() == int(GameData.WEAPONS["machado"]["ap"]), "força bruta não vale para arma de uma mão")
	c.weapon_id = "arco"
	_check(c.attack_ap() == int(GameData.WEAPONS["arco"]["ap"]), "força bruta não vale para arco")


# ------------------------------------------------------------------ talentos

func _test_talents() -> void:
	var m := Combatant.create("arqueiro", _rng, false)
	_check(m.talent_points == 0 and not m.can_learn_talent("robusto"), "nível 1: sem pontos de talento")
	m.gain_xp(100, _rng)
	_check(m.level == 2 and m.talent_points == 1, "cada nível dá 1 ponto de talento")
	_check(not m.can_learn_talent("sentinela"), "talento de nível 4 fica trancado no nível 2")
	var hp := m.max_hp
	_check(m.learn_talent("robusto") and m.max_hp == hp + 10 and m.hp == hp + 10 and m.talent_points == 0, "robusto: +10 de vida")
	_check(not m.learn_talent("aprendiz"), "sem pontos, não aprende")
	_check(not m.missing_talents().has("robusto") and m.missing_talents().size() == GameData.TALENTS.size() - 1, "aprendido sai da lista")
	var fearless := Combatant.create("lanceiro", _rng, false)
	fearless.level = 4
	fearless.talent_points = 1
	var resolve := fearless.resolve
	_check(fearless.learn_talent("destemido") and fearless.resolve == resolve + 10, "destemido: +10 de Determinação")

	var a := Combatant.create("arqueiro", _rng, false, "elfo")  # elfo: sem o bônus dos humanos
	a.talents.append("aprendiz")
	a.gain_xp(50, _rng)
	_check(a.xp == 60, "aprendiz: 20% a mais de XP")
	var human_apprentice := Combatant.create("arqueiro", _rng, false)
	human_apprentice.talents.append("aprendiz")
	human_apprentice.gain_xp(50, _rng)
	_check(human_apprentice.xp == 65, "humano aprendiz: 20% + 10% (Versátil) a mais de XP")
	var heavy := Combatant.create("espadachim", _rng, false)
	heavy.talents.append("costas_largas")
	_check(heavy.current_initiative() == heavy.initiative - int(heavy.gear_weight() / 2.0), "costas largas: o peso tira só metade")

	# Save: talentos vão e voltam; saves antigos ganham pontos pelos níveis já subidos.
	m.talent_points = 1
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(loaded.talents == ["robusto"] and loaded.talent_points == 1 and loaded.max_hp == m.max_hp, "talentos vão e voltam do save")
	var old := m.to_dict()
	old.erase("talents")
	old.erase("talent_points")
	old["level"] = 4
	var migrated := Combatant.from_dict(old)
	_check(migrated.talent_points == 3 and migrated.talents.is_empty(), "save antigo: 1 ponto por nível já subido")
	var bad := m.to_dict()
	bad["talents"] = ["robusto", "robusto", "voar", 3]
	_check(Combatant.from_dict(bad).talents == ["robusto"], "talentos repetidos ou desconhecidos são descartados")
	var two := m.to_dict()
	two["weapon_id"] = "espadao"
	two["shield_id"] = "escudo"
	_check(Combatant.from_dict(two).shield_id == "", "save com escudo e arma de duas mãos perde o escudo")
	var sw := Combatant.create("espadachim", _rng, false)
	sw.shield_id = ""
	var battle_init := sw.current_initiative()
	var sd := sw.to_dict()
	sd.erase("shield_id")
	var upgraded := Combatant.from_dict(sd)
	_check(upgraded.shield_id == "escudo" and upgraded.current_initiative() == battle_init,
		"save antigo: espadachim ganha o escudo e a iniciativa na batalha fica igual")

	# Na batalha.
	var b := _make_battle()
	var archer := _add_unit(b, "arqueiro", GameData.TEAM_PLAYER, Vector2i(0, 3))
	var target := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(5, 3))
	target.data.shield_id = ""
	_add_unit(b, "lanceiro", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var base := b.hit_chance(archer, target, archer.cell)
	_check(b.distance_penalty(archer, 5) == 10 and b.cover_count(archer, target, archer.cell, target.cell) == 1, "distância 5 e um aliado no caminho")
	archer.data.talents.append("tiro_por_cima")
	_check(b.hit_chance(archer, target, archer.cell) == base + GameData.COVER_PENALTY, "tiro por cima: quem está no caminho não atrapalha")
	archer.data.talents.append("olho_de_aguia")
	_check(b.hit_chance(archer, target, archer.cell) == base + GameData.COVER_PENALTY + 5, "olho de águia: metade da perda pela distância")
	_check(archer.data.max_range() == 7 and b.in_range(archer, Vector2i(7, 3), archer.cell), "olho de águia: arco alcança 1 casa a mais")

	var runner := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(6, 5))
	var watcher := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(6, 6))
	var normal := b.hit_chance(watcher, runner, watcher.cell)
	_check(b.hit_chance(watcher, runner, watcher.cell, Battle.NO_CELL, true) == normal, "ataque livre sem talentos: mesma chance")
	runner.data.talents.append("pes_ligeiros")
	_check(b.hit_chance(watcher, runner, watcher.cell, Battle.NO_CELL, true) == normal - GameData.FREE_ATTACK_DODGE, "pés ligeiros: ataque livre acerta menos")
	_check(b.hit_chance(watcher, runner, watcher.cell) == normal, "pés ligeiros não vale para ataque comum")
	watcher.data.talents.append("sentinela")
	_check(b.hit_chance(watcher, runner, watcher.cell, Battle.NO_CELL, true) == normal - GameData.FREE_ATTACK_DODGE + GameData.FREE_ATTACK_SENTINEL,
		"sentinela: ataque livre acerta mais")
	var risk := b.path_risk(runner, [Vector2i(7, 5)])
	_check(risk["threats"][0][1] == normal - GameData.FREE_ATTACK_DODGE + GameData.FREE_ATTACK_SENTINEL, "a previsão do caminho usa os talentos do ataque livre")

	watcher.data.talents.append("executor")
	var full_dmg := b.damage_range(watcher, runner)
	runner.data.hp = int(runner.data.max_hp / 2.0) - 1
	var low_dmg := b.damage_range(watcher, runner)
	_check(low_dmg.y > full_dmg.y and is_equal_approx(b.damage_mult(watcher, runner), 1.0 + GameData.EXECUTIONER_BONUS), "executor: mais dano em quem está mal")

	runner.data.talents.append("destemido")
	runner.set_morale(GameData.Morale.SHAKEN)
	b.morale_check(runner, -500)
	_check(runner.morale == GameData.Morale.SHAKEN, "destemido nunca foge")

	# Grito de guerra: só com o talento, alguém abalado perto e uma vez por batalha.
	var leader := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(9, 1))
	_check(b.ability_block_reason(leader, "grito") != "" and b.abilities_for(leader).size() == 1, "sem o talento, sem grito")
	leader.data.talents.append("grito_de_guerra")
	_check(b.abilities_for(leader).size() == 2 and not b.can_use_ability(leader, "grito"), "com o talento, mas ninguém abalado perto")
	var scared := _add_unit(b, "lanceiro", GameData.TEAM_PLAYER, Vector2i(9, 3))
	scared.set_morale(GameData.Morale.FLEEING)
	_check(b.can_use_ability(leader, "grito") and b.war_cry_targets(leader) == [scared], "aliado fugindo a 2 casas: pode gritar")
	scared.cell = Vector2i(9, 5)
	_check(not b.can_use_ability(leader, "grito"), "a 4 casas o grito não alcança")
	scared.cell = Vector2i(9, 3)
	leader.cried = true
	_check(not b.can_use_ability(leader, "grito"), "só um grito por batalha")


# ------------------------------------------------------------------ resultado no mapa

# ------------------------------------------------------------------ raças

func _test_races() -> void:
	# Ficha: título, preço de tabela e equipamento.
	var dwarf := Combatant.create("espadachim", _rng, false, "anao")
	var human := Combatant.create("espadachim", _rng, false)
	_check(dwarf.full_title() == "Espadachim anão" and human.full_title() == "Espadachim", "título com a raça (humano: só o ofício)")
	_check(Combatant.base_price("espadachim", "humano") == 120 and Combatant.base_price("espadachim", "centauro") == 204,
		"preço de tabela multiplica pela raça")
	_check(Combatant.create("lanceiro", _rng, false, "raça_que_não_existe").race_id == "humano", "raça desconhecida vira humano")
	human.equip("cota")
	dwarf.equip("cota")
	human.equip("elmo")
	dwarf.equip("elmo")
	_check(dwarf.total_armor() == human.total_armor() + GameData.THICK_SKIN_ARMOR, "couro grosso: anão tem +1 de armadura")
	_check(human.xp_with_bonus(100) == 110 and dwarf.xp_with_bonus(100) == 100, "versátil: humano ganha 10% a mais de XP")

	# Alados: a cota da classe vira couro (para voar); com armadura pesada não voam.
	var bird := Combatant.create("espadachim", _rng, false, "alado")
	_check(bird.body_id == "couro" and bird.can_fly(), "alado espadachim vem de couro e voa")
	bird.equip("cota")
	_check(not bird.can_fly(), "alado de cota não voa")
	bird.equip("gibao")
	_check(bird.can_fly(), "alado de gibão voa")
	_check(not dwarf.can_fly(), "só alado voa")

	# Atributos: na média, a raça soma o que a tabela diz (cada um varia ±10%).
	var sums := {"humano": [0, 0, 0], "anao": [0, 0, 0], "elfo": [0, 0, 0]}
	var n := 300
	for race_id in sums:
		for i in n:
			var m := Combatant.create("lanceiro", _rng, false, race_id)
			sums[race_id][0] += m.resolve
			sums[race_id][1] += m.ranged_skill
			sums[race_id][2] += m.hire_price
	var resolve_gap: float = (sums["anao"][0] - sums["humano"][0]) / float(n)
	var aim_gap: float = (sums["elfo"][1] - sums["humano"][1]) / float(n)
	_check(absf(resolve_gap - 15.0) < 3.0, "anões: +15 de Determinação na média (%.1f)" % resolve_gap)
	_check(absf(aim_gap - 10.0) < 3.0, "elfos: +10 de Pontaria na média (%.1f)" % aim_gap)
	_check(sums["elfo"][2] > sums["humano"][2] * 1.4, "elfos custam bem mais que humanos")

	# Filho do bosque: árvore não bloqueia a flecha do elfo; pedra bloqueia.
	var b := _make_battle()
	b.grid.blocked[Vector2i(4, 3)] = true
	b.grid.obstacles[Vector2i(4, 3)] = "arvore"
	var archer := _add_unit(b, "arqueiro", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var target := _add_unit(b, "saqueador", GameData.TEAM_ENEMY, Vector2i(6, 3))
	_check(not b.reaches(archer, target.cell, archer.cell), "árvore bloqueia a flecha do humano")
	archer.data.race_id = "elfo"
	_check(b.reaches(archer, target.cell, archer.cell), "árvore não bloqueia a flecha do elfo")
	b.grid.obstacles[Vector2i(4, 3)] = "pedra"
	_check(not b.reaches(archer, target.cell, archer.cell), "pedra bloqueia a flecha do elfo")


func _test_race_movement() -> void:
	# Galope: 2 casas de graça no começo do turno.
	var b := _make_battle()
	var horse := _add_unit(b, "lanceiro", GameData.TEAM_PLAYER, Vector2i(2, 2))
	horse.data.race_id = "centauro"
	var other := _add_unit(b, "espadachim", GameData.TEAM_PLAYER, Vector2i(0, 0))
	horse.ap = horse.data.max_ap
	horse.free_steps = b.gallop_steps(horse)
	b.turn_queue = [other]
	_check(horse.free_steps == 2 and b.gallop_steps(other) == 0, "só centauro galopa")
	_check(b.move_steps(horse, 9) == 6 and b.move_steps(other, 9) == 4, "centauro anda 6 casas com 9 PA (humano 4)")
	_check(b.move_cost(horse, 2) == 0 and b.move_cost(horse, 3) == 2, "as 2 primeiras casas não custam PA")
	_check(b.move_flood(horse, b.move_steps(horse, horse.ap)).has(Vector2i(8, 2)), "galope alcança 6 casas")
	_check(b._can_wait(horse), "centauro parado ainda pode esperar")
	b._pay_step(horse)
	_check(horse.free_steps == 1 and horse.ap == 9, "1º passo sai de graça")
	_check(not b._can_wait(horse), "depois de andar de graça, não pode mais esperar")
	b._pay_step(horse)
	b._pay_step(horse)
	_check(horse.free_steps == 0 and horse.ap == 7, "3º passo já custa 2 PA")
	horse.ap = 1
	_check(not b.can_pay_step(horse), "sem casa grátis e sem PA, não anda")

	# Voo: uma parede de pedras na coluna 3 separa o campo.
	var rocks: Array = []
	for y in Battle.MAP_H:
		rocks.append(Vector2i(3, y))
	var b2 := _make_battle(rocks)
	var bird := _add_unit(b2, "lanceiro", GameData.TEAM_PLAYER, Vector2i(2, 3))
	bird.data = Combatant.create("lanceiro", _rng, false, "alado")
	var walker := _add_unit(b2, "lanceiro", GameData.TEAM_PLAYER, Vector2i(2, 5))
	var friend := _add_unit(b2, "espadachim", GameData.TEAM_PLAYER, Vector2i(5, 3))
	bird.ap = 9
	walker.ap = 9
	var fly := b2.move_flood(bird, b2.move_steps(bird, bird.ap))
	var walk := b2.move_flood(walker, b2.move_steps(walker, walker.ap))
	_check(fly.has(Vector2i(4, 3)) and not walk.has(Vector2i(4, 3)), "alado voa por cima da parede de pedras; quem anda não passa")
	_check(not fly.has(Vector2i(3, 3)), "alado não pousa em cima da pedra")
	_check(BattleGrid.path_to(fly, Vector2i(4, 3)) == [Vector2i(3, 3), Vector2i(4, 3)], "o caminho do voo passa pela pedra")
	_check(fly.has(Vector2i(6, 3)) and not fly.has(friend.cell), "voa por cima de um aliado, mas não pousa nele")
	_check(b2._landing_path(bird, [Vector2i(3, 3)]).is_empty(), "voo que terminaria na pedra é cortado")
	bird.ap = 2
	_check(b2._landing_path(bird, [Vector2i(3, 3), Vector2i(4, 3)]).is_empty(), "sem PA para chegar ao outro lado, não decola")
	var field_fly := b2.grid.distance_field([Vector2i(6, 3)], true)
	var field_walk := b2.grid.distance_field([Vector2i(6, 3)])
	_check(int(field_fly.get(Vector2i(2, 3), -1)) == 4 and not field_walk.has(Vector2i(2, 3)), "a IA mede a distância por cima das pedras para quem voa")
	bird.data.equip("cota")
	bird.ap = 9
	_check(not b2.move_flood(bird, b2.move_steps(bird, bird.ap)).has(Vector2i(4, 3)), "alado de cota não voa por cima")


func _pending_for(party: EnemyParty) -> Dictionary:
	return {"party_id": party.id, "party_name": party.display_name, "enemies": party.army.duplicate(),
		"tier": party.tier, "terrain": "campo", "loot": 77, "battle_seed": 1}


func _test_campaign_results() -> void:
	Game.debug_seed = 21
	Game.new_campaign()
	var party: EnemyParty = Game.world.parties[0]
	var gold := Game.gold
	var dead: Combatant = Game.company[0]
	var hurt: Combatant = Game.company[1]
	var size := Game.company.size()
	dead.hp = 0
	hurt.hp = 1
	hurt.add_random_injury(_rng)
	party.mode = EnemyParty.Mode.CHASE
	Game.pending_battle = _pending_for(party)
	Game.finish_battle(GameData.Outcome.RETREAT, {"enemies_left": ["saqueador", "nao_existe"], "injured": [hurt.display_name]}, false)
	_check(Game.company.size() == size - 1 and not Game.company.has(dead) and Game.company.has(hurt), "recuo: morto sai, ferido fica")
	_check(Game.world.party_by_id(party.id) == party and party.army == ["saqueador"], "recuo: o bando fica no mapa só com quem sobrou")
	_check(party.mode == EnemyParty.Mode.IDLE and Game.encounter_grace >= Game.RETREAT_GRACE, "recuo: o bando para e há tempo para fugir")
	_check(Game.gold == gold and Game.battles_won == 0 and Game.pending_battle.is_empty(), "recuo: sem saque nem vitória")
	var logged := Game.log_lines.any(func(l): return l.contains("resgatado com vida") and l.contains(hurt.display_name))
	_check(logged, "o registro conta quem foi resgatado ferido")

	# Saves guardam os ferimentos.
	var data := Game.to_save_dict()
	Game.apply_save_dict(JSON.parse_string(JSON.stringify(data)))
	var reloaded: Combatant = null
	for m in Game.company:
		if m.display_name == hurt.display_name:
			reloaded = m
	_check(reloaded != null and reloaded.injuries.size() == 1, "ferimento continua depois de carregar")

	# O tempo cura (acampado, em dobro).
	reloaded.injuries[0]["days_left"] = 1.0
	Game.advance_time(0.6, true)
	_check(reloaded.injuries.is_empty(), "acampado, 0,6 dia vale 1,2 dia para o ferimento")
	_check(Game.log_lines[-1].contains("se recuperou") or Game.log_lines.any(func(l): return l.contains("se recuperou")), "o registro avisa quando sara")

	var party2: EnemyParty = Game.world.parties[0]
	Game.pending_battle = _pending_for(party2)
	gold = Game.gold
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Game.world.party_by_id(party2.id) == null and Game.gold == gold + 77 and Game.battles_won == 1, "vitória: bando some e o saque entra")
