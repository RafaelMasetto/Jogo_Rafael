class_name Gifts
extends RefCounted
## Step 32d (docs/trade.md, *The catalogue*): what each people's own attachment (Attachments, "race") gives besides its ware,
## no two alike: a supply sold nowhere else, food that keeps, a better or cheaper kind of gear, a service, or a piece of the
## company's **kit** (KIT). A gift holds while its place works (not burnt nor held, step 32c) and its settlement is not sacked.

## By attachment. "text": what it does, in a sentence (its tooltip). The rest says how, read by the functions below:
##   "sells": kinds of supply on sale here (Supplies.KINDS); "kit": a piece of kit on sale (KIT);
##   "keeps": {kind: how many times longer it keeps, 0: for good}; "cheap_supply": {ware: price factor};
##   "no_season": a ware made as much in every season (Trade.season_made); "beasts": the mule's and the cart's price factor;
##   "floor": a ware its settlement is never short of; "reach": {"ware", "tiles"}: nor any settlement so near;
##   "cheap": {"group", "factor"}: gear (in_group) for less; "stock": {"group", "count"}: more pieces always on sale;
##   "better": a group with a piece a grade above the market's own always on sale; "ammo": arrows and bolts' price factor;
##   "blade": a Masterwork blade a season, from Hard times on; "smith", "surgeon": their work done here, at this price factor.
const GIFTS := {
	"cellar_fields": {"no_season": "grain",
		"text": "Under the mountain there is no winter: these fields give as much under the snow as in summer."},
	"moon_sown_meadow": {"keeps": {"bread": 2.0},
		"text": "Bread baked from this rye keeps twice as long."},
	"cliff_granary": {"floor": "grain",
		"text": "Its stores hang out of everyone's reach: the settlement is never short of grain while it stands."},
	"trampled_acres": {"cheap_supply": {"grain": 0.75},
		"text": "They sell by the double sack: bread, grain and hardtack cost a quarter less."},
	"goat_ledges": {"sells": ["goat_cheese"],
		"text": "Sells goat's cheese, a food found nowhere else."},
	"deer_park": {"sells": ["game"],
		"text": "Sells fresh venison, which no other market has."},
	"falcon_mews": {"sells": ["dried_hare"],
		"text": "Sells dried hare: light to carry, and it keeps for months."},
	"great_herd": {"beasts": 0.7,
		"text": "The pack mule and the cart and horse cost three tenths less."},
	"blind_fish_pools": {"keeps": {"dried_fish": 0.0},
		"text": "Fish that never saw light never turns: dried fish bought here does not spoil."},
	"heron_stairs": {"sells": ["smoked_trout"],
		"text": "Sells smoked trout, a supper that lifts the company's mood."},
	"diving_perches": {"sells": ["fish_basket"],
		"text": "Sells fish by the basket: half as much again for little more."},
	"ford_nets": {"reach": {"ware": "fish", "tiles": 14},
		"text": "They run their catch to every settlement within 14 tiles: none of them is ever short of fish."},
	"salve_kitchen": {"sells": ["bear_salve"],
		"text": "Sells bear-grease salve: medicine by the pot, cheap, and it never spoils."},
	"old_grove": {"keeps": {"herbs": 0.0},
		"text": "Herbs cut here with silver never lose their strength."},
	"crag_lichens": {"kit": "lichen_flask",
		"text": "Sells the lichen flask: poison works half as long on the company."},
	"healers_camp": {"surgeon": 0.5,
		"text": "Its healers do a surgeon's work, for half a surgeon's price."},
	"stone_wool_pits": {"kit": "stone_wool_wraps",
		"text": "Sells stone-wool wraps: food in the packs keeps half as long again."},
	"nettle_looms": {"cheap": {"group": "cloth", "factor": 0.7},
		"text": "Tunics, gambesons and hoods cost three tenths less."},
	"high_loom": {"better": "light",
		"text": "Its market always has a piece of light armor a grade better than a place like this would sell."},
	"felt_tents": {"kit": "felt_tent",
		"text": "Sells the felt tent: winter nights in camp are no longer cold, and the wounded heal faster there."},
	"boiling_vats": {"smith": 0.5,
		"text": "Its armorers mend the company's worn gear, as a smith does, for half the price."},
	"bark_tanners": {"kit": "marching_boots",
		"text": "Sells bark-tanned soles for the whole company: it marches a twentieth faster."},
	"eyrie_furriers": {"kit": "fur_cloaks",
		"text": "Sells fur cloaks for the whole company: it marches faster over snow."},
	"harness_camp": {"kit": "centaur_harness",
		"text": "Sells centaur-cut harness: the mule and the cart carry half as much again."},
	"prop_yard": {"cheap": {"group": "shields", "factor": 0.7}, "stock": {"group": "shields", "count": 2},
		"text": "Its market always has shields, and they cost three tenths less."},
	"singing_wood": {"better": "bows",
		"text": "Its market always has a bow or crossbow a grade better than a place like this would sell."},
	"crown_cutters": {"ammo": 0.5,
		"text": "Arrows and bolts cost half, and the great quivers are always on sale."},
	"lance_makers": {"stock": {"group": "poles", "count": 3},
		"text": "Its market always has three more spears, javelins or polearms."},
	"deep_forge": {"better": "metal",
		"text": "Its market always has a piece of mail or plate a grade better than a place like this would sell."},
	"star_iron_hollow": {"blade": true,
		"text": "From Hard times on, its smiths finish one Masterwork blade a season; it waits in the market for whoever can pay."},
	"sky_mine": {"cheap": {"group": "mail", "factor": 0.75},
		"text": "Rings and chain by the basket: ring, scale and mail armor cost a quarter less."},
	"nail_makers": {"sells": ["nail_barrel"],
		"text": "Sells nails by the barrel: the cheapest tools anywhere, and the heaviest."},
}

## The company's kit (Game.kit): bought once, for good, for everybody. "price", by the standing; "does", its rule in a
## sentence; the numbers are the constants below.
const KIT := {
	"felt_tent": {"name": "Felt tent", "price": 140, "desc": "A round tent of centaur felt, big enough for the whole company, with a hole for the smoke.",
		"does": "No cold nights in winter camps, and the wounded heal 15% faster in camp."},
	"stone_wool_wraps": {"name": "Stone-wool wraps", "price": 90, "desc": "Grey cloths that itch, do not burn, and keep the damp and the heat out of a pack.",
		"does": "Food bought, found or looted from now on keeps half as long again."},
	"lichen_flask": {"name": "Lichen flask", "price": 120, "desc": "An orange draught that tastes of stones. A mouthful each before the fighting starts.",
		"does": "Poison works half as long on the company's fighters."},
	"marching_boots": {"name": "Bark-tanned soles", "price": 160, "desc": "A year in the bark pit, and they outlast the road. A pair for everybody, and spares.",
		"does": "The company marches 5% faster."},
	"fur_cloaks": {"name": "Fur cloaks", "price": 120, "desc": "Marten and lynx, sewn by people who sleep in the wind.",
		"does": "The company marches 15% faster over snow."},
	"centaur_harness": {"name": "Centaur harness", "price": 130, "desc": "Broad straps that sit where a back is strong: cut by those who know what a load is.",
		"does": "The mule and the cart carry half as much again."},
	"catch_pole": {"name": "Catch-pole and cage", "price": 150, "desc": "Six feet of ash with a noose at the end, and an iron cage on wheels for whatever ends up in the noose.",  # step 43d: kennels sell it
		"does": "A hunter, a trapper, a houndsman or a bear-leader can catch a wolf or a wild boar alive in battle, one at a time, and break it in on the road; a bear-leader, a giant spider or a gold ant too."},
	"fiery_finger": {"name": "The fiery finger", "price": 0, "desc": "It burns in a pail of sand, in rain, in wind, and has not grown any shorter. It points at whoever is looking.",  # step 46d: the first Chudo-Yudo's
		"does": "No cold nights in winter camps. Against another Chudo-Yudo anybody can light a brand at it, wherever they stand."},
}
const TENT_HEALING := 1.15
const WRAPS_KEEP := 1.5
const FLASK_POISON := 0.5
const BOOTS_PACE := 1.05
const CLOAKS_PACE := 1.15
const HARNESS_CARRY := 1.5


# ------------------------------------------------------------------ which gifts a settlement has

## The gifts of a settlement's working attachments (GIFTS entries).
static func working(w: WorldState, t: Town, day: int) -> Array:
	var out: Array = []
	if t == null or t.is_sacked(day):
		return out
	for a in t.attachments:
		var id := str(a["id"])
		if GIFTS.has(id) and (w == null or Trade.place_state(w, a, day) == ""):
			out.append(GIFTS[id])
	return out


## The same today, in the campaign being played.
static func at(t: Town) -> Array:
	return working(Game.world, t, Game.day())


## The product of a factor over a settlement's gifts (1 when none has it).
static func factor(t: Town, key: String) -> float:
	var f := 1.0
	for g in at(t):
		if g.has(key):
			f *= float(g[key])
	return f


static func has_key(t: Town, key: String) -> bool:
	return at(t).any(func(g): return g.has(key))


# ------------------------------------------------------------------ supplies

## The kinds of supply only its gifts put on sale here.
static func sells(t: Town) -> Array:
	var out: Array = []
	for g in at(t):
		out.append_array(g.get("sells", []))
	return out


## The gifts' factor on a supply's or a beast's price.
static func supply_factor(t: Town, id: String) -> float:
	var f := 1.0
	for g in at(t):
		if Supplies.BEASTS.has(id):
			f *= float(g.get("beasts", 1.0))
		else:
			f *= float(g.get("cheap_supply", {}).get(Supplies.ware_of(id), 1.0))
	return f


## An entry bought here, keeping as its gifts have it keep.
static func kept(t: Town, e: Dictionary, day: int) -> Dictionary:
	for g in at(t):
		if int(e["spoils"]) >= 0 and g.get("keeps", {}).has(e["kind"]):
			var times := float(g["keeps"][e["kind"]])
			e["spoils"] = -1 if times <= 0.0 else day + roundi((int(e["spoils"]) - day) * times)
	return e


# ------------------------------------------------------------------ gear

## The groups of gear the gifts speak of.
static func in_group(id: String, group: String) -> bool:
	var armor := GameData.armor_path(id)
	var family := str(GameData.WEAPONS.get(id, {}).get("family", ""))
	match group:
		"cloth":
			return Trade.item_ware(id) == "cloth"
		"light":
			return armor == "light_armor"
		"mail":
			return armor == "medium_armor"
		"metal":
			return ["medium_armor", "heavy_armor", "open_helmet", "closed_helmet"].has(armor)
		"shields":
			return ["buckler", "round_shield", "heater", "tower_shield"].has(armor)
		"bows":
			return family == "bow" or family == "crossbow"
		"poles":
			return family == "spear" or family == "polearm" or GameData.weapon_path(id) == "javelin"
		"ammo":
			return GameData.item_ammo(id) != "" and GameData.item_slot(id) == "usable"
	return false


## The gifts' factor on what a piece of gear costs here.
static func gear_factor(t: Town, id: String) -> float:
	var f := 1.0
	for g in at(t):
		if g.has("cheap") and in_group(id, str(g["cheap"]["group"])):
			f *= float(g["cheap"]["factor"])
		if g.has("ammo") and in_group(id, "ammo"):
			f *= float(g["ammo"])
	return f


## What the gifts add to a market being filled (Town.refresh_market): the pieces always in stock, the better one, the great
## quivers, the season's blade.
static func fill_market(t: Town, rng: RandomNumberGenerator, day: int, stage: int) -> void:
	for g in at(t):
		if g.has("stock"):
			var pool := pieces(str(g["stock"]["group"]), _grades_sold(t))
			for i in int(g["stock"]["count"]):
				if not pool.is_empty():
					t.market.append(pool[rng.randi() % pool.size()])
		if g.has("better"):
			var pool := pieces(str(g["better"]), [_better_grade(t, stage)])
			if not pool.is_empty():
				t.market.append(pool[rng.randi() % pool.size()])
		if g.has("ammo"):
			for id in ["great_quiver", "great_bolt_case"]:
				if not t.market.has(id):
					t.market.append(id)
		if g.has("blade") and stage >= 1:  # Masterwork is the late game's, here too (step 23b)
			var id := season_blade(t, day)
			if t.blade_sold != season_of(day) and not t.market.has(id):
				t.market.append(id)


## The pieces of a group people make and markets sell, of these grades.
static func pieces(group: String, grades: Array) -> Array:
	return (GameData.WEAPONS.keys() + GameData.ARMORS.keys()).filter(func(id): return in_group(id, group) and grades.has(GameData.item_grade(id)) \
		and not GameData.is_loot_only(id) and not GameData.is_unique(id) and not GameData.is_natural(id) and not GameData.is_centaur_gear(id))


static func _grades_sold(t: Town) -> Array:
	return Town.MARKET_GRADES.get(t.kind, Town.MARKET_GRADES["town"]).keys()


## A grade above the best this kind of settlement sells; Masterwork only from Hard times on, as in any market (step 23b).
static func _better_grade(t: Town, stage: int) -> String:
	var best := 0
	for grade in _grades_sold(t):
		best = maxi(best, GameData.GRADES.find(grade))
	return GameData.GRADES[mini(best + 1, 3 if stage >= 1 else 2)]


## The seasons since the campaign began (0 for the first).
static func season_of(day: int) -> int:
	return maxi(0, day - 1) / Seasons.LENGTH


## The blade the Star-iron hollow's smiths finish this season: always the same one for a settlement and a season.
static func season_blade(t: Town, day: int) -> String:
	var blades: Array = []
	for path in ["sword", "two_handed_sword", "axe", "two_handed_axe", "cleaver", "dagger"]:
		if GameData.WEAPON_PATHS.has(path):
			blades.append(GameData.WEAPON_PATHS[path][3])
	return blades[absi(hash([t.cell.x, t.cell.y, season_of(day), "blade"])) % blades.size()]


## How many turns poison lasts on one of the company's own, with the lichen flask or without.
static func poison_turns(turns: int) -> int:
	return maxi(1, roundi(turns * FLASK_POISON)) if Game.has_kit("lichen_flask") else turns


# ------------------------------------------------------------------ texts

static func text(place_id: String) -> String:
	return Loc.t(str(GIFTS[place_id]["text"])) if GIFTS.has(place_id) else ""


static func kit_name(id: String) -> String:
	return Loc.t(str(KIT.get(id, {}).get("name", id)))


static func kit_tip(id: String) -> String:
	return "%s\n%s\n%s" % [Loc.t(str(KIT[id]["desc"])), Loc.t(str(KIT[id]["does"])), Loc.t("Kit: bought once, for the whole company, for good.")]


## The gifts here that touch a price, for its tooltip: "Prop-yard: Its market always has shields..." ("" when none does).
static func price_note(t: Town, id: String) -> String:
	var lines: Array = []
	for a in t.attachments:
		var place := str(a["id"])
		if not GIFTS.has(place) or not at(t).has(GIFTS[place]):
			continue
		var g: Dictionary = GIFTS[place]
		var ware := Supplies.ware_of(id)
		if (g.has("cheap") and in_group(id, str(g["cheap"]["group"]))) or (g.has("ammo") and in_group(id, "ammo")) \
				or (g.has("beasts") and Supplies.BEASTS.has(id)) or (g.has("cheap_supply") and g["cheap_supply"].has(ware) and Supplies.is_kind(id)) \
				or (g.get("no_season", "-") == ware and Supplies.is_kind(id)) or g.get("keeps", {}).has(id) or g.get("sells", []).has(id):
			lines.append("%s: %s" % [Attachments.place_name(place), text(place)])
	return "\n".join(lines)


## Every text of the gifts and the kit, for the translation test.
static func all_texts() -> Array:
	var out: Array = []
	for id in GIFTS:
		out.append(str(GIFTS[id]["text"]))
	for id in KIT:
		for key in ["name", "desc", "does"]:
			out.append(str(KIT[id][key]))
	return out
