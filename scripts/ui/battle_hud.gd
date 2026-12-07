class_name BattleHUD
extends CanvasLayer
## Interface da batalha: ordem dos turnos, ficha da unidade, registro de combate e botões.
## Toda montada em código para ficar fácil de ler e alterar (estilo em ui_style.gd).

signal end_turn_requested
signal wait_requested
signal retreat_requested
signal restart_requested
## Botão de habilidade (Parede de escudos, Grito de guerra...).
signal ability_requested(id: String)

var _root: Control
var _round_label: Label
var _queue_box: HBoxContainer
var _portrait: TextureRect
var _name_label: Label
var _class_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _stat_labels := {}
var _weapon_label: Label
var _weapon_desc: Label
var _log: RichTextLabel
var _hint: Label
var _btn_wait: Button
var _btn_end: Button
var _btn_retreat: Button
var _ability_box: HBoxContainer
var _shield_label: Label
var _talent_label: Label
var _injury_label: Label
var _confirm_overlay: ColorRect
var _tooltip: PanelContainer
var _tooltip_label: Label
var _end_overlay: ColorRect
var _end_title: Label
var _end_body: Label
var _end_button: Button
var _end_panel: PanelContainer
var _shown_unit: BattleUnit = null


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
	_tooltip_label = UIStyle.label("", 15)
	_tooltip.add_child(_tooltip_label)
	_root.add_child(_tooltip)
	_build_confirm_panel()
	_build_end_panel()


func _unhandled_key_input(event: InputEvent) -> void:
	# Esc fecha a janela de recuo sem recuar.
	if _confirm_overlay.visible and event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
		_confirm_overlay.visible = false
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _tooltip.visible:
		_place_tooltip()


# ------------------------------------------------------------------ API usada pela batalha

func set_round(n: int) -> void:
	_round_label.text = "Rodada %d" % n


func log_message(text: String) -> void:
	_log.append_text(text + "\n")
	if Game.print_battle_log:
		print("  | ", _strip_bbcode(text))


## Tira as marcações de cor ([color=...]) para imprimir no console.
static func _strip_bbcode(text: String) -> String:
	var re := RegEx.create_from_string("\\[/?[a-z]+(=[^\\]]*)?\\]")
	return re.sub(text, "", true)


func update_queue(current: BattleUnit, queue: Array) -> void:
	UIStyle.clear_children(_queue_box)
	var list: Array = []
	if current != null and is_instance_valid(current) and current.is_alive():
		list.append(current)
	list.append_array(queue)
	for i in list.size():
		var u: BattleUnit = list[i]
		var box := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.1, 0.19, 0.31) if u.team == GameData.TEAM_PLAYER else Color(0.29, 0.11, 0.09)
		sb.border_color = Color(0.95, 0.76, 0.3) if i == 0 else Color(0.42, 0.35, 0.28)
		sb.set_border_width_all(3 if i == 0 else 2)
		sb.set_content_margin_all(2)
		box.add_theme_stylebox_override("panel", sb)
		box.tooltip_text = "%s (%s)" % [u.data.display_name, u.data.full_title()]
		if u.is_fleeing():
			box.modulate = Color(1, 1, 1, 0.5)
			box.tooltip_text += " — fugindo"
		var tr := TextureRect.new()
		tr.texture = u.sprite.texture
		tr.custom_minimum_size = Vector2(32, 40)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(tr)
		_queue_box.add_child(box)


func show_unit(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or u.data == null:
		return
	_shown_unit = u
	var d := u.data
	var w := d.weapon()
	_portrait.texture = u.sprite.texture
	_name_label.text = d.display_name
	var side := "Sua companhia" if u.team == GameData.TEAM_PLAYER else "Inimigo"
	_class_label.text = "%s  ·  Nível %d  ·  %s" % [d.full_title(), d.level, side]
	_hp_bar.max_value = d.max_hp
	_hp_bar.value = d.hp
	_hp_bar.add_theme_stylebox_override("fill", UIStyle.flat(GameData.hp_color(float(d.hp) / float(d.max_hp))))
	_hp_label.text = "Vida: %d / %d" % [d.hp, d.max_hp]
	var ap_now := u.ap if u.active else d.max_ap
	_stat_labels["ap"].text = "%d / %d" % [ap_now, d.max_ap]
	_stat_labels["armor"].text = str(d.total_armor())
	_stat_labels["melee"].text = str(d.melee_skill)
	_stat_labels["defense"].text = _defense_text(u, false)
	_stat_labels["ranged"].text = str(d.ranged_skill)
	_stat_labels["ranged_defense"].text = _defense_text(u, true)
	_stat_labels["initiative"].text = str(d.current_initiative())
	if int(w["min_range"]) == d.max_range():
		_stat_labels["range"].text = str(d.max_range())
	else:
		_stat_labels["range"].text = "%d-%d" % [w["min_range"], d.max_range()]
	_stat_labels["resolve"].text = str(d.resolve)
	_stat_labels["morale"].text = GameData.MORALE_NAMES[u.morale]
	var morale_colors := [UIStyle.TEXT, Color(0.96, 0.72, 0.22), UIStyle.BAD]
	_stat_labels["morale"].add_theme_color_override("font_color", morale_colors[u.morale])
	_weapon_label.text = "%s  —  dano %d-%d, %d PA" % [w["name"], w["min_dmg"], w["max_dmg"], d.attack_ap()]
	_weapon_desc.text = w["desc"]
	_shield_label.visible = d.has_shield()
	if d.has_shield():
		_shield_label.text = "%s: defesa +%d, à distância +%d" % [GameData.item_name(d.shield_id), d.shield_defense(false), d.shield_defense(true)]
		if u.shield_wall:
			_shield_label.text += "  ·  Parede de escudos (+%d)" % GameData.SHIELD_WALL_BONUS
	# Traço da raça (sempre) e talentos (se tiver).
	var race_trait := GameData.race_trait(d.race_id)
	var trait_text := "Traço: %s" % race_trait["name"]
	if d.has_trait("voo") and not d.can_fly():
		trait_text += " (pesado demais para voar)"
	elif u.free_steps > 0 and u.active:
		trait_text += " (%d casa(s) de graça)" % u.free_steps
	if not d.talents.is_empty():
		trait_text += "  ·  Talentos: " + d.talent_names()
	_talent_label.visible = true
	_talent_label.text = trait_text
	_talent_label.tooltip_text = race_trait["desc"]
	_talent_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_injury_label.visible = not d.injuries.is_empty()
	_injury_label.text = "Ferido: " + ", ".join(d.injuries.map(func(inj): return d.injury_text(inj)))


## Defesa total (atributo + escudo + parede); entre parênteses, quanto disso vem do escudo.
func _defense_text(u: BattleUnit, ranged: bool) -> String:
	var d := u.data
	var wall := GameData.SHIELD_WALL_BONUS if u.shield_wall and d.has_shield() else 0
	var extra := d.shield_defense(ranged) + wall
	var total := d.defense(ranged) + wall
	if extra == 0:
		return str(total)
	return "%d (+%d)" % [total, extra]


func refresh() -> void:
	if _shown_unit != null and is_instance_valid(_shown_unit):
		show_unit(_shown_unit)


func set_player_controls(enabled: bool, can_wait: bool) -> void:
	_btn_end.disabled = not enabled
	_btn_wait.disabled = not (enabled and can_wait)
	_btn_retreat.disabled = not enabled
	if not enabled:
		_confirm_overlay.visible = false
		set_abilities([])
	if enabled:
		_hint.text = "Sua vez! Azul: andar. Vermelho: atacar. Borda âmbar: sair dali dá ataque livre ao inimigo. Passe o mouse para ver as chances."
	else:
		_hint.text = "Aguarde... os combatentes estão agindo."


## Botões das habilidades de quem está agindo. Cada item: {"id", "name", "short", "ap", "desc", "reason"}
## ("reason" vazio = pode usar agora). As teclas 1, 2... seguem a ordem da lista.
func set_abilities(list: Array) -> void:
	UIStyle.clear_children(_ability_box)
	for i in list.size():
		var a: Dictionary = list[i]
		var id: String = a["id"]
		var b := UIStyle.button("%s %d PA  [%d]" % [a["short"], a["ap"], i + 1], 150)
		var reason: String = a["reason"]
		b.disabled = reason != ""
		b.tooltip_text = "%s (%d PA)\n%s" % [a["name"], a["ap"], a["desc"]]
		if reason != "":
			b.tooltip_text += "\nAgora não: " + reason
		b.pressed.connect(func(): ability_requested.emit(id))
		_ability_box.add_child(b)


func set_hint(text: String) -> void:
	_hint.text = text


func is_dialog_open() -> bool:
	return _confirm_overlay.visible


func open_retreat_dialog() -> void:
	set_tooltip("")
	_confirm_overlay.visible = true


func set_tooltip(text: String) -> void:
	_tooltip_label.text = text
	_tooltip.visible = text != ""
	if _tooltip.visible:
		_tooltip.reset_size()
		_place_tooltip()


## "good": vitória (título dourado); senão, título vermelho (recuo ou derrota).
func show_end(title: String, good: bool, body: String, button_text: String) -> void:
	set_tooltip("")
	set_player_controls(false, false)
	_hint.text = ""
	_end_title.text = title
	_end_title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.3) if good else UIStyle.BAD)
	_end_body.text = body
	_end_button.text = button_text
	_end_overlay.visible = true
	_fit_end_panel.call_deferred()


## A janela cresce conforme o texto (companhia grande = lista longa) e fica centralizada.
func _fit_end_panel() -> void:
	_end_panel.size = Vector2(560, 0)
	_end_panel.reset_size()
	_end_panel.position = (UIStyle.SCREEN - _end_panel.size) / 2.0


# ------------------------------------------------------------------ montagem

func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	_root.add_child(bar)
	bar.position = Vector2.ZERO
	bar.size = Vector2(UIStyle.SCREEN.x, 68)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	row.add_child(UIStyle.label("LÂMINAS DE ALUGUEL", 20, UIStyle.GOLD))
	row.add_child(VSeparator.new())
	_round_label = UIStyle.label("Rodada 1", 18)
	row.add_child(_round_label)
	row.add_child(VSeparator.new())
	row.add_child(UIStyle.label("Ordem:", 15, UIStyle.MUTED))
	_queue_box = HBoxContainer.new()
	_queue_box.add_theme_constant_override("separation", 4)
	row.add_child(_queue_box)


func _build_side_panel() -> void:
	var panel := PanelContainer.new()
	_root.add_child(panel)
	panel.position = Vector2(824, 84)
	panel.size = Vector2(432, 620)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	var frame := UIStyle.portrait(null, Vector2(64, 80))
	_portrait = frame.get_child(0)
	head.add_child(frame)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(info)
	_name_label = UIStyle.label("", 20, UIStyle.GOLD)
	_class_label = UIStyle.label("", 14, UIStyle.MUTED)
	_hp_bar = UIStyle.hp_bar(1, 1, Vector2(0, 14))
	_hp_label = UIStyle.label("", 14)
	info.add_child(_name_label)
	info.add_child(_class_label)
	info.add_child(_hp_bar)
	info.add_child(_hp_label)

	var stats := GridContainer.new()
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 10)
	stats.add_theme_constant_override("v_separation", 2)
	col.add_child(stats)
	var entries := [
		["ap", "Pontos de ação"], ["armor", "Armadura"],
		["melee", "Ataque"], ["defense", "Defesa"],
		["ranged", "Pontaria"], ["ranged_defense", "Def. distância"],
		["initiative", "Iniciativa"], ["range", "Alcance"],
		["resolve", "Determinação"], ["morale", "Moral"],
	]
	for entry in entries:
		stats.add_child(UIStyle.label(entry[1], 14, UIStyle.MUTED))
		var value := UIStyle.label("-", 15)
		value.custom_minimum_size = Vector2(56, 0)
		stats.add_child(value)
		_stat_labels[entry[0]] = value

	_weapon_label = UIStyle.label("", 15, UIStyle.GOLD)
	_weapon_desc = UIStyle.wrapped_label("", 13)
	col.add_child(_weapon_label)
	col.add_child(_weapon_desc)
	_shield_label = UIStyle.wrapped_label("", 13, Color(0.7, 0.82, 0.95))
	_shield_label.visible = false
	col.add_child(_shield_label)
	_talent_label = UIStyle.wrapped_label("", 13, Color(0.85, 0.78, 0.55))
	_talent_label.visible = false
	col.add_child(_talent_label)
	_injury_label = UIStyle.wrapped_label("", 13, UIStyle.BAD)
	_injury_label.visible = false
	col.add_child(_injury_label)
	col.add_child(HSeparator.new())
	col.add_child(UIStyle.label("Registro de combate", 15, UIStyle.GOLD))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_log)


func _build_bottom_bar() -> void:
	# Duas linhas: a dica em cima; habilidades (à esquerda) e botões do turno embaixo.
	var bar := PanelContainer.new()
	_root.add_child(bar)
	bar.position = Vector2(26, 608)
	bar.size = Vector2(780, 106)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	bar.add_child(col)
	_hint = UIStyle.wrapped_label("", 14)
	_hint.custom_minimum_size = Vector2(750, 0)
	col.add_child(_hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	_ability_box = HBoxContainer.new()
	_ability_box.add_theme_constant_override("separation", 8)
	_ability_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_ability_box)
	_btn_wait = UIStyle.button("Esperar  [W]", 130)
	_btn_wait.tooltip_text = "Passa a vez para o fim da fila desta rodada (só antes de agir)."
	_btn_wait.pressed.connect(func(): wait_requested.emit())
	row.add_child(_btn_wait)
	_btn_end = UIStyle.button("Encerrar turno  [Espaço]", 210)
	_btn_end.pressed.connect(func(): end_turn_requested.emit())
	row.add_child(_btn_end)
	_btn_retreat = UIStyle.button("Recuar", 90)
	_btn_retreat.tooltip_text = "Tirar a companhia da luta (pede confirmação)."
	_btn_retreat.pressed.connect(open_retreat_dialog)
	row.add_child(_btn_retreat)


## Janela "Recuar da batalha?" (o recuo só acontece depois de confirmar).
func _build_confirm_panel() -> void:
	_confirm_overlay = ColorRect.new()
	_confirm_overlay.color = Color(0, 0, 0, 0.55)
	_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	_root.add_child(_confirm_overlay)
	var panel := PanelContainer.new()
	_confirm_overlay.add_child(panel)
	panel.size = Vector2(520, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)
	var title := UIStyle.label("Recuar da batalha?", 26, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var survive := int(round(float(GameData.SURVIVE_CHANCE[GameData.Outcome.RETREAT]) * 100.0))
	var text := UIStyle.label("Cada inimigo colado nos seus homens ganha um ataque livre.\nSem saque e sem o XP da vitória (o XP do dano fica).\nQuem caiu tem só %d%% de chance de ser resgatado com vida.\nO bando continua no mapa, com quem sobrou." % survive, 15)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	var yes := UIStyle.button("Recuar", 180)
	yes.pressed.connect(func():
		_confirm_overlay.visible = false
		retreat_requested.emit())
	var no := UIStyle.button("Continuar lutando", 220)
	no.pressed.connect(func(): _confirm_overlay.visible = false)
	buttons.add_child(yes)
	buttons.add_child(no)
	col.add_child(buttons)
	panel.reset_size()
	panel.position = (UIStyle.SCREEN - panel.size) / 2.0


func _build_end_panel() -> void:
	_end_overlay = ColorRect.new()
	_end_overlay.color = Color(0, 0, 0, 0.6)
	_end_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end_overlay.visible = false
	_root.add_child(_end_overlay)
	var panel := PanelContainer.new()
	_end_overlay.add_child(panel)
	panel.custom_minimum_size = Vector2(560, 300)
	panel.size = Vector2(560, 300)
	panel.position = (UIStyle.SCREEN - panel.size) / 2.0
	_end_panel = panel
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	_end_title = UIStyle.label("", 44)
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_body = UIStyle.label("", 15)
	_end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Sem quebra automática: as linhas já vêm separadas, e a janela se ajusta ao texto.
	_end_button = UIStyle.button("Nova batalha", 220)
	_end_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_end_button.pressed.connect(func(): restart_requested.emit())
	col.add_child(_end_title)
	col.add_child(_end_body)
	col.add_child(_end_button)


func _place_tooltip() -> void:
	var mouse := Game.screenshot_mouse if Game.screenshot_mouse.x >= 0.0 else _root.get_local_mouse_position()
	var pos := mouse + Vector2(22, 18)
	var sz := _tooltip.size
	pos.x = minf(pos.x, UIStyle.SCREEN.x - sz.x - 6.0)
	pos.y = minf(pos.y, UIStyle.SCREEN.y - sz.y - 6.0)
	_tooltip.position = pos
