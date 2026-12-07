class_name SaveSystem
extends RefCounted
## Arquivos de save: um espaço automático e três manuais, em JSON.
##
## Os arquivos ficam em user://saves, que no Windows é
## %APPDATA%\Godot\app_userdata\Lâminas de Aluguel\saves\
## O JSON é legível de propósito: dá para abrir no Bloco de Notas e ver o que foi salvo.
##
## O que vai dentro de cada arquivo é montado por Game.to_save_dict(); aqui só se lê
## e grava, com cuidado para não perder o save antigo se algo der errado no meio.

## Versão atual do formato. Aumente quando o formato mudar.
## v1: primeira versão. v2: equipamento (armadura, elmo), bagagem, mercado, níveis.
## v3: Determinação e ferimentos. v4: escudos e talentos. v5: raças e o povo de cada cidade.
const SAVE_VERSION := 5
## Saves a partir desta versão ainda são lidos (os campos novos ganham valores padrão).
const MIN_SAVE_VERSION := 1
const AUTOSAVE := "autosave"
const MANUAL_SLOTS := ["slot_1", "slot_2", "slot_3"]

## Pasta dos saves. Os testes trocam com --save-dir=... para não mexer nos saves de verdade.
static var save_dir := "user://saves"


static func all_slots() -> Array:
	return [AUTOSAVE] + MANUAL_SLOTS


static func slot_path(slot: String) -> String:
	return save_dir.path_join(slot + ".json")


static func slot_label(slot: String) -> String:
	if slot == AUTOSAVE:
		return "Automático"
	var i := MANUAL_SLOTS.find(slot)
	return "Espaço %d" % (i + 1) if i >= 0 else slot


## Grava num arquivo temporário e só depois troca pelo definitivo:
## se o jogo fechar no meio da gravação, o save anterior continua inteiro.
static func write(slot: String, data: Dictionary) -> bool:
	var err := DirAccess.make_dir_recursive_absolute(save_dir)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("Não foi possível criar a pasta de saves: %s" % save_dir)
		return false
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Não foi possível gravar %s (erro %d)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(data, "\t", false, true))
	var write_error := f.get_error()
	f.close()
	if write_error != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	return DirAccess.rename_absolute(tmp, path) == OK


## Lê um save. Devolve {} se o arquivo não existir, estiver corrompido ou for de outra versão.
static func read(slot: String) -> Dictionary:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_warning("Save corrompido: %s (linha %d: %s)" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	var data = json.data
	if not data is Dictionary:
		return {}
	var meta = data.get("meta")
	if not meta is Dictionary:
		return {}
	var version := int(meta.get("version", 0))
	if version < MIN_SAVE_VERSION or version > SAVE_VERSION:
		return {}
	return data


## Resumo do save para mostrar na tela (data, dia, ouro...). Vazio se não houver save.
static func info(slot: String) -> Dictionary:
	return read(slot).get("meta", {})


static func exists(slot: String) -> bool:
	return not info(slot).is_empty()


## O espaço salvo mais recentemente, ou "" se não houver nenhum.
static func latest_slot() -> String:
	var best := ""
	var best_time := -1.0
	for slot in all_slots():
		var meta := info(slot)
		if meta.is_empty():
			continue
		var t := float(meta.get("saved_unix", 0.0))
		if t > best_time:
			best_time = t
			best = slot
	return best


static func delete(slot: String) -> void:
	if FileAccess.file_exists(slot_path(slot)):
		DirAccess.remove_absolute(slot_path(slot))


# ------------------------------------------------------------------ conversões para JSON
# O JSON só conhece números, textos, listas e dicionários: vetores viram listas [x, y].

static func vec_to_array(v: Vector2) -> Array:
	return [v.x, v.y]


static func array_to_vec(a) -> Vector2:
	if a is Array and a.size() >= 2:
		return Vector2(float(a[0]), float(a[1]))
	return Vector2.ZERO


static func cell_to_array(c: Vector2i) -> Array:
	return [c.x, c.y]


static func array_to_cell(a) -> Vector2i:
	if a is Array and a.size() >= 2:
		return Vector2i(int(a[0]), int(a[1]))
	return Vector2i.ZERO


## Lista de pontos -> [x0, y0, x1, y1, ...] (aceita Array ou PackedVector2Array).
static func points_to_array(points) -> Array:
	var out: Array = []
	for p in points:
		var v: Vector2 = p
		out.append(v.x)
		out.append(v.y)
	return out


static func array_to_points(a) -> Array:
	var out: Array = []
	if not a is Array:
		return out
	for i in range(0, a.size() - 1, 2):
		out.append(Vector2(float(a[i]), float(a[i + 1])))
	return out


## Oferta ou contrato vindo do JSON: ids e valores voltam a ser inteiros.
static func clean_offer(d) -> Dictionary:
	if not d is Dictionary or d.is_empty():
		return {}
	var out: Dictionary = d.duplicate()
	for key in ["party_id", "reward"]:
		if out.has(key):
			out[key] = int(out[key])
	if out.has("done"):
		out["done"] = bool(out["done"])
	return out
