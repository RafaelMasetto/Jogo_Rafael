class_name GameData
extends RefCounted
## Dados fixos do jogo: regras, armas, classes e nomes.
## Para criar uma arma ou classe nova, basta adicionar uma entrada aqui.

const TEAM_PLAYER := 0
const TEAM_ENEMY := 1

## Pontos de ação (PA) que cada combatente recebe no início do seu turno.
const MAX_AP := 9
## Custo em PA para andar uma casa.
const MOVE_COST := 2

## Como terminou uma batalha.
enum Outcome { VICTORY, RETREAT, DEFEAT }

# ---------------------------------------------------------------- combate: moral

## Moral de quem está em campo (só existe durante a batalha).
## Abalado: -10 para acertar e defesa mais fraca. Fugindo: não ataca, corre para a
## própria borda do mapa e escapa da luta se chegar lá.
enum Morale { STEADY, SHAKEN, FLEEING }
const MORALE_NAMES := ["Firme", "Abalado", "Fugindo"]
## Teste de moral: passa se 1d100 <= Determinação + bônus do motivo + ajustes.
const MORALE_BONUS_WOUNDED := 30      # levou um golpe e ficou com menos da metade da vida
const MORALE_BONUS_ALLY_DIED := 30    # um aliado caiu a até MORALE_RANGE casas
const MORALE_BONUS_LEADER_DIED := 10  # o chefe caiu (todo o bando testa)
const MORALE_RANGE := 3
## +5 por aliado colado, -5 por inimigo colado.
const MORALE_PER_ADJACENT := 5
## +5 por combatente a mais do que o outro lado (até ±20): quem está perdendo, debanda.
const MORALE_PER_ADVANTAGE := 5
const MORALE_ADVANTAGE_CAP := 20
## Efeitos: [penalidade para acertar, bônus de quem ataca esta unidade].
const MORALE_HIT_PENALTY := [0, 10, 0]
const MORALE_DEFENSE_PENALTY := [0, 5, 20]

# ---------------------------------------------------------------- combate: ferimentos

## Chance de quem caiu sobreviver (ferido) conforme o resultado da batalha.
const SURVIVE_CHANCE := {Outcome.VICTORY: 0.5, Outcome.RETREAT: 0.25, Outcome.DEFEAT: 0.0}
## Ferimentos: atributo afetado, quanto e por quantos dias (mínimo, máximo).
## Acampar conta em dobro para sarar. Só estes atributos podem ser afetados.
const INJURIES := {
	"costelas": {"name": "Costelas quebradas", "stat": "max_hp", "amount": -8, "days": [5, 8]},
	"braco": {"name": "Braço ferido", "stat": "melee_skill", "amount": -10, "days": [4, 7]},
	"perna": {"name": "Perna ferida", "stat": "initiative", "amount": -15, "days": [4, 7]},
	"concussao": {"name": "Concussão", "stat": "melee_defense", "amount": -8, "days": [3, 6]},
	"olho": {"name": "Olho inchado", "stat": "ranged_skill", "amount": -10, "days": [3, 6]},
}
const INJURY_STATS := ["max_hp", "melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve"]
const STAT_NAMES := {
	"max_hp": "Vida", "melee_skill": "Ataque", "ranged_skill": "Pontaria", "melee_defense": "Defesa",
	"ranged_defense": "Def. à distância", "initiative": "Iniciativa", "resolve": "Determinação",
}
## Cada unidade (de qualquer lado) na linha de tiro tira isto da chance de acerto do arco.
const COVER_PENALTY := 10

## Armas. "price" é o preço no mercado; "sprite" é o desenho usado (ver PixelArt).
const WEAPONS := {
	"espada": {
		"name": "Espada",
		"min_dmg": 10, "max_dmg": 16,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"price": 80, "sprite": "espada",
		"desc": "Equilibrada e precisa. Parado, dá para golpear duas vezes no turno.",
	},
	"espada_larga": {
		"name": "Espada larga",
		"min_dmg": 13, "max_dmg": 20,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"price": 300, "sprite": "espada_larga",
		"desc": "Aço de qualidade: mais dano, a mesma rapidez da espada comum.",
	},
	"lanca": {
		"name": "Lança",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"price": 60, "sprite": "lanca",
		"desc": "Alcança 2 casas: ataca por trás de um aliado na linha de frente. Dá para usar com escudo.",
	},
	"lanca_guerra": {
		"name": "Lança de guerra",
		"min_dmg": 11, "max_dmg": 17,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"two_handed": true,
		"price": 260, "sprite": "lanca_guerra",
		"desc": "Ponta larga de aço, de duas mãos. Alcança 2 casas.",
	},
	"machado": {
		"name": "Machado",
		"min_dmg": 12, "max_dmg": 18,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"price": 70, "sprite": "machado",
		"desc": "Golpes pesados, porém menos precisos.",
	},
	"machado_guerra": {
		"name": "Machado de guerra",
		"min_dmg": 16, "max_dmg": 24,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true, "ignores_shield": true,
		"price": 280, "sprite": "machado_guerra",
		"desc": "De duas mãos. Racha escudos: a defesa do escudo do alvo não conta. Lento e difícil de acertar.",
	},
	"arco": {
		"name": "Arco",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 5,
		"min_range": 2, "max_range": 6,
		"hit_bonus": 0,
		"ranged": true,
		"two_handed": true,
		"price": 70, "sprite": "arco",
		"desc": "Dispara de 2 a 6 casas. Perde precisão a partir de 4 casas.",
	},
	"arco_longo": {
		"name": "Arco longo",
		"min_dmg": 10, "max_dmg": 16,
		"ap": 5,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"price": 280, "sprite": "arco_longo",
		"desc": "Dispara de 2 a 7 casas, com mais força. Perde precisão a partir de 4 casas.",
	},
	"espadao": {
		"name": "Espadão",
		"min_dmg": 17, "max_dmg": 25,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"two_handed": true,
		"price": 360, "sprite": "espadao",
		"desc": "Espada de duas mãos: golpes enormes e certeiros, mas lentos.",
	},
}

## Armaduras ("body"), elmos ("head") e escudos ("shield"). A armadura de cada peça é somada e
## descontada do dano recebido. O "peso" diminui a Iniciativa (quem age primeiro).
## "look" é o visual do elmo (ver PixelArt.unit_texture).
const ARMORS := {
	"gibao": {"slot": "body", "name": "Gibão acolchoado", "armor": 1, "weight": 0, "price": 40},
	"couro": {"slot": "body", "name": "Couraça de couro", "armor": 2, "weight": 3, "price": 100},
	"cota": {"slot": "body", "name": "Cota de malha", "armor": 3, "weight": 6, "price": 230},
	"placas": {"slot": "body", "name": "Peitoral de placas", "armor": 5, "weight": 12, "price": 480},
	"capuz": {"slot": "head", "name": "Capuz", "armor": 0, "weight": 0, "price": 10, "look": "capuz"},
	"elmo": {"slot": "head", "name": "Elmo de ferro", "armor": 1, "weight": 1, "price": 80, "look": "elmo"},
	"elmo_fechado": {"slot": "head", "name": "Elmo fechado", "armor": 2, "weight": 3, "price": 220, "look": "elmo_fechado"},
	# Escudos: somam "defense" à Defesa e "ranged_defense" à Def. à distância.
	# Só com arma de uma mão (ver "two_handed" nas armas).
	"escudo": {"slot": "shield", "name": "Escudo de madeira", "armor": 0, "defense": 10, "ranged_defense": 10, "weight": 4, "price": 60, "look": "madeira"},
	"escudo_reforcado": {"slot": "shield", "name": "Escudo reforçado", "armor": 0, "defense": 15, "ranged_defense": 20, "weight": 7, "price": 250, "look": "reforcado"},
}

## Nomes das partes do corpo onde vai cada item.
const SLOT_NAMES := {"weapon": "Arma", "body": "Armadura", "head": "Elmo", "shield": "Escudo"}
const GEAR_SLOTS := ["weapon", "body", "head", "shield"]

## Versão melhor de cada item: bandos fortes às vezes aparecem com ela.
const UPGRADES := {
	"espada": "espada_larga", "lanca": "lanca_guerra", "machado": "machado_guerra", "arco": "arco_longo",
	"gibao": "couro", "couro": "cota", "cota": "placas", "capuz": "elmo", "elmo": "elmo_fechado",
	"escudo": "escudo_reforcado",
}

## "weapon", "body", "head" e "shield": equipamento inicial ("shield_chance": chance de vir com escudo).
## "resolve": Determinação (resistência ao medo; ver testes de moral acima).
## "talents": talentos que já vêm com a classe (ex.: o chefe sabe o Grito de guerra).
## "initiative" já conta o peso desse equipamento (ex.: 111 - 11 de peso = 100 na batalha).
## "look": detalhes do visual que não vêm dos itens (máscara, pluma).
## "price": preço base de contratação (classes que podem ser recrutadas).
## "loot": ouro médio que o inimigo deixa ao ser derrotado.
const CLASSES := {
	"espadachim": {
		"title": "Espadachim", "plural": "Espadachins",
		"weapon": "espada", "body": "cota", "head": "elmo", "shield": "escudo",
		"hp": 42, "melee": 65, "ranged": 25,
		"defense": 15, "ranged_defense": 10, "initiative": 111, "resolve": 45,
		"price": 120,
		"look": {},
	},
	"lanceiro": {
		"title": "Lanceiro", "plural": "Lanceiros",
		"weapon": "lanca", "body": "couro", "head": "elmo",
		"hp": 38, "melee": 60, "ranged": 25,
		"defense": 10, "ranged_defense": 10, "initiative": 99, "resolve": 40,
		"price": 100,
		"look": {},
	},
	"arqueiro": {
		"title": "Arqueiro", "plural": "Arqueiros",
		"weapon": "arco", "body": "gibao", "head": "capuz",
		"hp": 32, "melee": 40, "ranged": 65,
		"defense": 5, "ranged_defense": 15, "initiative": 110, "resolve": 35,
		"price": 110,
		"look": {},
	},
	"saqueador": {
		"title": "Saqueador", "plural": "Saqueadores",
		"weapon": "machado", "body": "couro", "head": "capuz", "shield_chance": 0.4,
		"hp": 34, "melee": 55, "ranged": 20,
		"defense": 10, "ranged_defense": 5, "initiative": 98, "resolve": 35,
		"loot": 20,
		"look": {"mask": true},
	},
	"atirador": {
		"title": "Atirador Saqueador", "plural": "Atiradores",
		"weapon": "arco", "body": "", "head": "capuz",
		"hp": 28, "melee": 35, "ranged": 55,
		"defense": 5, "ranged_defense": 10, "initiative": 105, "resolve": 30,
		"loot": 18,
		"look": {"mask": true},
	},
	"chefe": {
		"title": "Chefe Saqueador", "plural": "Chefes",
		"weapon": "machado", "body": "cota", "head": "elmo_fechado", "shield": "escudo",
		"hp": 55, "melee": 65, "ranged": 20,
		"defense": 15, "ranged_defense": 15, "initiative": 103, "resolve": 60,
		"loot": 80, "leader": true, "talents": ["grito_de_guerra"],
		"look": {"mask": true, "plume": true},
	},
}

# ---------------------------------------------------------------- raças

## Raças. A classe é o ofício (espadachim, lanceiro, arqueiro) e a raça vem por cima dela.
## "adjective": vai depois do ofício ("Espadachim anão"); vazio nos humanos.
## "frequency": chance relativa de aparecer na taverna (a raça do povo da cidade vale FAVORED_RACE_MULT vezes mais).
## "price_mult": multiplica o preço de contratação (o salário acompanha: 10% do preço).
## "mods": somado aos atributos da classe ao criar o combatente (com os nomes dos campos da ficha).
## "trait": traço da raça (ver RACE_TRAITS; os efeitos ficam nas regras, procure por has_trait).
## "hair": cores de cabelo (nos alados, das penas). "first_names" e "epithets": nomes próprios da raça.
## Sem "hair" ou sem nomes, usa as listas dos humanos (HAIR_COLORS, FIRST_NAMES, EPITHETS).
const RACES := {
	"humano": {
		"name": "Humano", "plural": "Humanos", "adjective": "",
		"frequency": 70, "price_mult": 1.0, "mods": {}, "trait": "versatil",
	},
	"anao": {
		"name": "Anão", "plural": "Anões", "adjective": "anão",
		"frequency": 12, "price_mult": 1.3,
		"mods": {"max_hp": 6, "resolve": 15, "initiative": -15}, "trait": "couro_grosso",
		"hair": ["9c4a26", "b05a2a", "5a3a22", "7a7068", "c9a24a", "2b2228"],
		"first_names": ["Brunhaldo", "Dagoberto", "Gualtério", "Hildebrando", "Ormundo", "Rodolfo",
			"Tibério", "Ulrico", "Baltasar", "Gondim"],
		"epithets": ["Barba-de-Ferro", "Pé-de-Pedra", "o Atarracado", "Martelo", "Bigorna", "o Ruivo",
			"Punho-de-Cobre", "o Velho"],
	},
	"elfo": {
		"name": "Elfo", "plural": "Elfos", "adjective": "elfo",
		"frequency": 6, "price_mult": 1.6,
		"mods": {"ranged_skill": 10, "initiative": 10, "max_hp": -4}, "trait": "filho_do_bosque",
		"hair": ["e8dcae", "d8d8e0", "c9a24a", "2b2228", "7a3a22"],
		"first_names": ["Aerion", "Caelith", "Elandor", "Fenrel", "Ilvaran", "Lethor", "Sylvar",
			"Thaeron", "Naerys", "Orlen"],
		"epithets": ["Folha-de-Prata", "o Silente", "Olho-de-Lua", "Arco-Leve", "Passo-de-Vento", "o Pálido"],
	},
	"centauro": {
		"name": "Centauro", "plural": "Centauros", "adjective": "centauro",
		"frequency": 6, "price_mult": 1.7,
		"mods": {"max_hp": 10, "melee_defense": -5, "initiative": 5}, "trait": "galope",
		"first_names": ["Arcádio", "Bóreas", "Crisanto", "Eurico", "Galeno", "Teodósio", "Xisto",
			"Leôncio", "Filoteu"],
		"epithets": ["Casco-Duro", "Crina-Negra", "o Veloz", "Quatro-Ventos", "Galope-Largo", "o Bravo"],
	},
	"alado": {
		"name": "Alado", "plural": "Alados", "adjective": "alado",
		"frequency": 6, "price_mult": 1.7,
		"mods": {"initiative": 10, "max_hp": -4, "ranged_defense": -10}, "trait": "voo",
		"hair": ["6b4a2c", "e8e4d8", "4a4a52", "8a5a2a", "2a2630"],
		"first_names": ["Ascar", "Kerrik", "Plúmio", "Rapino", "Skarn", "Tiriu", "Zefir", "Corvino", "Grifo"],
		"epithets": ["Bico-Torto", "Asa-Rota", "Pena-Branca", "o Gavião", "Garra-Fina", "Olho-de-Falcão"],
	},
}

## Traços das raças. Os efeitos ficam espalhados pelas regras (procure por has_trait("...")).
const RACE_TRAITS := {
	"versatil": {"name": "Versátil", "desc": "Aprende rápido: ganha 10% a mais de XP."},
	"couro_grosso": {"name": "Couro grosso", "desc": "+1 de armadura natural, somada à do equipamento."},
	"filho_do_bosque": {"name": "Filho do bosque", "desc": "Árvores não bloqueiam os ataques à distância dele (pedras ainda bloqueiam)."},
	"galope": {"name": "Galope", "desc": "As 2 primeiras casas que anda em cada turno não gastam PA."},
	"voo": {"name": "Voo", "desc": "Voa por cima de pedras, árvores e outras pessoas (sem parar em cima). Sair de perto de um inimigo ainda dá ataque livre. Só voa com armadura leve (gibão, couro ou nenhuma)."},
}

## Na cidade cujo povo é desta raça, ela aparece na taverna este tanto de vezes mais.
const FAVORED_RACE_MULT := 4
## Versátil (humanos): XP a mais.
const VERSATILE_BONUS := 0.1
## Couro grosso (anões): armadura natural.
const THICK_SKIN_ARMOR := 1
## Galope (centauros): casas grátis no começo de cada turno.
const GALLOP_FREE_STEPS := 2
## Voo (alados): peso máximo da armadura de corpo para conseguir voar (couro = 3).
const FLIGHT_MAX_ARMOR_WEIGHT := 3

# ---------------------------------------------------------------- progressão

## XP total para chegar a cada nível (índice = nível). Nível máximo = tamanho - 1.
const XP_FOR_LEVEL := [0, 0, 100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700, 3300]
## XP ganha na batalha: por ponto de dano causado, por inimigo abatido e por sobreviver à vitória.
const XP_PER_DAMAGE := 1
const XP_PER_KILL := 20
const XP_VICTORY := 20
## A cada nível, o salário sobe isto (mercenário experiente cobra mais).
const WAGE_PER_LEVEL := 1
## Quantos atributos o jogador escolhe melhorar a cada nível.
const LEVEL_UP_PICKS := 3
## Atributos que podem subir de nível: [campo da ficha, nome, aumento mínimo, máximo].
const LEVEL_UP_STATS := [
	["max_hp", "Vida", 2, 4],
	["melee_skill", "Ataque", 1, 3],
	["ranged_skill", "Pontaria", 1, 3],
	["melee_defense", "Defesa", 1, 3],
	["ranged_defense", "Def. à distância", 2, 4],
	["initiative", "Iniciativa", 2, 5],
	["resolve", "Determinação", 2, 4],
]

## Talentos: a cada nível o mercenário ganha 1 ponto para aprender um (a partir do "level").
## Os efeitos ficam espalhados pelas regras (procure por has_talent("...")).
const TALENTS := {
	"robusto": {"name": "Robusto", "level": 2, "desc": "+10 de Vida máxima."},
	"aprendiz": {"name": "Aprendiz", "level": 2, "desc": "Ganha 20% a mais de XP."},
	"costas_largas": {"name": "Costas largas", "level": 2, "desc": "O peso do equipamento tira só metade da Iniciativa."},
	"pes_ligeiros": {"name": "Pés ligeiros", "level": 2, "desc": "Ataques livres contra ele acertam 25% menos."},
	"escudeiro": {"name": "Escudeiro", "level": 2, "desc": "O escudo defende 50% mais e a Parede de escudos custa 2 PA a menos."},
	"tiro_por_cima": {"name": "Tiro por cima", "level": 2, "desc": "Gente no caminho não atrapalha as flechas dele."},
	"destemido": {"name": "Destemido", "level": 4, "desc": "+10 de Determinação e nunca foge (no máximo fica abalado)."},
	"sentinela": {"name": "Sentinela", "level": 4, "desc": "Os ataques livres dele acertam 15% mais."},
	"olho_de_aguia": {"name": "Olho de águia", "level": 4, "desc": "Arcos alcançam 1 casa a mais e perdem só metade da precisão com a distância."},
	"forca_bruta": {"name": "Força bruta", "level": 6, "desc": "Armas de duas mãos de corpo a corpo custam 1 PA a menos."},
	"executor": {"name": "Executor", "level": 6, "desc": "+30% de dano contra quem tem menos da metade da vida."},
	"grito_de_guerra": {"name": "Grito de guerra", "level": 6, "desc": "Habilidade (5 PA, uma vez por batalha): ele e os aliados a até 3 casas melhoram um passo na moral."},
}

# ---------------------------------------------------------------- habilidades na batalha

## Parede de escudos: gasta PA e, até o próximo turno de quem usou, soma este bônus
## à Defesa e à Def. à distância (além do próprio escudo).
const SHIELD_WALL_AP := 4
const SHIELD_WALL_BONUS := 15
## Grito de guerra (talento): PA e alcance em casas.
const WAR_CRY_AP := 5
const WAR_CRY_RANGE := 3
## Talentos com números.
const FREE_ATTACK_DODGE := 25     # Pés ligeiros
const FREE_ATTACK_SENTINEL := 15  # Sentinela
const EXECUTIONER_BONUS := 0.3    # Executor
const APPRENTICE_BONUS := 0.2     # Aprendiz

## Fração do preço que o mercado paga ao comprar um item seu.
const SELL_FACTOR := 0.5


## Ficha de qualquer item (arma, armadura, elmo ou escudo). Vazio se não existir.
static func item(id: String) -> Dictionary:
	if WEAPONS.has(id):
		return WEAPONS[id]
	return ARMORS.get(id, {})


static func item_slot(id: String) -> String:
	if WEAPONS.has(id):
		return "weapon"
	return ARMORS.get(id, {}).get("slot", "")


static func item_name(id: String) -> String:
	return item(id).get("name", "nada")


static func sell_price(id: String) -> int:
	return maxi(1, int(round(int(item(id).get("price", 0)) * SELL_FACTOR)))


## Arma que ocupa as duas mãos (não deixa usar escudo).
static func is_two_handed(weapon_id: String) -> bool:
	return bool(WEAPONS.get(weapon_id, {}).get("two_handed", false))


## Resumo curto do item: "dano 10-16, 4 PA", "armadura 3, peso 6" ou "defesa +10, ...".
static func item_summary(id: String) -> String:
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		var text := "dano %d-%d, %d PA" % [w["min_dmg"], w["max_dmg"], w["ap"]]
		if int(w["max_range"]) > 1:
			text += ", alcance %d-%d" % [w["min_range"], w["max_range"]]
		if w.get("two_handed", false):
			text += ", duas mãos"
		return text
	var a := item(id)
	if a.is_empty():
		return ""
	if a["slot"] == "shield":
		return "defesa +%d, à distância +%d, peso %d" % [a["defense"], a["ranged_defense"], a["weight"]]
	return "armadura %d, peso %d" % [a["armor"], a["weight"]]


static func talent_name(id: String) -> String:
	return TALENTS.get(id, {}).get("name", id)


## Ficha da raça (humano, se o id não existir).
static func race(id: String) -> Dictionary:
	return RACES.get(id, RACES["humano"])


## Traço da raça: {"name", "desc"}.
static func race_trait(race_id: String) -> Dictionary:
	return RACE_TRAITS.get(race(race_id).get("trait", ""), {"name": "", "desc": ""})


## Raças que não são humanas (as que podem ser o povo de uma cidade).
static func other_races() -> Array:
	return RACES.keys().filter(func(id): return id != "humano")

## Classes que aparecem nas tavernas para recrutar.
const PLAYER_CLASSES := ["espadachim", "lanceiro", "arqueiro"]

const TOWN_NAMES := [
	"Vila Pedrosa", "Porto Cinzento", "Alto do Corvo", "Ribeira Velha",
	"Santa Brígida", "Monte Ermo", "Vau do Lobo",
]

const FIRST_NAMES := [
	"Aurélio", "Bento", "Cássio", "Dário", "Elói", "Fausto", "Gaspar", "Heitor",
	"Ivo", "Jordão", "Lauro", "Matias", "Nuno", "Otávio", "Rui", "Silvano",
	"Tobias", "Vasco", "Brás", "Custódio", "Lourenço", "Simão",
]
const EPITHETS := [
	"o Ruivo", "Mão-Firme", "o Velho", "Dente-Torto", "o Calado", "Olho-Vivo",
	"o Manco", "Pé-Leve", "o Moço", "Barba-Cinza", "o Teimoso", "Cara-Cortada",
]
const ENEMY_NAMES := [
	"Gonçalo", "Raimundo", "Bartolo", "Crispim", "Anselmo", "Teodoro",
	"Zacarias", "Leandro", "Fabrício", "Quirino", "Belmiro", "Agenor",
]
const HAIR_COLORS := ["5a3a22", "2b2228", "c9a24a", "9c4a26", "7a7068"]


## Cor da barra de vida conforme a fração restante (0.0 a 1.0).
static func hp_color(fraction: float) -> Color:
	if fraction > 0.6:
		return Color("6cc04a")
	if fraction > 0.3:
		return Color("e0c040")
	return Color("d04a3a")
