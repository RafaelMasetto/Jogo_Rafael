class_name BattleUnit
extends Node2D
## Um combatente em campo: visual, animações e posição no grid.
## As regras (acerto, dano, turnos) ficam em battle.gd; aqui é só "corpo".

var data: Combatant
var team := 0
var cell := Vector2i.ZERO
var ap := 0
## Casas que ainda pode andar de graça neste turno (Galope dos centauros).
var free_steps := 0
var has_waited := false
var active := false
var round_initiative := 0
## GameData.Morale: firme, abalado ou fugindo (só durante esta batalha).
var morale: int = GameData.Morale.STEADY
## Parede de escudos de pé (até o próximo turno dele).
var shield_wall := false
## Já usou o Grito de guerra nesta batalha.
var cried := false

var sprite: Sprite2D
## Imagem parada do boneco, para os retratos (o sprite pode estar tocando a respiração).
var portrait: Texture2D
var _time := 0.0

## Respiração: só para arte pronta que tem tira de quadros (PixelArt.unit_idle_strip).
const IDLE_FRAME_TIME := 0.18
var _idle_frames := 1
var _idle_clock := 0.0


func setup(combatant: Combatant, team_id: int, start_cell: Vector2i, world_pos: Vector2) -> void:
	data = combatant
	team = team_id
	cell = start_cell
	position = world_pos
	ap = data.max_ap
	portrait = PixelArt.unit_texture(data, team)
	sprite = Sprite2D.new()
	sprite.texture = portrait
	sprite.centered = false
	var tex_size := portrait.get_size()
	# A origem do nó fica nos pés do personagem (bom para ordenar a profundidade).
	sprite.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)
	var strip := PixelArt.unit_idle_strip(data, team)
	if strip != null:
		_idle_frames = int(strip.get_width() / tex_size.x)
		sprite.texture = strip
		sprite.hframes = _idle_frames
		# Cada um começa num ponto da respiração, para o bando não respirar em coro.
		_idle_clock = posmod(start_cell.x * 3 + start_cell.y * 5, _idle_frames) * IDLE_FRAME_TIME
	var s := PixelArt.pixel_scale(sprite.texture)
	sprite.scale = Vector2(s, s)
	add_child(sprite)
	face(1.0 if team == GameData.TEAM_PLAYER else -1.0)


func is_alive() -> bool:
	return data != null and data.hp > 0


func is_fleeing() -> bool:
	return morale == GameData.Morale.FLEEING


func set_morale(value: int) -> void:
	morale = clampi(value, GameData.Morale.STEADY, GameData.Morale.FLEEING)
	if is_fleeing():
		shield_wall = false  # quem foge larga a formação
	queue_redraw()


func set_shield_wall(value: bool) -> void:
	shield_wall = value
	queue_redraw()


## Vira o sprite para a direita (dir_x > 0) ou esquerda (dir_x < 0).
func face(dir_x: float) -> void:
	if absf(dir_x) < 0.01:
		return
	sprite.scale.x = PixelArt.pixel_scale(sprite.texture) * (1.0 if dir_x > 0.0 else -1.0)


func face_towards(world_pos: Vector2) -> void:
	face(world_pos.x - position.x)


func set_active(value: bool) -> void:
	active = value
	_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if _idle_frames > 1 and is_alive():
		_idle_clock = fmod(_idle_clock + delta, IDLE_FRAME_TIME * _idle_frames)
		sprite.frame = int(_idle_clock / IDLE_FRAME_TIME)
	if active:
		_time += delta
		queue_redraw()


func _draw() -> void:
	# Sombra e anel com a cor do time, nos pés.
	var ring := Color(0.4, 0.65, 1.0, 0.8) if team == GameData.TEAM_PLAYER else Color(1.0, 0.4, 0.32, 0.8)
	draw_set_transform(Vector2(0, -3), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 27.0, Color(0, 0, 0, 0.3))
	draw_arc(Vector2.ZERO, 27.0, 0.0, TAU, 32, ring, 4.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if data == null:
		return

	# Barra de vida acima da cabeça (14 px acima do topo do sprite: -94 nos bonecos de 20 pixels).
	var bar_w := 44.0
	var top := -sprite.texture.get_height() * absf(sprite.scale.y) - 14.0
	draw_rect(Rect2(-bar_w / 2.0 - 2.0, top - 2.0, bar_w + 4.0, 9.0), Color(0.07, 0.05, 0.05))
	var frac := clampf(float(data.hp) / float(data.max_hp), 0.0, 1.0)
	draw_rect(Rect2(-bar_w / 2.0, top, bar_w * frac, 5.0), GameData.hp_color(frac))

	# Moral: "!" amarelo = abalado; bandeira branca = fugindo.
	if morale != GameData.Morale.STEADY:
		var badge := Vector2(-bar_w / 2.0 - 11.0, top + 2.0)
		var fleeing := morale == GameData.Morale.FLEEING
		draw_circle(badge, 8.0, Color(0.07, 0.05, 0.05))
		draw_circle(badge, 6.5, Color(0.92, 0.92, 0.88) if fleeing else Color(0.95, 0.72, 0.2))
		if fleeing:
			draw_line(badge + Vector2(-2.5, 4.5), badge + Vector2(-2.5, -4.5), Color(0.25, 0.18, 0.12), 1.5)
			draw_rect(Rect2(badge + Vector2(-2.0, -4.5), Vector2(5.0, 3.5)), Color(0.25, 0.18, 0.12))
		else:
			draw_rect(Rect2(badge + Vector2(-1.0, -4.5), Vector2(2.0, 5.5)), Color(0.15, 0.08, 0.04))
			draw_rect(Rect2(badge + Vector2(-1.0, 2.5), Vector2(2.0, 2.0)), Color(0.15, 0.08, 0.04))

	# Parede de escudos: escudinho azul à direita da barra.
	if shield_wall:
		var c := Vector2(bar_w / 2.0 + 11.0, top + 2.0)
		var outer := PackedVector2Array([c + Vector2(-7, -7), c + Vector2(7, -7), c + Vector2(7, 1), c + Vector2(0, 8), c + Vector2(-7, 1)])
		var inner := PackedVector2Array([c + Vector2(-5, -5), c + Vector2(5, -5), c + Vector2(5, 0), c + Vector2(0, 5.5), c + Vector2(-5, 0)])
		draw_colored_polygon(outer, Color(0.07, 0.05, 0.05))
		draw_colored_polygon(inner, Color(0.55, 0.75, 1.0))

	# Setinha dourada pulando sobre quem está agindo.
	if active:
		var bob := sin(_time * 6.0) * 3.0
		var tip := Vector2(0, top - 6.0 + bob)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-8, -10), tip + Vector2(8, -10)]), Color(0.95, 0.76, 0.3))


# ------------------------------------------------------------------ animações

## Altura do voo, em pixels de tela (o sprite sobe; a sombra fica no chão).
const FLIGHT_HEIGHT := -26.0


## Anda pelas casas do caminho, com um pulinho a cada passo.
## "flying": já está no ar (ver take_off()), então desliza sem pular.
func move_along(path: Array, grid: BattleGrid, flying := false) -> void:
	for step in path:
		var next_cell: Vector2i = step
		var target := grid.cell_to_world(next_cell)
		face(target.x - position.x)
		var t := create_tween()
		t.tween_property(self, "position", target, 0.16)
		if not flying:
			var hop := create_tween()
			hop.tween_property(sprite, "position:y", -6.0, 0.08)
			hop.tween_property(sprite, "position:y", 0.0, 0.08)
		await t.finished
		cell = next_cell


## Levanta voo (antes de um movimento voando).
func take_off() -> void:
	var t := create_tween()
	t.tween_property(sprite, "position:y", FLIGHT_HEIGHT, 0.12).set_ease(Tween.EASE_OUT)
	await t.finished


## Pousa (depois de um movimento voando).
func land() -> void:
	var t := create_tween()
	t.tween_property(sprite, "position:y", 0.0, 0.12).set_ease(Tween.EASE_IN)
	await t.finished


## Avança na direção do alvo (o golpe). Depois chame recover().
func lunge(target_pos: Vector2) -> void:
	face_towards(target_pos)
	var dir := (target_pos - position).normalized()
	var t := create_tween()
	t.tween_property(sprite, "position", dir * 18.0, 0.09).set_ease(Tween.EASE_OUT)
	await t.finished


func recover() -> void:
	var t := create_tween()
	t.tween_property(sprite, "position", Vector2.ZERO, 0.14)


func play_hurt() -> void:
	queue_redraw()
	sprite.modulate = Color(1.0, 0.3, 0.3)
	var t := create_tween()
	t.tween_property(sprite, "modulate", Color.WHITE, 0.3)
	var shake := create_tween()
	shake.tween_property(sprite, "position:x", 5.0, 0.04)
	shake.tween_property(sprite, "position:x", -5.0, 0.05)
	shake.tween_property(sprite, "position:x", 0.0, 0.04)
	await t.finished


func play_dodge() -> void:
	var base_y := sprite.position.y  # quem está voando desvia lá no alto
	var t := create_tween()
	t.tween_property(sprite, "position:y", base_y - 10.0, 0.08)
	t.tween_property(sprite, "position:y", base_y, 0.1)
	await t.finished


## Sai correndo pela borda do mapa e some.
func play_escape(dir_x: float) -> void:
	active = false
	queue_redraw()
	face(dir_x)
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "position:x", position.x + dir_x * 48.0, 0.45)
	t.tween_property(self, "modulate:a", 0.0, 0.45)
	await t.finished


func play_death() -> void:
	active = false
	queue_redraw()
	var fall_dir := -1.0 if sprite.scale.x > 0.0 else 1.0
	var t := create_tween().set_parallel(true)
	t.tween_property(sprite, "rotation", fall_dir * PI / 2.0, 0.3)
	t.tween_property(self, "modulate:a", 0.0, 0.7).set_delay(0.3)
	await t.finished
