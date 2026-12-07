class_name MainMenu
extends Node2D
## Menu principal: continuar, nova campanha, carregar e sair.
##
## As opções de depuração --new-game, --load=ESPAÇO, --auto-travel e --open-town
## pulam o menu e vão direto para o mapa.

const PANEL_TOP := 236.0

var _root: Control
var _title_box: VBoxContainer
var _panel: PanelContainer
var _box: VBoxContainer
var _view := ""


func _ready() -> void:
	if Game.start_load_slot != "":
		var slot := Game.start_load_slot
		Game.start_load_slot = ""
		if Game.load_game(slot):
			return
		push_warning("Não foi possível carregar o save '%s'." % slot)
	elif Game.start_new_game or Game.auto_travel or Game.open_town:
		Game.start_new_game = false
		_start_new_campaign()
		return

	_build_lineup()
	var layer := CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UIStyle.make_theme()
	layer.add_child(_root)

	_title_box = VBoxContainer.new()
	_title_box.position = Vector2(0, 56)
	_title_box.size = Vector2(UIStyle.SCREEN.x, 150)
	_title_box.add_theme_constant_override("separation", 4)
	_root.add_child(_title_box)
	var title := UIStyle.label("LÂMINAS DE ALUGUEL", 60, UIStyle.GOLD)
	title.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	title.add_theme_constant_override("outline_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(title)
	var sub := UIStyle.label("Uma companhia de mercenários em busca de ouro e glória", 18, UIStyle.TEXT)
	sub.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	sub.add_theme_constant_override("outline_size", 6)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(sub)

	var footer := UIStyle.label("protótipo · Godot 4.7", 12, UIStyle.MUTED)
	footer.position = Vector2(UIStyle.SCREEN.x - 180, UIStyle.SCREEN.y - 28)
	_root.add_child(footer)

	_panel = PanelContainer.new()
	_root.add_child(_panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)
	if Game.open_menu == "carregar":
		Game.open_menu = ""
		_show_load()
	else:
		_show_main()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _view != "main" and _view != "":
			_show_main()


# ------------------------------------------------------------------ telas

func _show_main() -> void:
	_open_panel("main", Vector2(440, 0), PANEL_TOP)
	var latest := SaveSystem.latest_slot()

	var cont := UIStyle.button("Continuar", 380)
	cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont.disabled = latest == ""
	cont.pressed.connect(func(): _load(latest))
	_box.add_child(cont)
	var info_text := "Nenhuma campanha salva ainda."
	if latest != "":
		info_text = "%s — %s" % [SaveSystem.slot_label(latest), SaveSystem.info(latest).get("summary", "")]
	var info := UIStyle.label(info_text, 13, UIStyle.MUTED)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(info)

	var new_game := UIStyle.button("Nova campanha", 380)
	new_game.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	new_game.pressed.connect(_on_new_campaign_pressed)
	_box.add_child(new_game)

	var load_btn := UIStyle.button("Carregar", 380)
	load_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	load_btn.disabled = latest == ""
	load_btn.pressed.connect(_show_load)
	_box.add_child(load_btn)

	var quit := UIStyle.button("Sair", 380)
	quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quit.pressed.connect(func(): get_tree().quit())
	_box.add_child(quit)


func _show_load(status := "") -> void:
	_open_panel("load", SaveSlotsList.panel_size("load"), -1.0)
	var list := SaveSlotsList.new("load", status)
	list.slot_chosen.connect(_load)
	list.closed.connect(_show_main)
	_box.add_child(list)


func _show_confirm_new() -> void:
	_open_panel("confirm", Vector2(560, 0), PANEL_TOP)
	var title := UIStyle.label("Começar uma nova campanha?", 24, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	var body := UIStyle.wrapped_label("O salvamento automático (%s) será substituído pela nova campanha.\nOs espaços de save manuais continuam guardados." % [
		SaveSystem.info(SaveSystem.AUTOSAVE).get("summary", "")], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.custom_minimum_size = Vector2(500, 0)
	_box.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var go := UIStyle.button("Começar", 180)
	go.pressed.connect(_start_new_campaign)
	row.add_child(go)
	var back := UIStyle.button("Voltar  [Esc]", 180)
	back.pressed.connect(_show_main)
	row.add_child(back)
	_box.add_child(row)


## Abre o painel central. Altura 0 = ajusta ao conteúdo; topo -1 = centraliza na tela.
func _open_panel(view: String, panel_size: Vector2, top: float) -> void:
	_view = view
	UIStyle.clear_children(_box)
	_title_box.visible = view != "load"
	_panel.custom_minimum_size = panel_size
	_panel.size = panel_size
	var y := (UIStyle.SCREEN.y - panel_size.y) / 2.0 if top < 0.0 else top
	_panel.position = Vector2((UIStyle.SCREEN.x - panel_size.x) / 2.0, y)
	# O conteúdo novo só é medido no próximo quadro: reajusta a altura e a posição depois.
	_panel.reset_size.call_deferred()


# ------------------------------------------------------------------ ações

func _on_new_campaign_pressed() -> void:
	if SaveSystem.exists(SaveSystem.AUTOSAVE):
		_show_confirm_new()
	else:
		_start_new_campaign()


func _start_new_campaign() -> void:
	Game.new_campaign()
	get_tree().change_scene_to_file.call_deferred(Game.WORLD_SCENE)


func _load(slot: String) -> void:
	if not Game.load_game(slot):
		_show_load("Não foi possível carregar o %s (arquivo corrompido?)." % SaveSystem.slot_label(slot).to_lower())


# ------------------------------------------------------------------ cenário

## Fundo: um pedaço de mapa com estrada, escurecido para o menu se destacar.
func _draw() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 11
	noise.frequency = 0.08
	var t := WorldState.TILE
	for y in int(UIStyle.SCREEN.y / t) + 1:
		for x in int(UIStyle.SCREEN.x / t) + 1:
			var n := noise.get_noise_2d(x, y)
			var kind: int = WorldState.Terrain.GRASS
			if n > 0.2:
				kind = WorldState.Terrain.FOREST
			elif n < -0.42:
				kind = WorldState.Terrain.HILLS
			draw_texture_rect(PixelArt.world_tile(kind, (x * 7 + y * 13) % 4), Rect2(x * t, y * t, t, t), false)
	var road := PackedVector2Array()
	for i in 42:
		road.append(Vector2(i * 32.0 - 16.0, _road_y(i * 32.0 - 16.0)))
	draw_polyline(road, Color(0.36, 0.27, 0.17), 30.0)
	draw_polyline(road, Color(0.64, 0.52, 0.34), 22.0)
	draw_rect(Rect2(Vector2.ZERO, UIStyle.SCREEN), Color(0.05, 0.035, 0.02, 0.5))


func _road_y(x: float) -> float:
	return 652.0 + sin(x / 150.0) * 14.0


## A companhia e um bando se encarando na estrada.
func _build_lineup() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var heroes := ["espadachim", "lanceiro", "espadachim", "arqueiro"]
	var hero_races := ["anao", "centauro", "humano", "elfo"]
	for i in heroes.size():
		var x := 90.0 + i * 74.0
		_add_figure(Combatant.create(heroes[i], rng, false, hero_races[i]), GameData.TEAM_PLAYER, x)
	var bandits := ["chefe", "saqueador", "atirador"]
	for i in bandits.size():
		var x := UIStyle.SCREEN.x - 90.0 - i * 74.0
		_add_figure(Combatant.create(bandits[i], rng, true), GameData.TEAM_ENEMY, x)


func _add_figure(c: Combatant, team: int, x: float) -> void:
	var s := Sprite2D.new()
	s.texture = PixelArt.unit_texture(c, team)
	s.centered = false
	var tex_size := s.texture.get_size()
	s.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)  # pés no ponto de origem
	var facing := 1.0 if team == GameData.TEAM_PLAYER else -1.0
	var px := PixelArt.pixel_scale(s.texture)
	s.scale = Vector2(px * facing, px)
	s.position = Vector2(x, _road_y(x) + 6.0)
	add_child(s)
