class_name PixelArt
extends RefCounted
## Gera toda a arte em pixel do protótipo direto no código.
##
## Cada sprite é um "desenho" feito de letras: cada letra é uma cor da paleta
## e "." é transparente. Os desenhos são empilhados em camadas (corpo, elmo,
## arma...) e depois recebem um contorno escuro automático.
## Quando tivermos arte desenhada à mão, basta trocar estas funções por
## load("res://arte/....png").

## Cada pixel do desenho vira SCALE x SCALE pixels na tela.
const SCALE := 4

## Arte pronta (PNG) que substitui o boneco montado em código, por "raça_ofício".
## O valor é a escala na tela: arte mais detalhada tem mais pixels e escala menor.
## O arquivo fica em UNIT_ART_DIR, virado para a direita, com a roupa do time em azul
## (os inimigos ganham a roupa em vermelho). Ainda não muda com o equipamento.
## Respiração (opcional): "<raça>_<ofício>_idle.png" na mesma pasta, com os quadros lado a lado,
## cada um do tamanho do boneco parado (o boneco parado é o 1º quadro).
const UNIT_ART_DIR := "res://assets/units/"
const UNIT_ART := {
	"anao_espadachim": 2,
}

static var _cache := {}

# ---------------------------------------------------------------- personagens
# Tela de 16x20, virado para a direita. Letras do corpo:
# s pele, k pele sombreada, e olho, h cabelo, c/C roupa (cor do time),
# b cinto, y fivela/ouro, p/P calça, f botas.
const BODY := [
	"................",
	"................",
	"................",
	".......hhh......",
	"......hhhhh.....",
	"......hhhss.....",
	"......hhses.....",
	"......hssss.....",
	".......kss......",
	".....Cccccc.....",
	"....CCcccccc....",
	"....CCcccccc....",
	"....kCcccccs....",
	".....bbbbyb.....",
	".....Cccccc.....",
	"......pp.pp.....",
	"......PP.pp.....",
	"......PP.pp.....",
	".....fff.fff....",
	"................",
]

# m/M/l metal (normal, sombra, brilho)
const HELMET := [
	"................",
	"................",
	".......mmm......",
	"......mlmmm.....",
	"......mmmmM.....",
	".....MMMMMMM....",
	"..........M.....",
]

# u/U capuz (cor depende do time)
const HOOD := [
	"................",
	"................",
	"................",
	"......uuuu......",
	".....uuuuuu.....",
	".....Uuuu.......",
	".....Uuu........",
	".....Uuu........",
	".....UUu........",
	".....UU.........",
]

const CLOSED_HELMET := [
	"................",
	"................",
	".......mmm......",
	"......mlmmm.....",
	"......mmmmM.....",
	".....MMMMMMM....",
	"......mmMeM.....",
	"......mmmmM.....",
	".......mmM......",
]

# Armaduras por cima da roupa (a cor do time continua aparecendo nos braços).
# d/D couro
const LEATHER := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"................",
	"......dddD......",
	"......dddD......",
	"......dddD......",
]

const CHAIN_MAIL := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	".......mMm......",
	"......mMmMm.....",
	"......MmMmM.....",
	"......mMmMm.....",
	"................",
	"......MmMmM.....",
]

const PLATE := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"......mlmmM.....",
	"......llmmmM....",
	"......lmmmmM....",
	"......mmmmM.....",
	"................",
	"......MmMmM.....",
]

const BODY_ARMOR_SPRITES := {"couro": LEATHER, "cota": CHAIN_MAIL, "placas": PLATE}

const MASK := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"........uuu.....",
	"........uu......",
]

const PLUME := [
	"....rrr.........",
	".....rrrr.......",
]

# ---------------------------------------------------------------- raças
# Anões: barba (cor do cabelo) por cima da armadura; depois o boneco perde 2 linhas
# das pernas (ver DWARF_CUT_FROM), ficando mais baixo e atarracado.
const DWARF_BEARD := [
	"................", "................", "................", "................",
	"................", "................", "................",
	"........hhh.....",
	".......hhhhh....",
	".......hhhhh....",
	"........hhh.....",
	".........h......",
]
## Linhas tiradas das pernas dos anões (a partir desta, quantas).
const DWARF_CUT_FROM := 15
const DWARF_CUT_ROWS := 2

# Elfos: orelha pontuda saindo pela nuca (aparece até por cima do capuz).
const ELF_EARS := [
	"................", "................", "................", "................",
	"....s...........",
	"....ss..........",
	".....s..........",
]

# Alados: bico (a) e asas dobradas nas costas (v/V, cor das penas), desenhadas antes do corpo.
const BIRD_BEAK := [
	"................", "................", "................", "................",
	"................", "................",
	"...........a....",
	"...........aa...",
]

const WINGS := [
	"................", "................", "................", "................",
	"................", "................",
	"....v...........",
	"...vvv..........",
	"..vvvvv.........",
	"..vvVvv.........",
	".vvvVv..........",
	".vvVVv..........",
	".vVVv...........",
	"..vVV...........",
	"..vV............",
	"...V............",
]

# Centauros: corpo de cavalo (o/O pelagem, n cauda, f cascos) num desenho de 20 de largura;
# o tronco humano vai por cima, deslocado CENTAUR_OFFSET para a frente.
const HORSE := [
	"....................", "....................", "....................", "....................",
	"....................", "....................", "....................", "....................",
	"....................", "....................", "....................", "....................",
	"..ooooo.............",
	".ooooooooooooooo....",
	"noooooooooooooooo...",
	"n.OOooooooooooOO....",
	"n.OO.oo....OO.oo....",
	"..OO.oo....OO.oo....",
	"..ff.ff....ff.ff....",
]
const CENTAUR_OFFSET := Vector2i(4, 0)
const CENTAUR_SIZE := Vector2i(20, 20)

# w/W madeira, x corda do arco
const SWORD := [
	"................",
	"................",
	"................",
	"............l...",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"...........yyyy.",
	"............w...",
	"............y...",
]

const SPEAR := [
	"............l...",
	"...........mlm..",
	"...........mlm..",
	"............m...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
]

const AXE := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"............wm..",
	"............wml.",
	"............wml.",
	"............wml.",
	"............wm..",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
]

const BOW := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"............w...",
	"............xw..",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............xw..",
	"............w...",
]

const LONGSWORD := [
	"................",
	"............l...",
	"............lm..",
	"...........llm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmM..",
	"..........yyyyy.",
	"............w...",
	"............y...",
]

const WAR_SPEAR := [
	"............l...",
	"...........mlm..",
	"..........mmlmm.",
	"...........mlm..",
	"............m...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
]

const GREAT_AXE := [
	"................",
	"................",
	"................",
	"................",
	"............w...",
	"...........mwm..",
	"..........mmwml.",
	"..........mmwml.",
	"..........mmwml.",
	"...........mwm..",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
]

const LONGBOW := [
	"................",
	"................",
	"............w...",
	"............xw..",
	"............x.w.",
	"............x.w.",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x.w.",
	"............x.w.",
	"............xw..",
	"............w...",
]

const GREATSWORD := [
	"............l...",
	"............lm..",
	"...........llm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmM..",
	".........yyyyyyy",
	"............w...",
	"............w...",
	"............W...",
	"...........yyy..",
]

## Desenho de cada arma (chave "sprite" em GameData.WEAPONS).
const WEAPON_SPRITES := {
	"espada": SWORD,
	"espada_larga": LONGSWORD,
	"espadao": GREATSWORD,
	"lanca": SPEAR,
	"lanca_guerra": WAR_SPEAR,
	"machado": AXE,
	"machado_guerra": GREAT_AXE,
	"arco": BOW,
	"arco_longo": LONGBOW,
}

# Escudos: seguros na frente do peito (desenhados antes da arma).
const ROUND_SHIELD := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	".......WWW......",
	"......WwwwW.....",
	"......WwmwW.....",
	"......WwMwW.....",
	"......WwwwW.....",
	".......WWW......",
]

const HEATER_SHIELD := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"......MmmmM.....",
	"......MccCM.....",
	"......McyCM.....",
	"......MccCM.....",
	".......McM......",
	"........M.......",
]

## Desenho de cada escudo (chave "look" do escudo em GameData.ARMORS).
const SHIELD_SPRITES := {"madeira": ROUND_SHIELD, "reforcado": HEATER_SHIELD}

# ---------------------------------------------------------------- cenário
# r/R/l pedra; g/G/L copa da árvore; t/T tronco
const ROCK := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"......lll.......",
	"....llrrrrr.....",
	"...lrrrrrrrr....",
	"..lrrrrrrrrrR...",
	"..rrrrrrrrrRR...",
	"..rrrrrrrrRRRR..",
	".rrrrrrrrRRRRR..",
	".RrrrrrrRRRRRR..",
	"..RRRRRRRRRRR...",
	"................",
	"................",
]

const TREE := [
	"................",
	"......LLLL......",
	"....LLLLgggg....",
	"...LLgggLgggG...",
	"..LLggggggggGG..",
	"..LgggLgggggGG..",
	".LggggggggggGGG.",
	".gggggggLgggGGG.",
	".ggLgggggggGGGG.",
	".gggggggggGGGGG.",
	"..gggggggGGGGG..",
	"..GgggggGGGGGG..",
	"...GGGGGGGGGG...",
	".....GGtTGG.....",
	"......ttT.......",
	"......ttT.......",
	"......ttT.......",
	".....tttTT......",
	"....tt...TT.....",
	"................",
]

# ---------------------------------------------------------------- mapa-mundo
const MINI_TREE := [
	"..L..",
	".LLg.",
	"LLggG",
	"LggGG",
	"gggGG",
	".GGG.",
	"..t..",
]

const HILL := [
	"...hhh...",
	".hhhhhHH.",
	"hhhhhHHHH",
]

# m/M/l rocha, s/S neve
const MOUNTAIN := [
	"......sS......",
	".....sssS.....",
	"....smmsSM....",
	"...mmmmmMMM...",
	"...mmmmmMMM...",
	"..mmmlmmMMMM..",
	"..mmmmmmMMMM..",
	".mmmmmmMMMMMM.",
	".mmlmmmMMMMMM.",
	"mmmmmmMMMMMMMM",
	"mmmmmMMMMMMMMM",
]

# b/B telhado da torre, f bandeira, s/S pedra, d porta
const TOWER := [
	"..ff.",
	"..b..",
	".bbb.",
	"bbbbB",
	".sss.",
	".sSs.",
	".sss.",
	".sdS.",
	".sdS.",
]

# r/R telhado, w/W parede, d porta
const HOUSE := [
	"...r...",
	"..rrR..",
	".rrrRR.",
	"rrrrRRR",
	".wwwWW.",
	".wdwWW.",
	".wdwWW.",
]

# x penas, w haste, m/l ponta
const ARROW := [
	"..........",
	".xx....m..",
	".xwwwwwml.",
	".xx....m..",
	"..........",
]


## Sprite de um combatente, montado em camadas conforme a raça, a classe e o time.
## Humanos, anões, elfos e alados: 16x20. Centauros: 20x20 (o corpo de cavalo é mais comprido).
static func unit_texture(c: Combatant, team: int) -> Texture2D:
	var art_id := "%s_%s" % [c.race_id, c.class_id]
	if UNIT_ART.has(art_id):
		return _unit_art(art_id, team)
	var look: Dictionary = GameData.CLASSES[c.class_id]["look"]
	var key := "unit|%s|%s|%s|%s|%s|%s|%d|%s" % [c.race_id, c.class_id, c.weapon_id, c.body_id, c.head_id, c.shield_id, team, c.hair_color.to_html()]
	if _cache.has(key):
		return _cache[key]

	var pal := _character_palette()
	pal["h"] = c.hair_color
	if team == GameData.TEAM_PLAYER:
		pal["c"] = Color("3d6aa3")
		pal["C"] = Color("2a4a75")
		pal["u"] = Color("4d6b3b")
		pal["U"] = Color("35492a")
	else:
		pal["c"] = Color("8e3a2c")
		pal["C"] = Color("5f261d")
		pal["u"] = Color("4f4236")
		pal["U"] = Color("362d25")
	_race_palette(pal, c)

	var centaur := c.race_id == "centauro"
	var size := CENTAUR_SIZE if centaur else Vector2i(16, 20)
	# Onde fica o "humano" dentro do desenho (no centauro, mais para a frente).
	var off := CENTAUR_OFFSET if centaur else Vector2i.ZERO
	var layers: Array = []
	if centaur:
		layers.append(HORSE)
		layers.append(_at(BODY.slice(0, 15), off))  # só o tronco: as pernas são do cavalo
	else:
		if c.race_id == "alado":
			layers.append(WINGS)
		layers.append(BODY)
	if BODY_ARMOR_SPRITES.has(c.body_id):
		layers.append(_at(BODY_ARMOR_SPRITES[c.body_id], off))
	if c.race_id == "anao":
		layers.append(DWARF_BEARD)
	var head_look: String = GameData.item(c.head_id).get("look", "")
	match head_look:
		"elmo":
			layers.append(_at(HELMET, off))
		"elmo_fechado":
			layers.append(_at(CLOSED_HELMET, off))
		"capuz":
			layers.append(_at(HOOD, off))
	if head_look != "elmo_fechado":
		if c.race_id == "elfo":
			layers.append(ELF_EARS)
		elif c.race_id == "alado":
			layers.append(BIRD_BEAK)
	if look.get("mask", false):
		layers.append(_at(MASK, off))
	if look.get("plume", false):
		layers.append(_at(PLUME, off))
	var shield_look: String = GameData.item(c.shield_id).get("look", "")
	if SHIELD_SPRITES.has(shield_look):
		layers.append(_at(SHIELD_SPRITES[shield_look], off))
	layers.append(_at(WEAPON_SPRITES.get(c.weapon()["sprite"], SWORD), off))

	var img := _draw_layers(layers, pal, size)
	if c.race_id == "anao":
		img = _cut_rows(img, DWARF_CUT_FROM, DWARF_CUT_ROWS)
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Escala na tela de um sprite de combatente (a arte pronta pode ter outra densidade de pixels).
static func pixel_scale(tex: Texture2D) -> float:
	return float(tex.get_meta("pixel_scale", SCALE))


## Tira de quadros da respiração de um combatente com arte pronta, ou null se ele não tiver.
## Os quadros ficam lado a lado, cada um do tamanho de unit_texture().
static func unit_idle_strip(c: Combatant, team: int) -> Texture2D:
	var art_id := "%s_%s" % [c.race_id, c.class_id]
	var path := UNIT_ART_DIR + art_id + "_idle.png"
	if not UNIT_ART.has(art_id) or not ResourceLoader.exists(path):
		return null
	return _team_art(path, team, UNIT_ART[art_id])


static func _unit_art(art_id: String, team: int) -> Texture2D:
	return _team_art(UNIT_ART_DIR + art_id + ".png", team, UNIT_ART[art_id])


## PNG de arte pronta na cor do time. O time do jogador é o azul do arquivo; o inimigo troca
## o azul por vermelho, como a roupa dos bonecos montados em código.
static func _team_art(path: String, team: int, scale: int) -> Texture2D:
	var key := "art|%s|%d" % [path, team]
	if _cache.has(key):
		return _cache[key]
	var source: Texture2D = load(path)
	var img := source.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if team != GameData.TEAM_PLAYER:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.0 and c.h > 0.52 and c.h < 0.7 and c.s > 0.25:
					img.set_pixel(x, y, Color.from_hsv(0.025, minf(c.s * 1.15, 1.0), c.v * 0.85, c.a))
	var tex := ImageTexture.create_from_image(img)
	tex.set_meta("pixel_scale", scale)
	_cache[key] = tex
	return tex


## Cores próprias de cada raça (pele, penas, pelagem).
static func _race_palette(pal: Dictionary, c: Combatant) -> void:
	match c.race_id:
		"anao":
			pal["s"] = Color("e3a98a")
			pal["k"] = Color("b97a5c")
		"elfo":
			pal["s"] = Color("f3d9c2")
			pal["k"] = Color("d2ab90")
		"alado":
			# Rosto e mãos cobertos de penas, um tom mais claro que a plumagem.
			pal["s"] = c.hair_color.lightened(0.3)
			pal["k"] = c.hair_color.lightened(0.1)
			pal["v"] = c.hair_color
			pal["V"] = c.hair_color.darkened(0.3)
			pal["a"] = Color("e8a33a")
		"centauro":
			pal["o"] = c.hair_color.lightened(0.18)
			pal["O"] = c.hair_color.darkened(0.15)
			pal["n"] = c.hair_color.darkened(0.35)


## Camada deslocada (para o tronco do centauro e o que vai em cima dele).
static func _at(rows: Array, offset: Vector2i):
	if offset == Vector2i.ZERO:
		return rows
	return {"rows": rows, "offset": offset}


## Tira "count" linhas a partir de "from_row"; as de cima descem (o boneco fica mais baixo).
static func _cut_rows(img: Image, from_row: int, count: int) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(img, Rect2i(0, 0, w, from_row), Vector2i(0, count))
	var below := from_row + count
	out.blit_rect(img, Rect2i(0, below, w, h - below), Vector2i(0, below))
	return out


## Árvores e pedras.
static func obstacle_texture(kind: String) -> Texture2D:
	var key := "obstacle|" + kind
	if _cache.has(key):
		return _cache[key]
	var pal := {
		"r": Color("8a8a86"), "R": Color("5f5f66"), "l": Color("b8b8b0"),
		"g": Color("2f6b35"), "G": Color("214d27"), "L": Color("4a8a44"),
		"t": Color("6b4a2c"), "T": Color("4a321e"),
	}
	var tex: Texture2D
	if kind == "arvore":
		tex = _compose([TREE], pal, Vector2i(16, 20))
	else:
		tex = _compose([ROCK], pal, Vector2i(16, 16))
	_cache[key] = tex
	return tex


static func arrow_texture() -> Texture2D:
	var key := "arrow"
	if _cache.has(key):
		return _cache[key]
	var pal := {"x": Color("e8e0d0"), "w": Color("8a5a32"), "m": Color("a8b0b8"), "l": Color("e4ecf0")}
	var tex := _compose([ARROW], pal, Vector2i(10, 5))
	_cache[key] = tex
	return tex


## Ladrilho de chão 16x16 gerado com ruído. kind: "grama", "flores" ou "estrada".
static func ground_texture(kind: String, variant: int) -> Texture2D:
	var key := "ground|%s|%d" % [kind, variant]
	if _cache.has(key):
		return _cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	if kind == "estrada":
		img.fill(Color("8d6f4a"))
		_speckle(img, rng, Color("765c3c"), 34)
		_speckle(img, rng, Color("a2845c"), 18)
		_speckle(img, rng, Color("b5a283"), 4)
	else:
		img.fill(Color("5b8a3d"))
		_speckle(img, rng, Color("4d7a33"), 40)
		_speckle(img, rng, Color("6c9b48"), 20)
		for i in 4:  # tufos de grama
			var x := rng.randi_range(1, 14)
			var y := rng.randi_range(2, 15)
			img.set_pixel(x, y, Color("7fae55"))
			img.set_pixel(x, y - 1, Color("7fae55"))
			img.set_pixel(x - 1, y - 2, Color("7fae55"))
		if kind == "flores":
			var colors := [Color("e8d36a"), Color("f2efe6"), Color("c77dd8")]
			for i in 3:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), colors[rng.randi() % colors.size()])
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Ladrilho 16x16 do mapa-mundo (desenhado com escala 2). kind = WorldState.Terrain.
static func world_tile(kind: int, variant: int) -> Texture2D:
	var key := "world|%d|%d" % [kind, variant]
	if _cache.has(key):
		return _cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	if kind == WorldState.Terrain.WATER:
		img.fill(Color("3b6ea8"))
		_speckle(img, rng, Color("34629a"), 30)
		for i in 3:  # ondinhas
			var x := rng.randi_range(1, 11)
			var y := rng.randi_range(1, 14)
			for k in 3:
				img.set_pixel(x + k, y, Color("6a9bd0"))
	elif kind == WorldState.Terrain.MOUNTAIN:
		img.fill(Color("6e6a58"))
		_speckle(img, rng, Color("5f5b4b"), 30)
		var pal := {
			"m": Color("8f8a80"), "M": Color("65615a"), "l": Color("aaa59a"),
			"s": Color("eef0f2"), "S": Color("c8ccd4"),
		}
		_overlay(img, [[MOUNTAIN, Vector2i(1, 3)]], pal)
	else:
		img.fill(Color("5f8f40"))
		_speckle(img, rng, Color("517d36"), 36)
		_speckle(img, rng, Color("70a04c"), 18)
		if kind == WorldState.Terrain.HILLS:
			var hill_pal := {"h": Color("86a052"), "H": Color("5d7a38")}
			_stamp(img, HILL, hill_pal, Vector2i(rng.randi_range(0, 3), rng.randi_range(2, 4)))
			_stamp(img, HILL, hill_pal, Vector2i(rng.randi_range(6, 7), rng.randi_range(9, 11)))
		elif kind == WorldState.Terrain.FOREST:
			var tree_pal := {"g": Color("2f6b35"), "G": Color("214d27"), "L": Color("4a8a44"), "t": Color("4a321e")}
			_overlay(img, [
				[MINI_TREE, Vector2i(rng.randi_range(0, 3), rng.randi_range(0, 1))],
				[MINI_TREE, Vector2i(rng.randi_range(8, 10), rng.randi_range(0, 2))],
				[MINI_TREE, Vector2i(rng.randi_range(1, 4), rng.randi_range(7, 8))],
				[MINI_TREE, Vector2i(rng.randi_range(9, 10), rng.randi_range(8, 8))],
			], tree_pal)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Sprite de cidade (torre e casinhas), 20x14.
static func town_texture() -> Texture2D:
	var key := "town"
	if _cache.has(key):
		return _cache[key]
	var pal := {
		"r": Color("a8432f"), "R": Color("7a2f22"), "w": Color("e2d3b0"), "W": Color("b9a682"),
		"d": Color("5a3a22"), "s": Color("9c968a"), "S": Color("77726a"),
		"b": Color("3e5f8f"), "B": Color("2c456a"), "f": Color("c23b2b"),
	}
	var img := Image.create_empty(20, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_stamp(img, TOWER, pal, Vector2i(8, 0))
	_stamp(img, HOUSE, pal, Vector2i(1, 5))
	_stamp(img, HOUSE, pal, Vector2i(12, 6))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Desenha um desenho de letras em "img" a partir de "offset" (sem contorno).
static func _stamp(img: Image, rows: Array, palette: Dictionary, offset: Vector2i) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch: String = row[x]
			var px := offset.x + x
			var py := offset.y + y
			if ch == "." or not palette.has(ch):
				continue
			if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height():
				img.set_pixel(px, py, palette[ch])


## Desenha vários desenhos numa camada própria, contorna e cola por cima de "img".
static func _overlay(img: Image, stamps: Array, palette: Dictionary) -> void:
	var layer := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	for s in stamps:
		_stamp(layer, s[0], palette, s[1])
	_add_outline(layer)
	img.blend_rect(layer, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i.ZERO)


static func _character_palette() -> Dictionary:
	return {
		"s": Color("e8b796"), "k": Color("c48a6a"), "e": Color("2a1d2e"),
		"h": Color("5a3a22"), "b": Color("6b4528"), "y": Color("d8a83a"),
		"p": Color("54483f"), "P": Color("3f352e"), "f": Color("3d2a20"),
		"m": Color("a8b0b8"), "M": Color("6f7882"), "l": Color("e4ecf0"),
		"w": Color("8a5a32"), "W": Color("5e3c22"), "x": Color("e0d8c0"),
		"d": Color("8a6038"), "D": Color("5e4026"),
		"r": Color("b02e2e"),
		"c": Color("3d6aa3"), "C": Color("2a4a75"),
		"u": Color("4d6b3b"), "U": Color("35492a"),
	}


## Ícone de um item (para o mercado e a tela da companhia).
## Armaduras e elmos aparecem vestidos num boneco de roupa cinza.
static func item_texture(id: String) -> Texture2D:
	var key := "item|" + id
	if _cache.has(key):
		return _cache[key]
	var pal := _character_palette()
	pal["c"] = Color("8a8274")
	pal["C"] = Color("666056")
	pal["u"] = Color("7a6244")
	pal["U"] = Color("54432e")
	var layers: Array = []
	var region := Rect2i()
	match GameData.item_slot(id):
		"weapon":
			layers = [WEAPON_SPRITES.get(GameData.item(id).get("sprite", ""), SWORD)]
		"body":
			layers = [BODY]
			if BODY_ARMOR_SPRITES.has(id):
				layers.append(BODY_ARMOR_SPRITES[id])
			region = Rect2i(3, 8, 10, 8)
		"head":
			layers = [BODY]
			match GameData.item(id).get("look", ""):
				"elmo":
					layers.append(HELMET)
				"elmo_fechado":
					layers.append(CLOSED_HELMET)
				"capuz":
					layers.append(HOOD)
			region = Rect2i(4, 1, 8, 9)
		"shield":
			# Escudo solto: a face colorida fica na cor neutra do mercado.
			layers = [SHIELD_SPRITES.get(GameData.item(id).get("look", ""), ROUND_SHIELD)]
	var img := _compose_image(layers, pal, Vector2i(16, 20))
	if region.size == Vector2i.ZERO:
		region = img.get_used_rect()
	var tex := ImageTexture.create_from_image(img.get_region(region))
	_cache[key] = tex
	return tex


## Desenha as camadas (de baixo para cima) e aplica o contorno.
static func _compose(layers: Array, palette: Dictionary, size: Vector2i) -> ImageTexture:
	return ImageTexture.create_from_image(_compose_image(layers, palette, size))


static func _compose_image(layers: Array, palette: Dictionary, size: Vector2i) -> Image:
	var img := _draw_layers(layers, palette, size)
	_add_outline(img)
	return img


## Desenha as camadas (de baixo para cima), sem contorno. Cada camada é uma lista de
## linhas ou {"rows": linhas, "offset": Vector2i} (ver _at()).
static func _draw_layers(layers: Array, palette: Dictionary, size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for layer in layers:
		var rows: Array
		var off := Vector2i.ZERO
		if layer is Dictionary:
			rows = layer["rows"]
			off = layer["offset"]
		else:
			rows = layer
		for y in rows.size():
			var row: String = rows[y]
			var py: int = y + off.y
			if py < 0 or py >= size.y:
				continue
			for x in row.length():
				var ch: String = row[x]
				var px: int = x + off.x
				if ch != "." and palette.has(ch) and px >= 0 and px < size.x:
					img.set_pixel(px, py, palette[ch])
	return img


## Pinta de escuro todo pixel transparente vizinho de um pixel desenhado.
static func _add_outline(img: Image) -> void:
	var outline := Color("1b1420")
	var src: Image = img.duplicate()
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h and src.get_pixel(nx, ny).a > 0.0:
					img.set_pixel(x, y, outline)
					break


static func _speckle(img: Image, rng: RandomNumberGenerator, color: Color, count: int) -> void:
	for i in count:
		img.set_pixel(rng.randi_range(0, 15), rng.randi_range(0, 15), color)
