class_name Events
extends RefCounted
## Events with choices (step 15b; the design is docs/events.md, the texts docs/event_texts.md): small happenings on
## the road, at camp, entering a settlement and after a battle won. Each has a text, choices and hidden outcomes,
## and what follows. Texts are in English here and in Portuguese in locale/pt_BR.po; {name} is the member the event
## is about, {settlement} the settlement nearby; in Portuguese {o|a} takes {name}'s sex.
##
## An event: "place" (road, camp, town, battle; or a list of them), "cooldown" (days before it can come again),
## "weight" (missing: 1), "needs" (conditions, see holds()), "who" (who {name} is, see _pick_who(): a rule, or a
## filter of the members, see _fits()), "who2" ("other": {name2} is a second member at random), "once_each" (never twice
## about the same member), "recruit" (backgrounds: a stranger, {recruit}, made for the event), "crimes" ({crime} by
## {name}'s background), "states" (a hidden state rolled at the start, as {state: weight}), "title", "text", "choices".
## A choice: "text", "who" (a choice may be about someone else: the best archer), "needs" (step 15c: only shown when
## a member has one of these "background", "trait" or "race"; that member is the choice's "as", {name2} unless said,
## and the button starts with their background, trait or race: "[Hunter] Ada..."), "distinct" (that member must not be
## one the event already names), "cost" (gold, or the name of a worked-out amount: hidden if the company lacks it),
## "outcomes".
## An outcome: "chance" (relative weight; "chance_if": {trait: weight} instead, when the choice's member has it, or
## "pair:trait" when {name} or {name2} has it), "chance_from" (a stat of the choice's member, see _chance_from()),
## "chance_vs" (their stat against {recruit}'s), "if" (only in that hidden state), "text", "effects" (see apply()) and
## "page" (a second page: "choices").
## Worked-out amounts, filled in texts as {raise}, {bonus}, {fine} and {price} (see _amounts()).

## The clock: no event within MIN_GAP days of the last one; after that, the chance of one on the road or at camp
## grows by RATE_PER_DAY each day (per day of travel). A settlement or a battle won rolls PLACE_CHANCE.
const MIN_GAP := 1.0
const RATE_PER_DAY := 0.5
const PLACE_CHANCE := 0.25
## A fight's enemies come at this strength (for the loot and the Glory).
const FIGHT_TIER := 1

const PLACES := ["road", "camp", "town", "battle"]
## The slots a member can fill in an event's texts.
const SLOTS := ["name", "name2", "name3", "name4"]

## An old crime (town_old_crime): what the accuser shouts, by {name}'s background.
const CRIMES := {
	"thief": "\"That's the one who cleaned out my shop, three winters back!\"",
	"raider": "\"That one burned my brother's farm! I'd know that face in my grave!\"",
	"deserter": "\"A deserter from {house}'s levy! There's a price on that head!\"",
	"poacher": "\"That's who took the lord's deer and let my boy hang for it!\"",
}
## Its first three choices, again on the page after a failed clever word.
const CRIME_CHOICES := [
	{"text": "Hand {name} over to the watch.", "outcomes": [
		{"text": "The watch takes {name} away. The crowd cheers. Nobody in the company cheers.",
			"effects": [["leave", 10, 20, "held", 10], ["rep", 8], ["rep_house", 5, "deserter"], ["mood_others", -6]]},
	]},
	{"text": "Pay the man off ({fine} gold).", "cost": "fine", "outcomes": [
		{"chance": 70, "text": "The man weighs the purse, spits, and goes. The watch shrugs.",
			"effects": [["gold_var", "fine", -1], ["rep", -2], ["mood", 8]]},
		{"chance": 30, "text": "He takes the coin, and tells the whole tavern about it that night.",
			"effects": [["gold_var", "fine", -1], ["rep", -6], ["mood", 8]]},
	]},
	{"text": "Stand by {name}: the company answers for its own.", "outcomes": [
		{"text": "The company closes ranks around {name}. The watch looks at the company's steel and decides it is not paid enough.",
			"effects": [["rep", -10], ["rep_house", -6, "deserter"], ["mood", 15], ["mood_all", 3]]},
	]},
]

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
			{"text": "{name2} has a look at the axle.", "needs": {"background": ["blacksmith"]}, "outcomes": [
				{"text": "{name2} wedges the axle, binds it with wire from the merchant's own load, and has the wheel back on before the merchant has finished thanking the gods. He pays double, out of sheer surprise.",
					"effects": [["gold", 35], ["rep", 4], ["mood", 5, "name2"]]},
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
			{"text": "{name2} follows the tracks.", "needs": {"background": ["hunter", "poacher"]}, "outcomes": [
				{"chance": 70, "text": "{name2} comes back at dusk with the stag across the shoulders. That night the company eats like lords.",
					"effects": [["mood_all", 6], ["xp", 20, "name2"]]},
				{"chance": 30, "text": "{name2} brings back the stag, and news: the boot prints lead to a camp of armed men, not far.",
					"effects": [["mood_all", 6], ["xp", 20, "name2"], ["reveal_party"]]},
			]},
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
			{"text": "{name2} watches the trees.", "needs": {"trait": ["farsighted", "keen_eyed", "sharp_eyed"]}, "outcomes": [
				{"if": "bait", "text": "{name2} sees it: the glint of an arrowhead between the leaves, then another. The man in the ditch sees that {name2} has seen, and stops moaning.",
					"effects": [], "page": {"choices": [
						{"text": "Charge the trees before they shoot.", "outcomes": [
							{"text": "The company goes at the trees at a run, before the bows are drawn.",
								"effects": [["fight", ["raider", "raider", "raider", "raider_archer", "raider_archer"], "bandits"]]},
						]},
						{"text": "Go back and around.", "outcomes": [
							{"text": "The company turns back and takes the long way round. Nobody says it, but they were not fools today.",
								"effects": [["time", 0.5], ["mood_all", 2]]},
						]},
					]}},
				{"if": "real", "text": "{name2} watches the trees a long while. Nothing moves. Only a hurt man, then: a carter from {settlement}, robbed of his mule and his wages. When his wound is bound he looks at the company's weapons a long time.\n\"I can't go home with nothing,\" he says.",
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
			]},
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
			{"text": "{name2} knows wolves.", "needs": {"background": ["hunter"]}, "outcomes": [
				{"text": "{name2} piles green wood on the fire for smoke, then walks out to the edge of the light, shouting and clashing two pans together. The eyes go out one by one.",
					"effects": [["xp", 15, "name2"], ["mood", 4, "name2"]]},
			]},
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
			{"text": "{name2} gets them up for drills instead.", "needs": {"background": ["retired_mercenary"]}, "outcomes": [
				{"text": "\"Stories don't block a spear,\" says {name2}, and has them on their feet with sticks until the fire dies. They hate it. They learn.",
					"effects": [["xp_young", 45, 3], ["mood_young", -2, 3], ["mood", 3, "name2"]]},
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
			{"text": "{name2} keeps an eye on her hands.", "needs": {"background": ["thief"]}, "outcomes": [
				{"text": "She sees {name2} watching and smiles with all four teeth. Her story, this time, is a good one.",
					"effects": [["reveal_lair"], ["mood", 3, "name2"]]},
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
			{"text": "{name2} knows this game.", "needs": {"background": ["beggar"]}, "outcomes": [
				{"text": "{name2} crouches and asks the child a few quiet questions. A man takes the begging children's coins at the end of each day. {name2} takes the child to the temple, and has a word with the town watch about the man.",
					"effects": [["rep", 6], ["mood", 6, "name2"]]},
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
			{"text": "{name2} stands up.", "needs": {"background": ["pit_fighter"]}, "distinct": true, "outcomes": [
				{"chance": 80, "text": "It is over in three blows, and the first two are the bully's. The room cheers, and the bets come {name2}'s way.",
					"effects": [["gold", 15], ["glory", 1], ["mood_all", 4]]},
				{"chance": 20, "text": "The bully is better than he looks. {name2} wakes up on the floor, to laughter.",
					"effects": [["injury", "concussion", "name2"], ["mood", -4, "name2"]]},
			]},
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
			{"text": "{name2} knows these people.", "needs": {"background": ["shepherd"]}, "outcomes": [
				{"text": "{name2} walks over and talks with them, calling each by name. That evening they come back with bread, cheese and a cask of cider.",
					"effects": [["rep", 5], ["mood_all", 5]]},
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
	# ---------------------------------------------------------------- batch 2 (step 15c): the company's people
	"camp_quarrel": {
		"place": "camp", "cooldown": 25, "needs": {"members": 3}, "who": "hot_headed_first", "who2": "other",
		"title": "A quarrel by the fire",
		"text": "It started over a wager, or the last of the stew, or a word about somebody's mother. By the time anyone listens, {name} and {name2} are on their feet across the fire, and the rest of the camp has gone very quiet.",
		"choices": [
			{"text": "Side with {name}.", "outcomes": [
				{"text": "{name} grins. {name2} spits into the fire and goes to sleep at the edge of the camp.",
					"effects": [["mood", 4], ["mood", -8, "name2"]]},
			]},
			{"text": "Side with {name2}.", "outcomes": [
				{"text": "{name2} nods, satisfied. {name} says nothing for the rest of the night, which is worse.",
					"effects": [["mood", 4, "name2"], ["mood", -8]]},
			]},
			{"text": "Let them settle it with their fists.", "outcomes": [
				{"chance": 60, "chance_if": {"pair:hot_headed": 35}, "text": "A few blows, a bloody nose, and an hour later they are sharing a skin of wine as if nothing had happened.",
					"effects": [["mood", 3], ["mood", 3, "name2"], ["mood_all", 1]]},
				{"chance": 40, "chance_if": {"pair:hot_headed": 65}, "text": "It goes too far. Someone grabs a burning branch, and the others have to drag them apart.",
					"effects": [["injury", "swollen_eye", "name2"], ["mood", -4], ["mood", -4, "name2"]]},
			]},
			{"text": "{name3} talks them down.", "needs": {"trait": ["steady"]}, "as": "name3", "distinct": true, "outcomes": [
				{"text": "{name3} steps between them, says something too low for the others to hear, and sits them down on the same log. Whatever it was, it works.",
					"effects": [["mood", 2], ["mood", 2, "name2"], ["mood", 3, "name3"], ["mood_all", 1]]},
			]},
		],
	},
	"camp_harvest_home": {
		"place": "camp", "cooldown": 30, "once_each": true,
		"who": {"background": ["farmer", "shepherd", "miller"], "joined": 20},
		"title": "Harvest home",
		"text": "{name} has been quiet for days. Tonight it comes out: a letter from home, three weeks on a pedlar's cart. The grain is standing in the fields and there is no one to bring it in. \"Two weeks,\" says {name}. \"Three at the most. Then I come back. I swear it on my mother.\"",
		"choices": [
			{"text": "Go, with our blessing.", "outcomes": [
				{"text": "{name} is gone before the sun is up, with a sack of bread and a borrowed cloak.",
					"effects": [["leave", 15, 20, "harvest", 80], ["mood_all", 2]]},
			]},
			{"text": "Send money home instead (40 gold).", "cost": 40, "outcomes": [
				{"chance": 70, "text": "{name} turns the purse over in both hands. \"It'll hire two pairs of hands. It's not the same. But thank you.\"",
					"effects": [["gold", -40], ["mood", 6]]},
				{"chance": 30, "text": "\"Money doesn't cut wheat,\" {name} says, and gives it back.",
					"effects": [["mood", -6]]},
			]},
			{"text": "We need every blade. Refuse.", "outcomes": [
				{"text": "{name} folds the letter very small and puts it away, and does not look at you again that night.",
					"effects": [["mood", -18], ["mood_all", -2]]},
			]},
		],
	},
	"camp_desertion": {
		"place": ["camp", "road"], "cooldown": 5, "weight": 3.0, "needs": {"members": 2},
		"who": {"mood_below": 20, "pick": "lowest_mood"},  # 20: below Unhappy, Ready to quit (Mood.LEVELS)
		"title": "In the grey before dawn",
		"text": "The sentry catches {name} in the grey before dawn, pack on back, halfway to the trees. {name} does not run.\n\"I'm done,\" {name} says, tired more than angry. \"Pay that doesn't come, roads that don't end. Let me go.\"",
		"choices": [
			{"text": "Offer more pay: {raise} more a day, from today.", "outcomes": [
				{"chance": 80, "chance_if": {"greedy": 95}, "text": "{name} stops. Thinks. Takes the pack off.",
					"effects": [["wage"], ["mood", 30]]},
				{"chance": 20, "chance_if": {"greedy": 5}, "text": "\"It isn't the money,\" {name} says, and goes.",
					"effects": [["desert"]]},
			]},
			{"text": "Put a bonus of {bonus} gold in their hand now.", "cost": "bonus", "outcomes": [
				{"chance": 65, "chance_if": {"greedy": 90}, "text": "The coins go into {name}'s belt, and {name} comes back to the fire.",
					"effects": [["gold_var", "bonus", -1], ["mood", 22]]},
				{"chance": 35, "chance_if": {"greedy": 10}, "text": "{name} takes the coins, and stays, and is still sullen about it.",
					"effects": [["gold_var", "bonus", -1], ["mood", 10]]},
			]},
			{"text": "Remind them what they swore, and who they would leave behind.", "outcomes": [
				{"chance": 45, "chance_if": {"brave": 70, "greedy": 25}, "text": "{name} looks back at the sleeping shapes around the fire for a long time. Then {name} walks back and lies down among them.",
					"effects": [["mood", 20]]},
				{"chance": 55, "chance_if": {"brave": 30, "greedy": 75}, "text": "\"They'll manage,\" says {name}, and is gone.",
					"effects": [["desert"]]},
			]},
			{"text": "Threaten them: deserters hang.", "outcomes": [
				{"chance": 60, "chance_if": {"craven": 85, "nervous": 85, "brave": 15, "hot_headed": 15}, "text": "{name} goes white, and stays. The others heard.",
					"effects": [["mood", 10], ["mood_others", -3]]},
				{"chance": 40, "chance_if": {"craven": 15, "nervous": 15, "brave": 85, "hot_headed": 85}, "text": "{name} laughs in your face and walks into the trees. Nobody follows.",
					"effects": [["desert"], ["mood_others", -3]]},
			]},
			{"text": "Let them go, with the {bonus} gold they are owed.", "outcomes": [
				{"text": "{name} takes the purse, and your hand. \"You were fair. Mostly.\"",
					"effects": [["gold_var", "bonus", -1], ["flag", "parted_good"], ["desert"], ["mood_others", 2]]},
			]},
		],
	},
	"town_sweetheart": {
		"place": "town", "cooldown": 40, "weight": 0.5, "once_each": true, "needs": {"kinds": ["village", "town"], "visited": true},
		"who": {"mood_from": 40},
		"title": "Someone in {settlement}",
		"text": "It turns out {name} has been finding reasons to come back to {settlement} for a while now. Today {name} comes to you with a face scrubbed clean and says it straight: there is someone here. They want to marry. {name} wants to stay.",
		"choices": [
			{"text": "Give them your blessing.", "outcomes": [
				{"text": "Half the village comes to the wedding. The company drinks to {name}'s health, and marches on one blade short.",
					"effects": [["leave", 30, 45, "married", 70], ["mood_all", 3], ["rep", 5]]},
			]},
			{"text": "Pay for a wedding feast (40 gold), and ask {name} to stay on.", "cost": 40, "outcomes": [
				{"chance": 50, "text": "The feast goes on till dawn. In the morning {name} shoulders a pack after all: \"They'll wait for me. I'll come back to them between contracts.\"",
					"effects": [["gold", -40], ["mood_all", 6], ["mood", 25], ["rep", 6]]},
				{"chance": 50, "text": "The feast is a good one. In the morning {name} is not at the gate.",
					"effects": [["gold", -40], ["mood_all", 6], ["leave", 30, 45, "married", 70], ["rep", 8]]},
			]},
			{"text": "Refuse: the company needs {name}.", "outcomes": [
				{"text": "{name} stands very still, then nods once. That night {name} drinks alone.",
					"effects": [["mood", -25]]},
			]},
			{"text": "{name2} weds them at the village shrine.", "needs": {"background": ["monk"]}, "distinct": true, "outcomes": [
				{"chance": 65, "text": "{name2} says the old words, and asks for nothing. After, {name} takes {name2} aside: \"I'll come back to them between contracts. Tell the captain.\"",
					"effects": [["mood", 25], ["mood", 4, "name2"], ["mood_all", 4]]},
				{"chance": 35, "text": "{name2} says the old words, and asks for nothing. In the morning {name} is not at the gate.",
					"effects": [["leave", 30, 45, "married", 70], ["mood_all", 3], ["rep", 5]]},
			]},
		],
	},
	"town_old_crime": {
		"place": "town", "cooldown": 40, "once_each": true, "needs": {"not_start": true},
		"who": {"background": ["thief", "raider", "deserter", "poacher"]}, "crimes": true,
		"title": "An old crime",
		"text": "A man in the square stops dead, stares at {name}, and starts to shout. {crime} The watch comes at a trot. A crowd gathers. Everyone is looking at you.",
		"choices": CRIME_CHOICES + [
			{"text": "{name2} picks the story apart.", "needs": {"trait": ["bright"]}, "distinct": true, "outcomes": [
				{"chance": 60, "text": "{name2} asks the man three questions. The winter was the wrong winter, the town the wrong town. The crowd starts to laugh, at him.",
					"effects": [["mood", 10], ["mood", 4, "name2"]]},
				{"chance": 40, "text": "The crowd is not in the mood for clever talk.",
					"effects": [], "page": {"choices": CRIME_CHOICES}},
			]},
		],
	},
	"town_challenge": {
		"place": "town", "cooldown": 30, "needs": {"kinds": ["town", "city"]}, "who": "best_attack",
		"recruit": ["sellsword", "pit_fighter", "squire"],
		"title": "The challenge",
		"text": "In the square, a stranger in a battered gambeson stands on an upturned barrel and calls out to the company. {recruit} will sign with any company in the land: any company whose best can beat {r:him|her} with blunt steel, here, in front of everyone. A crowd is already gathering.",
		"choices": [
			{"text": "Send in {name}, the company's best blade.", "outcomes": [
				{"chance_vs": ["melee_skill", 0], "text": "{name} takes a blow on the shoulder, gives one back on the helm, and {recruit} sits down in the mud, laughing. \"Done. Where do I sign?\"",
					"effects": [["hire", "free"], ["xp", 40], ["mood", 6], ["mood_all", 2]]},
				{"text": "It is over quickly, and not the way anyone in the company hoped. {recruit} helps {name} up, bows to the crowd, and walks off.",
					"effects": [["injury", "swollen_eye"], ["mood", -6]]},
			]},
			{"text": "{name2} steps into the ring.", "needs": {"background": ["pit_fighter"]}, "distinct": true, "outcomes": [
				{"chance_vs": ["melee_skill", 10], "text": "{name2} fights dirty, the way the pits teach, and {recruit} ends up in the mud, laughing. \"Done. Where do I sign?\" The crowd loved it.",
					"effects": [["hire", "free"], ["xp", 40, "name2"], ["mood", 6, "name2"], ["mood_all", 2], ["rep", 3]]},
				{"text": "It is over quickly, and not the way anyone in the company hoped. {recruit} helps {name2} up, bows to the crowd, and walks off.",
					"effects": [["injury", "swollen_eye", "name2"], ["mood", -6, "name2"]]},
			]},
			{"text": "{name3} trots into the ring: nobody said it had to be on two legs.", "needs": {"race": ["centaur"]}, "as": "name3", "distinct": true, "outcomes": [
				{"chance_vs": ["melee_skill", 10], "text": "{recruit} has never fought anyone with four hooves, and it shows. The crowd roars. \"Done. Where do I sign?\"",
					"effects": [["hire", "free"], ["xp", 40, "name3"], ["mood", 6, "name3"], ["mood_all", 2], ["rep", 3]]},
				{"text": "{recruit} ducks under the hooves and taps {name3} on the flank with the flat of the blade. The crowd roars anyway.",
					"effects": [["mood", -4, "name3"], ["rep", 3]]},
			]},
			{"text": "Offer {r:him|her} coin instead ({price} gold).", "cost": "price", "outcomes": [
				{"chance": 40, "text": "{recruit} shrugs. \"Silver spends the same.\"",
					"effects": [["hire", "price"]]},
				{"chance": 60, "text": "\"I said steel, not silver.\" {recruit} jumps down and walks off into the crowd.",
					"effects": []},
			]},
			{"text": "Walk on.", "outcomes": [
				{"text": "Behind the company, someone in the crowd jeers.", "effects": []},
			]},
		],
	},
	"camp_alp": {
		"place": "camp", "cooldown": 30, "needs": {"region": ["heartlands"]},
		"title": "The Alp",
		"text": "{name} is groaning in sleep, then choking. For a moment, by the embers, the sentry sees it: something small and grey squatting on {name}'s chest, grinning, heavy as a millstone. Then it is only shadow, and {name} still cannot wake.",
		"choices": [
			{"text": "Shake {name} awake, and keep the fire high till dawn.", "outcomes": [
				{"text": "{name} comes up gasping and will not sleep again. Neither will anyone else.",
					"effects": [["mood", -4], ["mood_others", -1]]},
			]},
			{"text": "Leave it. It's only a dream.", "outcomes": [
				{"chance": 60, "chance_if": {"brave": 80, "nervous": 40}, "text": "{name} wakes at dawn grey and shaking, and says nothing about it.",
					"effects": [["mood", -12]]},
				{"chance": 40, "chance_if": {"brave": 20, "nervous": 60}, "text": "{name} wakes at dawn, and is not quite the same after.",
					"effects": [["mood", -12], ["trait", "nervous"]]},
			]},
			{"text": "{name2} prays over {name}.", "needs": {"background": ["monk"]}, "distinct": true, "outcomes": [
				{"text": "Something hisses in the dark beyond the fire. {name} sighs and sleeps like a child.",
					"effects": [["mood", 2], ["mood", 4, "name2"], ["mood_all", 2]]},
			]},
			{"text": "{name3} knows the old ways: a knife under the head, a broom across the threshold.", "needs": {"background": ["gravedigger"]}, "as": "name3", "distinct": true, "outcomes": [
				{"chance": 85, "text": "There is no threshold, so {name3} lays a spear across the way into the camp. It works.",
					"effects": [["mood_all", 2]]},
				{"chance": 15, "text": "The Alp, it seems, has never heard of the old ways.",
					"effects": [["mood", -8]]},
			]},
			{"text": "{name4} sings the old ward-song of the forest folk.", "needs": {"race": ["elf"]}, "as": "name4", "distinct": true, "outcomes": [
				{"text": "The song is low and strange, and the weight lifts from {name}'s chest. Nobody asks {name4} what the words meant.",
					"effects": [["mood", 2], ["mood", 3, "name4"]]},
			]},
		],
	},
	"camp_old_wound": {
		"place": "camp", "cooldown": 30, "needs": {"terrain": ["snow", "hills"]},
		"who": {"any_of": [{"level_from": 4}, {"background": ["retired_mercenary", "sellsword", "militiaman", "raider", "pit_fighter"]}]},
		"title": "The old wound",
		"text": "The cold has got into {name}'s old wound, the one from before the company. {name} says nothing about it, but walks like someone twice that age, and winces at every step.",
		"choices": [
			{"text": "Rest a day: the march can wait.", "outcomes": [
				{"text": "A day by the fire, a hot stone wrapped in a cloth. By evening {name} can walk again.",
					"effects": [["time", 1.0], ["mood", 4]]},
			]},
			{"text": "March on; it'll loosen up.", "outcomes": [
				{"chance": 55, "chance_if": {"tough": 25}, "text": "It does not loosen up.",
					"effects": [["injury", "wounded_leg"]]},
				{"chance": 45, "chance_if": {"tough": 75}, "text": "By noon it has, more or less.",
					"effects": [["mood", -3]]},
			]},
			{"text": "{name2} has a salve, and a prayer to go with it.", "needs": {"background": ["monk"]}, "distinct": true, "outcomes": [
				{"text": "The salve stinks of goose fat and something worse. It works.",
					"effects": [["mood", 3]]},
			]},
			{"text": "{name3} brings out a stone jar of something that smells of tar.", "needs": {"race": ["dwarf"]}, "as": "name3", "distinct": true, "outcomes": [
				{"text": "It burns like fire. {name} howls, then admits it helps. {name3} looks very pleased.",
					"effects": [["mood", 2], ["mood", 3, "name3"]]},
			]},
		],
	},
	"camp_bad_meat": {
		"place": "camp", "cooldown": 30, "needs": {"members": 4},
		"title": "Bad meat",
		"text": "The salt pork from the last market has turned a colour that salt pork should not be. It is all the meat the company has, and everyone is hungry.",
		"choices": [
			{"text": "Boil it hard and eat it anyway.", "outcomes": [
				{"chance": 40, "text": "It tastes as bad as it looks, but nobody falls ill.",
					"effects": [["mood_all", -1]]},
				{"chance": 60, "text": "By midnight half the camp is in the bushes.",
					"effects": [["hurt_some", 0.33, 2, 4], ["time", 0.5], ["mood_all", -5]]},
			]},
			{"text": "Throw it out, and go to sleep hungry.", "outcomes": [
				{"text": "Nobody sleeps well on an empty belly, but everyone wakes up.",
					"effects": [["mood_all", -4]]},
			]},
			{"text": "{name2} has kept something back.", "needs": {"trait": ["frugal"]}, "outcomes": [
				{"text": "Out of {name2}'s pack come a hard cheese, half a sausage and the last good bread, saved for a day like this.",
					"effects": [["mood_all", 2], ["mood", 3, "name2"]]},
			]},
			{"text": "{name3} goes out for fresh meat.", "needs": {"background": ["hunter", "poacher"]}, "as": "name3", "outcomes": [
				{"text": "An hour after dark {name3} is back with a pair of hares, and the pork goes to the crows.",
					"effects": [["time", 0.2], ["mood_all", 3]]},
			]},
			{"text": "{name4} says dwarves have eaten worse in the mines.", "needs": {"race": ["dwarf"]}, "as": "name4", "outcomes": [
				{"chance": 80, "text": "{name4} eats a whole slab, to prove it, while the others watch. The others go to sleep hungry, but laughing.",
					"effects": [["mood_all", 1]]},
				{"chance": 20, "text": "{name4} eats a whole slab, to prove it, and spends the night proving something else. The others go to sleep hungry, but laughing.",
					"effects": [["mood_all", 1], ["hurt", 0.33, "name4"]]},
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
## leagues; it becomes the event's settlement); step 15c: "members" (at least so many in the company), "region"
## (the region the company is in: heartlands, north, west, east, south, desert), "visited" (the settlement entered
## was visited before this visit), "not_start" (not the settlement the campaign started from). An event about
## someone ("who" a filter) holds only when someone fits.
static func holds(id: String, ctx: Dictionary) -> bool:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty() or Game.company.is_empty() or Game.world == null:
		return false
	var world: WorldState = Game.world
	var cell := world.world_to_cell(world.player_pos)
	var town: Town = ctx.get("town")
	if e.get("who") is Dictionary and _candidates(id, e["who"]).is_empty():
		return false
	if e.has("who2") and Game.company.size() < 2:
		return false
	for key in e.get("needs", {}):
		var want = e["needs"][key]
		match key:
			"members":
				if Game.company.size() < int(want):
					return false
			"region":
				if not want.has(_region_key(world.region_at(cell))):
					return false
			"visited":
				if town == null or int(Game.town_visits.get(town.id, 0)) < 2:
					return false
			"not_start":
				if town == null or world.towns.is_empty() or town == world.towns[0]:
					return false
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
		if not places_of(id).has(place):
			continue
		var last := int(Game.event_days.get(id, -9999))
		if Game.day() - last < int(EVENTS[id].get("cooldown", 30)):
			continue
		if holds(id, ctx):
			out.append(id)
	return out


## The places an event can come at ("place": one, or a list).
static func places_of(id: String) -> Array:
	var p = EVENTS.get(id, {}).get("place", "")
	return p if p is Array else [str(p)]


## Starts an event: picks who it is about and its hidden state. Returns the running event ({} if it cannot run):
## "id", "name" (the member it is about), "name2" ("who2"), "town_id", "state", "choices" (the choices shown now: the
## event's, or a second page's), "text" (what the page says), "ctx", "amounts" (see _amounts()), and when the event
## has them "recruit" (a stranger, a Combatant) and "crime".
static func start(id: String, ctx: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty() or Game.company.is_empty():
		return {}
	var town: Town = ctx.get("town")
	if e.get("needs", {}).has("village"):
		town = village_near(float(e["needs"]["village"]))
	if town == null and Game.world != null:
		town = Game.nearest_town(Game.world.player_pos)
	var who: Combatant = null
	if e.get("who") is Dictionary:
		var fits := _candidates(id, e["who"])
		if fits.is_empty():
			return {}
		who = _best(fits, func(m): return -m.mood) if str(e["who"].get("pick", "")) == "lowest_mood" \
			else fits[rng.randi() % fits.size()]
	else:
		who = _pick_who(str(e.get("who", "random")), rng)
	var state := ""
	if e.has("states"):
		state = _weighted(e["states"], rng)
	var ev := {
		"id": id, "name": who.display_name, "town_id": town.id if town != null else -1, "state": state,
		"choices": [], "text": str(e["text"]), "ctx": {"faction": ctx.get("faction", ""), "loot": ctx.get("loot", 0)},
	}
	if str(e.get("who2", "")) == "other":
		var others: Array = Game.company.filter(func(m): return m != who)
		if others.is_empty():
			return {}
		ev["name2"] = others[rng.randi() % others.size()].display_name
	if e.has("recruit"):
		ev["recruit"] = make_stranger(e["recruit"], rng)
	if e.get("crimes", false):
		ev["crime"] = str(CRIMES.get(who.background_id, CRIMES["thief"]))
	ev["amounts"] = _amounts(ev)
	ev["choices"] = open_choices(e["choices"], ev)
	return ev


## A stranger an event brings ({recruit}): made like a tavern recruit of one of these backgrounds, at a level near
## the company's best.
static func make_stranger(backgrounds: Array, rng: RandomNumberGenerator) -> Combatant:
	var r := Combatant.create_recruit(str(backgrounds[rng.randi() % backgrounds.size()]), rng)
	var best := 1
	for m in Game.company:
		best = maxi(best, m.level)
	var target := maxi(1, best - rng.randi_range(0, 1))
	var guard := 0
	while r.level < target and guard < 20:
		r.gain_xp(maxi(1, GameData.XP_FOR_LEVEL[mini(r.level + 1, GameData.XP_FOR_LEVEL.size() - 1)] - r.xp), rng)
		guard += 1
	return r


## The worked-out amounts of a running event, for its texts and costs: {raise} (a quarter more of {name}'s wage a
## day, at least 2), {bonus} (a week of {name}'s wage), {fine} (what an accuser takes to go away: 30, and 10 for each
## level of {name}), {price} (what {recruit} asks to sign, as in a tavern).
static func _amounts(ev: Dictionary) -> Dictionary:
	var m := member(ev)
	var wage := m.wage if m != null else 5
	var out := {"raise": maxi(2, ceili(wage / 4.0)), "bonus": wage * 7,
		"fine": 30 + 10 * (m.level if m != null else 1), "price": 0}
	var r = ev.get("recruit")
	if r is Combatant:
		out["price"] = r.hire_price
	return out


## What a choice costs in gold (a number, or the name of an amount), 0 for most.
static func cost_of(choice: Dictionary, ev: Dictionary) -> int:
	var c = choice.get("cost", 0)
	if c is String:
		return int(ev.get("amounts", {}).get(c, 0))
	return int(c)


## The members an event about someone ("who" a filter) could be about: those who fit and, for a "once_each" event,
## have not had it yet.
static func _candidates(id: String, filter: Dictionary) -> Array:
	var done: Array = Game.event_people.get(id, []) if EVENTS.get(id, {}).get("once_each", false) else []
	return Game.company.filter(func(m): return _fits(m, filter) and not done.has(m.display_name))


## Does a member fit a "who" filter? "background" (one of these), "joined" (days with the company at least),
## "mood_below", "mood_from", "level_from", "any_of" (a list of filters, one is enough). "pick" says who is taken
## among those who fit (see start()), not who fits.
static func _fits(m: Combatant, filter: Dictionary) -> bool:
	for key in filter:
		var want = filter[key]
		match key:
			"background":
				if not want.has(m.background_id):
					return false
			"joined":
				if Game.day() - m.joined_day < int(want):
					return false
			"mood_below":
				if m.mood >= int(want):
					return false
			"mood_from":
				if m.mood < int(want):
					return false
			"level_from":
				if m.level < int(want):
					return false
			"any_of":
				if not want.any(func(f): return _fits(m, f)):
					return false
	return true


## The choices of a page that can be shown (step 15c): a choice that "needs" someone of a background, trait or race
## shows only when a member has one, and that member fills the choice's slot ("as", {name2} unless said): someone the
## event does not name yet if there is one, else anyone ("distinct": only someone new). Each shown choice keeps who
## it is about ("_who") and what opened it ("_label": [kind, id]), for its button.
static func open_choices(choices: Array, ev: Dictionary) -> Array:
	var out: Array = []
	for c in choices:
		var choice: Dictionary = c
		if cost_of(choice, ev) > Game.gold:
			continue  # the company cannot pay for it: not shown
		if not choice.has("needs"):
			out.append(choice)
			continue
		var slot := str(choice.get("as", "name2"))
		var named: Array = SLOTS.map(func(s): return str(ev.get(s, ""))).filter(func(n): return n != "")
		var picked: Combatant = null
		var label: Array = []
		for fresh in [true, false]:
			if picked != null or (not fresh and choice.get("distinct", false)):
				break
			for m in Game.company:
				var merc: Combatant = m
				if fresh and named.has(merc.display_name):
					continue
				var why := qualifies(merc, choice["needs"])
				if not why.is_empty():
					picked = merc
					label = why
					break
		if picked == null:
			continue
		ev[slot] = picked.display_name
		var shown := choice.duplicate()
		shown["_who"] = slot
		shown["_label"] = label
		out.append(shown)
	return out


## What opens a choice to this member: [kind, id] of the first background, trait or race of "needs" they have, or [].
static func qualifies(m: Combatant, needs: Dictionary) -> Array:
	if needs.get("background", []).has(m.background_id):
		return ["background", m.background_id]
	for t in needs.get("trait", []):
		if m.has_trait(str(t)):
			return ["trait", str(t)]
	if needs.get("race", []).has(m.race_id):
		return ["race", m.race_id]
	return []


## A choice's button label, "[Hunter] ", in the member's form ("[Caçadora] "), or "" for a choice anyone can take.
static func choice_label(choice: Dictionary, ev: Dictionary) -> String:
	var label: Array = choice.get("_label", [])
	if label.is_empty():
		return ""
	var m := member(ev, str(choice.get("_who", "name2")))
	var female := m != null and m.is_female()
	var word := ""
	match str(label[0]):
		"background":
			word = GameData.background_name(str(label[1]), female)
		"trait":
			word = GameData.trait_name(str(label[1]), female)
		"race":
			word = Loc.tg(str(GameData.race(str(label[1]))["name"]), female)
	return "[%s] " % word


## The settlement of a running event.
static func town_of(ev: Dictionary) -> Town:
	var id := int(ev.get("town_id", -1))
	if Game.world == null:
		return null
	for t in Game.world.towns:
		if t.id == id:
			return t
	return null


## The member a running event is about: in the company, away (sent off by this very outcome), or just gone for good
## ("_gone": a deserter, so the outcome's last effects still know who it was).
static func member(ev: Dictionary, key := "name") -> Combatant:
	var name := str(ev.get(key, ""))
	for m in Game.company:
		if m.display_name == name:
			return m
	for a in Game.away:
		if a["member"].display_name == name:
			return a["member"]
	var gone = ev.get("_gone")
	if gone is Combatant and gone.display_name == name:
		return gone
	return null


static func title(ev: Dictionary) -> String:
	return fill(Loc.t(str(EVENTS[ev["id"]]["title"])), ev)


## The page's text, in the language played, with the names filled in.
static func page_text(ev: Dictionary) -> String:
	return fill(Loc.t(str(ev["text"])), ev)


## The choices shown now (their texts, filled in).
static func choice_texts(ev: Dictionary) -> Array:
	return ev["choices"].map(func(c): return choice_label(c, ev) + fill(Loc.t(str(c["text"])), ev))


## Fills {name} (and {name2} to {name4}, the other members a choice is about), {settlement}, {house} (its house),
## {crime} (what an accuser shouts), {recruit} (the stranger) and the amounts ({raise}, {bonus}, {fine}, {price});
## {o|a} takes {name}'s sex, {2:o|a} {name2}'s and so on, {r:o|a} the stranger's.
static func fill(text: String, ev: Dictionary) -> String:
	var town := town_of(ev)
	if ev.has("crime"):
		text = text.replace("{crime}", Loc.t(str(ev["crime"])))
	for slot in SLOTS:
		text = text.replace("{%s}" % slot, str(ev.get(slot, "")))
	text = text.replace("{settlement}", town.display_name if town != null else Loc.t("the nearest settlement"))
	var house: NobleHouse = null
	if town != null and town.house_id >= 0 and Game.world != null:
		house = Game.world.house_by_id(town.house_id)
	text = text.replace("{house}", house.display_name if house != null else Loc.t("the lord"))
	var stranger = ev.get("recruit")
	if stranger is Combatant:
		text = text.replace("{recruit}", stranger.display_name)
	var amounts: Dictionary = ev.get("amounts", {})
	for key in amounts:
		text = text.replace("{%s}" % key, str(amounts[key]))
	var re := RegEx.create_from_string("\\{(?:([234r]):)?([^{}|:]*)\\|([^{}|]*)\\}")
	for found in re.search_all(text):
		var female := false
		if found.get_string(1) == "r":
			female = stranger is Combatant and stranger.is_female()
		else:
			var m := member(ev, "name" + found.get_string(1))
			female = m != null and m.is_female()
		text = text.replace(found.get_string(0), found.get_string(3) if female else found.get_string(2))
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
	ev["_as"] = str(choice.get("_who", "name"))  # whose traits and stats the outcome's chances read
	var outcome := _roll_outcome(choice["outcomes"], ev, rng)
	result["text"] = fill(Loc.t(str(outcome.get("text", ""))), ev)
	for effect in outcome.get("effects", []):
		apply(effect, ev, result, rng)
	if outcome.has("page"):
		ev["choices"] = open_choices(outcome["page"]["choices"], ev)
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
	# "chance_vs": a contest against {recruit}: the choice's member wins by their stat against the stranger's.
	var contest: Array = open.filter(func(o): return o.has("chance_vs"))
	if not contest.is_empty():
		var win := _chance_vs(contest[0]["chance_vs"], member(ev, str(ev.get("_as", "name"))), ev.get("recruit"))
		if rng.randi() % 100 < win:
			return contest[0]
		var others: Array = open.filter(func(o): return not o.has("chance_vs"))
		return others[0] if not others.is_empty() else contest[0]
	var weights := {}
	for i in open.size():
		weights[i] = _chance_of(open[i], ev)
	return open[int(_weighted(weights, rng))]


## An outcome's weight: its "chance", or the first of its "chance_if" that holds: {trait: weight} when the choice's
## member has that trait, "pair:trait" when {name} or {name2} has it.
static func _chance_of(outcome: Dictionary, ev: Dictionary) -> int:
	var by: Dictionary = outcome.get("chance_if", {})
	var m := member(ev, str(ev.get("_as", "name")))
	for key in by:
		var k := str(key)
		if k.begins_with("pair:"):
			var t := k.substr(5)
			var a := member(ev)
			var b := member(ev, "name2")
			if (a != null and a.has_trait(t)) or (b != null and b.has_trait(t)):
				return int(by[key])
		elif m != null and m.has_trait(k):
			return int(by[key])
	return int(outcome.get("chance", 1))


## A contest against the stranger, in %: 50, and 2 for each point of the stat ("spec": [stat, shift]) the member has
## over them, kept between 15 and 85.
static func _chance_vs(spec: Array, m: Combatant, stranger) -> int:
	if m == null or not stranger is Combatant:
		return 50
	var mine := int(m.get(str(spec[0]))) + int(spec[1])
	var theirs := int(stranger.get(str(spec[0])))
	return clampi(50 + 2 * (mine - theirs), 15, 85)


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
## the battle just won). Step 15c: "mood_others" (everyone but {name}), "gold_var" (an amount, times a sign), "wage"
## ({name}'s wage up by {raise}), "trait" (gained; one it clashes with goes, a race trait never), "leave" (days from,
## to, why, mood on coming back: away, kept, see Game.send_away), "desert" (gone for good, with what they wear),
## "flag" (a mark for later, with {name}), "hire" ({recruit} joins, "free" or for their "price"), "hurt" (a share of
## the Health, {name} or a slot), "hurt_some" (a share, from and to how many members).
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
			# A third word: only when {name} has that background (a deserter's house remembers).
			if effect.size() > 2 and (m == null or m.background_id != str(effect[2])):
				return
			if town != null and town.house_id >= 0:
				var house := Game.world.house_by_id(town.house_id)
				Game.change_reputation(town, 0, int(effect[1]), Loc.t("an event"))
				if house != null:
					lines.append(Loc.t("Reputation with %s: %+d") % [house.display_name, int(effect[1])])
		"glory":
			Game.add_glory(int(effect[1]))
			lines.append(Loc.t("Glory +%d") % int(effect[1]))
		"mood":
			var who := _target(effect, 2, ev)
			if who != null:
				var moved := who.change_mood(int(effect[1]))
				lines.append(Loc.t("%s: mood %+d") % [who.display_name, moved])
		"mood_young":
			for c in Game.company:
				if c.level <= int(effect[2]):
					c.change_mood(int(effect[1]))
			lines.append(Loc.t("Mood of those of level %d or less: %+d") % [int(effect[2]), int(effect[1])])
		"mood_all":
			for c in Game.company:
				c.change_mood(int(effect[1]))
			lines.append(Loc.t("Everyone's mood: %+d") % int(effect[1]))
		"mood_others":
			for c in Game.company:
				if c != m:
					c.change_mood(int(effect[1]))
			lines.append(Loc.t("Everyone else's mood: %+d") % int(effect[1]))
		"gold_var":
			_gold(int(ev.get("amounts", {}).get(str(effect[1]), 0)) * int(effect[2]), lines)
		"wage":
			if m != null:
				var raise := int(ev.get("amounts", {}).get("raise", 2))
				m.wage += raise
				lines.append(Loc.t("%s: wage %+d a day (now %d)") % [m.display_name, raise, m.wage])
		"trait":
			var who := _target(effect, 2, ev)
			if who != null:
				var dropped := who.gain_trait(str(effect[1]))
				if who.has_trait(str(effect[1])):
					lines.append(Loc.t("%s gains the trait %s") % [who.display_name, GameData.trait_name(str(effect[1]), who.is_female())])
				for t in dropped:
					lines.append(Loc.t("%s loses the trait %s") % [who.display_name, GameData.trait_name(str(t), who.is_female())])
		"leave":
			# [leave, min days, max days, why, mood on coming back]: kept with their gear, level and skills.
			if m != null:
				var days := rng.randi_range(int(effect[1]), int(effect[2]))
				Game.send_away(m, days, str(effect[3]), int(effect[4]))
				lines.append(Loc.t("%s leaves the company for %d days") % [m.display_name, days])
		"desert":
			if m != null:
				ev["_gone"] = m
				Game.lose_member(m)
				lines.append(Loc.t("%s leaves the company for good") % m.display_name)
		"flag":
			var key := str(effect[1]) + (":" + m.display_name if m != null else "")
			Game.flags[key] = Game.day()
		"hire":
			var stranger = ev.get("recruit")
			if not stranger is Combatant:
				return
			if Game.company.size() >= Game.MAX_COMPANY:
				lines.append(Loc.t("The company is full: nobody can join."))
				return
			if str(effect[1]) == "price":
				_gold(-stranger.hire_price, lines)
			Game.join_company(stranger)
			lines.append(Loc.t("%s (%s) joins the company") % [stranger.display_name, stranger.full_title()])
		"hurt":
			var who := _target(effect, 2, ev)
			if who != null:
				_hurt(who, float(effect[1]), lines)
		"hurt_some":
			var pool: Array = Game.company.duplicate()
			var count := rng.randi_range(int(effect[2]), int(effect[3]))
			for i in mini(count, pool.size()):
				_hurt(pool.pop_at(rng.randi() % pool.size()), float(effect[1]), lines)
		"xp":
			var who := _target(effect, 2, ev)
			if who != null:
				_xp(who, int(effect[1]), lines, rng)
		"xp_young":
			for c in Game.company:
				if c.level <= int(effect[2]):
					_xp(c, int(effect[1]), lines, rng)
		"injury":
			var who := _target(effect, 2, ev)
			if who != null:
				_injure(who, str(effect[1]), lines, rng)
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
				Game.join_company(r)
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
		"reveal_party":
			var party := _nearest_party()
			if party != null:
				var where := Game.direction_text(Game.world.player_pos, party.pos)
				var what := Loc.t("%s: %s, %s") % [party.display_name, party.strength_name().to_lower(), where]
				result["reveal"] = {"pos": party.pos, "what": party.display_name}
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


## Takes that share of their Health (never below 1): sickness, not an injury; it heals as wounds do.
static func _hurt(m: Combatant, share: float, lines: Array) -> void:
	var lost := mini(maxi(1, roundi(m.max_hp * share)), m.hp - 1)
	if lost <= 0:
		return
	m.hp -= lost
	lines.append(Loc.t("%s: %d Health lost") % [m.display_name, lost])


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

## Who {name} is: "random", "lowest_resolve", "best_aim", "best_health", "best_attack", "veteran" (the highest level)
## or "hot_headed_first" (a Hot-headed member if there is one, else anyone).
static func _pick_who(rule: String, rng: RandomNumberGenerator) -> Combatant:
	var people: Array = Game.company
	match rule:
		"best_attack":
			return _best(people, func(m): return m.melee_skill)
		"hot_headed_first":
			var hot: Array = people.filter(func(m): return m.has_trait("hot_headed"))
			if not hot.is_empty():
				return hot[rng.randi() % hot.size()]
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


## Who an effect is about: the member in the slot at "at" ("name2"...), if the effect names one; else {name}.
static func _target(effect: Array, at: int, ev: Dictionary) -> Combatant:
	if effect.size() > at and SLOTS.has(str(effect[at])):
		return member(ev, str(effect[at]))
	return member(ev)


## The nearest warband on the map, or null.
static func _nearest_party() -> EnemyParty:
	var best: EnemyParty = null
	var best_d := INF
	for p in Game.world.parties:
		var party: EnemyParty = p
		var d := Game.world.player_pos.distance_to(party.pos)
		if d < best_d:
			best = party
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
	var out: Array = CRIMES.values().duplicate()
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
