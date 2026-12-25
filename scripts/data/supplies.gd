class_name Supplies
extends RefCounted
## Step 30 (docs/supplies.md): the company's food, tools and medicine. Supplies are things in the stash (Game.supplies,
## apart from the gear): a sack of grain, a tool roll, a bundle of bandages, each holding some **units** and, if it can
## spoil, the day it does. Three **counters** add them up, by **type** (food, tools, medicine), for the top bar, the
## Company screen and the market.
##
## 30a: the kinds, the entries, the counters, the market's prices (by the wares since step 32a), the save. What spends them comes in the next
## parts: eating and hunger (30b), mending with tools (30c), healing with medicine (30d), weight and carrying (30e).
##
## An entry (Game.supplies): {"kind": id, "units": units left, "spoils": the day it spoils, or -1 if it keeps}.

const TYPES := ["food", "tools", "medicine"]
## A type's name (the counters') and its colour (the top bar, the icons).
const TYPE_NAMES := {"food": "Food", "tools": "Tools", "medicine": "Medicine"}
const TYPE_COLORS := {"food": Color(0.86, 0.72, 0.42), "tools": Color(0.68, 0.72, 0.78), "medicine": Color(0.9, 0.5, 0.48)}

## The kinds. "type"; "name" and "desc" (English, translated where shown); "units" a new one holds; "keeps", the days
## before it spoils (0: it keeps); "price", what a whole one is worth in gold (see price());
## "sold_in", the kinds of settlement whose market has it ([] : never sold, it only comes from loot or the land);
## "ware" (step 32a, Trade.WARES), what it is made of: its level in a settlement sets the price and whether it is on sale;
## "gift" (step 32d): sold only where a people's attachment makes it (Gifts, "sells"); "mood", added the night it is eaten;
## "needs", if set, the level the ware must have there to be sold (else any but None); "weight", what a whole one weighs (step 30e; less as it empties).
const KINDS := {
	"bread": {"ware": "grain", "type": "food", "name": "Bread and cheese", "units": 10, "keeps": 5, "price": 8, "weight": 4,
		"sold_in": ["village", "town"], "desc": "Coarse loaves and a wheel of hard cheese. Cheap and good, but stale in a few days."},
	"grain": {"ware": "grain", "type": "food", "name": "Sack of grain", "units": 30, "keeps": 40, "price": 22, "weight": 15,
		"sold_in": ["village", "castle"], "desc": "Oats and barley for porridge, morning and night. Cheap, plain, and heavy."},
	"salt_pork": {"ware": "meat", "type": "food", "name": "Salt pork", "units": 20, "keeps": 60, "price": 22, "weight": 10,
		"sold_in": ["town", "city"], "desc": "A side of pork packed in salt: dear, but it keeps on the march."},
	"dried_fish": {"ware": "fish", "type": "food", "name": "Dried fish", "units": 20, "keeps": 60, "price": 18, "weight": 6,
		"sold_in": ["village", "town", "city"], "needs": 2,
		"desc": "Split fish, dried hard on the racks by the water: cheap where it is caught, and it keeps."},
	"hardtack": {"ware": "grain", "type": "food", "name": "Hardtack", "units": 25, "keeps": 120, "price": 34, "weight": 6,
		"sold_in": ["city", "castle"], "desc": "Ship's biscuit, baked twice: dear and joyless, light, and it keeps for months."},
	"game": {"ware": "meat", "type": "food", "name": "Fresh meat", "units": 15, "keeps": 3, "price": 10, "weight": 10, "sold_in": [],
		"desc": "Venison, boar or whatever the hunters brought down. Free, and gone bad in three days."},
	"forage": {"ware": "herbs", "type": "food", "name": "Roots and berries", "units": 10, "keeps": 2, "price": 4, "weight": 3, "sold_in": [],
		"desc": "Wild garlic, nettles, hazelnuts and blackberries gathered round the camp. Thin fare, and it wilts in two days."},
	"tool_roll": {"ware": "iron", "type": "tools", "name": "Tool roll", "units": 10, "keeps": 0, "price": 24, "weight": 5,
		"sold_in": ["village", "town", "city", "castle"],
		"desc": "A leather roll of hammers, rivets, awls and waxed thread, for mending gear on the road."},
	"smith_kit": {"ware": "iron", "type": "tools", "name": "Smith's kit", "units": 25, "keeps": 0, "price": 52, "weight": 15, "sold_in": ["town", "city"],
		"desc": "A small anvil, tongs, files, a bag of rivets and plates of spare iron: a smithy on a mule's back."},
	"scrap_iron": {"ware": "iron", "type": "tools", "name": "Scrap iron", "units": 5, "keeps": 0, "price": 8, "weight": 5, "sold_in": [],
		"desc": "Broken blades, rings of mail and bent rivets from the field: worth something to whoever mends."},
	"bandages": {"ware": "cloth", "type": "medicine", "name": "Bandages", "units": 10, "keeps": 0, "price": 16, "weight": 1,
		"sold_in": ["village", "town", "city"], "desc": "Rolls of boiled linen and a pot of pine pitch for closing cuts."},
	"herbs": {"ware": "herbs", "type": "medicine", "name": "Herbs and salves", "units": 15, "keeps": 30, "price": 20, "weight": 2,
		"sold_in": ["village", "town"], "needs": 2,
		"desc": "Yarrow, comfrey and willow bark, and salves of lard and honey. They lose their strength in a month."},
	"surgeon_chest": {"ware": "herbs", "type": "medicine", "name": "Surgeon's chest", "units": 30, "keeps": 0, "price": 75, "weight": 8,
		"sold_in": ["city", "castle"], "desc": "Saws, needles, silk thread, poppy and strong wine in a brass-bound chest."},
	# Step 32d: sold only by the peoples' own attachments (Gifts).
	"goat_cheese": {"ware": "meat", "type": "food", "name": "Goat's cheese", "units": 15, "keeps": 20, "price": 14, "weight": 6,
		"sold_in": [], "gift": true, "desc": "Small hard white cheeses rolled in ash, sharp enough to wake the dead."},
	"dried_hare": {"ware": "meat", "type": "food", "name": "Dried hare", "units": 15, "keeps": 90, "price": 22, "weight": 3,
		"sold_in": [], "gift": true, "desc": "Hare cut in ribbons and dried in the wind of the heights: hardly any weight, and it keeps."},
	"smoked_trout": {"ware": "fish", "type": "food", "name": "Smoked trout", "units": 15, "keeps": 25, "price": 24, "weight": 6,
		"sold_in": [], "gift": true, "mood": 1, "desc": "Whole trout smoked over alder and juniper. The night it is eaten, nobody complains of anything."},
	"fish_basket": {"ware": "fish", "type": "food", "name": "Basket of fish", "units": 30, "keeps": 12, "price": 20, "weight": 12,
		"sold_in": [], "gift": true, "desc": "A wicker basket as tall as a child, packed with salted fish. Heavy, cheap, and best eaten soon."},
	"bear_salve": {"ware": "herbs", "type": "medicine", "name": "Bear-grease salve", "units": 25, "keeps": 0, "price": 28, "weight": 5,
		"sold_in": [], "gift": true, "desc": "A clay pot of grease, pine tar and ground stone. It stinks for days, and it closes a wound."},
	"nail_barrel": {"ware": "iron", "type": "tools", "name": "Barrel of nails", "units": 40, "keeps": 0, "price": 62, "weight": 26,
		"sold_in": [], "gift": true, "desc": "Nails, rivets, horseshoes and a hammer to argue with them. It takes two to lift it."},
}

## A sacked settlement sells no food, and asks this much more for the rest.
const SACKED_FACTOR := 2.0
## The market pays this share of a supply's price, by the units left (as gear: half).
const SELL_SHARE := 0.5

## What a new company sets out with (kinds, one entry each); also what an older save's company is given (save v51).
## Difficulty settings will decide it later (the owner, 2026-12-18).
const START := ["grain", "bread", "tool_roll", "tool_roll", "bandages"]


# ---- step 30b: eating and hunger (docs/supplies.md, *Food* and *Hunger*)

## Each midnight every mouth eats one unit of food (Game._eat). Variety: the kinds eaten over the last VARIETY_DAYS days
## move the mood of those who ate, each night (VARIETY_MOOD; five or more kinds count as five).
const VARIETY_DAYS := 3
const VARIETY_MOOD := {1: -3, 2: 0, 3: 1, 4: 2, 5: 3}
## Hunger (the owner's choice: harsh). A night without food: the mood falls as on a missed payday, and wounds do not heal
## while hungry; from TIRED_FROM nights on they come to a battle with HUNGER_FATIGUE of their fatigue pool already spent;
## from WASTING_FROM on they lose WASTING_SHARE of their full health each night (never below 1); from DEADLY_FROM on,
## one at 1 HP dies with DEATH_CHANCE each night, and one Ready to quit deserts in the night with no event to keep them.
const HUNGRY_MOOD := -20
const TIRED_FROM := 2
const HUNGER_FATIGUE := 0.3
const WASTING_FROM := 4
const WASTING_SHARE := 0.1
const DEADLY_FROM := 7
const DEATH_CHANCE := 0.25
## The food counter turns red, and the journal warns once, under this many days of food.
const LOW_DAYS := 2

# ---- step 30c: tools (Game.mend_with_tools)

## A unit of tools mends this many points of worn gear on the road and in camp (twice as many with a Blacksmith).
const TOOL_POINTS := 10

## Step 30d: a unit of medicine heals this much Health on the road and in camp, or an injury this many days (twice as
## far with a Herbalist). With none, wounds heal at NO_MEDICINE_PACE and injuries only at an inn or with a surgeon.
const MEDICINE_HEALTH := 10
const MEDICINE_INJURY_DAYS := 1
const NO_MEDICINE_PACE := 0.5

## Step 30e: what the company can carry: CARRY_PER_MEMBER for each member, and the beasts' share. Over it, the march
## slows by as much as it is over (10% over, 10% slower), down to OVERLOAD_PACE at most.
const CARRY_PER_MEMBER := 15
const OVERLOAD_PACE := 0.5
## The beasts: one of each at most. "carry", the weight it adds; "price" (by the settlement's standing, sold for half);
## "eats", units of food a night (it grazes when there are none); "sold_in", the settlements that sell it; "lost", the
## chance it is left behind when the company retreats from a battle.
const BEASTS := {
	"mule": {"ware": "meat", "name": "Pack mule", "carry": 40, "price": 90, "eats": 1, "sold_in": ["village", "town"], "lost": 0.25,
		"desc": "A grey mule with a scarred rump and a wooden pack saddle. Stubborn, sure-footed, and it bites."},
	"cart": {"ware": "timber", "name": "Cart and horse", "carry": 120, "price": 220, "eats": 2, "sold_in": ["town", "city"], "lost": 0.5,
		"desc": "A two-wheeled cart with a canvas cover and an old draught horse: slow to turn, slower to run from a fight."},
	# Step 42d: only at a stables ("sold_in" none), as the two above are at any time. "pace": what it makes of the march's.
	"ponies": {"ware": "meat", "name": "Pair of pack ponies", "carry": 75, "price": 170, "eats": 2, "sold_in": [], "lost": 0.35,
		"desc": "Two shaggy hill ponies who have never been parted, and scream if they are. They go where a cart cannot."},
	"ox_wagon": {"ware": "timber", "name": "Ox wagon", "carry": 240, "price": 460, "eats": 3, "sold_in": [], "lost": 0.7, "pace": 0.92,
		"desc": "Four wheels as high as a man's chest, and two oxen who have heard every curse there is. It arrives. It does not hurry."},
}


## Step 30e: what an entry weighs: its kind's weight, by the units left.
static func weight(e: Dictionary) -> float:
	var k := kind(str(e["kind"]))
	return float(k.get("weight", 0)) * int(e["units"]) / maxf(1.0, float(k.get("units", 1)))


static func total_weight(entries: Array) -> float:
	var w := 0.0
	for e in entries:
		w += weight(e)
	return w


## The march's pace for a load: 1 up to the limit, then slower by the share over it, down to OVERLOAD_PACE.
static func load_pace(load: float, limit: float) -> float:
	if limit <= 0.0:
		return OVERLOAD_PACE if load > 0.0 else 1.0
	return clampf(1.0 - maxf(0.0, load - limit) / limit, OVERLOAD_PACE, 1.0)


static func beast_name(id: String) -> String:
	return Loc.t(str(BEASTS.get(id, {}).get("name", id)))


## A beast's tooltip: what it is, what it carries, eats and costs.
static func beast_tip(id: String) -> String:
	var b: Dictionary = BEASTS[id]
	return "\n".join([Loc.t(str(b["desc"])), Loc.t("Carries %d weight; eats %d food a night (it grazes when there is none).") % [int(b["carry"]), int(b["eats"])],
		Loc.t("It may be left behind when the company retreats from a battle (%d%%).") % roundi(float(b["lost"]) * 100.0)]) \
		+ ("\n" + Loc.t("The whole company goes %d%% slower with it.") % roundi((1.0 - float(b["pace"])) * 100.0) if b.has("pace") else "")


## Step 30f-1: living off the land. Each night in camp a Hunter or a Trapper (HUNTERS, at most HUNT_MOST of them count)
## brings HUNT_UNITS of fresh meat in a forest or in the hills, out of the desert; and the company forages roots and
## berries on grass or in a forest of a temperate land (nothing in snow or sand). Step 31b: both by season (Seasons.FORAGE,
## Seasons.hunt_units: summer's are the numbers of 30g, foraging 1 or 2).
const HUNTERS := ["hunter", "trapper"]
const HUNT_UNITS := 4
const HUNT_MOST := 2

## Step 30f-3: a village pays part of a contract in kind, IN_KIND_CHANCE of its offers: IN_KIND_SHARE of the pay, in
## these kinds by these shares of its worth.
const IN_KIND_CHANCE := 0.5
const IN_KIND_SHARE := 1.0 / 3.0
const IN_KIND := [["grain", 0.6], ["herbs", 0.4]]

## Step 30f-1: what a won battle leaves of what the enemy carried, by faction: [kind, units for each foe]. The units are
## that times the foes, times LOOT_SHARE (the least and the most), whole; the undead and the vermin carry nothing.
const LOOT := {
	"bandits": [["bread", 1.5], ["salt_pork", 1.0], ["bandages", 0.5], ["scrap_iron", 0.4]],
	"orcs": [["game", 2.0], ["scrap_iron", 0.6]],
	"goblins": [["scrap_iron", 1.0], ["herbs", 0.5]],
	"boars": [["game", 4.0]],
	"wolves": [],
	"undead": [],
	"spiders": [],
	"ants": [],
	"drowned": [],
	"birds": [["scrap_iron", 0.5]],  # step 41i: bent feathers
}
const LOOT_SHARE := [0.5, 1.0]


## Step 30f-1: the supplies a won battle leaves: {kind: units} for a faction and its foes' count.
static func loot(faction: String, foes: int, rng: RandomNumberGenerator) -> Dictionary:
	var out := {}
	for pair in LOOT.get(faction, []):
		var n := roundi(float(pair[1]) * foes * rng.randf_range(LOOT_SHARE[0], LOOT_SHARE[1]))
		if n > 0:
			out[str(pair[0])] = n
	return out


## "units" of a kind as entries, none fuller than a whole one (a haul of 25 fresh meat: one of 15, one of 10).
static func entries_of(id: String, units: int, day: int) -> Array:
	var out: Array = []
	var full := int(kind(id).get("units", 1))
	while units > 0:
		out.append(entry(id, day, mini(units, full)))
		units -= full
	return out


## "Fresh meat 12, scrap iron 3" (for the journal).
static func haul_text(haul: Dictionary) -> String:
	return ", ".join(haul.keys().map(func(id): return "%s %d" % [kind_name(id).to_lower(), int(haul[id])]))


## The share of the fatigue pool a hungry fighter comes to a battle with.
static func hunger_fatigue(days: int) -> float:
	return HUNGER_FATIGUE if days >= TIRED_FROM else 0.0


## The mood a night's meal gives for so many kinds eaten in the last VARIETY_DAYS days.
static func variety_mood(kinds: int) -> int:
	return int(VARIETY_MOOD.get(clampi(kinds, 1, 5), 0))


## What hunger does after so many nights in a row, for a tooltip.
static func hunger_text(days: int) -> String:
	var lines: Array = [Loc.t("Hungry for %d nights: the mood falls each night without food, and wounds do not heal.") % days]
	if days >= TIRED_FROM:
		lines.append(Loc.t("Comes to battle already tired (%d%% of the fatigue pool spent).") % roundi(HUNGER_FATIGUE * 100))
	else:
		lines.append(Loc.t("From the %dnd night: comes to battle already tired.") % TIRED_FROM)
	if days >= WASTING_FROM:
		lines.append(Loc.t("Wasting away: loses %d%% of full health each night.") % roundi(WASTING_SHARE * 100))
	else:
		lines.append(Loc.t("From the %dth night: loses health each night.") % WASTING_FROM)
	if days >= DEADLY_FROM:
		lines.append(Loc.t("Starving: at 1 health, may die in the night; if Ready to quit, deserts."))
	else:
		lines.append(Loc.t("From the %dth night: may die of hunger, or desert.") % DEADLY_FROM)
	lines.append(Loc.t("One meal ends it."))
	return "\n".join(lines)


static func kind(id: String) -> Dictionary:
	return KINDS.get(id, {})


static func is_kind(id: String) -> bool:
	return KINDS.has(id)


static func type_of(id: String) -> String:
	return str(kind(id).get("type", ""))


static func kind_name(id: String) -> String:
	return Loc.t(str(kind(id).get("name", id)))


static func type_name(type: String) -> String:
	return Loc.t(str(TYPE_NAMES.get(type, type)))


## A new entry of a kind, bought or found on "day": full, spoiling after its days.
static func entry(id: String, day: int, units := -1) -> Dictionary:
	var k := kind(id)
	var keeps := Seasons.keeps(int(k.get("keeps", 0)), day)  # step 31b: fresh food by season
	return {"kind": id, "units": int(k.get("units", 1)) if units < 0 else units, "spoils": day + keeps if keeps > 0 else -1}


## An entry read back from a save: {} if it is not a known kind or holds nothing.
static func clean(e) -> Dictionary:
	if not e is Dictionary or not is_kind(str(e.get("kind", ""))):
		return {}
	var units := clampi(int(e.get("units", 0)), 0, int(kind(str(e["kind"]))["units"]))
	if units <= 0:
		return {}
	return {"kind": str(e["kind"]), "units": units, "spoils": int(e.get("spoils", -1))}


## The units of a type in a list of entries.
static func total(entries: Array, type: String) -> int:
	var n := 0
	for e in entries:
		if type_of(str(e["kind"])) == type:
			n += int(e["units"])
	return n


## Days until an entry spoils, from "day" (-1 if it keeps).
static func days_left(e: Dictionary, day: int) -> int:
	return -1 if int(e.get("spoils", -1)) < 0 else maxi(0, int(e["spoils"]) - day)


## The ware a kind of supply or a beast is made of (step 32a).
static func ware_of(id: String) -> String:
	return str(KINDS.get(id, BEASTS.get(id, {})).get("ware", ""))


## What the market of a settlement sells (kinds, in KINDS' order): what its kind of settlement sells, of the wares it has
## (step 32a: nothing made of a ware it has none of), and no food while sacked.
static func sold_at(town: Town, day: int) -> Array:
	var out: Array = []
	var gifts := Gifts.sells(town)  # step 32d
	for id in KINDS:
		var k: Dictionary = KINDS[id]
		if not (k["sold_in"] as Array).has(town.kind) and not gifts.has(id):
			continue
		if Trade.level(town, str(k["ware"])) < int(k.get("needs", Trade.Level.SHORT)):
			continue
		if town.is_sacked(day) and k["type"] == "food":
			continue
		out.append(id)
	return out


## The price factor of a kind in a settlement (before the standing): the level of its ware (step 32a), or a sacked place's, and
## the gifts'. The seasons work through what is made (step 32e, Trade.SEASON_MADE).
static func place_factor(town: Town, id: String, day: int) -> float:
	var f := SACKED_FACTOR if town.is_sacked(day) else Trade.price_factor(town, ware_of(id))
	return f * Gifts.supply_factor(town, id)  # step 32d


## What a whole one of a kind costs in a settlement, "standing" being Game.price_factor there.
static func price(town: Town, id: String, day: int, standing: float) -> int:
	return maxi(1, roundi(float(kind(id).get("price", 0)) * place_factor(town, id, day) / maxf(0.1, standing)))


## What the market pays for an entry: half the price there, by the units left.
static func sell_price(town: Town, e: Dictionary, day: int, standing: float) -> int:
	var id := str(e["kind"])
	var share := float(e["units"]) / float(kind(id).get("units", 1))
	return maxi(1, roundi(float(kind(id).get("price", 0)) * place_factor(town, id, day) * standing * SELL_SHARE * share))


## One line about an entry: "Salt pork: 14 of 20 food, spoils in 52 days".
static func entry_text(e: Dictionary, day: int) -> String:
	var id := str(e["kind"])
	var text := Loc.t("%s: %d of %d %s") % [kind_name(id), int(e["units"]), int(kind(id)["units"]), type_name(type_of(id)).to_lower()]
	text += ", " + Loc.t("weight %s") % weight_text(weight(e))
	var left := days_left(e, day)
	if left == 0:
		text += ", " + Loc.t("spoils today")
	elif left > 0:
		text += ", " + Loc.t("spoils in %d days") % left
	return text


## A weight as shown: whole, or with a tenth when small ("2", "0.4").
static func weight_text(w: float) -> String:
	return str(roundi(w)) if w >= 10.0 or is_equal_approx(w, roundf(w)) else "%.1f" % w


## A kind's tooltip: what it is, how many units, how long it keeps, where it is sold.
static func kind_tip(id: String) -> String:
	var k := kind(id)
	var lines: Array = [Loc.t(str(k["desc"]))]
	lines.append(Loc.t("%d units of %s.") % [int(k["units"]), type_name(str(k["type"])).to_lower()])
	lines.append(Loc.t("Keeps for %d days, then spoils.") % int(k["keeps"]) if int(k["keeps"]) > 0 else Loc.t("It keeps."))
	lines.append(Loc.t("Weighs %d when full.") % int(k.get("weight", 0)))
	if k.has("gift"):
		lines.append(Loc.t("Sold only where it is made, by a people's own hands."))
	elif (k["sold_in"] as Array).is_empty():
		lines.append(Loc.t("Not sold in markets: it comes from the land and from loot."))
	return "\n".join(lines)


## Step 30g: where the painted icons go (art_source/gemini/supply_icons_prompts.md), one per kind, type ("food",
## "tools", "medicine"), "load" and beast, named by its id.
const ICON_DIR := "res://assets/ui/supply_icons/"


## The painted icon of a kind, a type, the load or a beast; null until it is painted.
static func icon_texture(id: String) -> Texture2D:
	var path := ICON_DIR + id + ".png"
	return load(path) if ResourceLoader.exists(path) else null


## A small icon for a kind or a type: its painted picture (step 30g) when there is one, else a drawn one (a sack for
## food, a hammer for tools, a cross for medicine, a pack frame for the load and the beasts, in the type's colour).
static func icon(kind_or_type: String, size := 32) -> Control:
	var painted := icon_texture(kind_or_type)
	if painted != null:
		var tr := TextureRect.new()
		tr.texture = painted
		tr.custom_minimum_size = Vector2(size, size)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	var type := kind_or_type if TYPES.has(kind_or_type) else type_of(kind_or_type)
	if kind_or_type == "load" or BEASTS.has(kind_or_type) or Gifts.KIT.has(kind_or_type):  # step 30e: the load, the mule and the cart; 32d: the kit
		type = "load"
	var c := Control.new()
	c.custom_minimum_size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): _draw_icon(c, type))
	return c


static func _draw_icon(c: Control, type: String) -> void:
	var col: Color = TYPE_COLORS.get(type, Color.WHITE)
	var dark := col.darkened(0.55)
	var s := c.size.x / 32.0
	var m := c.size / 2.0
	match type:
		"food":  # a sack, tied at the neck
			c.draw_circle(m + Vector2(0, 4) * s, 10.0 * s, col)
			c.draw_rect(Rect2(m + Vector2(-4, -11) * s, Vector2(8, 6) * s), col.darkened(0.15))
			c.draw_line(m + Vector2(-6, -5) * s, m + Vector2(6, -5) * s, dark, 2.0 * s)
			c.draw_arc(m + Vector2(0, 4) * s, 10.0 * s, 0.0, TAU, 20, dark, 1.2 * s, true)
		"tools":  # a hammer
			c.draw_line(m + Vector2(-8, 10) * s, m + Vector2(5, -3) * s, col.darkened(0.3), 3.0 * s)
			var head := PackedVector2Array([m + Vector2(0, -12) * s, m + Vector2(11, -1) * s, m + Vector2(7, 3) * s, m + Vector2(-4, -8) * s])
			c.draw_colored_polygon(head, col)
			head.append(head[0])
			c.draw_polyline(head, dark, 1.2 * s, true)
		"load":  # a pack frame with a bundle
			c.draw_rect(Rect2(m + Vector2(-9, -10) * s, Vector2(18, 20) * s), Color(0.7, 0.55, 0.35))
			c.draw_rect(Rect2(m + Vector2(-9, -10) * s, Vector2(18, 20) * s), dark, false, 1.2 * s)
			c.draw_line(m + Vector2(-9, -2) * s, m + Vector2(9, -2) * s, dark, 1.5 * s)
			c.draw_line(m + Vector2(-6, -13) * s, m + Vector2(-6, 12) * s, Color(0.45, 0.32, 0.2), 2.0 * s)
			c.draw_line(m + Vector2(6, -13) * s, m + Vector2(6, 12) * s, Color(0.45, 0.32, 0.2), 2.0 * s)
		_:  # a cross on a pale square
			c.draw_rect(Rect2(m - Vector2(11, 11) * s, Vector2(22, 22) * s), Color(0.92, 0.88, 0.8))
			c.draw_rect(Rect2(m - Vector2(3, 8) * s, Vector2(6, 16) * s), col.darkened(0.2))
			c.draw_rect(Rect2(m - Vector2(8, 3) * s, Vector2(16, 6) * s), col.darkened(0.2))
			c.draw_rect(Rect2(m - Vector2(11, 11) * s, Vector2(22, 22) * s), dark, false, 1.2 * s)


## Every text of the supplies, for the translation test.
static func all_texts() -> Array:
	var out: Array = TYPE_NAMES.values()
	for id in KINDS:
		out.append(str(KINDS[id]["name"]))
		out.append(str(KINDS[id]["desc"]))
	for id in BEASTS:
		out.append(str(BEASTS[id]["name"]))
		out.append(str(BEASTS[id]["desc"]))
	return out
