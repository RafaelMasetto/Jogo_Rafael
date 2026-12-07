class_name WorldHUD
extends CanvasLayer
## Interface do mapa-mundo: barra do topo, companhia, diário, dicas e janelas
## (cidade, combate, fim de jogo, menu de pausa e saves).

const DEFAULT_HINT := "Clique no mapa para viajar, num bando para atacar ou numa cidade.\nCâmera: WASD ou botão direito · roda: zoom · C: centralizar · Esc: menu"

var map: WorldMap
## Qual janela está aberta: "", "town", "encounter", "game_over", "pause", "slots",
## "company" ou "market".
var modal_kind := ""

var _root: Control
var _gold_label: Label
var _time_label: Label
var _state_label: Label
var _contract_label: Label
var _roster_title: Label
var _roster_box: VBoxContainer
var _wages_label: Label
var _log: RichTextLabel
var _hint: Label
var _btn_pause: Button
var _btn_camp: Button
var _btn_company: Button
var _tooltip: PanelContainer
var _tooltip_label: Label
var _modal: ColorRect
var _modal_panel: PanelContainer
var _modal_box: VBoxContainer
var _roster_signature := ""
var _hint_timer := 0.0
var _slots_mode := ""
var _back := Callable()


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.make_theme()
	add_child(_root)
	_build_top_bar()
	_build_side_panel()
	_build_bottom_bar()
	_tooltip = UIStyle.tooltip_panel()
	_tooltip_label = UIStyle.label("", 14)
	_tooltip.add_child(_tooltip_label)
	_root.add_child(_tooltip)
	_build_modal()
	for line in Game.log_lines:
		_log.append_text(line + "\n")
	Game.log_added.connect(_on_log_added)
	refresh_roster()


func _process(delta: float) -> void:
	if _tooltip.visible:
		_place_tooltip()
	if _hint_timer > 0.0:
		_hint_timer -= delta / maxf(Engine.time_scale, 0.01)
		if _hint_timer <= 0.0:
			_hint.text = DEFAULT_HINT
	refresh_roster()


func mouse_screen_position() -> Vector2:
	return _root.get_local_mouse_position()


# ------------------------------------------------------------------ barra do topo e painel

func update_status() -> void:
	_gold_label.text = "Ouro: %d" % Game.gold
	_time_label.text = "Dia %d, %02dh (%s)" % [Game.day(), Game.hour(), Game.period_name()]
	var moving := not Game.world.player_path.is_empty()
	var state := "Parado"
	if map.camping:
		state = "Acampado (pausado)" if map.paused else "Acampado, curando"
	elif moving:
		state = "Pausado" if map.paused else "Viajando"
	_state_label.text = state
	_contract_label.text = Game.contract_status()
	_btn_pause.text = "Continuar  [Espaço]" if map.paused else "Pausar  [Espaço]"
	_btn_pause.disabled = not moving and not map.camping
	_btn_camp.text = "Levantar acampamento  [R]" if map.camping else "Acampar  [R]"


func refresh_roster() -> void:
	# Só redesenha quando algo visível mudou (vida, nível, equipamento...).
	var sig := ""
	for m in Game.company:
		sig += "%s:%d/%d:%d:%d:%d:%s%s%s%s:%d;" % [m.display_name, m.hp, m.max_hp, m.level, m.level_ups, m.talent_points,
			m.weapon_id, m.body_id, m.head_id, m.shield_id, m.injuries.size()]
	if sig == _roster_signature:
		return
	_roster_signature = sig
	UIStyle.clear_children(_roster_box)
	_roster_title.text = "Companhia  (%d/%d)" % [Game.company.size(), Game.MAX_COMPANY]
	var pending := Game.pending_level_ups()
	_btn_company.text = "Ver companhia  [I]" if pending == 0 else "▲ Subir de nível (%d)  [I]" % pending
	_btn_company.add_theme_color_override("font_color", UIStyle.GOLD if pending > 0 else Color(0.95, 0.89, 0.75))
	for m in Game.company:
		var merc: Combatant = m
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(UIStyle.portrait(PixelArt.unit_texture(merc, GameData.TEAM_PLAYER), Vector2(24, 30)))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		var merc_pending := merc.level_ups > 0 or merc.talent_points > 0
		var mark := "  ▲" if merc_pending else ""
		info.add_child(UIStyle.label(merc.display_name + mark, 13, UIStyle.GOLD if merc_pending else UIStyle.TEXT))
		if merc.injuries.is_empty():
			info.add_child(UIStyle.label("%s · nv %d · %d/dia" % [merc.full_title(), merc.level, merc.wage], 11, UIStyle.MUTED))
		else:
			var injury_label := UIStyle.label("%s · nv %d · %s" % [merc.full_title(), merc.level, merc.injury_names()], 11, UIStyle.BAD)
			injury_label.tooltip_text = "\n".join(merc.injuries.map(func(inj): return merc.injury_text(inj)))
			injury_label.mouse_filter = Control.MOUSE_FILTER_PASS
			info.add_child(injury_label)
		row.add_child(info)
		var hp := VBoxContainer.new()
		hp.add_theme_constant_override("separation", 0)
		hp.alignment = BoxContainer.ALIGNMENT_CENTER
		hp.add_child(UIStyle.hp_bar(merc.hp, merc.max_hp, Vector2(70, 8)))
		var hp_text := UIStyle.label("%d/%d" % [merc.hp, merc.max_hp], 11, UIStyle.MUTED)
		hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hp.add_child(hp_text)
		row.add_child(hp)
		_roster_box.add_child(row)
	_wages_label.text = "Salários: %d de ouro por dia" % Game.total_wages()
	if map != null:
		map.refresh_player_token()


func set_tooltip(text: String) -> void:
	_tooltip_label.text = text
	_tooltip.visible = text != ""
	if _tooltip.visible:
		_tooltip.reset_size()
		_place_tooltip()


func flash_hint(text: String) -> void:
	_hint.text = text
	_hint_timer = 2.0


func _on_log_added(line: String) -> void:
	_log.append_text(line + "\n")


# ------------------------------------------------------------------ janelas

func close_modal() -> void:
	_modal.visible = false
	modal_kind = ""


func show_town(town: Town) -> void:
	_open_modal(Vector2(760, 620), "town")
	var title := UIStyle.label(town.display_name, 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var sub := UIStyle.label("Povo: %s   ·   Ouro: %d   ·   Companhia: %d/%d   ·   Salários: %d/dia" % [
		town.people_text().to_lower(), Game.gold, Game.company.size(), Game.MAX_COMPANY, Game.total_wages()], 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(sub)

	# Taverna
	_modal_box.add_child(HSeparator.new())
	_modal_box.add_child(UIStyle.label("Taverna — mercenários procurando trabalho", 17, UIStyle.GOLD))
	if town.recruits.is_empty():
		_modal_box.add_child(UIStyle.label("Ninguém procurando trabalho. Volte daqui a alguns dias.", 14, UIStyle.MUTED))
	for i in town.recruits.size():
		var r: Combatant = town.recruits[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(UIStyle.portrait(PixelArt.unit_texture(r, GameData.TEAM_PLAYER), Vector2(32, 40)))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		var arms: String = r.weapon()["name"] + (" e escudo" if r.has_shield() else "")
		info.add_child(UIStyle.label("%s  —  %s (%s)" % [r.display_name, r.full_title(), arms], 15))
		info.add_child(UIStyle.label("Vida %d · Ataque %d · Defesa %d · Pontaria %d · Iniciativa %d · Armadura %d · Determ. %d" % [
			r.max_hp, r.melee_skill, r.melee_defense, r.ranged_skill, r.current_initiative(), r.total_armor(), r.resolve], 12, UIStyle.MUTED))
		var race_trait := GameData.race_trait(r.race_id)
		var trait_label := UIStyle.label("%s: %s" % [race_trait["name"], race_trait["desc"]], 12, Color(0.7, 0.82, 0.95))
		trait_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		trait_label.custom_minimum_size.x = 10  # corta com "..." em vez de alargar a janela
		trait_label.tooltip_text = race_trait["desc"]
		trait_label.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(trait_label)
		row.add_child(info)
		var price := UIStyle.label("%d de ouro\n%d/dia" % [r.hire_price, r.wage], 13, UIStyle.GOLD)
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(price)
		var b := UIStyle.button("Contratar", 120)
		b.disabled = Game.gold < r.hire_price or Game.company.size() >= Game.MAX_COMPANY
		b.pressed.connect(map.hire.bind(town, i))
		row.add_child(b)
		_modal_box.add_child(row)

	# Estalagem
	_modal_box.add_child(HSeparator.new())
	var inn := HBoxContainer.new()
	inn.add_theme_constant_override("separation", 10)
	var cost := Game.rest_cost()
	var inn_text := "Estalagem: uma noite de descanso cura todos os feridos." if cost > 0 else "Estalagem: ninguém está ferido."
	inn.add_child(UIStyle.wrapped_label(inn_text))
	var rest_btn := UIStyle.button("Descansar (%d de ouro)" % cost, 220)
	rest_btn.disabled = cost <= 0 or Game.gold < cost
	rest_btn.pressed.connect(map.rest_in_town.bind(town))
	inn.add_child(rest_btn)
	_modal_box.add_child(inn)

	# Contratos
	_modal_box.add_child(HSeparator.new())
	_modal_box.add_child(UIStyle.label("Quadro de contratos", 17, UIStyle.GOLD))
	var contract_row := HBoxContainer.new()
	contract_row.add_theme_constant_override("separation", 10)
	var c := Game.contract
	if not c.is_empty() and c.get("done", false) and c["town"] == town.display_name:
		contract_row.add_child(UIStyle.wrapped_label("O conselho agradece: o %s não vai mais incomodar ninguém." % c["party_name"]))
		var claim := UIStyle.button("Receber %d de ouro" % c["reward"], 220)
		claim.pressed.connect(map.claim_contract.bind(town))
		contract_row.add_child(claim)
	elif not town.contract_offer.is_empty():
		contract_row.add_child(UIStyle.wrapped_label(town.contract_offer["text"]))
		var accept := UIStyle.button("Aceitar", 140)
		accept.disabled = not c.is_empty()
		if not c.is_empty():
			accept.tooltip_text = "Você já tem um contrato em andamento."
		accept.pressed.connect(map.accept_contract.bind(town))
		contract_row.add_child(accept)
	else:
		contract_row.add_child(UIStyle.wrapped_label("Nenhum contrato no momento."))
	_modal_box.add_child(contract_row)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_box.add_child(spacer)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	var market := UIStyle.button("Mercado (%d itens)" % town.market.size(), 200)
	market.pressed.connect(show_market.bind(town))
	buttons.add_child(market)
	var company := UIStyle.button("Companhia", 160)
	company.pressed.connect(func(): show_company(show_town.bind(town)))
	buttons.add_child(company)
	var leave := UIStyle.button("Partir  [Esc]", 180)
	leave.pressed.connect(map.leave_town)
	buttons.add_child(leave)
	_modal_box.add_child(buttons)


func show_encounter(party: EnemyParty, initiated: bool) -> void:
	_open_modal(Vector2(540, 330), "encounter")
	var title := UIStyle.label("Combate!" if initiated else "Emboscada!", 32, UIStyle.BAD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var intro := "A companhia alcançou o %s." if initiated else "O %s caiu sobre a companhia!"
	var body := UIStyle.wrapped_label("%s\n\nForça: %s — %s\nSua companhia: %d combatentes (os feridos lutam com a vida que têm)." % [
		intro % party.display_name, party.strength_name(), party.army_summary(), Game.company.size()], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(body)
	var fight := UIStyle.button("Lutar!", 200)
	fight.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fight.pressed.connect(map.confirm_fight.bind(party))
	_modal_box.add_child(fight)
	if Game.auto_travel:
		get_tree().create_timer(0.5).timeout.connect(map.confirm_fight.bind(party))


func show_game_over() -> void:
	_open_modal(Vector2(600, 330), "game_over")
	var title := UIStyle.label("FIM DA COMPANHIA", 32, UIStyle.BAD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var body := UIStyle.wrapped_label("A companhia se desfez no dia %d, depois de %d vitória(s).\nOutros mercenários contarão essa história nas tavernas." % [
		Game.day(), Game.battles_won], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var again := UIStyle.button("Nova campanha", 180)
	again.pressed.connect(map.start_new_campaign)
	row.add_child(again)
	var load_btn := UIStyle.button("Carregar", 160)
	load_btn.disabled = SaveSystem.latest_slot() == ""
	load_btn.pressed.connect(func(): show_save_slots("load", show_game_over))
	row.add_child(load_btn)
	var menu := UIStyle.button("Menu principal", 180)
	menu.pressed.connect(map.go_to_main_menu)
	row.add_child(menu)
	_modal_box.add_child(row)
	if Game.auto_travel:
		get_tree().create_timer(1.0).timeout.connect(map.start_new_campaign)


## Menu do Esc: voltar, salvar, carregar, menu principal e sair.
func show_pause_menu() -> void:
	_open_modal(Vector2(400, 420), "pause")
	var title := UIStyle.label("Jogo pausado", 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var sub := UIStyle.label("Dia %d, %02dh  ·  %d de ouro" % [Game.day(), Game.hour(), Game.gold], 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(sub)
	var entries := [
		["Voltar ao jogo  [Esc]", map.close_pause_menu],
		["Salvar jogo", func(): show_save_slots("save", show_pause_menu)],
		["Carregar jogo", func(): show_save_slots("load", show_pause_menu)],
		["Menu principal", map.go_to_main_menu],
		["Sair do jogo", map.quit_game],
	]
	for entry in entries:
		var b := UIStyle.button(entry[0], 300)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(entry[1])
		_modal_box.add_child(b)
	var note := UIStyle.wrapped_label("O jogo também salva sozinho a cada novo dia, ao entrar numa cidade, antes e depois das batalhas e ao sair.", 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(note)


## Lista de saves dentro da janela. "back" é chamado no botão Voltar (ou Esc).
func show_save_slots(mode: String, back: Callable, status := "") -> void:
	_open_modal(SaveSlotsList.panel_size(mode), "slots")
	_slots_mode = mode
	_back = back
	var list := SaveSlotsList.new(mode, status)
	list.slot_chosen.connect(map.save_to_slot if mode == "save" else map.load_from_slot)
	list.closed.connect(back)
	_modal_box.add_child(list)


## Redesenha a lista de saves (depois de salvar, ou com uma mensagem de erro).
func refresh_save_slots(status: String) -> void:
	show_save_slots(_slots_mode, _back, status)


## Volta da janela atual para a anterior (botão Voltar ou Esc).
func modal_back() -> void:
	if _back.is_valid():
		_back.call()


## Tela da companhia. "back" fecha a tela (volta ao mapa ou à cidade).
func show_company(back: Callable, start_index := 0) -> void:
	_open_modal(CompanyScreen.PANEL_SIZE, "company")
	_back = back
	var screen := CompanyScreen.new(start_index)
	screen.closed.connect(back)
	_modal_box.add_child(screen)


func show_market(town: Town) -> void:
	_open_modal(MarketView.PANEL_SIZE, "market")
	_back = show_town.bind(town)
	var view := MarketView.new(town)
	view.closed.connect(show_town.bind(town))
	view.company_requested.connect(func(): show_company(show_market.bind(town)))
	_modal_box.add_child(view)


# ------------------------------------------------------------------ montagem

func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	_root.add_child(bar)
	bar.position = Vector2.ZERO
	bar.size = Vector2(UIStyle.SCREEN.x, 56)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	row.add_child(UIStyle.label("LÂMINAS DE ALUGUEL", 18, UIStyle.GOLD))
	row.add_child(VSeparator.new())
	_gold_label = UIStyle.label("", 16, Color(0.95, 0.8, 0.4))
	row.add_child(_gold_label)
	row.add_child(VSeparator.new())
	_time_label = UIStyle.label("", 16)
	row.add_child(_time_label)
	row.add_child(VSeparator.new())
	_state_label = UIStyle.label("", 15, UIStyle.MUTED)
	_state_label.custom_minimum_size = Vector2(150, 0)
	row.add_child(_state_label)
	row.add_child(VSeparator.new())
	_contract_label = UIStyle.label("", 14, UIStyle.GOLD)
	_contract_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contract_label.clip_text = true
	row.add_child(_contract_label)


func _build_side_panel() -> void:
	var panel := PanelContainer.new()
	_root.add_child(panel)
	panel.position = Vector2(WorldMap.UI_RIGHT, 60)
	panel.size = Vector2(UIStyle.SCREEN.x - WorldMap.UI_RIGHT - 4, 656)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	_roster_title = UIStyle.label("Companhia", 16, UIStyle.GOLD)
	col.add_child(_roster_title)
	_roster_box = VBoxContainer.new()
	_roster_box.add_theme_constant_override("separation", 4)
	col.add_child(_roster_box)
	_wages_label = UIStyle.label("", 13, UIStyle.MUTED)
	col.add_child(_wages_label)
	_btn_company = UIStyle.button("Ver companhia  [I]", 0)
	_btn_company.custom_minimum_size.y = 34
	_btn_company.tooltip_text = "Equipamento, bagagem e subida de nível."
	_btn_company.pressed.connect(func(): map.open_company())
	col.add_child(_btn_company)
	col.add_child(HSeparator.new())
	col.add_child(UIStyle.label("Diário", 15, UIStyle.GOLD))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 12)
	col.add_child(_log)


func _build_bottom_bar() -> void:
	var bar := PanelContainer.new()
	var bar_box := UIStyle.box(Color(0.137, 0.106, 0.078), Color(0.48, 0.36, 0.2), 3)
	bar_box.set_content_margin_all(6)
	bar.add_theme_stylebox_override("panel", bar_box)
	_root.add_child(bar)
	bar.position = Vector2(4, UIStyle.SCREEN.y - 56)
	bar.size = Vector2(WorldMap.UI_RIGHT - 8, 52)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	bar.add_child(row)
	_hint = UIStyle.label(DEFAULT_HINT, 12, UIStyle.MUTED)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.clip_text = true
	row.add_child(_hint)
	_btn_pause = UIStyle.button("Pausar  [Espaço]", 180)
	_btn_pause.custom_minimum_size.y = 36
	_btn_pause.pressed.connect(func(): map.toggle_pause())
	row.add_child(_btn_pause)
	_btn_camp = UIStyle.button("Acampar  [R]", 230)
	_btn_camp.custom_minimum_size.y = 36
	_btn_camp.tooltip_text = "O tempo passa sem viajar e os feridos se curam mais rápido."
	_btn_camp.pressed.connect(func(): map.toggle_camp())
	row.add_child(_btn_camp)


func _build_modal() -> void:
	_modal = ColorRect.new()
	_modal.color = Color(0, 0, 0, 0.6)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.visible = false
	_root.add_child(_modal)
	_modal_panel = PanelContainer.new()
	_modal.add_child(_modal_panel)
	_modal_box = VBoxContainer.new()
	_modal_box.add_theme_constant_override("separation", 10)
	_modal_panel.add_child(_modal_box)


func _open_modal(panel_size: Vector2, kind: String) -> void:
	modal_kind = kind
	UIStyle.clear_children(_modal_box)
	_modal_panel.size = panel_size
	_modal_panel.position = (UIStyle.SCREEN - panel_size) / 2.0
	_modal.visible = true
	set_tooltip("")


func _place_tooltip() -> void:
	var pos := _root.get_local_mouse_position() + Vector2(22, 18)
	var sz := _tooltip.size
	pos.x = minf(pos.x, UIStyle.SCREEN.x - sz.x - 6.0)
	pos.y = minf(pos.y, UIStyle.SCREEN.y - sz.y - 6.0)
	_tooltip.position = pos
