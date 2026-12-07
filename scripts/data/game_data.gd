class_name GameData
extends RefCounted
## Fixed game data: rules, weapons, classes and names.
## To create a new weapon or class, just add an entry here.

const TEAM_PLAYER := 0
const TEAM_ENEMY := 1

## Action points (AP) each combatant gets at the start of their turn.
const MAX_AP := 9
## AP cost to move one tile.
const MOVE_COST := 2

## How a battle ended.
enum Outcome { VICTORY, RETREAT, DEFEAT }

# ---------------------------------------------------------------- combat: morale

## Morale of whoever is on the field (only exists during battle).
## Shaken: -10 to hit and weaker defense. Fleeing: does not attack, runs to its
## own map edge and escapes the fight if it gets there.
enum Morale { STEADY, SHAKEN, FLEEING }
const MORALE_NAMES := ["Steady", "Shaken", "Fleeing"]
## Morale check: passes if 1d100 <= Resolve + reason bonus + adjustments.
const MORALE_BONUS_WOUNDED := 30      # took a hit and dropped below half health
const MORALE_BONUS_ALLY_DIED := 30    # an ally fell within MORALE_RANGE tiles
const MORALE_BONUS_LEADER_DIED := 10  # the chief fell (the whole warband checks)
const MORALE_RANGE := 3
## +5 per adjacent ally, -5 per adjacent enemy.
const MORALE_PER_ADJACENT := 5
## +5 per combatant more than the other side (up to ±20): whoever is losing breaks.
const MORALE_PER_ADVANTAGE := 5
const MORALE_ADVANTAGE_CAP := 20
## Effects: [penalty to hit, bonus for whoever attacks this unit].
const MORALE_HIT_PENALTY := [0, 10, 0]
const MORALE_DEFENSE_PENALTY := [0, 5, 20]

# ---------------------------------------------------------------- combat: injuries

## Chance that someone who fell survives (wounded), by battle outcome.
const SURVIVE_CHANCE := {Outcome.VICTORY: 0.5, Outcome.RETREAT: 0.25, Outcome.DEFEAT: 0.0}
## Injuries: affected stat, how much and for how many days (min, max).
## Camping counts double for healing. Only these stats can be affected.
const INJURIES := {
	"broken_ribs": {"name": "Broken ribs", "stat": "max_hp", "amount": -8, "days": [5, 8]},
	"wounded_arm": {"name": "Wounded arm", "stat": "melee_skill", "amount": -10, "days": [4, 7]},
	"wounded_leg": {"name": "Wounded leg", "stat": "initiative", "amount": -15, "days": [4, 7]},
	"concussion": {"name": "Concussion", "stat": "melee_defense", "amount": -8, "days": [3, 6]},
	"swollen_eye": {"name": "Swollen eye", "stat": "ranged_skill", "amount": -10, "days": [3, 6]},
}
const INJURY_STATS := ["max_hp", "melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve"]
const STAT_NAMES := {
	"max_hp": "Health", "melee_skill": "Attack", "ranged_skill": "Aim", "melee_defense": "Defense",
	"ranged_defense": "Ranged Def.", "initiative": "Initiative", "resolve": "Resolve",
}
## Each unit (on either side) in the line of fire takes this off a bow's chance to hit.
const COVER_PENALTY := 10

## Weapons. "price" is the market price; "sprite" is the drawing used (see PixelArt).
const WEAPONS := {
	"sword": {
		"name": "Sword",
		"min_dmg": 10, "max_dmg": 16,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"price": 80, "sprite": "sword",
		"desc": "Balanced and accurate. Standing still, you can strike twice in a turn.",
	},
	"broadsword": {
		"name": "Broadsword",
		"min_dmg": 13, "max_dmg": 20,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"price": 300, "sprite": "broadsword",
		"desc": "Quality steel: more damage, as quick as a common sword.",
	},
	"spear": {
		"name": "Spear",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"price": 60, "sprite": "spear",
		"desc": "Reaches 2 tiles: attacks from behind an ally in the front line. Can be used with a shield.",
	},
	"war_spear": {
		"name": "War spear",
		"min_dmg": 11, "max_dmg": 17,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"two_handed": true,
		"price": 260, "sprite": "war_spear",
		"desc": "Broad steel head, two-handed. Reaches 2 tiles.",
	},
	"axe": {
		"name": "Axe",
		"min_dmg": 12, "max_dmg": 18,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"price": 70, "sprite": "axe",
		"desc": "Heavy blows, but less accurate.",
	},
	"war_axe": {
		"name": "War axe",
		"min_dmg": 16, "max_dmg": 24,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true, "ignores_shield": true,
		"price": 280, "sprite": "war_axe",
		"desc": "Two-handed. Splits shields: the target's shield defense does not count. Slow and hard to land.",
	},
	"bow": {
		"name": "Bow",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 5,
		"min_range": 2, "max_range": 6,
		"hit_bonus": 0,
		"ranged": true,
		"two_handed": true,
		"price": 70, "sprite": "bow",
		"desc": "Shoots from 2 to 6 tiles. Loses accuracy from 4 tiles on.",
	},
	"longbow": {
		"name": "Longbow",
		"min_dmg": 10, "max_dmg": 16,
		"ap": 5,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"price": 280, "sprite": "longbow",
		"desc": "Shoots from 2 to 7 tiles, with more force. Loses accuracy from 4 tiles on.",
	},
	"greatsword": {
		"name": "Greatsword",
		"min_dmg": 17, "max_dmg": 25,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"two_handed": true,
		"price": 360, "sprite": "greatsword",
		"desc": "Two-handed sword: huge, accurate blows, but slow.",
	},
}

## Body armor ("body"), helmets ("head") and shields ("shield"). The armor of each piece is added up and
## taken off the damage received. "weight" lowers Initiative (who acts first).
## "look" is the helmet's appearance (see PixelArt.unit_texture).
const ARMORS := {
	"gambeson": {"slot": "body", "name": "Padded gambeson", "armor": 1, "weight": 0, "price": 40},
	"leather_armor": {"slot": "body", "name": "Leather cuirass", "armor": 2, "weight": 3, "price": 100},
	"chainmail": {"slot": "body", "name": "Chainmail", "armor": 3, "weight": 6, "price": 230},
	"plate_armor": {"slot": "body", "name": "Plate cuirass", "armor": 5, "weight": 12, "price": 480},
	"hood": {"slot": "head", "name": "Hood", "armor": 0, "weight": 0, "price": 10, "look": "hood"},
	"helmet": {"slot": "head", "name": "Iron helmet", "armor": 1, "weight": 1, "price": 80, "look": "helmet"},
	"closed_helmet": {"slot": "head", "name": "Closed helmet", "armor": 2, "weight": 3, "price": 220, "look": "closed_helmet"},
	# Shields: add "defense" to Defense and "ranged_defense" to Ranged Def.
	# Only with a one-handed weapon (see "two_handed" on the weapons).
	"wooden_shield": {"slot": "shield", "name": "Wooden shield", "armor": 0, "defense": 10, "ranged_defense": 10, "weight": 4, "price": 60, "look": "wooden"},
	"reinforced_shield": {"slot": "shield", "name": "Reinforced shield", "armor": 0, "defense": 15, "ranged_defense": 20, "weight": 7, "price": 250, "look": "reinforced"},
}

## Names of the body parts where each item goes.
const SLOT_NAMES := {"weapon": "Weapon", "body": "Armor", "head": "Helmet", "shield": "Shield"}
const GEAR_SLOTS := ["weapon", "body", "head", "shield"]

## Better version of each item: strong warbands sometimes show up with it.
const UPGRADES := {
	"sword": "broadsword", "spear": "war_spear", "axe": "war_axe", "bow": "longbow",
	"gambeson": "leather_armor", "leather_armor": "chainmail", "chainmail": "plate_armor",
	"hood": "helmet", "helmet": "closed_helmet",
	"wooden_shield": "reinforced_shield",
}

## "weapon", "body", "head" and "shield": starting gear ("shield_chance": chance to come with a shield).
## "resolve": Resolve (resistance to fear; see morale checks above).
## "talents": talents that come with the class (e.g. the chief knows War Cry).
## "initiative" already counts the weight of that gear (e.g. 111 - 11 of weight = 100 in battle).
## "look": appearance details that do not come from items (mask, plume).
## "price": base hiring price (classes that can be recruited).
## "loot": average gold the enemy leaves when defeated.
const CLASSES := {
	"swordsman": {
		"title": "Swordsman", "plural": "Swordsmen",
		"weapon": "sword", "body": "chainmail", "head": "helmet", "shield": "wooden_shield",
		"hp": 42, "melee": 65, "ranged": 25,
		"defense": 15, "ranged_defense": 10, "initiative": 111, "resolve": 45,
		"price": 120,
		"look": {},
	},
	"spearman": {
		"title": "Spearman", "plural": "Spearmen",
		"weapon": "spear", "body": "leather_armor", "head": "helmet",
		"hp": 38, "melee": 60, "ranged": 25,
		"defense": 10, "ranged_defense": 10, "initiative": 99, "resolve": 40,
		"price": 100,
		"look": {},
	},
	"archer": {
		"title": "Archer", "plural": "Archers",
		"weapon": "bow", "body": "gambeson", "head": "hood",
		"hp": 32, "melee": 40, "ranged": 65,
		"defense": 5, "ranged_defense": 15, "initiative": 110, "resolve": 35,
		"price": 110,
		"look": {},
	},
	"raider": {
		"title": "Raider", "plural": "Raiders",
		"weapon": "axe", "body": "leather_armor", "head": "hood", "shield_chance": 0.4,
		"hp": 34, "melee": 55, "ranged": 20,
		"defense": 10, "ranged_defense": 5, "initiative": 98, "resolve": 35,
		"loot": 20,
		"look": {"mask": true},
	},
	"raider_archer": {
		"title": "Raider Archer", "plural": "Raider Archers",
		"weapon": "bow", "body": "", "head": "hood",
		"hp": 28, "melee": 35, "ranged": 55,
		"defense": 5, "ranged_defense": 10, "initiative": 105, "resolve": 30,
		"loot": 18,
		"look": {"mask": true},
	},
	"raider_chief": {
		"title": "Raider Chief", "plural": "Raider Chiefs",
		"weapon": "axe", "body": "chainmail", "head": "closed_helmet", "shield": "wooden_shield",
		"hp": 55, "melee": 65, "ranged": 20,
		"defense": 15, "ranged_defense": 15, "initiative": 103, "resolve": 60,
		"loot": 80, "leader": true, "talents": ["war_cry"],
		"look": {"mask": true, "plume": true},
	},
}

# ---------------------------------------------------------------- races

## Races. The class is the trade (swordsman, spearman, archer) and the race comes on top of it.
## "adjective": goes before the class ("Dwarf Swordsman"); empty for humans.
## "frequency": relative chance to show up in the tavern (the race of the town's people counts FAVORED_RACE_MULT times more).
## "price_mult": multiplies the hiring price (the wage follows: 10% of the price).
## "mods": added to the class stats when creating the combatant (with the field names of the sheet).
## "trait": the race's trait (see RACE_TRAITS; the effects live in the rules, search for has_trait).
## "hair": hair colors (feathers for the winged). "first_names" and "epithets": the race's own names.
## Without "hair" or without names, uses the human lists (HAIR_COLORS, FIRST_NAMES, EPITHETS).
const RACES := {
	"human": {
		"name": "Human", "plural": "Humans", "adjective": "",
		"frequency": 70, "price_mult": 1.0, "mods": {}, "trait": "versatile",
	},
	"dwarf": {
		"name": "Dwarf", "plural": "Dwarves", "adjective": "Dwarf",
		"frequency": 12, "price_mult": 1.3,
		"mods": {"max_hp": 6, "resolve": 15, "initiative": -15}, "trait": "thick_skin",
		"hair": ["9c4a26", "b05a2a", "5a3a22", "7a7068", "c9a24a", "2b2228"],
		"first_names": ["Brunhald", "Dagobert", "Walter", "Hildebrand", "Ormund", "Rudolf",
			"Tiberius", "Ulric", "Balthazar", "Gondin"],
		"epithets": ["Ironbeard", "Stonefoot", "the Stout", "Hammer", "Anvil", "the Red",
			"Copperfist", "the Old"],
	},
	"elf": {
		"name": "Elf", "plural": "Elves", "adjective": "Elf",
		"frequency": 6, "price_mult": 1.6,
		"mods": {"ranged_skill": 10, "initiative": 10, "max_hp": -4}, "trait": "forest_born",
		"hair": ["e8dcae", "d8d8e0", "c9a24a", "2b2228", "7a3a22"],
		"first_names": ["Aerion", "Caelith", "Elandor", "Fenrel", "Ilvaran", "Lethor", "Sylvar",
			"Thaeron", "Naerys", "Orlen"],
		"epithets": ["Silverleaf", "the Silent", "Mooneye", "Lightbow", "Windstep", "the Pale"],
	},
	"centaur": {
		"name": "Centaur", "plural": "Centaurs", "adjective": "Centaur",
		"frequency": 6, "price_mult": 1.7,
		"mods": {"max_hp": 10, "melee_defense": -5, "initiative": 5}, "trait": "gallop",
		"first_names": ["Arcadius", "Boreas", "Chrysanthus", "Euric", "Galen", "Theodosius", "Sixtus",
			"Leontius", "Philotheus"],
		"epithets": ["Hardhoof", "Blackmane", "the Swift", "Fourwinds", "Longstride", "the Bold"],
	},
	"winged": {
		"name": "Winged", "plural": "Winged", "adjective": "Winged",
		"frequency": 6, "price_mult": 1.7,
		"mods": {"initiative": 10, "max_hp": -4, "ranged_defense": -10}, "trait": "flight",
		"hair": ["6b4a2c", "e8e4d8", "4a4a52", "8a5a2a", "2a2630"],
		"first_names": ["Ascar", "Kerrik", "Plumio", "Rapino", "Skarn", "Tiriu", "Zephyr", "Corvin", "Griff"],
		"epithets": ["Crookbeak", "Tornwing", "Whitefeather", "the Hawk", "Sharpclaw", "Falconeye"],
	},
}

## Race traits. The effects are spread through the rules (search for has_trait("...")).
const RACE_TRAITS := {
	"versatile": {"name": "Versatile", "desc": "Learns fast: gains 10% more XP."},
	"thick_skin": {"name": "Thick skin", "desc": "+1 natural armor, added to the gear's armor."},
	"forest_born": {"name": "Forest-born", "desc": "Trees do not block their ranged attacks (rocks still do)."},
	"gallop": {"name": "Gallop", "desc": "The first 2 tiles moved each turn cost no AP."},
	"flight": {"name": "Flight", "desc": "Flies over rocks, trees and other people (without stopping on top). Leaving an enemy's side still gives a free attack. Only flies in light armor (gambeson, leather or none)."},
}

## In a town whose people are of this race, it shows up in the tavern this many times more.
const FAVORED_RACE_MULT := 4
## Versatile (humans): extra XP.
const VERSATILE_BONUS := 0.1
## Thick skin (dwarves): natural armor.
const THICK_SKIN_ARMOR := 1
## Gallop (centaurs): free tiles at the start of each turn.
const GALLOP_FREE_STEPS := 2
## Flight (winged): maximum body armor weight to be able to fly (leather = 3).
const FLIGHT_MAX_ARMOR_WEIGHT := 3

# ---------------------------------------------------------------- progression

## Total XP to reach each level (index = level). Maximum level = size - 1.
const XP_FOR_LEVEL := [0, 0, 100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700, 3300]
## XP earned in battle: per point of damage dealt, per enemy slain and for surviving a victory.
const XP_PER_DAMAGE := 1
const XP_PER_KILL := 20
const XP_VICTORY := 20
## Each level, the wage goes up this much (an experienced mercenary charges more).
const WAGE_PER_LEVEL := 1
## How many stats the player picks to improve each level.
const LEVEL_UP_PICKS := 3
## Stats that can level up: [sheet field, name, minimum increase, maximum].
const LEVEL_UP_STATS := [
	["max_hp", "Health", 2, 4],
	["melee_skill", "Attack", 1, 3],
	["ranged_skill", "Aim", 1, 3],
	["melee_defense", "Defense", 1, 3],
	["ranged_defense", "Ranged Def.", 2, 4],
	["initiative", "Initiative", 2, 5],
	["resolve", "Resolve", 2, 4],
]

## Talents: each level the mercenary gets 1 point to learn one (from "level" on).
## The effects are spread through the rules (search for has_talent("...")).
const TALENTS := {
	"sturdy": {"name": "Sturdy", "level": 2, "desc": "+10 max Health."},
	"quick_learner": {"name": "Quick learner", "level": 2, "desc": "Gains 20% more XP."},
	"broad_back": {"name": "Broad back", "level": 2, "desc": "Gear weight takes only half as much Initiative."},
	"fleet_footed": {"name": "Fleet-footed", "level": 2, "desc": "Free attacks against them hit 25% less often."},
	"shieldbearer": {"name": "Shieldbearer", "level": 2, "desc": "The shield defends 50% more and Shield Wall costs 2 AP less."},
	"arcing_shot": {"name": "Arcing shot", "level": 2, "desc": "People in the way do not hinder their arrows."},
	"fearless": {"name": "Fearless", "level": 4, "desc": "+10 Resolve and never flees (at worst becomes shaken)."},
	"sentinel": {"name": "Sentinel", "level": 4, "desc": "Their free attacks hit 15% more often."},
	"eagle_eye": {"name": "Eagle eye", "level": 4, "desc": "Bows reach 1 tile farther and lose only half the accuracy with distance."},
	"brute_force": {"name": "Brute force", "level": 6, "desc": "Two-handed melee weapons cost 1 AP less."},
	"executioner": {"name": "Executioner", "level": 6, "desc": "+30% damage against anyone below half health."},
	"war_cry": {"name": "War cry", "level": 6, "desc": "Ability (5 AP, once per battle): they and allies within 3 tiles improve one step of morale."},
}

# ---------------------------------------------------------------- battle abilities

## Shield Wall: spends AP and, until the next turn of whoever used it, adds this bonus
## to Defense and Ranged Def. (besides the shield itself).
const SHIELD_WALL_AP := 4
const SHIELD_WALL_BONUS := 15
## War Cry (talent): AP and range in tiles.
const WAR_CRY_AP := 5
const WAR_CRY_RANGE := 3
## Talents with numbers.
const FREE_ATTACK_DODGE := 25     # Fleet-footed
const FREE_ATTACK_SENTINEL := 15  # Sentinel
const EXECUTIONER_BONUS := 0.3    # Executioner
const APPRENTICE_BONUS := 0.2     # Quick learner

## Fraction of the price the market pays when buying one of your items.
const SELL_FACTOR := 0.5

# ---------------------------------------------------------------- old saves

## Portuguese ids from saves made before version 6 (when the game was translated to English).
## SaveSystem passes every saved id through legacy_id() when loading.
const LEGACY_IDS := {
	# classes
	"espadachim": "swordsman", "lanceiro": "spearman", "arqueiro": "archer",
	"saqueador": "raider", "atirador": "raider_archer", "chefe": "raider_chief",
	# races
	"humano": "human", "anao": "dwarf", "elfo": "elf", "centauro": "centaur", "alado": "winged",
	# weapons
	"espada": "sword", "espada_larga": "broadsword", "lanca": "spear", "lanca_guerra": "war_spear",
	"machado": "axe", "machado_guerra": "war_axe", "arco": "bow", "arco_longo": "longbow",
	"espadao": "greatsword",
	# armor
	"gibao": "gambeson", "couro": "leather_armor", "cota": "chainmail", "placas": "plate_armor",
	"capuz": "hood", "elmo": "helmet", "elmo_fechado": "closed_helmet",
	"escudo": "wooden_shield", "escudo_reforcado": "reinforced_shield",
	# injuries
	"costelas": "broken_ribs", "braco": "wounded_arm", "perna": "wounded_leg",
	"concussao": "concussion", "olho": "swollen_eye",
	# talents
	"robusto": "sturdy", "aprendiz": "quick_learner", "costas_largas": "broad_back",
	"pes_ligeiros": "fleet_footed", "escudeiro": "shieldbearer", "tiro_por_cima": "arcing_shot",
	"destemido": "fearless", "sentinela": "sentinel", "olho_de_aguia": "eagle_eye",
	"forca_bruta": "brute_force", "executor": "executioner", "grito_de_guerra": "war_cry",
	# battle map kinds
	"campo": "field", "floresta": "forest", "colinas": "hills",
}

## Town names from saves made before version 6.
const LEGACY_TOWN_NAMES := {
	"Vila Pedrosa": "Stonebury", "Porto Cinzento": "Greyport", "Alto do Corvo": "Raven's Height",
	"Ribeira Velha": "Oldbrook", "Santa Brígida": "Saint Bridget", "Monte Ermo": "Lonesome Hill",
	"Vau do Lobo": "Wolf's Ford",
}


## The current id for an id read from a save (old Portuguese ids become English ones).
static func legacy_id(id: String) -> String:
	return LEGACY_IDS.get(id, id)


## Sheet of any item (weapon, armor, helmet or shield). Empty if it does not exist.
static func item(id: String) -> Dictionary:
	if WEAPONS.has(id):
		return WEAPONS[id]
	return ARMORS.get(id, {})


static func item_slot(id: String) -> String:
	if WEAPONS.has(id):
		return "weapon"
	return ARMORS.get(id, {}).get("slot", "")


static func item_name(id: String) -> String:
	return item(id).get("name", "nothing")


static func sell_price(id: String) -> int:
	return maxi(1, int(round(int(item(id).get("price", 0)) * SELL_FACTOR)))


## Weapon that takes both hands (no shield allowed).
static func is_two_handed(weapon_id: String) -> bool:
	return bool(WEAPONS.get(weapon_id, {}).get("two_handed", false))


## Short item summary: "damage 10-16, 4 AP", "armor 3, weight 6" or "defense +10, ...".
static func item_summary(id: String) -> String:
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		var text := "damage %d-%d, %d AP" % [w["min_dmg"], w["max_dmg"], w["ap"]]
		if int(w["max_range"]) > 1:
			text += ", range %d-%d" % [w["min_range"], w["max_range"]]
		if w.get("two_handed", false):
			text += ", two-handed"
		return text
	var a := item(id)
	if a.is_empty():
		return ""
	if a["slot"] == "shield":
		return "defense +%d, ranged +%d, weight %d" % [a["defense"], a["ranged_defense"], a["weight"]]
	return "armor %d, weight %d" % [a["armor"], a["weight"]]


static func talent_name(id: String) -> String:
	return TALENTS.get(id, {}).get("name", id)


## The race's sheet (human, if the id does not exist).
static func race(id: String) -> Dictionary:
	return RACES.get(id, RACES["human"])


## The race's trait: {"name", "desc"}.
static func race_trait(race_id: String) -> Dictionary:
	return RACE_TRAITS.get(race(race_id).get("trait", ""), {"name": "", "desc": ""})


## Races that are not human (the ones that can be a town's people).
static func other_races() -> Array:
	return RACES.keys().filter(func(id): return id != "human")

## Classes that show up in taverns for hire.
const PLAYER_CLASSES := ["swordsman", "spearman", "archer"]

const TOWN_NAMES := [
	"Stonebury", "Greyport", "Raven's Height", "Oldbrook",
	"Saint Bridget", "Lonesome Hill", "Wolf's Ford",
]

const FIRST_NAMES := [
	"Aurel", "Benedict", "Cassius", "Darius", "Eloy", "Faust", "Jasper", "Hector",
	"Ivo", "Jordan", "Laurence", "Matthias", "Nolan", "Octavian", "Roy", "Silvan",
	"Tobias", "Vance", "Blaise", "Custer", "Lorenzo", "Simon",
]
const EPITHETS := [
	"the Red", "Steadyhand", "the Old", "Crooktooth", "the Quiet", "Sharpeye",
	"the Lame", "Lightfoot", "the Young", "Greybeard", "the Stubborn", "Scarface",
]
const ENEMY_NAMES := [
	"Garrick", "Raymond", "Bartholomew", "Crispin", "Anselm", "Theodore",
	"Zachary", "Leander", "Fabian", "Quentin", "Belmont", "Agenor",
]
const HAIR_COLORS := ["5a3a22", "2b2228", "c9a24a", "9c4a26", "7a7068"]


## Health bar color by the remaining fraction (0.0 to 1.0).
static func hp_color(fraction: float) -> Color:
	if fraction > 0.6:
		return Color("6cc04a")
	if fraction > 0.3:
		return Color("e0c040")
	return Color("d04a3a")
