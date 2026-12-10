class_name Events
extends RefCounted
## Events with choices (step 15b; the design is docs/events.md, the texts docs/event_texts.md): small happenings on
## the road, at camp, entering a settlement and after a battle won. Each has a text, choices and hidden outcomes,
## and what follows. Texts are in English here and in Portuguese in locale/pt_BR.po; {name} is the member the event
## is about, {settlement} the settlement nearby; in Portuguese {o|a} takes {name}'s sex.
##
## An event: "place" (road, camp, town, battle), "cooldown" (days before it can come again), "weight" (missing: 1),
## "needs" (conditions, see holds()), "who" (who {name} is, see _pick_who()), "states" (a hidden state rolled at the
## start, as {state: weight}), "title", "text" and "choices".
## A choice: "text", "who" (a choice may be about someone else: the best archer), "outcomes".
## An outcome: "chance" (relative weight; or "chance_from": a stat of {name}, see _chance_from()), "if" (only in that
## hidden state), "text", "effects" (see apply()) and "page" (a second page: "choices").
## The choices that need someone of a background, trait or race (docs/event_texts.md) come in step 15c.

## The clock: no event within MIN_GAP days of the last one; after that, the chance of one on the road or at camp
## grows by RATE_PER_DAY each day (per day of travel). A settlement or a battle won rolls PLACE_CHANCE.
const MIN_GAP := 1.0
const RATE_PER_DAY := 0.5
const PLACE_CHANCE := 0.25
## A fight's enemies come at this strength (for the loot and the Glory).
const FIGHT_TIER := 1

const PLACES := ["road", "camp", "town", "battle"]

const EVENTS := {
	# ---------------------------------------------------------------- on the road
	"road_broken_axle": {
		"place": "road", "cooldown": 30, "needs": {"road": true},
		"title": "The broken axle",
		"text": "A merchant's cart leans in the mud, one wheel off its broken axle. The merchant, a thin man with ink-stained fingers, watches the company come up the road the way a hare watches a dog.\n\"I carry nothing worth the taking,\" he says, too quickly.",
		"choices": [
			{"text": "Help him lift the cart and mend the axle.", "outcomes": [
				{"chance": 70, "text": "It takes the rest of the morning and a good deal of swearing, but the cart rolls again. The merchant presses a purse into your hand and promises to speak well of you in {settlement}.",
					"effects": [["gold", 20], ["rep", 3], ["time", 0.3]]},
				{"chance": 30, "text": "The cart slips as they lift it and comes down on {name}'s arm. The merchant pays, pale and apologising.",
					"effects": [["gold", 10], ["injury", "wounded_arm"], ["time", 0.3]]},
			]},
			{"text": "Take what is in the cart.", "outcomes": [
				{"text": "He was lying: bolts of good cloth and a strongbox. He weeps while you load it. Word of this will reach {settlement}.",
					"effects": [["gold", 60], ["rep", -10], ["rep_house", -3]]},
			]},
			{"text": "Leave him to it.", "outcomes": [
				{"text": "The company walks on. Behind you, the merchant curses his mule.", "effects": []},
			]},
		],
	},
	"road_fresh_tracks": {
		"place": "road", "cooldown": 25, "needs": {"terrain": ["forest", "hills"]},
		"title": "Fresh tracks",
		"text": "Across the path, pressed deep into the mud, the hoofprints of a stag: a big one, and not long gone. A fine supper is somewhere in those trees. Among the prints, half hidden, there is something else: the mark of a boot.",
		"choices": [
			{"text": "Send two of the company after it.", "outcomes": [
				{"chance": 40, "text": "They come back with the stag, muddy and proud.", "effects": [["mood_all", 5], ["time", 0.25]]},
				{"chance": 40, "text": "They come back with nothing but wet boots.", "effects": [["time", 0.25]]},
				{"chance": 20, "text": "{name} turns an ankle in a hidden hole and is carried back cursing.",
					"effects": [["injury", "wounded_leg"], ["time", 0.25]]},
			]},
			{"text": "Keep moving.", "outcomes": [
				{"text": "The company keeps to the road. Somewhere in the trees, a stag lives another day.", "effects": []},
			]},
		],
	},
	"road_man_in_ditch": {
		"place": "road", "cooldown": 40, "needs": {"terrain": ["forest", "hills"], "far": 2},
		"states": {"real": 50, "bait": 50},
		"title": "The man in the ditch",
		"text": "A man lies in the ditch beside the road, his shirt dark with blood. He lifts a hand as you come near.\n\"Robbers,\" he gasps. \"They took everything. Please.\"\nPast him, the road bends into the trees, and the trees are very quiet.",
		"choices": [
			{"text": "Go and help him.", "outcomes": [
				{"if": "real", "text": "He is a carter from {settlement}, robbed of his mule and his wages. When his wound is bound he looks at the company's weapons a long time.\n\"I can't go home with nothing,\" he says.",
					"effects": [], "page": {"choices": [
						{"text": "Take him on.", "outcomes": [
							{"text": "He limps along beside the wagon, and by evening he is telling the cook how to do his job.",
								"effects": [["recruit", "caravan_hand", "broken_ribs"]]},
						]},
						{"text": "See him to the road home.", "outcomes": [
							{"text": "He goes home with a bandaged side and a story that grows better with every mile. {settlement} will hear it.",
								"effects": [["rep", 4], ["mood_all", 2]]},
						]},
					]}},
				{"if": "bait", "text": "Arrows hiss out of the trees. The \"wounded\" man rolls aside with a knife in his hand.",
					"effects": [["fight", ["raider", "raider", "raider", "raider", "raider_archer", "raider_archer"], "bandits"]]},
			]},
			{"text": "Ride on.", "outcomes": [
				{"text": "The company passes by on the far side of the road. The man calls after you for a while, then stops.", "effects": []},
			]},
		],
	},
	# ---------------------------------------------------------------- at camp
	"camp_wolves": {
		"place": "camp", "cooldown": 30, "needs": {"terrain": ["forest", "hills", "snow"], "far": 4},
		"title": "Eyes in the dark",
		"text": "Past midnight the horses start to stamp. At the edge of the firelight there are eyes, green and low, and more of them every time you count. The wolves are thin. Winter has been hard on them too.",
		"choices": [
			{"text": "Build up the fires and keep watch.", "outcomes": [
				{"chance": 70, "text": "Nobody sleeps, but at grey dawn the wolves are gone.", "effects": [["mood_all", -2]]},
				{"chance": 30, "text": "Near dawn, hunger beats fear. They come in low and fast.",
					"effects": [["fight", ["wolf", "wolf", "wolf", "wolf"], "wolves"]]},
			]},
			{"text": "Go out and drive them off with steel.", "outcomes": [
				{"text": "The company takes up torches and weapons and goes out into the dark.",
					"effects": [["fight", ["wolf", "wolf", "wolf", "wolf"], "wolves", {"north": ["warg", "wolf", "wolf", "wolf"]}]]},
			]},
		],
	},
	"camp_old_stories": {
		"place": "camp", "cooldown": 20, "needs": {"levels": [5, 2]}, "who": "veteran",
		"title": "Stories by the fire",
		"text": "{name} has had a cup or two and is telling the young ones about the shield wall at a ford whose name nobody else remembers. The story grows with every telling. Still, they are listening, and some of it is even true.",
		"choices": [
			{"text": "Let them talk late into the night.", "outcomes": [
				{"text": "The fire burns low before the last story is told. In the morning the young ones are slow, but they stand a little straighter.",
					"effects": [["xp_young", 25, 3], ["mood_all", 3], ["time", 0.1]]},
			]},
			{"text": "Everyone to sleep: we march at dawn.", "outcomes": [
				{"text": "{name} grumbles and finishes the story in a whisper.", "effects": [["mood", -2]]},
			]},
		],
	},
	"camp_stranger_at_fire": {
		"place": "camp", "cooldown": 30,
		"title": "A stranger at the fire",
		"text": "An old woman walks out of the dark and asks, politely, for a place by the fire. Her cloak is mostly patches. When the pot comes round she eats like a soldier, and then she wipes her mouth and says she knows where there is silver under the stones, if anyone cares to hear.",
		"choices": [
			{"text": "Share the fire and the food, and listen.", "outcomes": [
				{"chance": 60, "text": "Her directions are odd but exact: a lair the company did not know of, and what it guards. By dawn she is gone, and so is the last of the bread.",
					"effects": [["reveal_lair"]]},
				{"chance": 40, "text": "Her story is long and goes nowhere. In the morning she is gone, and so is a purse from the company's chest.",
					"effects": [["gold", -30]]},
			]},
			{"text": "Send her on her way.", "outcomes": [
				{"text": "She goes without a word. Later someone swears they heard her laughing, far off in the dark.", "effects": []},
			]},
		],
	},
	# ---------------------------------------------------------------- entering a settlement
	"town_beggar_child": {
		"place": "town", "cooldown": 30, "needs": {"kinds": ["town", "city"]},
		"title": "The beggar child",
		"text": "At the gate a child in rags falls in beside the company, hand held out, saying nothing. The child is very thin, and very good at walking exactly at your pace.",
		"choices": [
			{"text": "Give a coin.", "outcomes": [
				{"text": "The coin disappears so fast nobody sees where it goes.", "effects": [["gold", -2], ["mood_all", 1]]},
			]},
			{"text": "Give a good handful.", "outcomes": [
				{"text": "The child stares at the coins, then runs. A woman at a stall saw it, and nods to you.",
					"effects": [["gold", -15], ["rep", 4], ["mood_all", 2]]},
			]},
			{"text": "Shoo the child off.", "outcomes": [
				{"text": "The child goes. One or two of the company look away.", "effects": [["mood_all", -1]]},
			]},
		],
	},
	"tavern_bully": {
		"place": "town", "cooldown": 30, "needs": {"tavern": true}, "who": "lowest_resolve",
		"title": "The local bully",
		"text": "The tavern goes quiet when a man the size of a door stops beside {name}'s bench. He says something about sellswords and their mothers, loud enough for the whole room, and pours {name}'s ale onto the floor.",
		"choices": [
			{"text": "Everyone on their feet.", "outcomes": [
				{"chance": 60, "text": "The bully counts the company, counts again, and remembers he has somewhere to be.", "effects": [["mood_all", 2]]},
				{"chance": 40, "text": "He swings anyway, and his friends join in. By the time the watch arrives the tables are kindling.",
					"effects": [["injury_some", ["concussion", "swollen_eye"], 2], ["gold", -20], ["rep", -3]]},
			]},
			{"text": "Buy him a drink and laugh it off.", "outcomes": [
				{"text": "He drinks it, laughs louder than you, and walks off. {name} stares at the table for the rest of the night.",
					"effects": [["gold", -3], ["mood", -4]]},
			]},
		],
	},
	"town_fair": {
		"place": "town", "cooldown": 40, "needs": {"kinds": ["town", "city"]},
		"title": "Fair day",
		"text": "It is fair day in {settlement}. There are stalls, music, a roasting pig, and at the far end of the square two contests with purses for the winners: archery at the butts, and wrestling in a ring of straw.",
		"choices": [
			{"text": "Put up your best archer.", "who": "best_aim", "outcomes": [
				{"chance_from": ["ranged_skill", -10, {"farsighted": 10, "keen_eyed": 10, "shortsighted": -15}],
					"text": "{name}'s last arrow splits the peg. The crowd roars.", "effects": [["gold", 40], ["glory", 2], ["mood", 5]]},
				{"text": "{name} comes second, to a farmer's daughter with a bow taller than she is.", "effects": [["mood", -2]]},
			]},
			{"text": "Put up your strongest for the wrestling.", "who": "best_health", "outcomes": [
				{"chance_from": ["max_hp", 5, {"strong": 15, "tough": 5}],
					"text": "{name} throws the town's champion into the straw, twice.", "effects": [["gold", 30], ["glory", 2], ["mood", 5]]},
				{"chance_from_rest": 25, "text": "The town's champion is a blacksmith, and {name} learns how an anvil feels.",
					"effects": [["injury", "broken_ribs"]]},
				{"text": "The town's champion is a blacksmith, and {name} goes down in the straw, twice.", "effects": [["mood", -2]]},
			]},
			{"text": "Give everyone a few coins and a day off.", "outcomes": [
				{"text": "The company scatters into the fair and comes back late, loud and happy.",
					"effects": [["gold_each", -3], ["mood_all", 6], ["time", 0.5]]},
			]},
			{"text": "Pass through.", "outcomes": [
				{"text": "The company goes about its business while the music plays on behind it.", "effects": []},
			]},
		],
	},
	# ---------------------------------------------------------------- after a battle won
	"battle_dying_enemy": {
		"place": "battle", "cooldown": 20, "needs": {"factions": ["bandits", "orcs", "goblins"]},
		"title": "Mercy",
		"text": "The fight is over. As {name} walks among the fallen, a hand grabs their boot: one of the enemy, with a wound in his belly, still alive.\n\"Mercy,\" he says. \"Please. I know things.\"",
		"choices": [
			{"text": "Bind his wound and hear what he knows.", "outcomes": [
				{"chance": 50, "text": "He talks all night: where his band keeps its camp, and how many are left there.", "effects": [["reveal_lair", "faction"]]},
				{"chance": 30, "text": "He talks of his mother and the farm he left, and by morning he is dead.", "effects": [["mood", -2]]},
				{"chance": 20, "text": "In the morning he is gone, and so is a weapon from the stash.", "effects": [["lose_weapon"]]},
			]},
			{"text": "End it quickly.", "outcomes": [
				{"text": "{name} does it cleanly. Nobody speaks of it.", "effects": []},
			]},
			{"text": "Leave him for the crows.", "outcomes": [
				{"text": "His voice follows the company a long way.", "effects": [["mood_all", -1]]},
			]},
		],
	},
	"battle_villagers_strip": {
		"place": "battle", "cooldown": 30, "needs": {"village": 5},
		"title": "The scavengers",
		"text": "Before the company has even counted its own, people come out of the trees with sacks: villagers from {settlement}, thin and quick, pulling boots and belts off the dead.",
		"choices": [
			{"text": "Let them take what we leave.", "outcomes": [
				{"text": "They wait at a distance until the company has picked over the field, then sweep it clean.", "effects": [["rep", 4]]},
			]},
			{"text": "Share the spoils with them.", "outcomes": [
				{"text": "The company hands over half of the gold. An old man kisses {name}'s hand.",
					"effects": [["half_loot"], ["rep", 8], ["mood_all", 2]]},
			]},
			{"text": "Drive them off.", "outcomes": [
				{"text": "They scatter at the first shout. One of them throws a stone over her shoulder as she runs.", "effects": [["rep", -5]]},
			]},
		],
	},
	"battle_trophy_banner": {
		"place": "battle", "cooldown": 25, "needs": {"chief": true},
		"title": "The enemy's banner",
		"text": "The enemy's banner lies in the mud where its bearer fell, torn but whole. Someone has already picked it up and is waving it, to cheers.",
		"choices": [
			{"text": "Keep it: hang it over the company's camp.", "outcomes": [
				{"text": "It goes up on a spear by the fire. Every time someone looks at it they stand a little taller.",
					"effects": [["glory", 3], ["mood_all", 3]]},
			]},
			{"text": "Sell it in the next town.", "outcomes": [
				{"text": "There are always collectors for such things, and lords who like to hang them in their halls.", "effects": [["gold", 35]]},
			]},
			{"text": "Burn it.", "outcomes": [
				{"text": "It burns badly, with a stink of old grease. But it burns.", "effects": [["mood_all", 1]]},
			]},
		],
	},
}


# ------------------------------------------------------------------ choosing an event

## Do the event's conditions hold where the company is now? "ctx": {"town": the settlement nearby (or entered),
## "faction" and "chief" (after a battle)}. "needs": "road" (on a road, track or bridge), "terrain" (forest, hills or
## snow within two cells), "far" (leagues at least from any settlement), "kinds" (the settlement's kind), "tavern"
## (a settlement with a tavern), "levels" ([a, b]: someone of level a or more and someone of level b or less),
## "factions" (the beaten faction), "chief" (the beaten warband had a chief), "village" (a village within so many
## leagues; it becomes the event's settlement).
static func holds(id: String, ctx: Dictionary) -> bool:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty() or Game.company.is_empty() or Game.world == null:
		return false
	var world: WorldState = Game.world
	var cell := world.world_to_cell(world.player_pos)
	var town: Town = ctx.get("town")
	for key in e.get("needs", {}):
		var want = e["needs"][key]
		match key:
			"road":
				if not (world.road.has(cell) or world.track.has(cell) or world.bridges.has(cell)):
					return false
			"terrain":
				if not _terrain_near(world, cell, want):
					return false
			"far":
				var near := Game.nearest_town(world.player_pos)
				if near != null and _leagues(world.player_pos, world.cell_center(near.cell)) < float(want):
					return false
			"kinds":
				if town == null or not want.has(town.kind):
					return false
			"tavern":
				if town == null or town.kind == "castle":
					return false
			"levels":
				if not Game.company.any(func(m): return m.level >= int(want[0])) \
						or not Game.company.any(func(m): return m.level <= int(want[1])):
					return false
			"factions":
				if not want.has(str(ctx.get("faction", ""))):
					return false
			"chief":
				if not bool(ctx.get("chief", false)):
					return false
			"village":
				if village_near(float(want)) == null:
					return false
	return true


## The events that could come up at this place now: their conditions hold and their cooldown is over.
static func available(place: String, ctx: Dictionary) -> Array:
	var out: Array = []
	for id in EVENTS:
		if str(EVENTS[id]["place"]) != place:
			continue
		var last := int(Game.event_days.get(id, -9999))
		if Game.day() - last < int(EVENTS[id].get("cooldown", 30)):
			continue
		if holds(id, ctx):
			out.append(id)
	return out


## Starts an event: picks who it is about and its hidden state. Returns the running event ({} if it cannot run):
## "id", "name" (the member it is about), "town_id", "state", "page" (the choices shown now: the event's, or a second
## page's), "text" (what the page says), "ctx".
static func start(id: String, ctx: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty() or Game.company.is_empty():
		return {}
	var town: Town = ctx.get("town")
	if e.get("needs", {}).has("village"):
		town = village_near(float(e["needs"]["village"]))
	if town == null and Game.world != null:
		town = Game.nearest_town(Game.world.player_pos)
	var who := _pick_who(str(e.get("who", "random")), rng)
	var state := ""
	if e.has("states"):
		state = _weighted(e["states"], rng)
	return {
		"id": id, "name": who.display_name, "town_id": town.id if town != null else -1, "state": state,
		"choices": e["choices"], "text": str(e["text"]), "ctx": {"faction": ctx.get("faction", ""), "loot": ctx.get("loot", 0)},
	}


## The settlement of a running event.
static func town_of(ev: Dictionary) -> Town:
	var id := int(ev.get("town_id", -1))
	if Game.world == null:
		return null
	for t in Game.world.towns:
		if t.id == id:
			return t
	return null


## The member a running event is about, if they are still in the company.
static func member(ev: Dictionary, key := "name") -> Combatant:
	for m in Game.company:
		if m.display_name == str(ev.get(key, "")):
			return m
	return null


static func title(ev: Dictionary) -> String:
	return Loc.t(str(EVENTS[ev["id"]]["title"]))


## The page's text, in the language played, with the names filled in.
static func page_text(ev: Dictionary) -> String:
	return fill(Loc.t(str(ev["text"])), ev)


## The choices shown now (their texts, filled in).
static func choice_texts(ev: Dictionary) -> Array:
	return ev["choices"].map(func(c): return fill(Loc.t(str(c["text"])), ev))


## Fills {name}, {settlement} and {house}; in Portuguese, {o|a} by {name}'s sex.
static func fill(text: String, ev: Dictionary) -> String:
	var m := member(ev)
	var town := town_of(ev)
	text = text.replace("{name}", str(ev.get("name", "")))
	text = text.replace("{settlement}", town.display_name if town != null else Loc.t("the nearest settlement"))
	var female := m != null and m.is_female()
	var re := RegEx.create_from_string("\\{([^{}|]*)\\|([^{}|]*)\\}")
	for found in re.search_all(text):
		text = text.replace(found.get_string(0), found.get_string(2) if female else found.get_string(1))
	return text


# ------------------------------------------------------------------ choosing and what follows

## Plays a choice: rolls its outcome and applies its effects. Returns the result: "text" (what happened), "lines"
## (what changed, for the result page), "fight" (a battle to start, or {}), "reveal" ({"pos", "what"} to mark on the
## map, or {}), "next" (true when a second page follows: the event now shows its choices).
static func choose(ev: Dictionary, index: int, rng: RandomNumberGenerator) -> Dictionary:
	var choices: Array = ev["choices"]
	var result := {"text": "", "lines": [], "fight": {}, "reveal": {}, "next": false}
	if index < 0 or index >= choices.size():
		return result
	var choice: Dictionary = choices[index]
	if choice.has("who"):
		ev["name"] = _pick_who(str(choice["who"]), rng).display_name
	var outcome := _roll_outcome(choice["outcomes"], ev, rng)
	result["text"] = fill(Loc.t(str(outcome.get("text", ""))), ev)
	for effect in outcome.get("effects", []):
		apply(effect, ev, result, rng)
	if outcome.has("page"):
		ev["choices"] = outcome["page"]["choices"]
		ev["text"] = str(outcome.get("text", ""))
		result["next"] = true
	return result


## Picks one of a choice's outcomes: those of the event's hidden state, by their "chance" (relative weights); an
## outcome with "chance_from" wins by {name}'s stat (see _chance_from), the rest share what is left.
static func _roll_outcome(outcomes: Array, ev: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var open: Array = outcomes.filter(func(o): return not o.has("if") or str(o["if"]) == str(ev.get("state", "")))
	if open.is_empty():
		return {}
	var skilled: Array = open.filter(func(o): return o.has("chance_from"))
	if not skilled.is_empty():
		var win := _chance_from(skilled[0]["chance_from"], member(ev))
		if rng.randi() % 100 < win:
			return skilled[0]
		var rest: Array = open.filter(func(o): return not o.has("chance_from"))
		if rest.is_empty():
			return skilled[0]
		# "chance_from_rest": the share (in %) of the losses that take this outcome.
		for o in rest:
			if o.has("chance_from_rest"):
				if rng.randi() % 100 < int(o["chance_from_rest"]):
					return o
		var plain: Array = rest.filter(func(o): return not o.has("chance_from_rest"))
		return plain[0] if not plain.is_empty() else rest[0]
	var weights := {}
	for i in open.size():
		weights[i] = int(open[i].get("chance", 1))
	return open[int(_weighted(weights, rng))]


## A contest's chance to win, in %: the member's stat plus a shift and their traits' bonuses, kept between 15 and 85.
static func _chance_from(spec: Array, m: Combatant) -> int:
	if m == null:
		return 50
	var value := int(m.get(str(spec[0]))) + int(spec[1])
	var traits: Dictionary = spec[2] if spec.size() > 2 else {}
	for t in traits:
		if m.has_trait(str(t)):
			value += int(traits[t])
	return clampi(value, 15, 85)


## One effect of an outcome, and its line on the result page. "gold" (may be negative; never more than the company
## has), "gold_each" (that much for each member), "rep" and "rep_house" (the event's settlement and its house),
## "glory", "mood" ({name}), "mood_all", "xp" ({name}), "xp_young" (amount, every member of that level or less),
## "injury" ({name}, by id), "injury_some" (ids, up to that many members), "time" (days lost), "recruit" (a free
## recruit of that background, with that injury), "fight" (kits, faction, by region {region: kits}), "reveal_lair"
## ("faction": the beaten faction's), "lose_weapon" (the cheapest weapon in the stash), "half_loot" (half the gold of
## the battle just won).
static func apply(effect: Array, ev: Dictionary, result: Dictionary, rng: RandomNumberGenerator) -> void:
	var lines: Array = result["lines"]
	var m := member(ev)
	var town := town_of(ev)
	match str(effect[0]):
		"gold":
			_gold(int(effect[1]), lines)
		"gold_each":
			_gold(int(effect[1]) * Game.company.size(), lines)
		"half_loot":
			_gold(-int(int(ev["ctx"].get("loot", 0)) / 2), lines)
		"rep":
			if town != null:
				Game.change_reputation(town, int(effect[1]), 0, Loc.t("an event"))
				lines.append(Loc.t("Reputation with %s: %+d") % [town.display_name, int(effect[1])])
		"rep_house":
			if town != null and town.house_id >= 0:
				var house := Game.world.house_by_id(town.house_id)
				Game.change_reputation(town, 0, int(effect[1]), Loc.t("an event"))
				if house != null:
					lines.append(Loc.t("Reputation with %s: %+d") % [house.display_name, int(effect[1])])
		"glory":
			Game.add_glory(int(effect[1]))
			lines.append(Loc.t("Glory +%d") % int(effect[1]))
		"mood":
			if m != null:
				var moved := m.change_mood(int(effect[1]))
				lines.append(Loc.t("%s: mood %+d") % [m.display_name, moved])
		"mood_all":
			for c in Game.company:
				c.change_mood(int(effect[1]))
			lines.append(Loc.t("Everyone's mood: %+d") % int(effect[1]))
		"xp":
			if m != null:
				_xp(m, int(effect[1]), lines, rng)
		"xp_young":
			for c in Game.company:
				if c.level <= int(effect[2]):
					_xp(c, int(effect[1]), lines, rng)
		"injury":
			if m != null:
				_injure(m, str(effect[1]), lines, rng)
		"injury_some":
			var pool: Array = Game.company.duplicate()
			var count := rng.randi_range(1, int(effect[2]))
			for i in mini(count, pool.size()):
				var who: Combatant = pool.pop_at(rng.randi() % pool.size())
				var ids: Array = effect[1]
				_injure(who, str(ids[rng.randi() % ids.size()]), lines, rng)
		"time":
			Game.advance_time(float(effect[1]), false)
			lines.append(Loc.t("Time lost: %s days") % String.num(float(effect[1]), 2))
		"recruit":
			if Game.company.size() < Game.MAX_COMPANY:
				var r := Combatant.create_recruit(str(effect[1]), rng)
				if effect.size() > 2:
					_injure(r, str(effect[2]), [], rng)
				r.hire_price = 0
				Game.company.append(r)
				Game.add_log(Loc.t("%s (%s) joined the company.") % [r.display_name, r.full_title()])
				lines.append(Loc.t("%s (%s) joins the company") % [r.display_name, r.full_title()])
			else:
				lines.append(Loc.t("The company is full: nobody can join."))
		"fight":
			var kits: Array = effect[1]
			if effect.size() > 3 and Game.world != null:
				var by_region: Dictionary = effect[3]
				var region := _region_key(Game.world.region_at(Game.world.world_to_cell(Game.world.player_pos)))
				if by_region.has(region):
					kits = by_region[region]
			result["fight"] = {"kits": kits, "faction": str(effect[2]),
				"name": Loc.t("the wolf pack") if str(effect[2]) == "wolves" else Loc.t("the ambushers")}
			lines.append(Loc.t("A fight!"))
		"reveal_lair":
			var faction := str(ev["ctx"].get("faction", "")) if effect.size() > 1 else ""
			var lair := _nearest_lair(faction)
			if lair != null:
				var where := Game.direction_text(Game.world.player_pos, Game.world.cell_center(lair.cell))
				var what := Loc.t("%s: %s, %s") % [lair.kind_name(), lair.strength_name().to_lower(), where]
				result["reveal"] = {"pos": Game.world.cell_center(lair.cell), "what": lair.kind_name()}
				lines.append(Loc.t("Marked on the map: %s") % what)
				Game.add_log(Loc.t("Marked on the map: %s") % what)
			else:
				lines.append(Loc.t("Nothing comes of it: there is no such place left."))
		"lose_weapon":
			var cheapest := ""
			for id in Game.stash:
				if GameData.WEAPONS.has(id) and (cheapest == "" or int(GameData.item(id).get("price", 0)) < int(GameData.item(cheapest).get("price", 0))):
					cheapest = id
			if cheapest != "":
				Game.stash.erase(cheapest)
				lines.append(Loc.t("Lost from the stash: %s") % GameData.item_name(cheapest))
			else:
				lines.append(Loc.t("There was nothing in the stash to take."))


static func _gold(amount: int, lines: Array) -> void:
	if amount < 0:
		amount = -mini(-amount, Game.gold)
	Game.gold += amount
	if amount != 0:
		lines.append(Loc.t("Gold: %+d") % amount)


static func _xp(m: Combatant, amount: int, lines: Array, rng: RandomNumberGenerator) -> void:
	var levels := m.gain_xp(amount, rng)
	lines.append(Loc.t("%s: %+d XP") % [m.display_name, m.xp_with_bonus(amount)])
	if levels > 0:
		lines.append(Loc.t("%s reached level %d!") % [m.display_name, m.level])


static func _injure(m: Combatant, injury_id: String, lines: Array, rng: RandomNumberGenerator) -> void:
	var info: Dictionary = GameData.INJURIES.get(injury_id, {})
	if info.is_empty():
		return
	var days := rng.randi_range(int(info["days"][0]), int(info["days"][1]))
	m.add_injury(injury_id, str(info["stat"]), int(info["amount"]), float(days))
	lines.append(Loc.t("%s: %s, %d days") % [m.display_name, Combatant.injury_name(injury_id).to_lower(), days])


# ------------------------------------------------------------------ helpers

## Who {name} is: "random", "lowest_resolve", "best_aim", "best_health" or "veteran" (the highest level).
static func _pick_who(rule: String, rng: RandomNumberGenerator) -> Combatant:
	var people: Array = Game.company
	match rule:
		"lowest_resolve":
			return _best(people, func(m): return -m.current_resolve())
		"best_aim":
			return _best(people, func(m): return m.ranged_skill)
		"best_health":
			return _best(people, func(m): return m.max_hp)
		"veteran":
			return _best(people, func(m): return m.level)
	return people[rng.randi() % people.size()]


static func _best(people: Array, score: Callable) -> Combatant:
	var best: Combatant = people[0]
	for m in people:
		if score.call(m) > score.call(best):
			best = m
	return best


## Picks a key of {key: weight} at random by its weight.
static func _weighted(weights: Dictionary, rng: RandomNumberGenerator):
	var total := 0
	for k in weights:
		total += maxi(0, int(weights[k]))
	var roll := rng.randi() % maxi(1, total)
	for k in weights:
		roll -= maxi(0, int(weights[k]))
		if roll < 0:
			return k
	return weights.keys()[0]


static func _leagues(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b) / WorldState.TILE / 3.0


static func _terrain_near(world: WorldState, cell: Vector2i, kinds: Array) -> bool:
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var c := cell + Vector2i(dx, dy)
			if not world.in_bounds(c):
				continue
			var t := world.terrain_at(c)
			if (kinds.has("forest") and t == WorldState.Terrain.FOREST) or (kinds.has("hills") and t == WorldState.Terrain.HILLS) \
					or (kinds.has("snow") and world.climate_at(c) == WorldState.Climate.SNOW):
				return true
	return false


## The nearest village within so many leagues of the company, or null.
static func village_near(leagues: float) -> Town:
	var best: Town = null
	var best_d := INF
	for t in Game.world.towns:
		if t.kind != "village":
			continue
		var d := _leagues(Game.world.player_pos, Game.world.cell_center(t.cell))
		if d <= leagues and d < best_d:
			best = t
			best_d = d
	return best


## The nearest lair (of that faction, if given), or null.
static func _nearest_lair(faction: String) -> Lair:
	var best: Lair = null
	var best_d := INF
	for l in Game.world.lairs:
		var lair: Lair = l
		if faction != "" and lair.faction() != faction:
			continue
		var d := Game.world.player_pos.distance_to(Game.world.cell_center(lair.cell))
		if d < best_d:
			best = lair
			best_d = d
	return best


static func _region_key(region: int) -> String:
	return ["heartlands", "north", "west", "east", "south", "desert"][clampi(region, 0, 5)]


## Every text an event can show (for the translation test).
static func all_texts() -> Array:
	var out: Array = []
	for id in EVENTS:
		out.append(str(EVENTS[id]["title"]))
		out.append(str(EVENTS[id]["text"]))
		_choice_texts(EVENTS[id]["choices"], out)
	return out


static func _choice_texts(choices: Array, out: Array) -> void:
	for c in choices:
		out.append(str(c["text"]))
		for o in c["outcomes"]:
			out.append(str(o.get("text", "")))
			if o.has("page"):
				_choice_texts(o["page"]["choices"], out)
