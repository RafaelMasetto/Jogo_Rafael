class_name Goods
extends RefCounted
## Step 32f (docs/trade.md): **trade goods**, made in some regions and wanted in others, for a company with room on its cart; and
## **valuables**, what the beaten leave: pelts, stolen silver, grave goods. Both are carried as Game.goods ({id: how many}), weigh
## with the supplies, and are good for nothing but selling.

## Trade goods. "worth" a load; "weight" of a load; "made" and "wanted", regions (WorldNames.REGION_KEYS); "color" of the drawn icon.
const GOODS := {
	"salt": {"name": "Salt", "worth": 40, "weight": 12, "made": ["desert", "west"], "wanted": ["north", "east", "heartlands"], "color": "d8d4c4",
		"desc": "Grey blocks sawn out of a dry sea or boiled out of a wet one. No salt, no winter."},
	"wine": {"name": "Wine", "worth": 60, "weight": 12, "made": ["south"], "wanted": ["heartlands", "north", "west"], "color": "7a2438",
		"desc": "Black southern wine in pitched jars, thick enough to stain a table for good."},
	"mead": {"name": "Mead", "worth": 50, "weight": 12, "made": ["north", "west"], "wanted": ["desert", "south"], "color": "d09a34",
		"desc": "Small kegs of heather mead. It tastes of a summer somebody else had."},
	"amber": {"name": "Amber", "worth": 110, "weight": 2, "made": ["north", "east"], "wanted": ["south", "desert"], "color": "e08a20",
		"desc": "Raw lumps from cold beaches, a gnat or a leaf still caught in some of them."},
	"furs": {"name": "Furs", "worth": 80, "weight": 8, "made": ["north", "east"], "wanted": ["heartlands", "west"], "color": "8a5a34",
		"desc": "Sable, marten and winter fox, baled skin side out."},
	"spices": {"name": "Spices", "worth": 120, "weight": 3, "made": ["desert"], "wanted": ["heartlands", "north", "west"], "color": "b8431e",
		"desc": "Pepper, saffron and a brown bark nobody can name, in sealed clay jars."},
	"incense": {"name": "Incense", "worth": 100, "weight": 3, "made": ["desert"], "wanted": ["west", "heartlands", "south"], "color": "c9b26a",
		"desc": "Pale tears of resin. Every temple burns it, and none of them grows it."},
	"silverwork": {"name": "Silverwork", "worth": 130, "weight": 4, "made": ["heartlands", "north"], "wanted": ["south", "east"], "color": "c4ccd4",
		"desc": "Cups, buckles and a salt-cellar like a small ship, wrapped in rags so they do not ring."},
	"dyed_cloth": {"name": "Dyed cloth", "worth": 70, "weight": 6, "made": ["south", "desert"], "wanted": ["north", "west", "east"], "color": "9a2f5c",
		"desc": "Bolts of crimson and indigo that have never been rained on."},
	"glass": {"name": "Glass", "worth": 75, "weight": 6, "made": ["desert", "south"], "wanted": ["north", "heartlands"], "color": "6fb0a0",
		"desc": "Green and blue beakers packed in straw, and a prayer packed with them."},
	"walrus_ivory": {"name": "Walrus ivory", "worth": 115, "weight": 5, "made": ["north"], "wanted": ["south", "desert", "west"], "color": "e6dcc0",
		"desc": "Yellow tusks as long as an arm, for chessmen, saints and knife handles."},
	"beeswax": {"name": "Beeswax", "worth": 55, "weight": 7, "made": ["east", "heartlands"], "wanted": ["west", "south"], "color": "d8b04a",
		"desc": "Round cakes stamped with a bee-master's mark. A rich man's night is lit with it."},
	"tin": {"name": "Tin", "worth": 45, "weight": 14, "made": ["west"], "wanted": ["heartlands", "south", "desert"], "color": "a8b0b4",
		"desc": "Knucklebone-shaped ingots. Alone it is good for spoons; with copper it was once good for empires."},
	"fine_linen": {"name": "Fine linen", "worth": 65, "weight": 6, "made": ["heartlands", "west"], "wanted": ["desert", "east"], "color": "d9d6cc",
		"desc": "White linen so close-woven that water stands on it."},
}
## Raw loads off a robbed cart (Trade, a band's booty): no market sells them; they are worth what the settlement's level of their
## ware makes them.
const RAW := {
	"hide_bundle": {"name": "Bundle of hides", "worth": 35, "weight": 10, "ware": "hides", "color": "8e643c",
		"desc": "Raw hides off a robbed cart, tied with their own tails."},
	"seasoned_timber": {"name": "Seasoned timber", "worth": 30, "weight": 16, "ware": "timber", "color": "9a6a3c",
		"desc": "Ash and oak, split and dried for two years, and robbed in an afternoon."},
}
const RAW_OF := {"hides": "hide_bundle", "timber": "seasoned_timber"}
## Valuables, by the faction that leaves them: "tier", the least strength of a band that carries one. "wanted": a ware whose makers
## pay WANTED_MORE for it; "house": the standing with the house of the settlement where it is sold; "offends": the peoples in whose
## settlements selling it costs OFFENCE standing (robbed graves).
const VALUABLES := {
	# bandits
	"tin_rings": {"faction": "bandits", "tier": 0, "name": "Purse of rings", "worth": 12, "weight": 0.2,
		"desc": "Tin, brass, one of thin gold. Each was somebody's."},
	"silver_spoons": {"faction": "bandits", "tier": 1, "name": "Silver spoons", "worth": 32, "weight": 0.5,
		"desc": "Six of a set of twelve, with a crest nobody has bothered to file off."},
	"wedding_chain": {"faction": "bandits", "tier": 3, "name": "Wedding chain", "worth": 85, "weight": 0.3,
		"desc": "A heavy chain of silver links, two names scratched inside the clasp."},
	"bishops_ring": {"faction": "bandits", "tier": 5, "name": "Bishop's ring", "worth": 220, "weight": 0.1,
		"desc": "A garnet as big as a hazelnut. The finger is no longer attached."},
	# orcs
	"hacked_silver": {"faction": "orcs", "tier": 0, "name": "Hacked silver", "worth": 14, "weight": 0.5,
		"desc": "Plates and cups chopped into even lumps: orcs share fairly, among themselves."},
	"tusk_trophy": {"faction": "orcs", "tier": 1, "name": "String of tusks", "worth": 35, "weight": 1.0,
		"desc": "Boar tusks, wolf fangs, and some teeth that were neither, on a sinew cord."},
	"lords_banner": {"faction": "orcs", "tier": 3, "name": "Lord's stolen banner", "worth": 90, "weight": 3.0, "house": 5,
		"desc": "Silk and gold thread, used for a year as a saddle blanket. Its kind of people pay well to have such a thing back."},
	"chiefs_torque": {"faction": "orcs", "tier": 5, "name": "Chief's torque", "worth": 240, "weight": 2.0,
		"desc": "A neck-ring of twisted gold as thick as a thumb, beaten out of four crowns."},
	# goblins
	"shiny_rubbish": {"faction": "goblins", "tier": 0, "name": "Sack of shiny rubbish", "worth": 9, "weight": 2.0,
		"desc": "Buttons, a doorknob, fish scales, glass, and one small coin of real silver."},
	"church_candlesticks": {"faction": "goblins", "tier": 1, "name": "Church candlesticks", "worth": 34, "weight": 3.0,
		"desc": "A pair in gilded brass, one of them bitten."},
	"true_gem": {"faction": "goblins", "tier": 3, "name": "The one true gem", "worth": 88, "weight": 0.1,
		"desc": "It was at the bottom of the sack, under the doorknobs. They never knew."},
	"childs_crown": {"faction": "goblins", "tier": 5, "name": "A child-king's crown", "worth": 230, "weight": 1.0,
		"desc": "Small, plain and very old. Every goblin in the band had tried it on."},
	# undead
	"old_coins": {"faction": "undead", "tier": 0, "name": "Coins of the dead", "worth": 13, "weight": 0.4, "offends": ["dwarf", "elf"],
		"desc": "Green copper and black silver, laid on eyes that have opened since."},
	"arm_ring": {"faction": "undead", "tier": 1, "name": "Barrow arm-ring", "worth": 38, "weight": 0.5, "offends": ["dwarf", "elf"],
		"desc": "A coil of bronze with a beast's head at each end, still cold after a day by the fire."},
	"kings_comb": {"faction": "undead", "tier": 3, "name": "King's comb", "worth": 95, "weight": 0.2, "offends": ["dwarf", "elf"],
		"desc": "Walrus ivory and garnets. A few long white hairs will not come out of it."},
	"burial_mask": {"faction": "undead", "tier": 5, "name": "Burial mask", "worth": 260, "weight": 2.0, "offends": ["dwarf", "elf"],
		"desc": "A face of thin beaten gold, eyes shut. By candlelight they are not always shut."},
	# wolves
	"wolf_pelts": {"faction": "wolves", "tier": 0, "name": "Wolf pelts", "worth": 12, "weight": 3.0, "wanted": "hides",
		"desc": "Grey, thin and full of old scars. Somebody will line a hood with them."},
	"black_pelt": {"faction": "wolves", "tier": 1, "name": "Black wolf pelt", "worth": 32, "weight": 3.0, "wanted": "hides",
		"desc": "A whole black pelt without a hole in it, which says something for the spear."},
	"warg_teeth": {"faction": "wolves", "tier": 3, "name": "Warg's teeth", "worth": 75, "weight": 1.0,
		"desc": "Four fangs as long as fingers. Hunters buy them, and say they killed the rest of it."},
	"dire_hide": {"faction": "wolves", "tier": 5, "name": "Dire wolf hide", "worth": 200, "weight": 12.0, "wanted": "hides",
		"desc": "It covers a table for eight, claws and all. Lords fight over such a floor."},
	# boars
	"bristle_hide": {"faction": "boars", "tier": 0, "name": "Bristle hides", "worth": 11, "weight": 4.0, "wanted": "hides",
		"desc": "Hides for soles and bristles for brushes. The smell is free."},
	"boar_tusks": {"faction": "boars", "tier": 1, "name": "Boar tusks", "worth": 30, "weight": 1.0,
		"desc": "A yellow pair, one chipped on somebody's shield."},
	"great_tusks": {"faction": "boars", "tier": 3, "name": "Great boar's tusks", "worth": 78, "weight": 2.0,
		"desc": "Curved like sickles and as long. A hunting horn is made of less."},
	"iron_ridge": {"faction": "boars", "tier": 5, "name": "Razorback's ridge", "worth": 205, "weight": 6.0,
		"desc": "A strip of spine with bristles like nails. Nobody agrees what it is for; everybody wants one."},
	# spiders
	"silk_skein": {"faction": "spiders", "tier": 0, "name": "Skein of spider silk", "worth": 14, "weight": 0.3, "wanted": "cloth",
		"desc": "Wound round a stick, sticky for a day, then stronger than wire."},
	"venom_gland": {"faction": "spiders", "tier": 1, "name": "Venom glands", "worth": 34, "weight": 0.3, "wanted": "herbs",
		"desc": "Three soft yellow sacs in a jar of salt. A drop numbs a tooth; two numb the tooth's owner."},
	"silk_bolt": {"faction": "spiders", "tier": 3, "name": "Cocoon silk", "worth": 85, "weight": 1.0, "wanted": "cloth",
		"desc": "Reeled off something that was still wrapped in it. Washed twice."},
	"spinneret": {"faction": "spiders", "tier": 5, "name": "Broodmother's spinneret", "worth": 215, "weight": 1.5, "wanted": "cloth",
		"desc": "A black horn thimble with a thousand holes. Weavers whisper about owning one."},
	# ants
	"gold_dust": {"faction": "ants", "tier": 0, "name": "Gold dust", "worth": 16, "weight": 0.3,
		"desc": "Sifted out of the spoil of the nest, with a few legs."},
	"nest_wax": {"faction": "ants", "tier": 1, "name": "Nest wax", "worth": 36, "weight": 2.0,
		"desc": "Amber-coloured, smelling of lemons and iron. It burns for a week."},
	"queens_scent": {"faction": "ants", "tier": 3, "name": "Queen's scent gland", "worth": 92, "weight": 0.3, "wanted": "herbs",
		"desc": "One breath of it and every ant for a league would die for you. It fades on the skin of the rich."},
	"heart_nugget": {"faction": "ants", "tier": 5, "name": "Heart-nugget", "worth": 250, "weight": 3.0,
		"desc": "The lump of raw gold the queen lay curled round, licked smooth as an egg."},
	# the mill-pond (step 41j)
	"wet_purse": {"faction": "drowned", "tier": 0, "name": "Wet purse", "worth": 12, "weight": 0.5,
		"desc": "The coins are green and there is a small fish in it. The fish is not for sale."},
	"drowned_bell": {"faction": "drowned", "tier": 1, "name": "Drowned bell", "worth": 37, "weight": 3.0,
		"desc": "Off a goat, a sledge or a chapel boat. Shake it, and it takes a moment to remember how."},
	"soul_cup": {"faction": "drowned", "tier": 3, "name": "Upturned cup", "worth": 90, "weight": 0.5,
		"desc": "A plain clay cup, stopped with wax and kept upside down. Those who know what he keeps under them pay to turn one over."},
	# the Chudo-Yudo (step 46d, Kalinov.LEAVES): every one of them leaves these, whatever its strength; one day they will be made into things
	"chudo_tooth": {"faction": "chudo", "tier": 5, "name": "Tooth as long as a hand", "worth": 90, "weight": 1.0,
		"desc": "Yellow at the root and clear as glass at the tip. It is still sharp, and nobody has found out how to make it stop."},
	"chudo_hide": {"faction": "chudo", "tier": 5, "name": "Hide of the Chudo-Yudo", "worth": 320, "weight": 14.0, "wanted": "hides",
		"desc": "A rolled strip of green scales, each as big as a palm. Water runs off it, and so do sparks."},
	"fire_gland": {"faction": "chudo", "tier": 5, "name": "Fire gland", "worth": 260, "weight": 2.0,
		"desc": "It lies in a jar of sand and is warm. Do not take it out of the sand."},
	"masters_pipe": {"faction": "drowned", "tier": 5, "name": "Pond master's pipe", "worth": 225, "weight": 1.0,
		"desc": "Black oak and silver, as long as an arm. It draws best in the rain."},
	# the bronze birds (step 41i)
	"bronze_quills": {"faction": "birds", "tier": 0, "name": "Bundle of bronze quills", "worth": 13, "weight": 1.0,
		"desc": "They write very well, if one does not mind the holes in the table."},
	"bronze_beak_tip": {"faction": "birds", "tier": 1, "name": "Bronze beak", "worth": 35, "weight": 1.5,
		"desc": "It still snaps shut if one is careless with the hinge."},
	"singing_plume": {"faction": "birds", "tier": 3, "name": "Singing plume", "worth": 88, "weight": 0.5,
		"desc": "A tail feather as long as an arm. Flick it, and it hums the same low note until somebody asks you to stop."},
	"bronze_egg": {"faction": "birds", "tier": 5, "name": "Bronze egg", "worth": 235, "weight": 4.0,
		"desc": "Warm, whatever the weather. Something inside it is waiting, and has been for a long time."},
}

## Prices: what a settlement asks for a load made here, for one nobody here cares about, for one it wants; the drift of each good's
## price from one ten days to the next; what it pays of its own price (and never more than SELL_CAP of what it asks). Each load
## sold there lately takes GLUT off, down to GLUT_LEAST; the market forgets half a load a day.
const MADE := 0.7
const WANTED := 1.35
const DRIFT := 0.08
const DRIFT_DAYS := 10
const SELL_SHARE := 0.8
const SELL_CAP := 0.95
const GLUT := 0.08
const GLUT_LEAST := 0.5
const GLUT_FORGETS := 0.5
## How many kinds of its region's goods a settlement sells, and how many loads of each (villages few, castles none), anew
## every STOCK_DAYS. Castles want fine things whatever their region.
const KINDS_SOLD := {"village": 1, "town": 2, "city": 4, "castle": 0}
const LOADS := {"village": Vector2i(1, 2), "town": Vector2i(2, 4), "city": Vector2i(3, 6), "castle": Vector2i(0, 0)}
const STOCK_DAYS := 6
const CASTLE_WANTS := ["wine", "amber", "spices", "silverwork", "walrus_ivory", "furs"]

## Valuables: more for one from those who work with it; the standing lost selling grave goods.
const WANTED_MORE := 1.5
const OFFENCE := -3
## Steps 42c and 42d: the shops that buy valuables on terms of their own: what (ids, or what these factions leave), and for how many times its worth.
const SHOP_BUYS := {
	"alchemist": {"ids": ["venom_gland", "nest_wax", "queens_scent"], "pays": 2.0},
	"trophy_house": {"factions": ["wolves", "boars", "spiders", "ants", "birds"], "pays": 1.5},
	"goldsmith": {"factions": ["bandits", "orcs", "goblins", "undead"], "pays": 1.5},
}
## Step 42d, the merchants' hall: how many kinds of trade goods it has, from every region, by the settlement's wealth; how many loads of each; what it pays of its
## own price; how far and how many the settlements whose prices it knows are.
const HALL_KINDS := [5, 6, 7, 8]
const HALL_LOADS := Vector2i(2, 5)
const HALL_SHARE := 0.9
const HALL_KNOWS := 5
## The share of a band's gold that comes as valuables instead (a pack of beasts has no purse: more than half); what they are worth
## against the gold they take the place of; how many pieces at most; how often a band of robbers has a load of trade goods too.
const SHARE_PEOPLE := 0.28
const SHARE_BEASTS := 0.6
const FOR_THE_GOLD := 0.9
const MOST_PIECES := 5
const ROBBED_CHANCE := 0.15

const ICON_DIR := "res://assets/ui/goods_icons/"


static func info(id: String) -> Dictionary:
	return GOODS.get(id, RAW.get(id, VALUABLES.get(id, {})))


static func is_known(id: String) -> bool:
	return not info(id).is_empty()


static func is_valuable(id: String) -> bool:
	return VALUABLES.has(id)


static func good_name(id: String) -> String:
	return Loc.t(str(info(id).get("name", id)))


static func weight(goods: Dictionary) -> float:
	var w := 0.0
	for id in goods:
		w += float(info(str(id)).get("weight", 0.0)) * int(goods[id])
	return w


## "Salt 2, wolf pelts" (a haul, for the journal and the end of a battle).
static func haul_text(goods: Dictionary) -> String:
	return ", ".join(goods.keys().map(func(id): return good_name(str(id)).to_lower() + (" %d" % int(goods[id]) if int(goods[id]) > 1 else "")))


# ------------------------------------------------------------------ trade goods in the markets

## Whether a good is "made" near a settlement, "wanted" there, or neither ("").
static func here(t: Town, id: String) -> String:
	var g: Dictionary = GOODS.get(id, {})
	var region := WorldNames.region_key(t.region)
	if g.is_empty():
		return ""
	if (g["made"] as Array).has(region) or (id == "furs" and t.attachments.any(func(a): return a["id"] == "eyrie_furriers")):
		return "made"
	if t.kind == "castle" and CASTLE_WANTS.has(id):
		return "wanted"
	# Three settlements in four of a region that wants it do.
	if (g["wanted"] as Array).has(region) and absi(hash([t.cell.x, t.cell.y, id])) % 4 != 0:
		return "wanted"
	return ""


## A settlement's price for a load against its worth, before the standing.
static func factor(t: Town, id: String, day: int) -> float:
	if RAW.has(id):
		return Trade.price_factor(t, str(RAW[id]["ware"]))
	var f := 1.0
	match here(t, id):
		"made":
			f = MADE
		"wanted":
			f = WANTED
	var drift := (absi(hash([t.cell.x, t.cell.y, id, day / DRIFT_DAYS])) % 201 - 100) / 100.0 * DRIFT
	return f * (1.0 + drift)


## The loads of a good sold here lately that the market has not forgotten yet.
static func glut(t: Town, id: String, day: int) -> float:
	var g = t.glut.get(id)
	return maxf(0.0, float(g[0]) - GLUT_FORGETS * (day - int(g[1]))) if g is Array else 0.0


static func buy_price(t: Town, id: String, day: int, standing: float) -> int:
	return maxi(1, roundi(int(info(id)["worth"]) * factor(t, id, day) / maxf(0.1, standing)))


static func sell_price(t: Town, id: String, day: int, standing: float, shop := "") -> int:
	var worth := int(info(id).get("worth", 0))
	if SHOP_BUYS.has(shop):  # steps 42c, 42d
		return maxi(1, roundi(worth * float(SHOP_BUYS[shop]["pays"])))
	if is_valuable(id):
		return maxi(1, roundi(worth * (WANTED_MORE if asked_for(t, id) else 1.0)))
	var full := worth * factor(t, id, day)
	var pays := minf(full * (HALL_SHARE if shop == "merchants_hall" else SELL_SHARE) * standing, full / maxf(0.1, standing) * SELL_CAP)
	return maxi(1, floori(pays * maxf(GLUT_LEAST, 1.0 - GLUT * glut(t, id, day))))


## Whether a shop deals in it: the merchants' hall in every trade good, the others in their own valuables (SHOP_BUYS); a market ("") in everything.
static func shop_buys(shop: String, id: String) -> bool:
	if shop == "merchants_hall":
		return GOODS.has(id) or RAW.has(id)
	if not SHOP_BUYS.has(shop):
		return shop == ""
	return (SHOP_BUYS[shop].get("ids", []) as Array).has(id) or (SHOP_BUYS[shop].get("factions", []) as Array).has(str(VALUABLES.get(id, {}).get("faction", "")))


## What the merchants' hall has for sale these days: what is made hereabouts, then goods of every region; no dice of the campaign's.
static func restock_hall(t: Town, day: int) -> void:
	if day - t.hall_day < STOCK_DAYS:
		return
	t.hall_day = day
	t.hall = {}
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([t.cell.x, t.cell.y, day / STOCK_DAYS, "hall"])
	var kinds: Array = GOODS.keys()
	for id in GOODS:  # what is made hereabouts, and cheap, always (else the plain market would be the better place to buy)
		if here(t, id) == "made" and t.hall.size() < HALL_KINDS[0]:
			t.hall[id] = dice.randi_range(HALL_LOADS.x, HALL_LOADS.y)
			kinds.erase(id)
	while t.hall.size() < int(HALL_KINDS[clampi(t.wealth, 0, HALL_KINDS.size() - 1)]):
		t.hall[kinds.pop_at(dice.randi() % kinds.size())] = dice.randi_range(HALL_LOADS.x, HALL_LOADS.y)


## The settlements whose prices the hall of "t" knows: those its carts can go to, the nearest first.
static func hall_knows(w: WorldState, t: Town) -> Array:
	var near: Array = w.towns.filter(func(o): return o != t and Trade.cart_days(w, t, o) <= Trade.CART_REACH)
	near.sort_custom(func(a, b): return [Trade.cart_days(w, t, a), a.id] < [Trade.cart_days(w, t, b), b.id])
	return near.slice(0, HALL_KNOWS)


## What sells better in "to" than it costs or sells for in the hall of "t": [[id, its price there, its price here], ...], the best first; of what the hall
## has and the company carries.
static func hall_tips(t: Town, to: Town, day: int) -> Array:
	var out: Array = []
	for id in GOODS:
		if not t.hall.has(id) and int(Game.goods.get(id, 0)) <= 0:
			continue
		var here_now := buy_price(t, id, day, Game.price_factor(t))
		var there := sell_price(to, id, day, Game.price_factor(to))
		if there > here_now:
			out.append([id, there, here_now])
	out.sort_custom(func(a, b): return [b[1] - b[2], a[0]] < [a[1] - a[2], b[0]])
	return out


## Whether somebody here works with a valuable (its "wanted" ware is made here).
static func asked_for(t: Town, id: String) -> bool:
	var ware := str(VALUABLES.get(id, {}).get("wanted", ""))
	return ware != "" and Trade.makes(t, ware)


## A load sold here: the next pays a little less for a while.
static func note_sale(t: Town, id: String, day: int) -> void:
	if not is_valuable(id):
		t.glut[id] = [glut(t, id, day) + 1.0, day]


## What a settlement has for sale these days, {id: loads}: some of what its region makes, a city one thing from elsewhere too;
## always the same for a settlement and a day, with no dice of the campaign's.
static func restock(t: Town, day: int) -> void:
	if day - t.goods_day < STOCK_DAYS:
		return
	t.goods_day = day
	t.goods = {}
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([t.cell.x, t.cell.y, day / STOCK_DAYS, "goods"])
	var made: Array = GOODS.keys().filter(func(id): return here(t, id) == "made")
	var kinds := int(KINDS_SOLD.get(t.kind, 0))
	var loads: Vector2i = LOADS.get(t.kind, Vector2i.ZERO)
	while t.goods.size() < kinds and not made.is_empty():
		var id: String = made.pop_at(dice.randi() % made.size())
		t.goods[id] = dice.randi_range(loads.x, loads.y)
	if t.kind == "city":
		var others: Array = GOODS.keys().filter(func(id): return here(t, id) == "")
		if not others.is_empty():
			t.goods[others[dice.randi() % others.size()]] = 1


# ------------------------------------------------------------------ what the beaten leave

## A battle's valuables, in place of part of its gold: {"gold": what is left of it, "goods": {id: how many}}. The stronger the band, the
## finer the thing, not more of them. Its own dice, so the campaign's do not move.
static func loot(faction: String, tier: int, gold: int, seed_value: int) -> Dictionary:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([seed_value, "valuables"])
	var out := {"gold": gold, "goods": {}}
	var share := SHARE_BEASTS if ContractTypes.BEASTS.has(faction) else SHARE_PEOPLE
	var left := gold * share * dice.randf_range(0.5, 1.5)
	var worth := 0
	var pool: Array = VALUABLES.keys().filter(func(id): return VALUABLES[id]["faction"] == faction and int(VALUABLES[id]["tier"]) <= tier)
	pool.sort_custom(func(a, b): return int(VALUABLES[a]["worth"]) > int(VALUABLES[b]["worth"]))
	for i in MOST_PIECES:
		var fits := pool.filter(func(id): return int(VALUABLES[id]["worth"]) <= left * 1.25)
		if fits.is_empty():
			break
		var id: String = fits[0] if dice.randf() < 0.65 else fits[dice.randi() % fits.size()]
		out["goods"][id] = int(out["goods"].get(id, 0)) + 1
		left -= int(VALUABLES[id]["worth"])
		worth += int(VALUABLES[id]["worth"])
	out["gold"] = maxi(0, gold - roundi(worth * FOR_THE_GOLD))
	if Trade.ROBBERS.has(faction) and tier >= 1 and dice.randf() < ROBBED_CHANCE:
		var id: String = GOODS.keys()[dice.randi() % GOODS.size()]
		out["goods"][id] = 1
	return out


# ------------------------------------------------------------------ texts

static func regions_text(keys: Array) -> String:
	return ", ".join(keys.map(func(k): return WorldState.region_name(WorldNames.REGION_KEYS.find(k))))


static func tip(id: String) -> String:
	var g := info(id)
	var lines: Array = [Loc.t(str(g["desc"]))]
	if GOODS.has(id):
		lines.append(Loc.t("Trade goods. Made in: %s. Wanted in: %s.") % [regions_text(g["made"]), regions_text(g["wanted"])])
		lines.append(Loc.t("A load is worth %d gold and weighs %s.") % [int(g["worth"]), Supplies.weight_text(float(g["weight"]))])
	elif RAW.has(id):
		lines.append(Loc.t("Off a robbed cart: wherever %s is short pays well for it.") % Trade.ware_name(str(g["ware"])).to_lower())
		lines.append(Loc.t("A load is worth %d gold and weighs %s.") % [int(g["worth"]), Supplies.weight_text(float(g["weight"]))])
	else:
		lines.append(Loc.t("A valuable: worth %d gold in any market, whatever your standing. It weighs %s.") % [int(g["worth"]), Supplies.weight_text(float(g["weight"]))])
		if g.has("wanted"):
			lines.append(Loc.t("Settlements that make %s pay half as much again.") % Trade.ware_name(str(g["wanted"])).to_lower())
		if g.has("house"):
			lines.append(Loc.t("Sold in a noble house's settlement, it raises your standing with the house by %d.") % int(g["house"]))
		if g.has("offends"):
			lines.append(Loc.t("Dwarves and elves know where such things come from: selling it among them costs %d standing.") % -OFFENCE)
	return "\n".join(lines)


## Where a price comes from, for its button.
static func price_tip(t: Town, id: String, buying: bool, day: int, standing: float, shop := "") -> String:
	if SHOP_BUYS.has(shop):
		return Loc.t("An alchemist has a use for it: twice its worth.") if shop == "alchemist" else Loc.t("It is their trade: half as much again as its worth, whatever your standing.")  # steps 42c, 42d
	if is_valuable(id):
		return Loc.t("Somebody here works with it: half as much again.") if asked_for(t, id) else Loc.t("The same in any market.")
	var lines: Array = [Loc.t("Worth %d gold a load; here times %.2f; your standing: %.2f.") % [int(info(id)["worth"]), factor(t, id, day), standing]]
	match here(t, id):
		"made":
			lines.append(Loc.t("Made hereabouts: cheap."))
		"wanted":
			lines.append(Loc.t("Wanted here: it fetches a third more."))
	if not buying:
		lines.append(Loc.t("The market pays four fifths of its own price.") if shop != "merchants_hall" else Loc.t("The hall pays nine tenths of its own price."))
		if glut(t, id, day) >= 0.5:
			lines.append(Loc.t("You have sold it here lately: each load more pays less, for some days."))
	return "\n".join(lines)


static func icon_texture(id: String) -> Texture2D:
	var path := ICON_DIR + id + ".png"
	return load(path) if ResourceLoader.exists(path) else null


## A good's icon: its painted picture, or (until it is painted) a drawn one: a corded bale in its colour, or a cut stone for a
## valuable.
static func icon(id: String, size := 32) -> Control:
	var painted := icon_texture(id)
	if painted != null:
		var tr := TextureRect.new()
		tr.texture = painted
		tr.custom_minimum_size = Vector2(size, size)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	var c := Control.new()
	c.custom_minimum_size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): _draw_icon(c, id))
	return c


const FACTION_COLORS := {"bandits": "b8b8c0", "orcs": "c8a040", "goblins": "5fa86a", "undead": "7f9a86", "wolves": "7a7672", "boars": "a08050",
	"spiders": "d8d4e0", "ants": "e0b030", "birds": "c08038", "drowned": "5f8f8a"}


static func _draw_icon(c: Control, id: String) -> void:
	var g := info(id)
	var s := c.size.x / 32.0
	var m := c.size / 2.0
	var col := Color(str(g.get("color", FACTION_COLORS.get(g.get("faction", ""), "b0a080"))))
	var dark := col.darkened(0.6)
	if is_valuable(id):
		var pts := PackedVector2Array([m + Vector2(-9, -3) * s, m + Vector2(-5, -9) * s, m + Vector2(5, -9) * s, m + Vector2(9, -3) * s, m + Vector2(0, 10) * s])
		c.draw_colored_polygon(pts, col)
		c.draw_line(m + Vector2(-9, -3) * s, m + Vector2(9, -3) * s, dark, 1.2 * s)
		c.draw_line(m + Vector2(-3, -3) * s, m + Vector2(0, 10) * s, dark, 1.0 * s)
		c.draw_line(m + Vector2(3, -3) * s, m + Vector2(0, 10) * s, dark, 1.0 * s)
		pts.append(pts[0])
		c.draw_polyline(pts, dark, 1.4 * s, true)
		return
	var bale := Rect2(m + Vector2(-11, -8) * s, Vector2(22, 17) * s)
	c.draw_rect(bale, col)
	c.draw_rect(bale, dark, false, 1.4 * s)
	for x in [-5.0, 5.0]:
		c.draw_line(m + Vector2(x, -8) * s, m + Vector2(x, 9) * s, dark, 1.8 * s)
	c.draw_line(m + Vector2(-11, 0) * s, m + Vector2(11, 0) * s, dark, 1.8 * s)


## The company's goods read back from a save, or a settlement's: known ones, at least one of each.
static func clean(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for id in d:
			if is_known(str(id)) and int(d[id]) > 0:
				out[str(id)] = int(d[id])
	return out


## Every text of the tables, for the translation test.
static func all_texts() -> Array:
	var out: Array = []
	for table in [GOODS, RAW, VALUABLES]:
		for id in table:
			out.append(str(table[id]["name"]))
			out.append(str(table[id]["desc"]))
	return out
