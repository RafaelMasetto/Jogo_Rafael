extends Node
## Teste automático da progressão: XP, níveis, equipamento, bagagem, mercado,
## saves com esses dados e saves antigos (versão 1) continuando a carregar.
##
## Rodar (usa uma pasta de saves separada, nunca os saves de verdade):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/progression_test.tscn
## Com "-- --vitrine", deixa no espaço 3 de user://saves_teste uma campanha de exemplo
## (níveis para distribuir, bagagem cheia) para tirar capturas de tela.

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	_test_levels()
	_test_gear()
	_test_market()
	_test_town_races()
	_test_saves()
	_test_art()
	_test_company_ui()
	if OS.get_cmdline_user_args().has("--vitrine"):
		_make_showcase()
	if _failures.is_empty():
		print("TESTE PROGRESSAO: PASSOU (%d verificações)" % _checks)
		get_tree().quit(0)
	else:
		print("TESTE PROGRESSAO: FALHOU")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _new_campaign(seed_value: int) -> void:
	Game.debug_seed = seed_value
	Game.new_campaign()


# ------------------------------------------------------------------ níveis

func _test_levels() -> void:
	_new_campaign(11)
	var m: Combatant = Game.company[0]
	var wage_before := m.wage
	_check(m.gain_xp(60, Game.rng) == 0 and m.level == 1, "60 XP não sobe de nível")
	_check(m.gain_xp(60, Game.rng) == 1 and m.level == 2, "120 XP: nível 2")
	_check(m.level_ups == 1 and m.wage == wage_before + GameData.WAGE_PER_LEVEL, "nível a distribuir e salário maior")
	_check(m.level_rolls.size() == GameData.LEVEL_UP_STATS.size(), "aumentos sorteados para todos os atributos")
	for stat in GameData.LEVEL_UP_STATS:
		var roll: int = m.level_rolls.get(stat[0], -1)
		_check(roll >= int(stat[2]) and roll <= int(stat[3]), "aumento de %s dentro da faixa" % stat[1])

	_check(not Game.level_up(m, ["max_hp", "melee_skill"]), "precisa escolher 3 atributos")
	_check(not Game.level_up(m, ["max_hp", "max_hp", "melee_skill"]), "não pode repetir atributo")
	_check(not Game.level_up(m, ["max_hp", "melee_skill", "gold"]), "não aceita atributo inventado")
	var before := {"max_hp": m.max_hp, "hp": m.hp, "melee_skill": m.melee_skill, "initiative": m.initiative}
	var rolls := m.level_rolls.duplicate()
	_check(Game.level_up(m, ["max_hp", "melee_skill", "initiative"]), "subida de nível com 3 atributos")
	_check(m.max_hp == before["max_hp"] + rolls["max_hp"] and m.hp == before["hp"] + rolls["max_hp"], "vida máxima e atual sobem")
	_check(m.melee_skill == before["melee_skill"] + rolls["melee_skill"], "ataque sobe")
	_check(m.initiative == before["initiative"] + rolls["initiative"], "iniciativa sobe")
	_check(m.level_ups == 0 and m.level_rolls.is_empty(), "nada mais a distribuir")

	var gained := m.gain_xp(100000, Game.rng)
	_check(m.level == m.max_level() and gained == m.max_level() - 2, "XP enorme para no nível máximo")
	_check(m.level_ups == gained and not m.level_rolls.is_empty(), "vários níveis acumulados")
	_check(Game.level_up(m, ["max_hp", "ranged_skill", "melee_defense"]) and not m.level_rolls.is_empty(),
		"depois de distribuir um, já há sorteio para o próximo")
	_check(m.next_level_xp() == -1, "nível máximo não tem próximo")


# ------------------------------------------------------------------ equipamento

func _test_gear() -> void:
	_new_campaign(12)
	var m: Combatant = Game.company[0]  # espadachim: espada, cota, elmo, escudo de madeira
	_check(m.weapon_id == "espada" and m.body_id == "cota" and m.head_id == "elmo" and m.shield_id == "escudo", "equipamento inicial da classe")
	_check(m.total_armor() == 4 and m.gear_weight() == 11, "armadura 4 e peso 11 (cota + elmo + escudo)")
	_check(m.current_initiative() == m.initiative - 11, "peso tira iniciativa")

	Game.stash.append("espada_larga")
	_check(Game.equip_from_stash(m, 0), "equipar da bagagem")
	_check(m.weapon_id == "espada_larga" and Game.stash == ["espada"], "a espada velha volta para a bagagem")
	_check(Game.unequip_to_stash(m, "head") and m.head_id == "" and Game.stash.has("elmo"), "tirar o elmo")
	_check(m.total_armor() == 3, "sem elmo: armadura 3")
	_check(not Game.unequip_to_stash(m, "weapon") and m.weapon_id == "espada_larga", "a arma não pode ficar vazia")
	_check(not Game.unequip_to_stash(m, "head"), "não tira o que não está vestido")
	Game.stash.append("placas")
	_check(Game.equip_from_stash(m, Game.stash.find("placas")) and m.body_id == "placas", "vestir placas")
	_check(m.total_armor() == 5 and m.current_initiative() == m.initiative - 16, "placas: armadura 5, peso 16 (com o escudo)")
	_check(not Game.equip_from_stash(m, 99), "índice inválido não equipa")

	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var bandit := Combatant.create("saqueador", rng, true)
	bandit.upgrade_gear(rng, 1.0)
	_check(bandit.weapon_id == "machado_guerra" and bandit.body_id == "cota" and bandit.head_id == "elmo",
		"bando forte melhora o equipamento")


# ------------------------------------------------------------------ mercado

func _test_market() -> void:
	_new_campaign(13)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	_check(town.market.size() >= 4 and town.market.size() <= 6, "mercado com 4 a 6 itens")
	for id in town.market:
		_check(GameData.item_slot(id) != "", "item do mercado existe: %s" % id)
	Game.stash.clear()
	Game.gold = 0
	_check(not Game.buy_item(town, 0), "sem ouro não compra")
	Game.gold = 1000
	var id: String = town.market[0]
	var size_before := town.market.size()
	_check(Game.buy_item(town, 0), "comprar")
	_check(Game.gold == 1000 - int(GameData.item(id)["price"]) and Game.stash == [id] and town.market.size() == size_before - 1,
		"ouro descontado e item na bagagem")
	var gold_before := Game.gold
	_check(Game.sell_item(town, 0), "vender")
	_check(Game.gold == gold_before + GameData.sell_price(id) and Game.stash.is_empty() and town.market.has(id),
		"vende pela metade e o item fica à venda")
	_check(GameData.sell_price("espada") == 40, "espada vale 40 de revenda")
	var day := Game.day()
	Game.visit_town(town)
	_check(town.market_day == day, "estoque não muda na mesma semana")


# ------------------------------------------------------------------ saves

# ------------------------------------------------------------------ raças nas cidades

func _test_town_races() -> void:
	for seed_value in [31, 32, 33]:
		_new_campaign(seed_value)
		var used := {}
		var all_known := true
		for t in Game.world.towns:
			var town: Town = t
			if not GameData.other_races().has(town.favored_race):
				all_known = false
			used[town.favored_race] = true
		_check(all_known, "toda cidade tem um povo (semente %d)" % seed_value)
		_check(used.size() == mini(GameData.other_races().size(), Game.world.towns.size()),
			"cada raça é o povo de alguma cidade (semente %d)" % seed_value)
		# O povo não é sorteado: o mesmo mapa sempre dá o mesmo resultado.
		var before: Array = Game.world.towns.map(func(t): return t.favored_race)
		Game.world.assign_town_races()
		_check(Game.world.towns.map(func(t): return t.favored_race) == before, "povo das cidades é sempre o mesmo para o mesmo mapa")

	var elf_town := Town.new()
	elf_town.favored_race = "elfo"
	var dwarf_town := Town.new()
	dwarf_town.favored_race = "anao"
	_check(int(elf_town.race_weights()["elfo"]) == int(GameData.RACES["elfo"]["frequency"]) * GameData.FAVORED_RACE_MULT,
		"o povo da cidade aparece 4 vezes mais")
	_check(elf_town.people_text() == "Humanos e elfos", "texto do povo da cidade")
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var elves_here := 0
	var elves_there := 0
	var humans := 0
	for i in 2000:
		if elf_town.roll_race(rng) == "elfo":
			elves_here += 1
		var r := dwarf_town.roll_race(rng)
		if r == "elfo":
			elves_there += 1
		elif r == "humano":
			humans += 1
	_check(elves_here > elves_there * 2, "na cidade élfica aparecem bem mais elfos (%d contra %d)" % [elves_here, elves_there])
	_check(humans > 1000, "humanos continuam sendo a maioria (%d de 2000)" % humans)
	elf_town.refresh_recruits(rng, 1)
	_check(elf_town.recruits.all(func(r): return GameData.RACES.has(r.race_id)), "recrutas da taverna nascem com raça")


func _test_saves() -> void:
	_new_campaign(14)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	# Um elfo e um alado na companhia: a raça tem que voltar igual do save.
	Game.company.append(Combatant.create("arqueiro", Game.rng, false, "elfo"))
	Game.company.append(Combatant.create("lanceiro", Game.rng, false, "alado"))
	var m: Combatant = Game.company[1]
	m.gain_xp(300, Game.rng)  # nível 3, dois níveis para distribuir
	Game.stash.append_array(["arco_longo", "capuz"])
	Game.unequip_to_stash(m, "body")
	var before := Game.to_save_dict()
	_check(Game.save_game("slot_1"), "salvar com progressão")
	_new_campaign(15)
	_check(Game.load_game("slot_1", false), "carregar com progressão")
	var diff := _diff(before, Game.to_save_dict())
	_check(diff == "", "progressão volta igual do save (%s)" % diff)
	var loaded: Combatant = Game.company[1]
	_check(loaded.level == 3 and loaded.level_ups == 2 and loaded.level_rolls.size() == GameData.LEVEL_UP_STATS.size(),
		"nível e sorteios guardados")
	_check(Game.level_up(loaded, ["max_hp", "melee_skill", "melee_defense"]), "distribuir nível depois de carregar")
	_check(Game.stash.has("arco_longo") and loaded.body_id == "", "bagagem e equipamento guardados")
	_check(Game.company[-2].race_id == "elfo" and Game.company[-1].race_id == "alado", "raças guardadas no save")
	_check(Game.world.towns.all(func(t): return t.favored_race != ""), "povo das cidades guardado no save")

	# Save antigo (versão 1): sem armadura/elmo, iniciativa já descontada, sem bagagem nem mercado.
	var old := before.duplicate(true)
	old.erase("stash")
	for cd in old["company"]:
		cd.erase("body_id")
		cd.erase("head_id")
		cd.erase("shield_id")
		cd.erase("level_ups")
		cd.erase("level_rolls")
		cd.erase("talents")
		cd.erase("talent_points")
		cd.erase("race_id")
		cd["armor"] = 4
		cd["initiative"] = 100
	var town_races: Array = []
	for td in old["world"]["towns"]:
		town_races.append(td["favored_race"])
		td.erase("market")
		td.erase("market_day")
		td.erase("favored_race")
	old["meta"] = {"version": 1, "saved_unix": 1.0, "summary": "antigo"}
	_write_json("slot_2", old)
	_check(Game.load_game("slot_2", false), "save da versão 1 carrega")
	var first: Combatant = Game.company[0]
	var cls: Dictionary = GameData.CLASSES[first.class_id]
	_check(first.body_id == cls["body"] and first.head_id == cls["head"] and first.shield_id == cls["shield"], "save antigo ganha o equipamento da classe")
	_check(first.current_initiative() == 100, "iniciativa do save antigo continua igual na batalha")
	_check(Game.stash.is_empty(), "save antigo começa com bagagem vazia")
	_check(Game.company.all(func(c): return c.race_id == "humano"), "no save antigo, todo mundo vira humano")
	_check(Game.world.towns.map(func(t): return t.favored_race) == town_races, "save antigo: o povo das cidades sai do terreno (igual ao de antes)")
	var t: Town = Game.world.towns[0]
	Game.visit_town(t)
	_check(not t.market.is_empty(), "save antigo: mercado abre na próxima visita")
	_write_json("slot_2", {"meta": {"version": SaveSystem.SAVE_VERSION + 1}, "world": {}})
	_check(not Game.load_game("slot_2", false), "save de versão futura é recusado")
	SaveSystem.delete("slot_1")
	SaveSystem.delete("slot_2")


func _write_json(slot: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var f := FileAccess.open(SaveSystem.slot_path(slot), FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func _diff(a, b, path := "") -> String:
	var a_num := typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
	var b_num := typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
	if a_num and b_num:
		if absf(float(a) - float(b)) <= 1e-9 * maxf(1.0, absf(float(a))):
			return ""
		return "%s: %s vs %s" % [path, a, b]
	if typeof(a) != typeof(b):
		return "%s: tipos diferentes" % path
	if a is Dictionary:
		if a.size() != b.size():
			return "%s: chaves diferentes" % path
		for key in a:
			if not b.has(key):
				return "%s.%s: faltando" % [path, key]
			var d := _diff(a[key], b[key], "%s.%s" % [path, key])
			if d != "":
				return d
		return ""
	if a is Array:
		if a.size() != b.size():
			return "%s: tamanho %d vs %d" % [path, a.size(), b.size()]
		for i in a.size():
			var d := _diff(a[i], b[i], "%s[%d]" % [path, i])
			if d != "":
				return d
		return ""
	return "" if a == b else "%s: %s vs %s" % [path, a, b]


# ------------------------------------------------------------------ arte

func _test_art() -> void:
	var ids: Array = GameData.WEAPONS.keys() + GameData.ARMORS.keys()
	for id in ids:
		var tex := PixelArt.item_texture(id)
		_check(tex != null and tex.get_width() > 0, "ícone de %s" % id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var m := Combatant.create("lanceiro", rng, false)
	for id in ids:
		if GameData.item_slot(id) == "shield":
			m.equip("espada")  # escudo só com arma de uma mão
		m.equip(id)
		_check(m.gear(GameData.item_slot(id)) == id, "veste %s" % id)
		_check(PixelArt.unit_texture(m, GameData.TEAM_PLAYER) != null, "boneco com %s" % id)
	var with_shield := PixelArt.unit_texture(m, GameData.TEAM_PLAYER).get_image()
	m.unequip("shield")
	var without := PixelArt.unit_texture(m, GameData.TEAM_PLAYER).get_image()
	_check(with_shield.get_data() != without.get_data(), "o escudo aparece no boneco")

	# Raças: cada uma com o seu desenho, com todo ofício e elmo.
	var heights := {}
	var images := {}
	for race_id in GameData.RACES:
		for class_id in GameData.PLAYER_CLASSES:
			for head in ["", "capuz", "elmo_fechado"]:
				var c := Combatant.create(class_id, rng, false, race_id)
				c.head_id = head
				var tex := PixelArt.unit_texture(c, GameData.TEAM_ENEMY)
				_check(tex != null and tex.get_width() > 0, "boneco de %s %s %s" % [race_id, class_id, head])
		# Lanceiro: nenhuma raça tem arte pronta dele, então todas saem do desenho em código.
		var plain := Combatant.create("lanceiro", rng, false, race_id)
		plain.hair_color = Color("5a3a22")
		var img := PixelArt.unit_texture(plain, GameData.TEAM_PLAYER).get_image()
		heights[race_id] = img.get_used_rect().size.y
		images[race_id] = img
	_check(PixelArt.unit_texture(Combatant.create("lanceiro", rng, false, "centauro"), 0).get_width() == 20, "centauro tem desenho mais largo")
	_check(int(heights["anao"]) < int(heights["humano"]), "anão é mais baixo que humano")
	for race_id in GameData.other_races():
		_check(images[race_id].get_data() != images["humano"].get_data(), "%s não fica igual ao humano" % race_id)
	var drawn := PixelArt.unit_texture(Combatant.create("lanceiro", rng, false, "anao"), 0)
	_check(PixelArt.pixel_scale(drawn) == PixelArt.SCALE, "desenho em código usa a escala normal")

	# Arte pronta (PNG): carrega, tem a própria escala e o inimigo troca o azul da roupa.
	for art_id in PixelArt.UNIT_ART:
		var parts: PackedStringArray = art_id.split("_")
		var c := Combatant.create(parts[1], rng, false, parts[0])
		var mine := PixelArt.unit_texture(c, GameData.TEAM_PLAYER)
		var theirs := PixelArt.unit_texture(c, GameData.TEAM_ENEMY)
		_check(mine != null and mine.get_width() > 0, "arte pronta de %s carrega" % art_id)
		_check(PixelArt.pixel_scale(mine) == float(PixelArt.UNIT_ART[art_id]), "arte pronta de %s tem a própria escala" % art_id)
		_check(mine.get_image().get_data() != theirs.get_image().get_data(), "arte pronta de %s muda de cor no inimigo" % art_id)
		var strip := PixelArt.unit_idle_strip(c, GameData.TEAM_PLAYER)
		if strip != null:
			_check(strip.get_height() == mine.get_height() and strip.get_width() % mine.get_width() == 0 and strip.get_width() > mine.get_width(), "respiração de %s: quadros do tamanho do boneco parado" % art_id)
			_check(PixelArt.pixel_scale(strip) == PixelArt.pixel_scale(mine), "respiração de %s tem a escala do boneco" % art_id)
			_check(strip.get_image().get_data() != PixelArt.unit_idle_strip(c, GameData.TEAM_ENEMY).get_image().get_data(), "respiração de %s muda de cor no inimigo" % art_id)
	_check(PixelArt.unit_idle_strip(Combatant.create("lanceiro", rng, false, "humano"), 0) == null, "boneco em código não tem respiração")

	# Na batalha, o espadachim anão respira: o quadro muda com o tempo e o retrato fica parado.
	var breather := BattleUnit.new()
	breather.setup(Combatant.create("espadachim", rng, false, "anao"), GameData.TEAM_PLAYER, Vector2i.ZERO, Vector2.ZERO)
	var first_frame := breather.sprite.frame
	breather._process(0.4)
	_check(breather.sprite.hframes > 1 and breather.sprite.frame != first_frame, "espadachim anão respira na batalha")
	_check(breather.portrait.get_width() * breather.sprite.hframes == breather.sprite.texture.get_width(), "retrato é um quadro só")
	breather.free()


# ------------------------------------------------------------------ tela da companhia (cliques)

func _test_company_ui() -> void:
	_new_campaign(16)
	var m: Combatant = Game.company[0]
	m.gain_xp(120, Game.rng)
	Game.stash.clear()
	Game.stash.append("machado")
	var screen := CompanyScreen.new(0)
	add_child(screen)
	var max_hp := m.max_hp
	for label in ["Vida", "Ataque", "Defesa"]:
		var b := _find_button(screen, label + "  +")
		_check(b != null, "botão de atributo %s" % label)
		if b != null:
			b.button_pressed = true  # dispara "toggled", como um clique
	var extra := _find_button(screen, "Pontaria  +")
	if extra != null:
		extra.button_pressed = true  # o 4º não deve entrar
	var confirm := _find_button(screen, "Confirmar (3/3)")
	_check(confirm != null and not confirm.disabled, "Confirmar libera com 3 escolhidos (e só 3)")
	if confirm != null:
		confirm.pressed.emit()
	_check(m.level_ups == 0 and m.max_hp > max_hp, "clicar Confirmar aplica a subida de nível")
	_check(_find_button(screen, "Confirmar") == null, "o quadro de nível some depois de distribuir")
	var talent := _find_button(screen, "Robusto")
	_check(talent != null and m.talent_points == 1, "depois dos atributos, aparece o quadro de talentos")
	var locked := _find_button(screen, "Sentinela")
	_check(locked != null and locked.disabled, "talento de nível alto aparece trancado")
	var learn := _find_button(screen, "Aprender")
	_check(learn != null and learn.disabled, "Aprender começa desligado")
	if talent != null:
		talent.button_pressed = true
	learn = _find_button(screen, "Aprender")
	_check(learn != null and not learn.disabled, "marcar um talento libera Aprender")
	if learn != null:
		learn.pressed.emit()
	_check(m.has_talent("robusto") and m.talent_points == 0 and _find_button(screen, "Aprender") == null,
		"clicar Aprender ensina o talento e o quadro some")
	var equip := _find_button(screen, "Equipar")
	if equip != null:
		equip.pressed.emit()
	_check(m.weapon_id == "machado" and Game.stash == ["espada"], "clicar Equipar troca a arma")
	var take_off := _find_button(screen, "Tirar")
	if take_off != null:
		take_off.pressed.emit()
	_check(m.body_id == "" and Game.stash.has("cota"), "clicar Tirar guarda a armadura")
	screen.queue_free()


func _find_button(root: Node, prefix: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		var b: Button = node
		if b.text.begins_with(prefix) and b.is_inside_tree() and not b.is_queued_for_deletion():
			return b
	return null


# ------------------------------------------------------------------ vitrine para capturas

func _make_showcase() -> void:
	_new_campaign(21)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	Game.gold = 640
	Game.hire(town, 0)
	# Outras raças, para aparecerem nas capturas.
	Game.company.append(Combatant.create("arqueiro", Game.rng, false, "elfo"))
	Game.company.append(Combatant.create("lanceiro", Game.rng, false, "centauro"))
	Game.company.append(Combatant.create("espadachim", Game.rng, false, "anao"))
	Game.company.append(Combatant.create("lanceiro", Game.rng, false, "alado"))
	# Veterano: níveis já distribuídos, um talento aprendido e um ponto ainda por gastar.
	var vet: Combatant = Game.company[0]
	vet.gain_xp(280, Game.rng)
	vet.apply_level_up(["max_hp", "melee_skill", "melee_defense"], Game.rng)
	vet.apply_level_up(["max_hp", "melee_skill", "resolve"], Game.rng)
	vet.learn_talent("escudeiro")
	vet.equip("espada_larga")
	vet.equip("placas")
	vet.equip("escudo_reforcado")
	Game.company[1].gain_xp(130, Game.rng)
	Game.company[2].equip("elmo_fechado")
	Game.company[3].gain_xp(60, Game.rng)
	Game.company[1].hp -= 9
	Game.company[2].hp = 6
	Game.company[2].add_injury("braco", "melee_skill", -10, 4.0)
	Game.stash.append_array(["machado", "couro", "espadao", "arco_longo", "capuz", "escudo"])
	Game.save_game("slot_3")
	print("Vitrine salva em %s" % SaveSystem.slot_path("slot_3"))
