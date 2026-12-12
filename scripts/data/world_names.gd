class_name WorldNames
extends RefCounted
## Names of settlements and noble houses, by region of the world (see docs/world_lore.md):
## Germanic Heartlands, Norse North, Celtic West, Slavic East, Greco-Roman South, the Desert.
## Each region has hand-made names first, then names built from its own syllables.

## Same order as WorldState.Region.
const REGION_KEYS := ["heartlands", "north", "west", "east", "south", "desert"]

const SETTLEMENTS := {
	"heartlands": {
		"fixed": ["Stonebury", "Greyport", "Raven's Height", "Oldbrook", "Saint Bridget", "Lonesome Hill",
			"Wolf's Ford", "Ashcombe", "Thornwick", "Millstead", "Blackmere", "Elderfield"],
		"pre": ["Stone", "Grey", "Raven", "Old", "Wolf", "Ash", "Oak", "Black", "Elder", "Red", "Thorn",
			"Mill", "Hart", "Wil", "Brook", "Cold", "High", "Fen"],
		"suf": ["bury", "port", "ford", "brook", "wick", "ham", "stead", "field", "hill", "mere", "ton", "well"],
	},
	"north": {
		"fixed": ["Frostvik", "Hrafnheim", "Skeldal", "Ulfstad", "Torsholm", "Eikvik", "Gyrfjord", "Hvalnes"],
		"pre": ["Skel", "Hrafn", "Ulf", "Ask", "Frost", "Gyr", "Hval", "Tor", "Sigur", "Ein", "Bjorn", "Hel",
			"Is", "Kald"],
		"suf": ["heim", "vik", "stad", "fjord", "by", "holm", "nes", "dal", "gard", "vang"],
	},
	"west": {
		"fixed": ["Dunmore", "Kilbrenn", "Glenarra", "Caerwyn", "Penrhos", "Ardloch", "Ballaghan", "Inverrin"],
		"pre": ["Dun", "Kil", "Bal", "Glen", "Inver", "Aber", "Llan", "Tre", "Pen", "Ard", "Caer", "Ros"],
		"suf": ["more", "beg", "garry", "ross", "mor", "wen", "dara", "lough", "ach", "bryn"],
	},
	"east": {
		"fixed": ["Zlatogor", "Dubrava", "Svetlograd", "Moravsk", "Volkovets", "Belozersk", "Lisograd", "Radomir"],
		"pre": ["Bel", "Vol", "Kras", "Zlat", "Nov", "Vys", "Dub", "Lis", "Mor", "Rad", "Svet", "Jar"],
		"suf": ["grad", "ovo", "ets", "ava", "nik", "ino", "gorod", "ov", "ica", "ozersk"],
	},
	"south": {
		"fixed": ["Aurentia", "Valdona", "Castellum", "Montara", "Lucovium", "Aquilona", "Florentum", "Corvara"],
		"pre": ["Aur", "Val", "Cast", "Port", "Mont", "Sal", "Ver", "Luc", "Aqu", "Flor", "Corv", "Tib"],
		"suf": ["entia", "ium", "ona", "ia", "ellum", "ara", "ovium", "um", "ano", "ica"],
	},
	"desert": {
		"fixed": ["Zarabad", "Qasirah", "Sabbaran", "Khamesh", "Tamarun", "Darasir", "Najmara", "Sulabad"],
		"pre": ["Qas", "Zar", "Sab", "Bah", "Kham", "Mar", "Rash", "Sul", "Tam", "Has", "Naj", "Dar"],
		"suf": ["ara", "abad", "iyah", "un", "ir", "an", "ah", "esh", "im", "ira"],
	},
}

## Family names of noble houses ("House Varn").
const HOUSES := {
	"heartlands": ["Varn", "Ashcombe", "Holt", "Brandt", "Eldermoor", "Falkenrath", "Grauwald", "Hartwig",
		"Rosmer", "Stahl"],
	"north": ["Ulfrik", "Hrafnkel", "Skjold", "Ironfjord", "Sigvald", "Thrand", "Eyvind", "Bjarnhof",
		"Frostvik", "Haldor"],
	"west": ["Dunmore", "Ardgal", "Kilbrenn", "Morrin", "Tregaron", "Penwyn", "Glenarra", "Caerwyn",
		"Ballaghan", "Inverrin"],
	"east": ["Belozar", "Krasimir", "Zlatogor", "Dubrava", "Vysegor", "Radomir", "Svetozar", "Ostrogor",
		"Velimir", "Jarogniew"],
	"south": ["Aurelian", "Valerian", "Castellan", "Montaro", "Salvius", "Veridian", "Lucan", "Aquila",
		"Florian", "Corvinus"],
	"desert": ["Zarathan", "Qadir", "Sabbar", "Bahram", "Khazir", "Marwan", "Sulaym", "Tamir",
		"Hassad", "Nazar"],
}


static func region_key(region: int) -> String:
	return REGION_KEYS[clampi(region, 0, REGION_KEYS.size() - 1)]


## A settlement name of the region that is not in "used" (which it then joins).
static func settlement_name(region: int, rng: RandomNumberGenerator, used: Dictionary) -> String:
	var data: Dictionary = SETTLEMENTS[region_key(region)]
	var free: Array = data["fixed"].filter(func(n): return not used.has(n))
	var name := ""
	if not free.is_empty() and rng.randf() < 0.6:
		name = free[rng.randi() % free.size()]
	else:
		for tries in 60:
			var candidate: String = data["pre"][rng.randi() % data["pre"].size()] + data["suf"][rng.randi() % data["suf"].size()]
			if not used.has(candidate):
				name = candidate
				break
	if name == "":
		name = "%s %d" % [data["fixed"][0], used.size() + 1]
	used[name] = true
	return name


## A noble family name of the region that is not in "used".
static func house_name(region: int, rng: RandomNumberGenerator, used: Dictionary) -> String:
	var free: Array = HOUSES[region_key(region)].filter(func(n): return not used.has(n))
	if free.is_empty():
		for key in REGION_KEYS:
			free = HOUSES[key].filter(func(n): return not used.has(n))
			if not free.is_empty():
				break
	var name: String = free[rng.randi() % free.size()] if not free.is_empty() else "Nameless %d" % used.size()
	used[name] = true
	return name
