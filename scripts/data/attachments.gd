class_name Attachments
extends RefCounted
## Step 32a (docs/trade.md, *The catalogue*): what stands around a settlement and makes one of its wares: farms, a mine, a
## herb garden. The **ware** comes from the land (Trade.assign); the **variety** from who lives there and where: each ware
## has an ordinary one, two of certain regions, and one for each people. A variety is a name, a few words and its ware;
## the gifts of the peoples' own come with step 32d.

## "ware" (Trade.WARES); "race" (GameData.RACES), whose own it is; "regions" (WorldNames.REGION_KEYS), where it is found;
## neither: the ordinary one, found anywhere. "name" and "desc" are English, translated where shown.
const PLACES := {
	# grain
	"farms": {"ware": "grain", "name": "Farms",
		"desc": "Strip fields of oats and barley, a threshing floor, and ricks thatched against the rain."},
	"tithe_barn": {"ware": "grain", "regions": ["heartlands", "west"], "name": "Tithe barn",
		"desc": "A great stone barn where a tenth of every harvest is counted in, and argued over."},
	"terraced_fields": {"ware": "grain", "regions": ["south", "desert"], "name": "Terraced fields",
		"desc": "Wheat on stone terraces, watered by channels nobody remembers digging."},
	"cellar_fields": {"ware": "grain", "race": "dwarf", "name": "Cellar fields",
		"desc": "Pale barley and fat mushrooms in old galleries, under mirrors that bring the sun down."},
	"moon_sown_meadow": {"ware": "grain", "race": "elf", "name": "Moon-sown meadow",
		"desc": "Wild rye sown by hand on moonlit nights and never ploughed; the deer are left their share."},
	"cliff_granary": {"ware": "grain", "race": "winged", "name": "Cliff granary",
		"desc": "Grain hung in baskets from the crag, where neither rat nor army reaches it."},
	"trampled_acres": {"ware": "grain", "race": "centaur", "name": "Trampled acres",
		"desc": "Wide fields broken by hooves and no plough, and sown at a gallop."},
	# meat
	"herds": {"ware": "meat", "name": "Herds",
		"desc": "Cattle and pigs on the common, a salting shed, and a dog that trusts nobody."},
	"acorn_woods": {"ware": "meat", "regions": ["heartlands", "east"], "name": "Acorn woods",
		"desc": "Half-wild pigs fattened on acorns, and swineherds as shy as they are."},
	"smokehouse": {"ware": "meat", "regions": ["north", "west"], "name": "Smokehouse",
		"desc": "A long low house that never stops smoking, hung with hams by the hundred."},
	"goat_ledges": {"ware": "meat", "race": "dwarf", "name": "Goat ledges",
		"desc": "Stubborn goats on ledges a hand wide, milked by people on ropes."},
	"deer_park": {"ware": "meat", "race": "elf", "name": "Deer park",
		"desc": "Tall woods where the deer know their keepers, and only the old ones are taken."},
	"falcon_mews": {"ware": "meat", "race": "winged", "name": "Falcon mews",
		"desc": "Great hawks, flown by people with wings of their own, bring hares down to the salting tubs."},
	"great_herd": {"ware": "meat", "race": "centaur", "name": "Great herd",
		"desc": "A thousand head of long-horned cattle, which the centaurs run with rather than drive."},
	# fish
	"fishery": {"ware": "fish", "name": "Fishery",
		"desc": "Flat boats, nets on poles, and racks of split fish drying in the wind."},
	"herring_sheds": {"ware": "fish", "regions": ["north", "west"], "name": "Herring sheds",
		"desc": "Tarred sheds on stilts where the catch is gutted, salted and barrelled the same night."},
	"eel_weirs": {"ware": "fish", "regions": ["heartlands", "east"], "name": "Eel weirs",
		"desc": "Wicker traps across the slow water, and eels as thick as a wrist."},
	"blind_fish_pools": {"ware": "fish", "race": "dwarf", "name": "Blind-fish pools",
		"desc": "Lightless pools under the hill, and white fish that never needed eyes."},
	"heron_stairs": {"ware": "fish", "race": "elf", "name": "Heron stairs",
		"desc": "A stream led down forty little falls; the herons fish the top ones, the elves the rest."},
	"diving_perches": {"ware": "fish", "race": "winged", "name": "Diving perches",
		"desc": "Posts in deep water, and winged fishers who fold themselves up and drop."},
	"ford_nets": {"ware": "fish", "race": "centaur", "name": "Ford nets",
		"desc": "Long nets dragged between two centaurs, belly-deep in the shallows."},
	# herbs
	"herb_garden": {"ware": "herbs", "name": "Herb garden",
		"desc": "Beds of yarrow, comfrey and poppy behind a wattle fence, and a drying loft."},
	"cloister_garden": {"ware": "herbs", "regions": ["heartlands", "south"], "name": "Cloister garden",
		"desc": "Forty beds inside four walls, each with its painted saint and its cure."},
	"bog_cutters": {"ware": "herbs", "regions": ["west", "east"], "name": "Bog-cutters",
		"desc": "People on planks who cut moss for wounds and dig up roots nobody else dares to name."},
	"salve_kitchen": {"ware": "herbs", "race": "dwarf", "name": "Salve kitchen",
		"desc": "Kettles of bear grease, pine tar and ground stone. It stinks, and it closes a wound."},
	"old_grove": {"ware": "herbs", "race": "elf", "name": "Old grove",
		"desc": "Oaks that were old when the road was a deer path. What grows under them is cut with silver."},
	"crag_lichens": {"ware": "herbs", "race": "winged", "name": "Crag lichens",
		"desc": "Grey and orange lichens scraped from the high rocks by people who do not fear the drop."},
	"healers_camp": {"ware": "herbs", "race": "centaur", "name": "Healers' camp",
		"desc": "Painted tents that follow the flowering; the healers teach whoever can keep up."},
	# cloth
	"weavers": {"ware": "cloth", "name": "Weavers",
		"desc": "Looms in every front room, sheep on the hill, and wool drying on all the hedges."},
	"fulling_sheds": {"ware": "cloth", "regions": ["heartlands", "north"], "name": "Fulling sheds",
		"desc": "Wool trodden in tubs all day by people singing, until it turns the rain."},
	"dye_yards": {"ware": "cloth", "regions": ["south", "desert"], "name": "Dye yards",
		"desc": "Vats of madder, saffron and indigo sunk in the ground, and people blue to the elbow."},
	"stone_wool_pits": {"ware": "cloth", "race": "dwarf", "name": "Stone-wool pits",
		"desc": "A grey thread spun out of the mountain itself: it itches, and it does not burn."},
	"nettle_looms": {"ware": "cloth", "race": "elf", "name": "Nettle looms",
		"desc": "Nettles softened in the dew and woven so fine that a cloak folds into a fist."},
	"high_loom": {"ware": "cloth", "race": "winged", "name": "High loom",
		"desc": "Looms on a windy ledge, and a cloth of down and wool that weighs nothing."},
	"felt_tents": {"ware": "cloth", "race": "centaur", "name": "Felt tents",
		"desc": "Fleeces wetted, rolled and dragged at a gallop until they are felt."},
	# hides
	"tannery": {"ware": "hides", "name": "Tannery",
		"desc": "Pits of oak bark and worse, downwind of everybody."},
	"trappers_lodge": {"ware": "hides", "regions": ["north", "east"], "name": "Trappers' lodge",
		"desc": "Stretched pelts on every wall, and men who talk mostly to their dogs."},
	"saddlers_row": {"ware": "hides", "regions": ["south", "desert"], "name": "Saddlers' row",
		"desc": "Red leather, brass studs, and the best harness under the sun."},
	"boiling_vats": {"ware": "hides", "race": "dwarf", "name": "Boiling vats",
		"desc": "Hide boiled in wax and pressed in iron moulds: it comes out hard as wood."},
	"bark_tanners": {"ware": "hides", "race": "elf", "name": "Bark-tanners",
		"desc": "They take only the hide of what died by itself, and ask a year to cure it."},
	"eyrie_furriers": {"ware": "hides", "race": "winged", "name": "Eyrie furriers",
		"desc": "Marten and lynx from the high woods, sewn for people who sleep in the wind."},
	"harness_camp": {"ware": "hides", "race": "centaur", "name": "Harness camp",
		"desc": "Straps, girths and barding, cut by those who have to wear them."},
	# timber
	"woodcutters_camp": {"ware": "timber", "name": "Woodcutters' camp",
		"desc": "Stumps, a saw pit, and stacks of ash and oak seasoning under turf."},
	"bowyers_yews": {"ware": "timber", "regions": ["heartlands", "west"], "name": "Bowyers' yews",
		"desc": "A fenced stand of yews, older than the law that says who may cut them."},
	"log_drive": {"ware": "timber", "regions": ["north", "east"], "name": "Log drive",
		"desc": "Whole trunks sent down with the thaw, and people dancing on them to keep them straight."},
	"prop_yard": {"ware": "timber", "race": "dwarf", "name": "Prop-yard",
		"desc": "Pit props squared to a hair: no dwarf will sleep under another's timber."},
	"singing_wood": {"ware": "timber", "race": "elf", "name": "Singing wood",
		"desc": "Boughs grown to shape over a lifetime, sung to, and asked before they are cut."},
	"crown_cutters": {"ware": "timber", "race": "winged", "name": "Crown-cutters",
		"desc": "They fell a tree from the top down, and leave the stump for others."},
	"lance_makers": {"ware": "timber", "race": "centaur", "name": "Lance-makers",
		"desc": "Long straight ash, turned and tried at full gallop. The cracked ones are firewood."},
	# iron
	"iron_mine": {"ware": "iron", "name": "Iron mine",
		"desc": "A timbered hole in the hill, a bell for the shifts, and a red stream running out."},
	"bog_iron_diggers": {"ware": "iron", "regions": ["west", "heartlands"], "name": "Bog-iron diggers",
		"desc": "Lumps of rust raked out of the marsh and smelted in clay chimneys."},
	"old_empires_pits": {"ware": "iron", "regions": ["south", "desert"], "name": "Old empire's pits",
		"desc": "Shafts dug by a fallen empire; its numbers are still cut over every gallery."},
	"deep_forge": {"ware": "iron", "race": "dwarf", "name": "Deep forge",
		"desc": "The ore is smelted where it lies, a mile down, and comes up as steel already."},
	"star_iron_hollow": {"ware": "iron", "race": "elf", "name": "Star-iron hollow",
		"desc": "A round hollow where a star came down. The elves gather its iron, and ask its pardon."},
	"sky_mine": {"ware": "iron", "race": "winged", "name": "Sky-mine",
		"desc": "Ore hacked from the bare peak and sent down by the basket, on ropes that sing."},
	"nail_makers": {"ware": "iron", "race": "centaur", "name": "Nail-makers",
		"desc": "Horseshoes and nails by the barrel; nobody knows more about either."},
}


static func is_place(id: String) -> bool:
	return PLACES.has(id)


static func ware_of(id: String) -> String:
	return str(PLACES.get(id, {}).get("ware", ""))


static func place_name(id: String) -> String:
	return Loc.t(str(PLACES.get(id, {}).get("name", id)))


## The varieties of a ware a settlement of this people and region may have: the people's own first, then the region's, then
## the ordinary one. A castle ("race" "") has no people's own.
static func varieties(ware: String, race: String, region_key: String) -> Array:
	var own: Array = []
	var regional: Array = []
	var ordinary: Array = []
	for id in PLACES:
		var p: Dictionary = PLACES[id]
		if p["ware"] != ware:
			continue
		if p.has("race"):
			if p["race"] == race:
				own.append(id)
		elif p.has("regions"):
			if (p["regions"] as Array).has(region_key):
				regional.append(id)
		else:
			ordinary.append(id)
	return own + regional + ordinary


## Its tooltip: "Deep forge, of Hrafnheim", what it is, what it makes and whose it is.
static func tip(id: String, town: Town = null) -> String:
	var p: Dictionary = PLACES.get(id, {})
	if p.is_empty():
		return ""
	var lines: Array = [Loc.t("%s, by %s") % [place_name(id), town.display_name] if town != null else place_name(id), Loc.t(str(p["desc"]))]
	lines.append(Loc.t("Makes %s: plenty of it here, and merchants carry the rest to whoever lacks it.") % Trade.ware_name(str(p["ware"])).to_lower())
	if p.has("race"):
		lines.append(Loc.t("The %s have their own way of doing it.") % Loc.t(str(GameData.race(str(p["race"]))["plural"])).to_lower())
		lines.append(Gifts.text(id))  # step 32d
	if Game.world != null:  # step 32e
		for a in (town.attachments if town != null else [{"id": id, "cell": Vector2i(-1, -1)}]):
			if a["id"] == id:
				var word := season_text(Trade.season_made(Game.world if town != null else null, a, Seasons.season(Game.day())))
				if word != "":
					lines.append("%s: %s" % [Seasons.season_name(Game.day()), word])
				break
	return "\n".join(lines)


## Step 32e: how much a season lets it make, in words ("" for its usual).
const SEASON_WORDS := ["it makes nothing until spring.", "it makes little.", "it makes less than usual.", "it makes more than usual.", "it makes twice its usual."]


static func season_text(share: float) -> String:
	if share <= 0.0:
		return Loc.t(SEASON_WORDS[0])
	if share < 0.5:
		return Loc.t(SEASON_WORDS[1])
	if share < 0.95:
		return Loc.t(SEASON_WORDS[2])
	if share <= 1.05:
		return ""
	return Loc.t(SEASON_WORDS[3] if share < 2.0 else SEASON_WORDS[4])


## Every text of the catalogue, for the translation test.
static func all_texts() -> Array:
	var out: Array = SEASON_WORDS.duplicate()
	for id in PLACES:
		out.append(str(PLACES[id]["name"]))
		out.append(str(PLACES[id]["desc"]))
	return out
