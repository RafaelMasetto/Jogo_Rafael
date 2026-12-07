extends Node
## Teste automático de salvar e carregar.
##
## Monta uma campanha "bagunçada" (dias passados, contrato aceito, recruta contratado,
## companhia viajando e ferida), salva, troca por outra campanha, carrega e confere
## se TUDO voltou igual. Também testa saves ausentes, corrompidos e de outra versão.
##
## Rodar (usa uma pasta de saves separada, nunca os saves de verdade):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/save_roundtrip.tscn

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	_run()
	_run_ui()
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	if _failures.is_empty():
		print("TESTE SALVAR/CARREGAR: PASSOU (%d verificações)" % _checks)
		get_tree().quit(0)
	else:
		print("TESTE SALVAR/CARREGAR: FALHOU")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _snapshot() -> Dictionary:
	return Game.to_save_dict()


## Primeira diferença entre dois saves ("" se forem iguais). Números são comparados
## com tolerância: o leitor de JSON do Godot pode mudar a última casa de um float.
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


func _run() -> void:
	# --- uma campanha com um pouco de tudo
	Game.debug_seed = 42
	Game.new_campaign()
	var world := Game.world
	var town: Town = world.towns[0]
	Game.visit_town(town)
	_check(not town.recruits.is_empty(), "a cidade inicial tem recrutas")
	_check(not town.contract_offer.is_empty(), "a cidade inicial tem contrato")
	Game.accept_contract(town)
	Game.hire(town, 0)
	_check(Game.company.size() == 5, "contratou um recruta")
	Game.advance_time(1.7, false)  # passa dias: salários, cura, novos bandos
	for p in world.parties:
		var party: EnemyParty = p
		party.update(0.3, world, world.player_pos, true, Game.rng)  # bandos andando
	world.player_path = world.find_path(world.player_pos, world.towns[1].cell)
	world.player_pos = world.travel(world.player_pos, world.player_path, 3.0)
	_check(not world.player_path.is_empty(), "a companhia está no meio de uma viagem")
	var hurt: Combatant = Game.company[0]
	hurt.hp -= 7
	hurt.heal_buffer = 0.35
	Game.encounter_grace = 0.15

	var before := _snapshot()
	OS.delay_msec(40)  # para o horário do save ficar depois do salvamento automático
	_check(Game.save_game("slot_2"), "salvar no espaço 2")
	_check(SaveSystem.exists("slot_2"), "o arquivo do espaço 2 existe")
	_check(SaveSystem.latest_slot() == "slot_2", "o espaço 2 é o save mais recente")
	var meta := SaveSystem.info("slot_2")
	_check(str(meta.get("summary", "")).begins_with("Dia %d" % Game.day()), "resumo do save: %s" % meta.get("summary", ""))
	_check(not FileAccess.file_exists(SaveSystem.slot_path("slot_2") + ".tmp"), "não sobrou arquivo temporário")

	# O que o "acaso" sorteia depois de salvar tem que se repetir depois de carregar.
	var rolls_after_save: Array = []
	for i in 5:
		rolls_after_save.append(Game.rng.randi())

	# --- troca por outra campanha e carrega
	Game.debug_seed = 7
	Game.new_campaign()
	_check(_diff(before, _snapshot()) != "", "a outra campanha é diferente")
	_check(Game.load_game("slot_2", false), "carregar o espaço 2")
	var difference := _diff(before, _snapshot())
	_check(difference == "", "campanha carregada idêntica à salva (%s)" % difference)

	var rolls_after_load: Array = []
	for i in 5:
		rolls_after_load.append(Game.rng.randi())
	_check(rolls_after_load == rolls_after_save, "o sorteio continua de onde parou")
	_check(Game.load_game("slot_2", false), "carregar o espaço 2 de novo")

	# --- o mundo carregado funciona (caminhos, bandos, contrato)
	world = Game.world
	_check(not world.find_path(world.player_pos, world.towns[2].cell).is_empty(), "caminhos funcionam depois de carregar")
	_check(world.party_by_id(int(Game.contract["party_id"])) != null, "o bando do contrato existe")
	_check(Game.company[0].hp == Game.company[0].max_hp - 7, "o ferido continua ferido")
	_check(Game.company[0] is Combatant and Game.company[0].weapon().has("name"), "fichas reconstruídas")
	var old_pos := world.player_pos
	world.player_pos = world.travel(world.player_pos, world.player_path, 2.0)
	_check(world.player_pos != old_pos, "dá para continuar a viagem")
	Game.advance_time(1.0, false)
	_check(Game.save_game("slot_1"), "salvar de novo depois de jogar")

	# --- casos de erro: nada pode mudar na campanha atual
	var current := _snapshot()
	_check(not Game.load_game("slot_3", false), "espaço vazio não carrega")
	_write_raw("slot_3", "{ isso não é json")
	_check(not Game.load_game("slot_3", false), "save corrompido não carrega")
	_write_raw("slot_3", JSON.stringify({"meta": {"version": 999}, "world": {}}))
	_check(not Game.load_game("slot_3", false), "save de outra versão não carrega")
	_write_raw("slot_3", JSON.stringify({"meta": {"version": SaveSystem.SAVE_VERSION}, "world": {"terrain": "AAAA"}}))
	_check(not Game.load_game("slot_3", false), "save com mapa quebrado não carrega")
	_check(_diff(current, _snapshot()) == "", "a campanha atual não mudou com os erros")

	# --- não salva fora de hora
	Game.pending_battle = {"party_id": 1}
	_check(not Game.save_game("slot_3"), "não salva durante uma batalha")
	Game.pending_battle = {}
	Game.game_over = true
	_check(not Game.save_game("slot_3"), "não salva depois do fim de jogo")
	Game.game_over = false


## Abre o mapa de verdade e usa o menu de pausa como o jogador usaria (Esc e botões).
func _run_ui() -> void:
	Game.debug_seed = 42
	Game.new_campaign()
	SaveSystem.delete("slot_3")
	var map: WorldMap = (load("res://scenes/world_map.tscn") as PackedScene).instantiate()
	add_child(map)
	map._on_escape()
	_check(map.hud.modal_kind == "pause" and map.modal_open, "Esc abre o menu de pausa")
	_check(_press(map.hud, "Salvar jogo"), "botão Salvar jogo existe")
	_check(map.hud.modal_kind == "slots", "Salvar jogo abre a lista de espaços")
	_check(_press(map.hud, "Salvar aqui"), "botão Salvar aqui existe (espaço 3 vazio)")
	_check(SaveSystem.exists("slot_3"), "o botão gravou o espaço 3")
	_check(_has_text(map.hud, "Jogo salvo no espaço 3."), "mensagem de confirmação aparece")
	_check(not _has_text(map.hud, "Salvar aqui"), "o espaço 3 agora oferece Sobrescrever")
	map._on_escape()
	_check(map.hud.modal_kind == "pause", "Esc volta da lista para o menu")
	map._on_escape()
	_check(map.hud.modal_kind == "" and not map.modal_open, "Esc fecha o menu")
	map._on_escape()
	_check(_press(map.hud, "Voltar ao jogo  [Esc]") and not map.modal_open, "botão Voltar ao jogo fecha o menu")
	# O mapa precisa continuar funcionando no quadro seguinte ao "Menu principal".
	map._on_escape()
	_check(_press(map.hud, "Menu principal"), "botão Menu principal existe")
	_check(Game.world != null, "a campanha só é limpa depois da troca de cena")
	map._process(0.016)
	map.queue_free()


## Aperta o botão (visível) com esse texto. Devolve false se não achar.
func _press(root: Node, text: String) -> bool:
	for node in root.find_children("*", "Button", true, false):
		var b: Button = node
		if b.text == text and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit()
			return true
	return false


func _has_text(root: Node, text: String) -> bool:
	for node in root.find_children("*", "", true, false):
		if (node is Label or node is Button) and node.text == text and node.is_visible_in_tree():
			return true
	return false


func _write_raw(slot: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var f := FileAccess.open(SaveSystem.slot_path(slot), FileAccess.WRITE)
	f.store_string(text)
	f.close()
