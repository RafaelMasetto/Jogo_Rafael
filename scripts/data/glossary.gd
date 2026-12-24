class_name Glossary
extends RefCounted
## Step 21a: one text per term, so a term reads the same in every tooltip: what it is and what changes it. The
## screens add the numbers and where they come from (steps 21b to 21d). Each term: its name (as the sheets show it)
## and the lines of its tip, each a text of its own in the translation (some are older tooltips, kept word for word).
## Terms inside rich text (the battle log, an event's result) become hoverable through linked().

const TERMS := {
	"max_hp": {"name": "Health", "lines": ["Health: how much harm a fighter can take before falling. Blows that get past the armor take it; it comes back a little each day, faster in camp or at an inn. Levels and some traits raise the most; broken ribs lower it."]},
	"melee_skill": {"name": "Attack", "lines": ["Attack: the chance to hit in melee, less the target's Defense. Rises on level ups; the weapon, skills, traits, injuries, morale and the ground change it."]},
	"ranged_skill": {"name": "Aim", "lines": ["Aim: the chance to hit with a bow, a crossbow or a thrown weapon, less the target's Ranged Def. Rises on level ups; the distance, cover, skills, traits and injuries change it."]},
	"melee_defense": {"name": "Defense", "lines": ["Defense: taken off the chance of a melee blow to hit them. A shield, skills and traits raise it; some injuries lower it."]},
	"ranged_defense": {"name": "Ranged Def.", "lines": ["Ranged Def.: taken off the chance of a shot to hit them. A shield raises it most, more behind a Shield Wall; skills and traits too."]},
	"initiative": {"name": "Initiative", "lines": ["Initiative: who acts first in a round, the highest first. Heavy gear and fatigue lower it in battle; levels, skills and traits raise it, a wounded leg lowers it."]},
	"resolve": {"name": "Resolve", "lines": ["Resolve: nerve. It is tested when a friend falls nearby, after a heavy hit or a new injury, and against worse odds; a failed test shakes them or sends them fleeing. Levels, traits, skills and friends beside them help."]},
	"endurance": {"name": "Endurance", "lines": ["Endurance: the effort they can give in a battle before tiring. Less the fatigue of their gear, it sets the most fatigue they can build up. Rises on level ups; some injuries and scars lower it."]},
	"fatigue": {"name": "Fatigue", "lines": ["Fatigue: the effort spent this battle. Steps and actions add to it and a little comes back each turn, more with Catch breath; at the most they are exhausted. It is gone by the next battle."]},
	"ap": {"name": "Action points", "lines": ["Action points: what a fighter can do in one turn. Each step and each action costs some, and every turn starts with them all again."]},
	"range": {"name": "Range", "lines": ["Range: how many tiles away the weapon reaches: 1 for most melee weapons, 2 for two-handed spears and polearms, more for bows and crossbows."]},
	"sight": {"name": "Sight", "lines": ["Sight: how many tiles away a fighter sees in battle, counted as moves are, along a line trees and rocks do not block (the line a shot takes; the Forest-born see through trees, the flying over them). The tiles next to them are always seen. 7 for everyone; a closed helmet takes 2 away (1 with a Masterwork or Named visor), the keen-eyed traits add 1, Shortsighted takes 2, a cliff lookout sees 2 farther, Eagle eye 1.", "The company sees what any of its fighters sees; the rest of the field is dimmed and the enemies there hidden. A shot needs the shooter's own sight of the target: a bow shoots no farther than its archer sees. An enemy who strikes is seen until the end of their next turn.", "Spotted!: a move stops on the tile where a new enemy comes into sight; the steps not taken keep their action points. The enemy's moves stop the same way.", "The enemy sees by the same rule and goes where it last saw the company. Wolves and boars smell the company within 3 tiles, through trees and in the dark; spiders feel the steps of anyone who moved within 4. A lair's garrison holds its ground until it sees someone, a blow is struck, or 3 rounds pass.", "At night (21:00 to 5:00) everyone sees 3 tiles less, at dawn (5:00 to 7:00) and dusk (18:00 to 21:00) 1 less, and the board is darker; the undead see in the dark. A battle is fought at the world's hour."]},
	"morale": {"name": "Morale", "lines": ["Morale: how a fighter holds in this battle: Steady, Shaken or Fleeing. A failed Resolve test lowers it; the shaken hit less often and are hit more often, the fleeing run. On their turn they may rally, by their Resolve."]},
	"mood": {"name": "Mood", "lines": ["Mood: how a fighter feels about the company, apart from the morale of a battle.",
		"Lifted by battles won, contract pay, nights at an inn and new levels; lowered by missed paydays, defeats and retreats, wounds, comrades killed and long marches away from any settlement. It drifts back toward the middle with time. Someone Ready to quit leaves when a payday is missed."]},
	"prowess": {"name": "Prowess", "lines": ["Prowess: a natural gift in a stat, one to three flames, born with them. The stat rises more when a level up raises it, and gathers practice faster in battle."]},
	"xp": {"name": "XP", "lines": ["XP: experience, won in battle and in events. Enough of it brings a level up: stats rise, and skill points come."]},
	"gold": {"name": "Gold", "lines": ["Gold: the company's purse. Contracts, loot and sales fill it; wages, hiring, the market, the inn, the smith and the surgeon empty it."]},
	"glory": {"name": "Glory", "lines": ["Glory: the company's fame. It only grows, with victories, destroyed lairs and contracts paid, more for dangerous ones; each tier pays more and opens better work and recruits."]},
	"standing": {"name": "Standing", "lines": ["Standing: how a settlement or a house sees the company, from Hated to Honored. Contracts done raise it, failed ones lower it; it changes the pay, the prices and the work offered."]},
	# Step 30a: the supplies (docs/supplies.md); what spends them comes with 30b to 30d.
	"food": {"name": "Food", "lines": ["Food: the company's provisions, counted in units: each midnight everyone eats one, and goes hungry without. Markets sell it, cheap where grain, meat or fish is plenty and dear where they are short; some kinds spoil in days, others keep for months."]},
	"tools": {"name": "Tools", "lines": ["Tools: what the company mends its worn gear with on the road and in camp, counted in units; without them nothing mends until a smith. Markets sell them, cheap where iron is plenty; scrap iron comes from the field."]},
	"medicine": {"name": "Medicine", "lines": ["Medicine: bandages, herbs and salves for the wounded and the injured, counted in units. Healing on the road and in camp spends it, a unit for every 10 Health and for each day of an injury (twice as far with a Herbalist); without it wounds heal at half speed and injuries heal only at an inn or with a surgeon. Markets sell it, cheap where cloth and herbs are plenty; herbs lose their strength in a month."]},
	# Step 32f (docs/trade.md).
	"goods": {"name": "Goods and valuables", "lines": ["Goods and valuables: things the company carries only to sell. Trade goods (salt, wine, amber...) are cheap in the regions that make them and dear in those that want them. Valuables, what the beaten leave, are worth the same in any market, more to those who work with them. All of it weighs on the march."]},
	# Step 32a (docs/trade.md).
	"wares": {"name": "Wares", "lines": ["Wares: what a settlement lives on (grain, meat, fish, herbs, cloth, hides, timber, iron). What stands around it makes one or a few of them; the merchants' carts bring some of the rest. What it has plenty of is cheap in its market; what it is short of is dear, and what it has none of is not for sale."]},
	"wages": {"name": "Wages", "lines": ["Wages: the gold each fighter asks for every day, paid on paydays. A missed payday sours the mood, and someone Ready to quit leaves.", "Past ten members, camp followers (cooks, wagoners, grooms) ask for pay too: 2% of the members' wages for each member more. They are paid first."]},
	"armor": {"name": "Armor", "lines": ["Armor: a second layer of health. While it holds, part of each blow goes through to Health and the rest wears it down; worn pieces stay worn until mended on the road or in camp (with tools) or by a smith."]},
	"injury": {"name": "Injuries", "lines": ["Injuries: each lowers one stat until it heals, a day at a time (faster in camp), spending medicine on the road (without it, only at an inn or with a surgeon). A blow that takes a quarter or more of full Health after the armor can injure on the spot, %d%% to %d%% of the time (more for a heavier blow); which injury depends on the blow (a cut, a thrust or a crushing blow) and where it landed (head or body), and a new one tests Resolve. The same injury twice keeps the worse penalty and adds the days."]},
	"scar": {"name": "Scarred for good", "lines": ["Scarred for good: a lasting injury never heals, and its penalty stays. It comes to about one in %d of the fallen who are rescued alive, in place of a passing injury, and very rarely from a blow that takes half of full Health or more. It lowers the mood when it happens; a scarred recruit asks a quarter less to join, for each scar."]},
	# Step 23h-1.
	"bag": {"name": "Bag", "lines": ["Bag: up to %d items of any kind a fighter carries besides what they wear, each as worn as it was put in. Outside a fight anything in it can be swapped with what they wear, for nothing; in battle only a weapon, a shield or the usable item, for %d AP (the Bag action)."]},
	"rhythm": {"name": "Rhythm", "lines": ["Rhythm: a skill of the Light armor branch (tier 2). Every attack that misses them adds a beat, up to 5; each beat is +3 to both Defenses, times how much of the Light band their Load is in. An attack that lands on them ends it. The longer they go untouched, the harder they are to touch."]},
	"load": {"name": "Load", "context": "armor", "lines": ["Load: the weight of all the armor a fighter wears (body, head, legs, feet and hands, or a centaur's barding and hooves; each piece's fatigue). The Light, Medium and Heavy armor skills work by it: Light in full up to 21, Medium from 22 to 35, Heavy from 36; outside its band a skill fades over 10 points, to nothing (a skill with a number gives part of it, one with none works as a chance).", "A fighter's Endurance gives them room: every band widens by 1 on both sides for every 5 Endurance above 100 (at most 5), and narrows the same below. Growing stronger only widens it, so no armor skill is lost by becoming stronger."]},
	"hands": {"name": "Hands", "lines": ["Hands: a slot for gloves and gauntlets, from leather gloves to plate gauntlets. Their armor counts with the body's, as the legs' and the feet's does, and wears down after them; mended like any armor."]},
	"barding": {"name": "Barding", "lines": ["Barding: what a centaur wears on the horse's half, in place of leg armor and boots, from a padded trapper to plate. Its armor counts with the body's and wears down after the chest's; its weight counts in the Load. Plate takes one of the two tiles they gallop for no AP; saddlebags hold two things more. Sold where centaurs live."]},
	"hooves": {"name": "Hooves", "lines": ["Hooves: a centaur's shoes. Light ones save fatigue with every tile, spiked ones hold their ground against any push, war shoes throw whoever is trampled off balance. Hardly any armor. Sold where centaurs live."]},
	"usable": {"name": "Usable item", "lines": ["Usable item: a slot for something carried to be used in battle: a quiver of arrows for a bow, a case of bolts for a crossbow. A bow or a crossbow shoots nothing without its own there, and only as many shots a battle as it holds; it is full again after the battle. Every market sells them.", "Or an animal: whoever leads one has no quiver. On the leash it helps its handler; loosed in battle, it fights under your orders. Kennels sell them.", "Or an alchemist's flask, good for one use in battle: an oil for blades, a pot of smoke or of fire, waking salts. Another can be drawn from the bag."]},
}


## The term's name, translated ("Ranged Def.").
static func term_name(id: String) -> String:
	return Loc.t(str(TERMS.get(id, {}).get("name", id)), str(TERMS.get(id, {}).get("context", "")))  # step 35a: "Load" is the armor's, not the menu's


## The term's whole tip, translated: "Morale: how a fighter holds in this battle...".
static func tip(id: String) -> String:
	if not TERMS.has(id):
		return ""
	var parts: Array = []
	for line in TERMS[id]["lines"]:
		parts.append(Loc.t(str(line)))
	return _filled(id, " ".join(parts))


## The numbers some tips carry, from the rules that set them.
static func _filled(id: String, text: String) -> String:
	match id:
		"injury":
			return text % [roundi(GameData.INJURY_CHANCE_LOW * 100), roundi(GameData.INJURY_CHANCE_HIGH * 100)]
		"scar":
			return text % roundi(1.0 / GameData.LASTING_FOR_RESCUED)
		"bag":
			return text % [GameData.BAG_SIZE, GameData.BAG_SWAP_AP]
	return text


## BBCode that shows "shown" (the term's name by default) with the term's tip on hover.
static func hint(id: String, shown := "") -> String:
	var text := tip(id).replace("\"", "'").replace("[", "(").replace("]", ")")
	return "[hint=\"%s\"]%s[/hint]" % [text, shown if shown != "" else term_name(id)]


## BBCode with the first appearance of each term's name (as written, capital and all, a whole word, outside any
## tag) made hoverable. Text already inside a [url] or [hint] is left alone.
static func linked(bbcode: String, ids: Array = []) -> String:
	var out := bbcode
	for id in (ids if not ids.is_empty() else TERMS.keys()):
		var name := term_name(str(id))
		var re := RegEx.create_from_string("(?<![\\p{L}\\p{N}])" + _escaped(name) + "(?![\\p{L}\\p{N}])")
		for found in re.search_all(out):
			if _inside_tag(out, found.get_start()):
				continue
			out = out.substr(0, found.get_start()) + hint(str(id), found.get_string()) + out.substr(found.get_end())
			break
	return out


static func _escaped(text: String) -> String:
	var out := ""
	for ch in text:
		out += ("\\" + ch) if ".^$*+?()[]{}|\\-".contains(ch) else ch
	return out


## Is "at" inside a tag's brackets, or between an opening [url] or [hint] and its closing tag?
static func _inside_tag(text: String, at: int) -> bool:
	var before := text.substr(0, at)
	if before.rfind("[") > before.rfind("]"):
		return true
	for tag in ["url", "hint"]:
		if before.rfind("[" + tag) > before.rfind("[/" + tag + "]"):
			return true
	return false
