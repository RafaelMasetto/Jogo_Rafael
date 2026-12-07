class_name WorldMap
extends Node2D
## Mapa-mundo: a companhia viaja, o tempo passa, bandos rondam e cidades oferecem serviços.
##
## O tempo só corre enquanto a companhia anda ou está acampada.
## Um dia de jogo leva SECONDS_PER_DAY segundos.

const SECONDS_PER_DAY := 20.0
const PLAYER_SPEED := 18.0       # casas de campo por dia
const UI_RIGHT := 952.0          # início do painel da direita (coordenadas de tela)
const UI_TOP := 60.0
const UI_BOTTOM := 662.0
const CAMERA_PAN_SPEED := 700.0

var world: WorldState
var hud: WorldHUD
var camera: Camera2D
var day_tint: CanvasModulate
var terrain_layer: Node2D
var town_layer: Node2D
var marker_layer: Node2D
var token_layer: Node2D
var player_token: MapToken
var party_tokens := {}

var paused := true
var camping := false
var modal_open := false
var follow_camera := true
var target_town: Town = null
var target_party: EnemyParty = null
var _repath_left := 0.0
var _dragging := false


func _ready() -> void:
	if Game.world == null:
		Game.new_campaign()
	world = Game.world

	day_tint = CanvasModulate.new()
	add_child(day_tint)

	terrain_layer = Node2D.new()
	terrain_layer.draw.connect(_draw_terrain)
	add_child(terrain_layer)

	town_layer = Node2D.new()
	add_child(town_layer)
	_build_towns()

	marker_layer = Node2D.new()
	marker_layer.draw.connect(_draw_markers)
	add_child(marker_layer)

	token_layer = Node2D.new()
	token_layer.y_sort_enabled = true
	add_child(token_layer)
	player_token = MapToken.new()
	token_layer.add_child(player_token)
	refresh_player_token()

	camera = Camera2D.new()
	# Margens do tamanho das barras da interface, para o mapa não ficar escondido atrás delas.
	camera.limit_left = 0
	camera.limit_top = -int(UI_TOP)
	camera.limit_right = WorldState.W * WorldState.TILE + int(UIStyle.SCREEN.x - UI_RIGHT)
	camera.limit_bottom = WorldState.H * WorldState.TILE + int(UIStyle.SCREEN.y - UI_BOTTOM)
	add_child(camera)
	camera.make_current()
	camera.position = world.player_pos + _view_offset()
	_clamp_camera()

	hud = WorldHUD.new()
	hud.map = self
	add_child(hud)

	_sync_tokens()
	_update_day_tint()

	if Game.game_over:
		_show_game_over()
	elif Game.open_town and not world.towns.is_empty():
		Game.open_town = false
		_open_town(world.towns[0])
		if Game.open_menu == "mercado":
			Game.open_menu = ""
			hud.show_market(world.towns[0])
	elif Game.open_menu == "companhia":
		Game.open_menu = ""
		open_company()
	elif Game.open_menu != "":
		open_pause_menu()
		if Game.open_menu == "salvar":
			hud.show_save_slots("save", hud.show_pause_menu)
		elif Game.open_menu == "carregar":
			hud.show_save_slots("load", hud.show_pause_menu)
		Game.open_menu = ""


func _process(delta: float) -> void:
	_pan_camera_with_keys(delta)
	if not modal_open and not Game.game_over:
		if Game.auto_travel:
			_auto_travel_step()
		var moving := not world.player_path.is_empty()
		if not paused and (moving or camping):
			_advance(delta / SECONDS_PER_DAY)
	_sync_tokens()
	if follow_camera:
		camera.position = camera.position.lerp(world.player_pos + _view_offset(), minf(1.0, delta * 6.0))
		_clamp_camera()
	_update_hover()
	_update_day_tint()
	hud.update_status()
	marker_layer.queue_redraw()


## Avança "dd" dias: tempo, companhia e bandos.
func _advance(dd: float) -> void:
	Game.advance_time(dd, camping)
	if Game.game_over:
		_show_game_over()
		return

	if target_party != null:
		if world.party_by_id(target_party.id) == null:
			target_party = null
		else:
			_repath_left -= dd
			if _repath_left <= 0.0:
				_path_to_party(target_party)

	var before := world.player_pos
	world.player_pos = world.travel(world.player_pos, world.player_path, PLAYER_SPEED * dd)
	player_token.face(world.player_pos.x - before.x)

	var can_detect := Game.encounter_grace <= 0.0
	for p in world.parties:
		var party: EnemyParty = p
		party.update(dd, world, world.player_pos, can_detect, Game.rng)

	if _check_encounter():
		return
	if world.player_path.is_empty() and not camping:
		paused = true
		if target_town != null and world.player_pos.distance_to(world.cell_center(target_town.cell)) < 4.0:
			_open_town(target_town)


func _check_encounter() -> bool:
	for p in world.parties:
		var party: EnemyParty = p
		if party.pos.distance_to(world.player_pos) >= 18.0:
			continue
		# A trégua (depois de uma batalha, de recuar ou de sair da cidade) protege de
		# ser pego, mas não impede a companhia de atacar um bando por vontade própria.
		if Game.encounter_grace > 0.0 and party != target_party:
			continue
		_begin_encounter(party)
		return true
	return false


func _begin_encounter(party: EnemyParty) -> void:
	var initiated := target_party == party
	paused = true
	camping = false
	modal_open = true
	target_party = null
	target_town = null
	world.player_path = []
	hud.show_encounter(party, initiated)


# ------------------------------------------------------------------ ações (chamadas pela interface)

func confirm_fight(party: EnemyParty) -> void:
	Game.start_battle(party)


func toggle_pause() -> void:
	if modal_open or Game.game_over:
		return
	if world.player_path.is_empty() and not camping:
		return
	paused = not paused


func toggle_camp() -> void:
	if modal_open or Game.game_over:
		return
	camping = not camping
	world.player_path = []
	target_town = null
	target_party = null
	paused = not camping
	if camping:
		Game.add_log("A companhia monta acampamento para cuidar dos feridos.")


func leave_town() -> void:
	modal_open = false
	hud.close_modal()
	Game.encounter_grace = maxf(Game.encounter_grace, 0.1)


func hire(town: Town, index: int) -> void:
	Game.hire(town, index)
	refresh_player_token()
	hud.show_town(town)


func rest_in_town(town: Town) -> void:
	Game.rest()
	hud.show_town(town)
	if Game.game_over:
		_show_game_over()


func accept_contract(town: Town) -> void:
	Game.accept_contract(town)
	hud.show_town(town)


func claim_contract(town: Town) -> void:
	Game.claim_contract(town)
	hud.show_town(town)


func start_new_campaign() -> void:
	Game.new_campaign()
	get_tree().reload_current_scene()


# ------------------------------------------------------------------ menu de pausa e saves

func open_pause_menu() -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_pause_menu()


func close_pause_menu() -> void:
	modal_open = false
	hud.close_modal()


func save_to_slot(slot: String) -> void:
	var ok := Game.save_game(slot)
	var label := SaveSystem.slot_label(slot).to_lower()
	hud.refresh_save_slots("Jogo salvo no %s." % label if ok else "Não foi possível salvar no %s." % label)


func load_from_slot(slot: String) -> void:
	# Se der certo, o Game recarrega o mapa com a campanha salva.
	if not Game.load_game(slot):
		hud.refresh_save_slots("Não foi possível carregar o %s." % SaveSystem.slot_label(slot).to_lower())


func go_to_main_menu() -> void:
	Game.leave_to_menu()


func quit_game() -> void:
	Game.quit_game()


## Esc: abre/fecha o menu, volta da tela atual ou sai da cidade.
func _on_escape() -> void:
	match hud.modal_kind:
		"":
			open_pause_menu()
		"pause":
			close_pause_menu()
		"slots", "company", "market":
			hud.modal_back()
		"town":
			leave_town()


# ------------------------------------------------------------------ companhia

func open_company() -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_company(close_company)


func close_company() -> void:
	modal_open = false
	hud.close_modal()
	refresh_player_token()


func _open_town(town: Town) -> void:
	paused = true
	camping = false
	modal_open = true
	target_town = null
	world.player_path = []
	Game.visit_town(town)
	hud.show_town(town)


func _show_game_over() -> void:
	paused = true
	modal_open = true
	hud.show_game_over()


# ------------------------------------------------------------------ entrada

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_left_click(get_global_mouse_position())
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(2.0)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(1.0)
	elif event is InputEventMouseMotion and _dragging:
		camera.position -= event.relative / camera.zoom.x
		follow_camera = false
		_clamp_camera()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			toggle_pause()
		elif event.keycode == KEY_R:
			toggle_camp()
		elif event.keycode == KEY_C:
			follow_camera = true
		elif event.keycode == KEY_ESCAPE:
			_on_escape()
		elif event.keycode == KEY_I:
			if hud.modal_kind == "company":
				hud.modal_back()
			else:
				open_company()


func _on_left_click(pos: Vector2) -> void:
	if modal_open or Game.game_over:
		return
	camping = false
	var party := _party_at(pos)
	if party != null:
		target_party = party
		target_town = null
		_path_to_party(party)
	else:
		var town := _town_at(pos)
		var cell := town.cell if town != null else world.world_to_cell(pos)
		if not world.is_walkable(cell):
			hud.flash_hint("Não dá para passar por aí.")
			return
		target_party = null
		target_town = town
		world.player_path = world.find_path(world.player_pos, cell)
		if town != null and world.player_pos.distance_to(world.cell_center(cell)) < 4.0:
			_open_town(town)
			return
	paused = world.player_path.is_empty()
	follow_camera = true


func _path_to_party(party: EnemyParty) -> void:
	world.player_path = world.find_path(world.player_pos, world.world_to_cell(party.pos))
	world.player_path.append(party.pos)
	_repath_left = 0.03


func _party_at(pos: Vector2) -> EnemyParty:
	for p in world.parties:
		var party: EnemyParty = p
		if pos.distance_to(party.pos + Vector2(0, -10)) < 22.0:
			return party
	return null


func _town_at(pos: Vector2) -> Town:
	for t in world.towns:
		var town: Town = t
		if pos.distance_to(world.cell_center(town.cell)) < 28.0:
			return town
	return null


func _mouse_over_ui() -> bool:
	var mp := hud.mouse_screen_position()
	return mp.x >= UI_RIGHT or mp.y <= UI_TOP or mp.y >= UI_BOTTOM


func _update_hover() -> void:
	if modal_open or _mouse_over_ui():
		hud.set_tooltip("")
		return
	var pos := get_global_mouse_position()
	var party := _party_at(pos)
	if party != null:
		var lines: Array = ["%s  (%s)" % [party.display_name, party.strength_name()], party.army_summary()]
		if not Game.contract.is_empty() and int(Game.contract["party_id"]) == party.id:
			lines.append("◆ Alvo do seu contrato")
		lines.append("Clique para atacar")
		hud.set_tooltip("\n".join(lines))
		return
	var town := _town_at(pos)
	if town != null:
		hud.set_tooltip("%s\nClique para visitar: recrutar, descansar e contratos" % town.display_name)
		return
	var cell := world.world_to_cell(pos)
	if cell.x < 0 or cell.y < 0 or cell.x >= WorldState.W or cell.y >= WorldState.H:
		hud.set_tooltip("")
		return
	hud.set_tooltip(world.terrain_description(cell))


# ------------------------------------------------------------------ desenho

func _draw_terrain() -> void:
	var t := WorldState.TILE
	for y in WorldState.H:
		for x in WorldState.W:
			var kind := world.terrain_at(Vector2i(x, y))
			var variant := (x * 7 + y * 13) % 4
			terrain_layer.draw_texture_rect(PixelArt.world_tile(kind, variant), Rect2(x * t, y * t, t, t), false)
	for line in world.road_lines:
		terrain_layer.draw_polyline(line, Color(0.36, 0.27, 0.17), 10.0)
	for line in world.road_lines:
		terrain_layer.draw_polyline(line, Color(0.64, 0.52, 0.34), 6.0)


func _draw_markers() -> void:
	if world.player_path.is_empty():
		return
	var prev := world.player_pos
	var dot := Color(1.0, 0.95, 0.8, 0.9)
	for p in world.player_path:
		var point: Vector2 = p
		var steps := int(prev.distance_to(point) / 10.0)
		for i in steps:
			var q := prev.lerp(point, float(i + 1) / float(steps + 1))
			marker_layer.draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), dot)
		prev = point
	var dest: Vector2 = world.player_path.back()
	marker_layer.draw_line(dest + Vector2(-6, -6), dest + Vector2(6, 6), Color(0.95, 0.76, 0.3), 3.0)
	marker_layer.draw_line(dest + Vector2(-6, 6), dest + Vector2(6, -6), Color(0.95, 0.76, 0.3), 3.0)


func _build_towns() -> void:
	for t in world.towns:
		var town: Town = t
		var center := world.cell_center(town.cell)
		var s := Sprite2D.new()
		s.texture = PixelArt.town_texture()
		s.scale = Vector2(3, 3)
		s.position = center + Vector2(0, -4)
		town_layer.add_child(s)
		var l := Label.new()
		l.text = town.display_name
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
		l.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.03))
		l.add_theme_constant_override("outline_size", 5)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(180, 20)
		l.position = center + Vector2(-90, 18)
		town_layer.add_child(l)


func refresh_player_token() -> void:
	if Game.company.is_empty():
		return
	var tex := PixelArt.unit_texture(Game.company[0], GameData.TEAM_PLAYER)
	player_token.setup(tex, Color(0.4, 0.65, 1.0))
	player_token.badge = str(Game.company.size())
	player_token.queue_redraw()


func _sync_tokens() -> void:
	player_token.position = world.player_pos
	var alive := {}
	for p in world.parties:
		var party: EnemyParty = p
		alive[party.id] = true
		var token: MapToken = party_tokens.get(party.id)
		if token == null:
			token = MapToken.new()
			token_layer.add_child(token)
			token.setup(PixelArt.unit_texture(party.leader, GameData.TEAM_ENEMY), Color(1.0, 0.4, 0.32))
			token.position = party.pos
			party_tokens[party.id] = token
		token.face(party.pos.x - token.position.x)
		token.position = party.pos
		var is_target: bool = not Game.contract.is_empty() and int(Game.contract["party_id"]) == party.id \
			and not Game.contract.get("done", false)
		var badge := str(party.army.size())
		if token.highlight != is_target or token.badge != badge:
			token.highlight = is_target
			token.badge = badge
			token.queue_redraw()
	for id in party_tokens.keys():
		if not alive.has(id):
			party_tokens[id].queue_free()
			party_tokens.erase(id)


func _update_day_tint() -> void:
	var h := fposmod(Game.time_days, 1.0) * 24.0
	var night := Color(0.5, 0.55, 0.78)
	var day := Color(1, 1, 1)
	var dusk := Color(0.97, 0.8, 0.66)
	var c := day
	if h < 5.0 or h >= 21.0:
		c = night
	elif h < 7.0:
		c = night.lerp(day, (h - 5.0) / 2.0)
	elif h >= 19.5:
		c = dusk.lerp(night, (h - 19.5) / 1.5)
	elif h >= 18.0:
		c = day.lerp(dusk, (h - 18.0) / 1.5)
	day_tint.color = c


# ------------------------------------------------------------------ câmera

## Desloca a câmera para a companhia ficar no centro da área visível (sem o painel).
func _view_offset() -> Vector2:
	return Vector2((UIStyle.SCREEN.x - UI_RIGHT) / 2.0, 0.0) / camera.zoom.x if camera != null else Vector2.ZERO


func _set_zoom(z: float) -> void:
	camera.zoom = Vector2(z, z)
	_clamp_camera()


func _pan_camera_with_keys(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if dir != Vector2.ZERO:
		# divide pelo time_scale para a câmera não acelerar junto com --speed
		camera.position += dir.normalized() * CAMERA_PAN_SPEED * delta / maxf(Engine.time_scale, 0.01) / camera.zoom.x
		follow_camera = false
		_clamp_camera()


func _clamp_camera() -> void:
	var half := UIStyle.SCREEN / 2.0 / camera.zoom.x
	camera.position.x = clampf(camera.position.x, camera.limit_left + half.x, camera.limit_right - half.x)
	camera.position.y = clampf(camera.position.y, camera.limit_top + half.y, camera.limit_bottom - half.y)


# ------------------------------------------------------------------ depuração

## --auto-travel: caça sozinho o bando mais próximo (para testar o ciclo completo).
func _auto_travel_step() -> void:
	if target_party != null and world.party_by_id(target_party.id) != null:
		return
	var best: EnemyParty = null
	var best_dist := INF
	for p in world.parties:
		var party: EnemyParty = p
		var d := party.pos.distance_to(world.player_pos)
		if d < best_dist:
			best_dist = d
			best = party
	if best != null:
		target_party = best
		_path_to_party(best)
		paused = false
