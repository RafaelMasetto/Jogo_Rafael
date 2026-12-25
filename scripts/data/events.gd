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
## Pictures: an event shows the one named after it. "pictures" ({state: name}) is another for a hidden state it opens on, and an
## outcome's "picture" one for the scene it leads to, kept on the pages after it (see picture()).
## Worked-out amounts, filled in texts as {raise}, {bonus}, {fine} and {price} (see _amounts()).

## The clock: no event within MIN_GAP days of the last one; after that, the chance of one on the road or at camp
## grows by RATE_PER_DAY each day (per day of travel). A settlement or a battle won rolls PLACE_CHANCE.
const MIN_GAP := 1.0
const RATE_PER_DAY := 0.5
const PLACE_CHANCE := 0.25
## A fight's enemies come at this strength (for the loot and the Glory).
const FIGHT_TIER := 1

const PLACES := ["road", "camp", "town", "battle"]
## Step 15d: what a smith's reforging makes of a weapon (the better one of its family).
const REFORGE := {
	"rusted_sword": "sword", "sword": "broadsword", "old_spear": "spear", "goblin_spear": "spear",
	"spear": "war_spear", "cleaver": "axe", "axe": "war_axe", "bearded_axe": "war_axe",
}
## Step 15d: the plain weapon of each family (a second blade from the leftover ore).
const PLAIN_WEAPON := {"sword": "sword", "spear": "spear", "axe": "axe"}
## Step 15d: why someone was away -> the event of their return (instead of the plain one).
const RETURNS := {"harvest": "return_harvest", "married": "return_married", "held": "return_held",
	"training": "return_training", "hunt": "return_hunt"}
## A kept deserter can turn up again from this many days after leaving (to Game.KEPT_DAYS).
const KEPT_FROM := 20
## Step 15e: walking with pilgrims (the "escort" effect): the flag that marks it, the pace while it lasts, and what
## arriving at their settlement brings.
const ESCORT_FLAG := "pilgrims"
const ESCORT_PACE := 0.67
const ESCORT_REP := 8
const ESCORT_MOOD := 3
## A chain's flag must be this many days old before its next link comes (unless the event says otherwise).
const FLAG_DAYS := 3
## The slots a member can fill in an event's texts.
const SLOTS := ["name", "name2", "name3", "name4"]

## An old crime (town_old_crime): what the accuser shouts, by {name}'s background.
const CRIMES := {
	"thief": "\"That's the one who cleaned out my shop, three winters back!\"",
	"reaver": "\"That one burned my brother's farm! I'd know that face in my grave!\"",
	"turncloak": "\"A deserter from {house}'s levy! There's a price on that head!\"",
	"trapper": "\"That's who took the lord's deer and let my boy hang for it!\"",
}
## Its first three choices, again on the page after a failed clever word.
const CRIME_CHOICES := [
	{"text": "Hand {name} over to the watch.", "outcomes": [
		{"text": "The watch takes {name} away. The crowd cheers. Nobody in the company cheers.",
			"effects": [["leave", 10, 20, "held", 10], ["rep", 8], ["rep_house", 5, "turncloak"], ["mood_others", -6]]},
	]},
	{"text": "Pay the man off ({fine} gold).", "cost": "fine", "outcomes": [
		{"chance": 70, "text": "The man weighs the purse, spits, and goes. The watch shrugs.",
			"effects": [["gold_var", "fine", -1], ["rep", -2], ["mood", 8]]},
		{"chance": 30, "text": "He takes the coin, and tells the whole tavern about it that night.",
			"effects": [["gold_var", "fine", -1], ["rep", -6], ["mood", 8]]},
	]},
	{"text": "Stand by {name}: the company answers for its own.", "outcomes": [
		{"text": "The company closes ranks around {name}. The watch looks at the company's steel and decides it is not paid enough.",
			"effects": [["rep", -10], ["rep_house", -6, "turncloak"], ["mood", 15], ["mood_all", 3]]},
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
			{"text": "{name2} has a look at the axle.", "needs": {"background": ["blacksmith", "drover"]}, "outcomes": [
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
		"place": "road", "cooldown": 25, "needs": {"terrain": ["forest", "hills"], "season": ["spring", "summer", "autumn"]},
		"title": "Fresh tracks",
		"text": "Across the path, pressed deep into the mud, the hoofprints of a stag: a big one, and not long gone. A fine supper is somewhere in those trees. Among the prints, half hidden, there is something else: the mark of a boot.",
		"choices": [
			{"text": "{name2} follows the tracks.", "needs": {"background": ["hunter", "trapper"]}, "outcomes": [
				{"chance": 70, "text": "{name2} comes back at dusk with the stag across the shoulders. That night the company eats like lords.",
					"effects": [["mood_all", 6], ["xp", 20, "name2"], ["supply", "game", 15]]},
				{"chance": 30, "text": "{name2} brings back the stag, and news: the boot prints lead to a camp of armed men, not far.",
					"effects": [["mood_all", 6], ["xp", 20, "name2"], ["supply", "game", 15], ["reveal_party"]]},
			]},
			{"text": "Send two of the company after it.", "outcomes": [
				{"chance": 40, "text": "They come back with the stag, muddy and proud.", "effects": [["mood_all", 5], ["time", 0.25], ["supply", "game", 15]]},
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
			{"text": "{name2} watches the trees.", "needs": {"background": ["cliff_lookout"], "trait": ["farsighted", "keen_eyed", "sharp_eyed", "woods_wise"]}, "outcomes": [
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
				{"if": "real", "picture": "road_man_in_ditch_carter", "text": "{name2} watches the trees a long while. Nothing moves. Only a hurt man, then: a carter from {settlement}, robbed of his mule and his wages. When his wound is bound he looks at the company's weapons a long time.\n\"I can't go home with nothing,\" he says.",
					"effects": [], "page": {"choices": [
						{"text": "Take him on.", "outcomes": [
							{"text": "He limps along beside the wagon, and by evening he is telling the cook how to do his job.",
								"effects": [["recruit", "drover", "broken_ribs"]]},
						]},
						{"text": "See him to the road home.", "outcomes": [
							{"text": "He goes home with a bandaged side and a story that grows better with every mile. {settlement} will hear it.",
								"effects": [["rep", 4], ["mood_all", 2]]},
						]},
					]}},
			]},
			{"text": "Go and help him.", "outcomes": [
				{"if": "real", "picture": "road_man_in_ditch_carter", "text": "He is a carter from {settlement}, robbed of his mule and his wages. When his wound is bound he looks at the company's weapons a long time.\n\"I can't go home with nothing,\" he says.",
					"effects": [], "page": {"choices": [
						{"text": "Take him on.", "outcomes": [
							{"text": "He limps along beside the wagon, and by evening he is telling the cook how to do his job.",
								"effects": [["recruit", "drover", "broken_ribs"]]},
						]},
						{"text": "See him to the road home.", "outcomes": [
							{"text": "He goes home with a bandaged side and a story that grows better with every mile. {settlement} will hear it.",
								"effects": [["rep", 4], ["mood_all", 2]]},
						]},
					]}},
				{"if": "bait", "picture": "road_man_in_ditch_ambush", "text": "Arrows hiss out of the trees. The \"wounded\" man rolls aside with a knife in his hand.",
					"effects": [["fight", ["raider", "raider", "raider", "raider", "raider_archer", "raider_archer"], "bandits"]]},
			]},
			{"text": "Ride on.", "outcomes": [
				{"text": "The company passes by on the far side of the road. The man calls after you for a while, then stops.", "effects": []},
			]},
		],
	},
	# ---------------------------------------------------------------- at camp
	"camp_wolves": {
		"place": "camp", "cooldown": 30, "season_weight": {"winter": 2.0}, "needs": {"terrain": ["forest", "hills", "snow"], "far": 4},
		"title": "Eyes in the dark",
		"text": "Past midnight the horses start to stamp. At the edge of the firelight there are eyes, green and low, and more of them every time you count. The wolves are thin. Winter has been hard on them too.",
		"choices": [
			{"text": "{name2} knows wolves.", "needs": {"background": ["hunter", "charcoal_burner"]}, "outcomes": [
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
			{"text": "{name2} gets them up for drills instead.", "needs": {"background": ["border_veteran"]}, "outcomes": [
				{"text": "\"Stories don't block a spear,\" says {name2}, and has them on their feet with sticks until the fire dies. They hate it. They learn.",
					"effects": [["xp_young", 45, 3], ["mood_young", -2, 3], ["mood", 3, "name2"]]},
			]},
			{"text": "{name2} tells it better.", "needs": {"background": ["mummer"]}, "outcomes": [
				{"text": "{name2} plays every part: the captain, the giant, the giant's wife. By the end even the sentries have their backs to the dark, laughing.",
					"effects": [["mood_all", 5], ["mood", 3, "name2"]]},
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
					"effects": [["reveal_lair"], ["lose_supply", "bread", 1.0]]},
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
			{"text": "{name2} knows this game.", "needs": {"background": ["rat_catcher"]}, "outcomes": [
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
		"text": "The tavern goes quiet when a man the size of a door stops beside {name}'s bench. He says something about blades for hire and their mothers, loud enough for the whole room, and pours {name}'s ale onto the floor.",
		"choices": [
			{"text": "{name2} stands up.", "needs": {"background": ["fair_champion"]}, "distinct": true, "outcomes": [
				{"chance": 80, "text": "It is over in three blows, and the first two are the bully's. The room cheers, and the bets come {name2}'s way.",
					"effects": [["gold", 15], ["glory", 1], ["mood_all", 4]]},
				{"chance": 20, "text": "The bully is better than he looks. {name2} wakes up on the floor, to laughter.",
					"effects": [["injury", "concussion", "name2"], ["mood", -4, "name2"]]},
			]},
			{"text": "Everyone on their feet.", "outcomes": [
				{"chance": 60, "text": "The bully counts the company, counts again, and remembers he has somewhere to be.", "effects": [["mood_all", 2]]},
				{"chance": 40, "text": "He swings anyway, and his friends join in. By the time the watch arrives the tables are kindling.",
					"effects": [["injury_some", ["concussion", "swollen_eye", "cut_brow", "bruised_arm", "cracked_ribs"], 2], ["gold", -20], ["rep", -3]]},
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
				{"chance_from": ["max_hp", 5, {"brawny": 15}],
					"text": "{name} throws the town's champion into the straw, twice.", "effects": [["gold", 30], ["glory", 2], ["mood", 5]]},
				{"chance_from_rest": 25, "text": "The town's champion is a blacksmith, and {name} learns how an anvil feels.",
					"effects": [["injury", "cracked_ribs"]]},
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
				{"chance": 50, "text": "He talks all night: where his band keeps its camp, and how many are left there.", "effects": [["reveal_lair", "faction"], ["flag", "spared_raider"]]},
				{"chance": 30, "text": "He talks of his mother and the farm he left, and by morning he is dead.", "effects": [["mood", -2]]},
				{"chance": 20, "text": "In the morning he is gone, and so is a weapon from the stash.", "effects": [["lose_weapon"], ["flag", "spared_raider", "item"]]},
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
					"effects": [["rep", 5], ["mood_all", 5], ["supply", "bread", 10]]},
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
		"place": "camp", "cooldown": 30, "once_each": true, "needs": {"season": ["summer", "autumn"]},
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
				{"chance": 80, "chance_if": {"grasping": 95}, "text": "{name} stops. Thinks. Takes the pack off.",
					"effects": [["wage"], ["mood", 30]]},
				{"chance": 20, "chance_if": {"grasping": 5}, "text": "\"It isn't the money,\" {name} says, and goes.",
					"effects": [["desert"]]},
			]},
			{"text": "Put a bonus of {bonus} gold in their hand now.", "cost": "bonus", "outcomes": [
				{"chance": 65, "chance_if": {"grasping": 90}, "text": "The coins go into {name}'s belt, and {name} comes back to the fire.",
					"effects": [["gold_var", "bonus", -1], ["mood", 22]]},
				{"chance": 35, "chance_if": {"grasping": 10}, "text": "{name} takes the coins, and stays, and is still sullen about it.",
					"effects": [["gold_var", "bonus", -1], ["mood", 10]]},
			]},
			{"text": "Remind them what they swore, and who they would leave behind.", "outcomes": [
				{"chance": 45, "chance_if": {"brave": 70, "grasping": 25}, "text": "{name} looks back at the sleeping shapes around the fire for a long time. Then {name} walks back and lies down among them.",
					"effects": [["mood", 20]]},
				{"chance": 55, "chance_if": {"brave": 30, "grasping": 75}, "text": "\"They'll manage,\" says {name}, and is gone.",
					"effects": [["desert"]]},
			]},
			{"text": "Threaten them: deserters hang.", "outcomes": [
				{"chance": 60, "chance_if": {"skittish": 85, "nervous": 85, "brave": 15, "hot_headed": 15}, "text": "{name} goes white, and stays. The others heard.",
					"effects": [["mood", 10], ["mood_others", -3]]},
				{"chance": 40, "chance_if": {"skittish": 15, "nervous": 15, "brave": 85, "hot_headed": 85}, "text": "{name} laughs in your face and walks into the trees. Nobody follows.",
					"effects": [["desert"], ["mood_others", -3]]},
			]},
			{"text": "Let them go, with the {bonus} gold they are owed.", "outcomes": [
				{"text": "{name} takes the purse, and your hand. \"You were fair. Mostly.\"",
					"effects": [["gold_var", "bonus", -1], ["flag", "parted_good"], ["desert", "keep"], ["mood_others", 2]]},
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
				{"picture": "town_sweetheart_wedding", "text": "Half the village comes to the wedding. The company drinks to {name}'s health, and marches on one blade short.",
					"effects": [["leave", 30, 45, "married", 70], ["mood_all", 3], ["rep", 5]]},
			]},
			{"text": "Pay for a wedding feast (40 gold), and ask {name} to stay on.", "cost": 40, "outcomes": [
				{"chance": 50, "picture": "town_sweetheart_wedding", "text": "The feast goes on till dawn. In the morning {name} shoulders a pack after all: \"They'll wait for me. I'll come back to them between contracts.\"",
					"effects": [["gold", -40], ["mood_all", 6], ["mood", 25], ["rep", 6]]},
				{"chance": 50, "picture": "town_sweetheart_wedding", "text": "The feast is a good one. In the morning {name} is not at the gate.",
					"effects": [["gold", -40], ["mood_all", 6], ["leave", 30, 45, "married", 70], ["rep", 8]]},
			]},
			{"text": "Refuse: the company needs {name}.", "outcomes": [
				{"text": "{name} stands very still, then nods once. That night {name} drinks alone.",
					"effects": [["mood", -25]]},
			]},
			{"text": "{name2} weds them at the village shrine.", "needs": {"background": ["monk"]}, "distinct": true, "outcomes": [
				{"chance": 65, "picture": "town_sweetheart_wedding", "text": "{name2} says the old words, and asks for nothing. After, {name} takes {name2} aside: \"I'll come back to them between contracts. Tell the captain.\"",
					"effects": [["mood", 25], ["mood", 4, "name2"], ["mood_all", 4]]},
				{"chance": 35, "picture": "town_sweetheart_wedding", "text": "{name2} says the old words, and asks for nothing. In the morning {name} is not at the gate.",
					"effects": [["leave", 30, 45, "married", 70], ["mood_all", 3], ["rep", 5]]},
			]},
		],
	},
	"town_old_crime": {
		"place": "town", "cooldown": 40, "once_each": true, "needs": {"not_start": true},
		"who": {"background": ["thief", "reaver", "turncloak", "trapper"]}, "crimes": true,
		"title": "An old crime",
		"text": "A man in the square stops dead, stares at {name}, and starts to shout. {crime} The watch comes at a trot. A crowd gathers. Everyone is looking at you.",
		"choices": CRIME_CHOICES + [
			{"text": "{name2} picks the story apart.", "needs": {"trait": ["quick_study"]}, "distinct": true, "outcomes": [
				{"chance": 60, "text": "{name2} asks the man three questions. The winter was the wrong winter, the town the wrong town. The crowd starts to laugh, at him.",
					"effects": [["mood", 10], ["mood", 4, "name2"]]},
				{"chance": 40, "text": "The crowd is not in the mood for clever talk.",
					"effects": [], "page": {"choices": CRIME_CHOICES}},
			]},
		],
	},
	"town_challenge": {
		"place": "town", "cooldown": 30, "needs": {"kinds": ["town", "city"]}, "who": "best_attack",
		"recruit": ["free_lance", "fair_champion", "castle_guard"],
		"title": "The challenge",
		"text": "In the square, a stranger in a battered gambeson stands on an upturned barrel and calls out to the company. {recruit} will sign with any company in the land: any company whose best can beat {r:him|her} with blunt steel, here, in front of everyone. A crowd is already gathering.",
		"choices": [
			{"text": "Send in {name}, the company's best blade.", "outcomes": [
				{"chance_vs": ["melee_skill", 0], "text": "{name} takes a blow on the shoulder, gives one back on the helm, and {recruit} sits down in the mud, laughing. \"Done. Where do I sign?\"",
					"effects": [["hire", "free"], ["xp", 40], ["mood", 6], ["mood_all", 2]]},
				{"text": "It is over quickly, and not the way anyone in the company hoped. {recruit} helps {name} up, bows to the crowd, and walks off.",
					"effects": [["injury", "bruised_arm"], ["mood", -6]]},
			]},
			{"text": "{name2} steps into the ring.", "needs": {"background": ["fair_champion"]}, "distinct": true, "outcomes": [
				{"chance_vs": ["melee_skill", 10], "text": "{name2} fights dirty, the way the fairs teach, and {recruit} ends up in the mud, laughing. \"Done. Where do I sign?\" The crowd loved it.",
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
			{"text": "{name3} knows the old ways: a knife under the head, a broom across the threshold.", "needs": {"background": ["barrow_warden", "stone_keeper"]}, "as": "name3", "distinct": true, "outcomes": [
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
		"who": {"any_of": [{"level_from": 4}, {"background": ["border_veteran", "free_lance", "watchman", "reaver", "fair_champion"]}]},
		"title": "The old wound",
		"text": "The cold has got into {name}'s old wound, the one from before the company. {name} says nothing about it, but walks like someone twice that age, and winces at every step.",
		"choices": [
			{"text": "Rest a day: the march can wait.", "outcomes": [
				{"text": "A day by the fire, a hot stone wrapped in a cloth. By evening {name} can walk again.",
					"effects": [["time", 1.0], ["mood", 4]]},
			]},
			{"text": "March on; it'll loosen up.", "outcomes": [
				{"chance": 55, "chance_if": {"stubborn": 25}, "text": "It does not loosen up.",
					"effects": [["injury", "wounded_leg"]]},
				{"chance": 45, "chance_if": {"stubborn": 75}, "text": "By noon it has, more or less.",
					"effects": [["mood", -3]]},
			]},
			{"text": "{name2} has a salve, and a prayer to go with it.", "needs": {"background": ["herbalist", "monk"]}, "distinct": true, "outcomes": [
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
		"place": "camp", "cooldown": 30, "needs": {"members": 4, "supply": {"salt_pork": 5}},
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
					"effects": [["mood_all", -4], ["lose_supply", "salt_pork", 1.0]]},
			]},
			{"text": "{name2} has kept something back.", "needs": {"trait": ["thrifty"]}, "outcomes": [
				{"text": "Out of {name2}'s pack come a hard cheese, half a sausage and the last good bread, saved for a day like this.",
					"effects": [["mood_all", 2], ["mood", 3, "name2"]]},
			]},
			{"text": "{name3} goes out for fresh meat.", "needs": {"background": ["hunter", "trapper"]}, "as": "name3", "outcomes": [
				{"text": "An hour after dark {name3} is back with a pair of hares, and the pork goes to the crows.",
					"effects": [["time", 0.2], ["mood_all", 3], ["lose_supply", "salt_pork", 1.0], ["supply", "game", 6]]},
			]},
			{"text": "{name4} says dwarves have eaten worse in the mines.", "needs": {"race": ["dwarf"]}, "as": "name4", "outcomes": [
				{"chance": 80, "text": "{name4} eats a whole slab, to prove it, while the others watch. The others go to sleep hungry, but laughing.",
					"effects": [["mood_all", 1]]},
				{"chance": 20, "text": "{name4} eats a whole slab, to prove it, and spends the night proving something else. The others go to sleep hungry, but laughing.",
					"effects": [["mood_all", 1], ["hurt", 0.33, "name4"]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 3 (step 15d): the returns
	"return_harvest": {
		"place": "camp", "cooldown": 0, "priority": true, "returns": "harvest",
		"title": "Back from the harvest",
		"text": "{name} walks into camp at sundown, browner than before and a little heavier, with a sack over one shoulder. \"The grain is in,\" {name} says. \"And my mother sends this, for the ones who let me go.\" In the sack: a wheel of cheese, smoked sausage, two jars of honey and a stone bottle that sloshes.",
		"choices": [
			{"text": "Open the bottle tonight.", "outcomes": [
				{"text": "The cheese does not last the night, and nobody minds.",
					"effects": [["back", 75], ["mood_all", 4], ["mood", 4]]},
			]},
			{"text": "Sell the honey and the cheese at the next market.", "outcomes": [
				{"text": "The company eats the sausage and banks the rest. {name} says nothing, but it was meant for them.",
					"effects": [["back", 75], ["gold", 35], ["mood_all", 1], ["mood", -4]]},
			]},
			{"text": "{name2} asks how the harvest went, and means it.", "needs": {"background": ["farmer", "vineyard_hand"]}, "distinct": true, "outcomes": [
				{"text": "The two of them talk rain and rust and seed until the fire is ash. The cheese goes round anyway.",
					"effects": [["back", 75], ["mood_all", 4], ["mood", 6], ["mood", 6, "name2"]]},
			]},
		],
	},
	"return_married": {
		"place": "camp", "cooldown": 0, "priority": true, "returns": "married", "states": {"back": 50, "kin": 50},
		"recruit": "kin",
		"title": "Word from {settlement}",
		"text": "{name} turns up at the fire with the same pack and a new scar on the knuckles. \"Don't ask,\" {name} says. \"Is there stew?\"",
		"pictures": {"back": "return_married_back"},
		"texts": {
			"back": "{name} turns up at the fire with the same pack and a new scar on the knuckles. \"Don't ask,\" {name} says. \"Is there stew?\"",
			"kin": "A young {r:man|woman} with {name}'s chin and {name}'s way of standing walks into camp with a letter. {name} is staying in {settlement} for good: there is a child coming. \"And I'm {recruit},\" says the stranger. \"{name} says you'd take me in {name}'s place. I've done this work before.\"",
		},
		"choices": [
			{"text": "Ask no questions. Pass the stew.", "if": "back", "outcomes": [
				{"text": "{name} eats two bowls and sleeps like the dead.", "effects": [["back", 55]]},
			]},
			{"text": "Let the company tease {name} for it.", "if": "back", "outcomes": [
				{"chance": 50, "text": "{name} gives as good as {name} gets, and is laughing by the end.",
					"effects": [["back", 65], ["mood_all", 2]]},
				{"chance": 50, "text": "It is too soon. {name} walks off into the dark.", "effects": [["back", 35]]},
			]},
			{"text": "Take {recruit} on.", "if": "kin", "outcomes": [
				{"text": "{recruit} hands over the letter and a bundle: {name}'s old kit, sent back for the stash.",
					"effects": [["stay_gone"], ["hire", "free"], ["mood_all", 2]]},
			]},
			{"text": "Send {recruit} home with our congratulations, and a gift (20 gold).", "if": "kin", "cost": 20, "outcomes": [
				{"text": "{recruit} goes, a little disappointed, with a purse and a message for {name}.",
					"effects": [["gold", -20], ["stay_gone"], ["rep", 4], ["mood_all", 2]]},
			]},
			{"text": "Send {recruit} home with our congratulations.", "if": "kin", "outcomes": [
				{"text": "{recruit} goes, a little disappointed, with a message for {name}.",
					"effects": [["stay_gone"]]},
			]},
		],
	},
	"return_held": {
		"place": "camp", "cooldown": 0, "priority": true, "returns": "held",
		"title": "Out of the lockup",
		"text": "The watch let {name} out at dawn, {days} days thinner, head shaved for lice. {name} looks at the company for a long time before coming over. \"You handed me to them,\" {name} says. \"And then you waited.\"",
		"choices": [
			{"text": "Buy {name} a hot meal and a drink, and say sorry (10 gold).", "cost": 10, "outcomes": [
				{"chance": 70, "text": "{name} eats like a wolf, and by the bottom of the cup it is almost forgiven.",
					"effects": [["gold", -10], ["back", 45]]},
				{"chance": 30, "text": "{name} eats, and drinks, and says nothing at all.",
					"effects": [["gold", -10], ["back", 25]]},
			]},
			{"text": "Ask what {name} learned inside.", "outcomes": [
				{"chance": 50, "text": "A cellmate talked in his sleep: where his band hides its loot.",
					"effects": [["back", 20], ["reveal_lair"]]},
				{"chance": 50, "text": "\"To keep my back to the wall,\" {name} says.",
					"effects": [["back", 20], ["trait", "cautious"]]},
			]},
			{"text": "Say nothing. Hand {name} a sword.", "outcomes": [
				{"chance": 50, "text": "{name} takes it, and takes a place in the line. Something in {name} has gone hard.",
					"effects": [["back", 20], ["trait", "steady"]]},
				{"chance": 50, "text": "{name} takes it, and takes a place in the line. Something in {name} has gone hard, and sharp.",
					"effects": [["back", 20], ["trait", "hot_headed"]]},
			]},
		],
	},
	"return_training": {
		"place": "camp", "cooldown": 0, "priority": true, "returns": "training",
		"recruit": ["border_veteran"], "recruit_level": "above", "recruit_traits": ["steady"],
		"recruit_name": "Old Master Brand", "recruit_sex": "male",
		"title": "The master's pupil",
		"text": "{name} comes back down the road with the old master, and walks differently: lighter on the feet, the hand never far from the hilt. The master leans on his sword and looks the company over. \"{name} learned what I could teach in a season,\" he says. \"The rest is learned in the line. I would like to watch it. I am old, but not so old I can't hold a corner of it.\"",
		"choices": [
			{"text": "Welcome the master to the company ({price} gold).", "cost": "price", "outcomes": [
				{"text": "The old man counts the coins twice, and puts them in {name}'s hand. \"For the lessons you will give the others.\"",
					"effects": [["back", 75], ["skill_point"], ["master_skill"], ["hire", "free"], ["gold_var", "price", -1], ["mood", 5]]},
			]},
			{"text": "{name2} knows his name.", "needs": {"background": ["castle_guard", "border_veteran"]}, "distinct": true, "outcomes": [
				{"text": "{name2} goes red and bows, and tells the company who he was. He laughs: \"That was a long time ago. Fine: I will march for my keep.\"",
					"effects": [["back", 75], ["skill_point"], ["master_skill"], ["hire", "free"], ["mood", 5, "name2"], ["mood_all", 2]]},
			]},
			{"text": "Thank him, and part here.", "outcomes": [
				{"text": "The master bows to {name}, as to an equal, and goes on alone.",
					"effects": [["back", 75], ["skill_point"], ["master_skill"]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 3: chains and those who come back
	"town_deserter_back": {
		"place": "town", "cooldown": 0, "kept": true, "needs": {"kinds": ["village", "town"]},
		"title": "An old face",
		"text": "{name} is sitting on the tavern steps in {settlement}, thinner and shabbier than when {name} walked off into the trees, with an empty cup. {name} stands up when the company comes down the street. \"The roads didn't end,\" {name} says. \"You said I was fair to go. Was I fair enough to come back?\"",
		"choices": [
			{"text": "Take {name} back, at the old wage.", "outcomes": [
				{"text": "{name} picks up a pack as if it had been put down yesterday.",
					"effects": [["back", 60], ["mood_all", 2]]},
			]},
			{"text": "Take {name} back, at a lower wage (-{raise} a day).", "outcomes": [
				{"text": "\"Fair,\" {name} says, after a moment. It sounds like it costs something.",
					"effects": [["back", 40], ["wage_down"]]},
			]},
			{"text": "No. Buy {name} a drink, and go (5 gold).", "cost": 5, "outcomes": [
				{"text": "{name} raises the cup to the company's backs.",
					"effects": [["gold", -5], ["forget"], ["clear_flag", ["parted_good"]]]},
			]},
			{"text": "No. Walk on.", "outcomes": [
				{"text": "{name} watches the company go, and sits down again.",
					"effects": [["forget"], ["clear_flag", ["parted_good"]]]},
			]},
		],
	},
	"camp_sword_master": {
		"place": "camp", "cooldown": 9999,
		"who": {"level_from": 3, "mood_from": 40, "family": ["sword", "spear", "axe"]},
		"title": "The old master",
		"text": "{name} drills alone at the edge of the camp, as {name} does every night. Tonight an old man is watching from the dark, leaning on a long sword. When {name} stops, he steps into the light. \"Your feet are wrong,\" he says, \"and your shoulder, and your breathing. Everything else is good. Give me a season, and I will give you back someone who can't be killed by anyone in this camp.\"",
		"choices": [
			{"text": "Let {name} go with him.", "outcomes": [
				{"text": "{name} is gone with him at first light, walking the way he walks already.",
					"effects": [["leave", 25, 35, "training", 75]]},
			]},
			{"text": "Pay him to teach here, for a few days (50 gold).", "cost": 50, "outcomes": [
				{"chance": 70, "text": "Three days of shouting, bruises, and {name} on the ground. On the fourth, {name} stays up.",
					"effects": [["gold", -50], ["time", 3], ["xp", 60], ["mood", 6]]},
				{"chance": 30, "text": "On the second morning he is gone, with the gold. \"A lesson too,\" says somebody.",
					"effects": [["gold", -50], ["time", 1], ["mood_all", -2]]},
			]},
			{"text": "Send him away. We have no season to spare.", "outcomes": [
				{"text": "The old man shrugs. {name} watches him go for a long time.", "effects": [["mood", -10]]},
			]},
		],
	},
	"camp_spared_raider": {
		"place": "camp", "cooldown": 9999, "priority": true, "needs": {"flag": {"spared_raider": 8}},
		"who_flag": "spared_raider", "states": {"honest": 60, "scout": 40},
		"recruit": ["reaver", "turncloak"], "recruit_level": [1, 2],
		"extra": {"spared_raider": "He lays a bundle of sacking at your feet: the weapon he stole."},
		"on_start": [["give_item"]],
		"title": "The man from the field",
		"text": "The sentry brings in a thin man with his hands up and a dirty bandage round his belly. It takes a moment to know him: the one who begged {name} for mercy on the field. \"I said I'd remember,\" he says. \"I have nowhere to go back to. Let me carry your packs. Let me fight. I'm good with a knife.\"",
		"choices": [
			{"text": "Take him on.", "outcomes": [
				{"if": "honest", "text": "He carries the heaviest pack for a week without a word of complaint, and nobody minds him after that.",
					"effects": [["hire", "free"], ["mood_all", 1], ["clear_flag", ["spared_raider"]]]},
				{"if": "scout", "text": "Three nights later he is gone, and so is the best thing in the stash.",
					"effects": [["lose_item"], ["mood_all", -4], ["clear_flag", ["spared_raider"]]]},
			]},
			{"text": "{name2} has a word with him, alone.", "needs": {"background": ["thief"]}, "outcomes": [
				{"if": "honest", "text": "\"He's honest,\" says {name2}. \"Poor fool.\" He carries the heaviest pack for a week, and nobody minds him after that.",
					"effects": [["hire", "free"], ["mood_all", 1], ["clear_flag", ["spared_raider"]]]},
				{"if": "scout", "text": "{name2} comes back alone. \"His friends are two hills east. He's gone to tell them we're too many.\"",
					"effects": [["reveal_lair", "bandits"], ["mood", 3, "name2"], ["clear_flag", ["spared_raider"]]]},
			]},
			{"text": "Feed him, and send him on.", "outcomes": [
				{"text": "He eats, and thanks you, and goes. Whatever he was, he is someone else's trouble now.",
					"effects": [["mood_all", 1], ["clear_flag", ["spared_raider"]]]},
			]},
			{"text": "Hand him to the next town's watch.", "outcomes": [
				{"text": "He does not beg this time.",
					"effects": [["rep", 3], ["mood", -4], ["clear_flag", ["spared_raider"]]]},
			]},
		],
	},
	"town_widow": {
		"place": "town", "cooldown": 60, "needs": {"kinds": ["village"], "no_flag": ["widow_son", "widow_alive", "widow_dead"]},
		"title": "The widow's son",
		"text": "A woman in a widow's shawl stops the company at the well. Her son ran off with the bandits in the spring. \"Ansel. Sixteen. Red hair, and a scar here, through the eyebrow, from a fall when he was small.\" She holds out a little carved horse. \"He'll know this. Bring him home. I can pay. Not much, but I can pay.\"",
		"choices": [
			{"text": "Take the little horse, and promise.", "outcomes": [
				{"text": "She holds your hand in both of hers a long time.",
					"effects": [["flag_here", "widow_son"], ["mood_all", 2]]},
			]},
			{"text": "Tell her the truth: boys who ride with bandits don't come home.", "outcomes": [
				{"text": "She nods as if she knew it, and goes back inside.", "effects": [["mood_all", -2]]},
			]},
		],
	},
	"battle_widow_son": {
		"place": "battle", "cooldown": 0, "priority": true,
		"needs": {"factions": ["bandits"], "flag": {"widow_son": 3}}, "town_flag": "widow_son",
		"states": {"alive": 50, "dead": 50},
		"recruit": ["reaver"], "recruit_level": [1, 1], "recruit_name": "Ansel", "recruit_sex": "male",
		"title": "Red hair",
		"text": "Among the bandits on their knees there is a boy with red hair and a scar through his eyebrow. When he sees the little horse, his face comes apart.",
		"pictures": {"dead": "battle_widow_son_dead"},
		"texts": {
			"alive": "Among the bandits on their knees there is a boy with red hair and a scar through his eyebrow. When he sees the little horse, his face comes apart.",
			"dead": "Among the dead there is a boy with red hair and a scar through his eyebrow. He looks younger than sixteen.",
		},
		"choices": [
			{"text": "Take him home to his mother.", "if": "alive", "outcomes": [
				{"text": "He walks with the company, roped, then not roped. He never says thank you, but he carries water for everyone.",
					"effects": [["clear_flag", ["widow_son"]], ["flag_here", "widow_alive"]]},
			]},
			{"text": "He chose his road. Let him join us instead.", "if": "alive", "outcomes": [
				{"text": "\"Better than a rope,\" he says, and signs.",
					"effects": [["hire", "free"], ["clear_flag", ["widow_son"]], ["mood_all", -1]]},
			]},
			{"text": "Bury him, and take her his ring.", "if": "dead", "outcomes": [
				{"text": "It is a short grave, and a long silence.",
					"effects": [["time", 0.3], ["mood_all", -3], ["clear_flag", ["widow_son"]], ["flag_here", "widow_dead"]]},
			]},
			{"text": "Leave him with the rest.", "if": "dead", "outcomes": [
				{"text": "Nobody looks at the little horse again. Someone leaves it on his chest.",
					"effects": [["clear_flag", ["widow_son"]], ["mood_all", -5]]},
			]},
		],
	},
	"town_widow_return": {
		"place": "town", "cooldown": 0, "priority": true, "needs": {"flag_here": ["widow_alive", "widow_dead"]},
		"states_flag": {"widow_alive": "alive", "widow_dead": "dead"},
		"title": "The widow's door",
		"text": "She sees him from the door and does not run, as if running might wake her. Then she runs.",
		"pictures": {"dead": "town_widow_return_dead"},
		"texts": {
			"alive": "She sees him from the door and does not run, as if running might wake her. Then she runs.",
			"dead": "She sees the company's faces from the door, and the ring in your hand, and sits down on the step.",
		},
		"choices": [
			{"text": "Take what she can pay.", "outcomes": [
				{"if": "alive", "text": "Forty coins in a knotted cloth, and the whole village watching.",
					"effects": [["gold", 40], ["rep", 6], ["mood_all", 3], ["clear_flag", ["widow_alive", "widow_dead"]]]},
				{"if": "dead", "text": "Twenty coins. Nobody wants to touch them.",
					"effects": [["gold", 20], ["rep", 2], ["mood_all", -2], ["clear_flag", ["widow_alive", "widow_dead"]]]},
			]},
			{"text": "Take nothing.", "outcomes": [
				{"if": "alive", "text": "The village sends the company off with bread and a song, and the boy's eyes on its back.",
					"effects": [["rep", 12], ["glory", 1], ["mood_all", 6], ["supply", "bread", 10], ["clear_flag", ["widow_alive", "widow_dead"]]]},
				{"if": "dead", "text": "She holds the ring and does not look up.",
					"effects": [["rep", 6], ["mood_all", 1], ["clear_flag", ["widow_alive", "widow_dead"]]]},
			]},
		],
	},
	"town_smith_ore": {
		"place": "town", "cooldown": 60,
		"needs": {"kinds": ["village", "town", "city"], "no_flag": ["smith_ore", "smith_ore_got"]},
		"who": {"upgradable": true, "pick": "best_attack"},
		"title": "Good iron",
		"text": "The smith in {settlement} takes {name}'s weapon without asking, sights along it, and grunts. \"Bog iron. I could make you something real out of it, if I had the ore for it. They dig the good stuff up in the hills, where the goblins are. Bring me a sack of it, and I'll do the work for the price of the coal.\"",
		"choices": [
			{"text": "Shake on it.", "outcomes": [
				{"text": "\"Hills or a goblin hole,\" he says. \"Ore's ore. I'll know it.\"",
					"effects": [["flag_here", "smith_ore"]]},
			]},
			{"text": "{name2} asks to use his forge, now (30 gold).", "needs": {"background": ["blacksmith"]}, "cost": 30, "outcomes": [
				{"text": "The two of them argue over the anvil all afternoon, and agree on everything that matters.",
					"effects": [["gold", -30], ["time", 1], ["upgrade_weapon"], ["mood", 5, "name2"]]},
			]},
			{"text": "Not today.", "outcomes": [
				{"text": "He shrugs and goes back to his horseshoes.", "effects": []},
			]},
		],
	},
	"battle_ore": {
		"place": "battle", "cooldown": 0, "priority": true,
		"needs": {"flag": {"smith_ore": 3}, "no_flag": ["smith_ore_got"], "ore_ground": true}, "town_flag": "smith_ore",
		"title": "A sack of ore",
		"text": "Behind the fight, half hidden, there is a tunnel mouth, and in it a heap of dark, heavy stones with a rusty sheen. It is ore, and good ore, if the smith in {settlement} told the truth.",
		"choices": [
			{"text": "Fill a sack and carry it.", "outcomes": [
				{"text": "It is heavy, and it is the strongest who carry it, and they let everyone know.",
					"effects": [["flag_here", "smith_ore_got"], ["time", 0.3]]},
			]},
			{"text": "Leave it. We are not porters.", "outcomes": [
				{"text": "Someone kicks a stone back into the hole.", "effects": [["clear_flag", ["smith_ore"]]]},
			]},
		],
	},
	"town_smith_reforge": {
		"place": "town", "cooldown": 0, "priority": true, "needs": {"flag_here": ["smith_ore_got"]},
		"who": {"upgradable": true, "pick": "best_attack"},
		"title": "The reforging",
		"text": "The smith tips the sack out on his floor, picks up a stone, licks it, and laughs. All night the forge roars. In the morning he puts the weapon in {name}'s hands, still warm.",
		"choices": [
			{"text": "Pay for the coal (20 gold).", "cost": 20, "outcomes": [
				{"text": "{name} swings it twice and can't stop grinning.",
					"effects": [["gold", -20], ["upgrade_weapon"], ["mood", 6], ["clear_flag", ["smith_ore", "smith_ore_got"]]]},
			]},
			{"text": "Pay him double: the leftover ore makes a second blade (80 gold).", "cost": 80, "outcomes": [
				{"text": "He grumbles about a second night without sleep, and does it.",
					"effects": [["gold", -80], ["plain_weapon"], ["upgrade_weapon"], ["mood", 6], ["clear_flag", ["smith_ore", "smith_ore_got"]]]},
			]},
			{"text": "Not now: the ore will keep.", "outcomes": [
				{"text": "The smith shrugs and puts the sack in a corner. \"It'll be here.\"", "effects": []},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 4 (step 15e): on the road
	"road_toll_bridge": {
		"place": "road", "cooldown": 30, "needs": {"bridge": true},
		"title": "The toll",
		"text": "A log lies across the bridge, and behind it four men with spears and a crossbow. \"Toll,\" says the one in front, holding out a hand. \"{toll} gold, by order of the lord.\" None of them wears the lord's colours, and the crossbow is pointed at the ground, but not very far from it.",
		"choices": [
			{"text": "Pay ({toll} gold).", "cost": "toll", "outcomes": [
				{"text": "They lift the log and bow, grinning. Somebody in the company spits in the river.",
					"effects": [["gold_var", "toll", -1], ["mood_all", -2]]},
			]},
			{"text": "Refuse, and walk on through.", "outcomes": [
				{"chance": 40, "text": "The man in front looks at the company's steel, and the log rolls aside.", "effects": [["mood_all", 2]]},
				{"chance": 60, "text": "The crossbow comes up.", "effects": [["fight", ["raider", "raider", "raider", "raider_archer"], "bandits"]]},
			]},
			{"text": "{name2} asks which lord, exactly.", "needs": {"background": ["watchman"]}, "outcomes": [
				{"text": "{name2} asks the lord's name, and his steward's, and the name of the reeve of the next village. The answers get shorter. The log rolls aside, and the men are gone before the company is across.",
					"effects": [["mood", 4, "name2"], ["mood_all", 2], ["rep", 3]]},
			]},
		],
	},
	"road_pilgrims": {
		"place": "road", "cooldown": 40, "needs": {"far": 3, "no_flag": ["pilgrims"]},
		"title": "The pilgrims",
		"text": "A line of pilgrims comes down the road behind an old woman carrying a wooden saint on a pole. They are going to {settlement}, and there are bandits on the road, they have heard. They have no money. They can pray for you.",
		"choices": [
			{"text": "Walk with them to {settlement}.", "outcomes": [
				{"text": "They sing all the way, badly.", "effects": [["escort"]]},
			]},
			{"text": "Give them some coin for the road (15 gold).", "cost": 15, "outcomes": [
				{"text": "The old woman blesses the coins, and then the company, in that order.", "effects": [["gold", -15], ["mood_all", 2]]},
			]},
			{"text": "Wish them luck.", "outcomes": [
				{"text": "They go on singing. The sound follows the company a long way.", "effects": []},
			]},
			{"text": "{name2} walks a while with them, and prays.", "needs": {"background": ["monk"]}, "outcomes": [
				{"text": "{name2} comes back at dusk, quiet and light, with the old woman's blessing for every one of the company.",
					"effects": [["time", 0.3], ["mood_all", 4], ["mood", 6, "name2"]]},
			]},
		],
	},
	"road_peddler_amulet": {
		"place": "road", "cooldown": 40, "states": {"real": 40, "fake": 60},
		"title": "The peddler's amulet",
		"text": "A peddler with a mule hung with pots, ribbons and charms stops the company and holds up an amulet on a cord: a carved bone, old and yellow. \"Taken from the grave of a saint,\" he says, \"who never once lost his nerve. Wear it, and neither will you. Sixty gold, and I am robbing myself.\"",
		"choices": [
			{"text": "Buy it (60 gold).", "cost": 60, "outcomes": [
				{"if": "real", "text": "Whatever saint it came from, the bone is warm to the touch.", "effects": [["gold", -60], ["item", "bone_amulet"]]},
				{"if": "fake", "text": "By the next village the \"bone\" has a seam, and the seam says wood.", "effects": [["gold", -60], ["mood_all", -2]]},
			]},
			{"text": "Haggle him down.", "outcomes": [
				{"if": "real", "chance": 50, "text": "He wails, he swears, he sells it for thirty. The bone is warm to the touch.", "effects": [["gold", -30], ["item", "bone_amulet"]]},
				{"if": "fake", "chance": 50, "text": "He wails, he swears, he sells it for thirty. By the next village the \"bone\" has a seam, and the seam says wood.", "effects": [["gold", -30], ["mood_all", -2]]},
				{"if": "real", "chance": 50, "text": "He is offended, and goes, with the amulet.", "effects": []},
				{"if": "fake", "chance": 50, "text": "He is offended, and goes, with the amulet.", "effects": []},
			]},
			{"text": "{name2} watches his hands.", "needs": {"background": ["thief"]}, "outcomes": [
				{"if": "real", "text": "\"It's real,\" {name2} says, surprised. \"He doesn't know what he has.\" He sells it for thirty.", "effects": [["gold", -30], ["item", "bone_amulet"]]},
				{"if": "fake", "text": "{name2} lifts three more \"saints' bones\" out of the mule's packs, every one the same. The peddler leaves in a hurry.",
					"effects": [["mood_all", 3], ["mood", 3, "name2"]]},
			]},
			{"text": "Walk on.", "outcomes": [
				{"text": "\"Your loss!\" he calls after the company.", "effects": []},
			]},
		],
	},
	"road_gallows_crow": {
		"place": "road", "cooldown": 40, "needs": {"near_town": 2},
		"title": "The gallows",
		"text": "At the crossroads there is a gallows, and on it a man not long dead. A crow sits on the beam above him. As {name} passes underneath, it turns its head and says, quite clearly, \"{name}.\" Then it laughs, the way a man laughs.",
		"choices": [
			{"text": "Ask it what it knows.", "outcomes": [
				{"chance": 50, "text": "\"Warband,\" says the crow, and looks east, and won't say more.", "effects": [["reveal_party"]]},
				{"chance": 50, "text": "\"Dead,\" says the crow, looking at {name}. \"Dead, dead, dead.\"", "effects": [["mood", -8], ["mood_all", -2]]},
			]},
			{"text": "Throw a stone at it.", "outcomes": [
				{"text": "It flies off, laughing, and the company walks on faster than before.", "effects": [["mood_all", -1]]},
			]},
			{"text": "{name2} cuts the man down and buries him.", "needs": {"background": ["barrow_warden"]}, "outcomes": [
				{"picture": "road_gallows_crow_grave", "text": "{name2} digs quickly and well. When it is done the crow drops to the fresh earth, says \"Thank you,\" and tells {name2} where the hanged man's friends are camped.",
					"effects": [["time", 0.2], ["reveal_lair"], ["mood", 4, "name2"]]},
			]},
		],
	},
	"road_nokk": {
		"place": "road", "cooldown": 60, "needs": {"region": ["north"], "water": true, "season": ["spring", "summer", "autumn"]}, "who": "trait_first:nervous,dimwitted",
		"title": "The music at the ford",
		"text": "At the ford there is music: a fiddle, somewhere in the mist on the water, the sweetest tune anyone has ever heard. {name} stops, smiles, and walks into the river. The water is at {name}'s knees, then at {name}'s waist. In the mist, something pale sits on a rock and plays.",
		"choices": [
			{"text": "Run in after {name}.", "outcomes": [
				{"chance": 70, "picture": "road_nokk_rescue", "text": "The current is cold and strong, but the hands that grab {name} are stronger. The music stops all at once.",
					"effects": [["hurt", 0.33], ["mood_all", 2]]},
				{"chance": 30, "picture": "road_nokk_rescue", "text": "{name} fights them, half drowned, all the way to the bank.", "effects": [["injury", "concussion"], ["mood_all", -2]]},
			]},
			{"text": "Shout. Throw something. Make noise.", "outcomes": [
				{"chance": 50, "text": "The tune breaks. {name} stands in the river, blinking, and wades back alone.", "effects": [["mood", -4]]},
				{"chance": 50, "picture": "road_nokk_rescue", "text": "The music only gets louder, and the others have to go in after {name} after all.",
					"effects": [["injury", "concussion"], ["mood_all", -2]]},
			]},
			{"text": "{name2} holds on to {name}.", "needs": {"trait": ["steady"]}, "distinct": true, "outcomes": [
				{"picture": "road_nokk_rescue", "text": "{name2} wades in, takes {name} by the belt, and does not let go, whatever the music says. Afterwards {name} cannot remember the tune, and does not want to.",
					"effects": [["trait", "brave"], ["mood", 5, "name2"]]},
			]},
		],
	},
	"road_leshy": {
		"place": "road", "cooldown": 60, "needs": {"region": ["east"], "terrain": ["forest"]},
		"title": "The Leshy",
		"text": "The path is the same path. The split birch is the same split birch, the third time now. Someone swears they saw a man taller than the trees, made of bark, watching from between the trunks, and laughing without a sound.",
		"choices": [
			{"text": "Leave him an offering: bread and salt at the birch.", "outcomes": [
				{"chance": 70, "text": "The next time round, the path goes somewhere else.", "effects": [["time", 0.5]]},
				{"chance": 30, "text": "He takes the bread, and keeps the company anyway.", "effects": [["time", 1.5], ["mood_all", -3]]},
			]},
			{"text": "Turn your clothes inside out, as the old wives say.", "outcomes": [
				{"chance": 50, "text": "It works, and everybody laughs at everybody else.", "effects": [["time", 0.5], ["mood_all", 3]]},
				{"chance": 50, "text": "It doesn't, and everybody is cold, and inside out.", "effects": [["time", 2], ["mood_all", -4]]},
			]},
			{"text": "Cut straight through the trees.", "outcomes": [
				{"text": "The forest closes in. It takes two days to find a road, any road.", "effects": [["time", 2], ["mood_all", -5]]},
			]},
			{"text": "{name2} knows the old ways: left shoe on the right foot, and nobody looks back.", "needs": {"background": ["stone_keeper"], "trait": ["superstitious"]}, "outcomes": [
				{"text": "{name2} walks first, shoes swapped, muttering. Nobody looks back. By noon the birches are different birches.",
					"effects": [["time", 0.5], ["mood", 5, "name2"], ["mood_all", 1]]},
			]},
			{"text": "{name2} listens to the trees.", "needs": {"trait": ["forest_born"]}, "outcomes": [
				{"text": "{name2} speaks to the forest in a language nobody else knows. The laughing stops. The path is a path again.",
					"effects": [["mood", 5, "name2"], ["mood_all", 2]]},
			]},
		],
	},
	"road_deserter_begs": {
		"place": "road", "cooldown": 40, "needs": {"house_seat": 6},
		"recruit": ["turncloak"], "recruit_level": [1, 2], "recruit_sex": "male",
		"title": "The runaway",
		"text": "A young soldier in a torn tabard steps out of the hedge with empty hands. The badge on his chest has been ripped off, but everybody can see where it was: {house}'s. \"They'll hang me,\" {recruit} says. \"Take me on. I'll fight for you for nothing but bread. Please. They're not far behind.\"",
		"choices": [
			{"text": "Take him on.", "outcomes": [
				{"chance": 70, "text": "The horsemen ride past an hour later and see a mercenary company, nothing more.", "effects": [["hire", "free"]]},
				{"chance": 30, "text": "The horsemen ride past an hour later, and know his face.", "effects": [["hire", "free"], ["rep_house", -8]]},
			]},
			{"text": "Hand him over to {house}'s riders.", "outcomes": [
				{"text": "He does not fight. He just looks at you.", "effects": [["rep_house", 5], ["mood_all", -4], ["mood_bg", -8, "turncloak"]]},
			]},
			{"text": "Give him bread and point him at the hills.", "outcomes": [
				{"text": "He runs. Nobody asks what happened to him.", "effects": [["mood_all", 1]]},
			]},
			{"text": "{name2} knows what this is.", "needs": {"background": ["turncloak"]}, "outcomes": [
				{"text": "{name2} pulls the boy's tabard off, gives him a spare cloak, and teaches him to stand like a mercenary in the time it takes the riders to come up the road.",
					"effects": [["hire", "free"], ["mood", 6, "name2"]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 4: at camp
	"camp_wild_hunt": {
		"place": "camp", "cooldown": 9999, "weight": 0.3, "season_weight": {"winter": 2.0}, "needs": {"region": ["heartlands"]}, "who": "trait_first:brave,reckless",
		"title": "The Wild Hunt",
		"text": "The wind drops, and then the dogs come: baying in the sky, above the clouds, and horns, and hooves on nothing. The Wild Hunt is riding over the camp. The horses scream. Everyone throws themselves flat, except {name}, who stands up in the firelight and looks up, and up there something looks back.",
		"choices": [
			{"text": "Pull {name} down and put out the fire.", "outcomes": [
				{"text": "The Hunt passes. In the morning there are hoofprints burnt into the grass all round the camp.", "effects": [["mood_all", -4], ["mood", -6]]},
			]},
			{"text": "Let {name} answer it.", "outcomes": [
				{"picture": "camp_wild_hunt_rider", "text": "{name} raises a hand, and a riderless black horse comes down out of the sky. {name} gets on, and is gone.",
					"effects": [["mood_others", -6], ["leave", 10, 30, "hunt", 50]]},
			]},
			{"text": "Everyone: watch, and keep still.", "outcomes": [
				{"text": "Nobody who saw it will ever be the same, and nobody will ever say so.", "effects": [["xp_all", 30], ["mood_all", -3], ["trait_random", "nervous"]]},
			]},
			{"text": "{name2} prays aloud, louder than the horns.", "needs": {"background": ["monk"]}, "outcomes": [
				{"text": "The Hunt passes high above, and does not stoop.", "effects": [["mood_all", 2], ["mood", 6, "name2"]]},
			]},
		],
	},
	"return_hunt": {
		"place": "camp", "cooldown": 0, "priority": true, "returns": "hunt",
		"title": "The rider comes back",
		"text": "{name} walks into camp out of the morning mist, on foot. {name}'s hair has gone white, and {name} carries a knife with a hilt of antler that nobody has seen before. {name} says it has been one night. It has been {days} days.",
		"choices": [
			{"text": "Ask where they went.", "outcomes": [
				{"chance": 50, "text": "{name} tells it, all night. Nobody believes half of it. Nobody sleeps, either.",
					"effects": [["back", 50], ["xp", 150], ["trait", "brave"], ["mood_all", 2]]},
				{"chance": 50, "text": "{name} tells it, all night. Nobody believes half of it. Nobody sleeps, either.",
					"effects": [["back", 50], ["xp", 150], ["trait", "reckless"], ["mood_all", 2]]},
			]},
			{"text": "Don't ask.", "outcomes": [
				{"chance": 50, "text": "{name} looks grateful, and sits close to the fire for a long time.",
					"effects": [["back", 50], ["xp", 150], ["trait", "brave"], ["mood", 10]]},
				{"chance": 50, "text": "{name} looks grateful, and sits close to the fire for a long time.",
					"effects": [["back", 50], ["xp", 150], ["trait", "reckless"], ["mood", 10]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 4: entering a settlement
	"town_steward": {
		"place": "town", "cooldown": 40, "needs": {"kinds": ["town", "city"], "rival": true},
		"title": "The steward's favour",
		"text": "{house}'s steward finds the company in the tavern and sits down without being asked. \"There is a cart of {rival}'s going north tomorrow,\" he says quietly. \"It will be lost on the road. Who loses it, nobody needs to know. Eighty gold. And {house} remembers its friends.\"",
		"choices": [
			{"text": "Take the job.", "outcomes": [
				{"chance": 75, "text": "The cart is lost. The steward pays, and smiles thinly.",
					"effects": [["gold", 80], ["time", 1], ["rep_house", 6], ["rep_rival", -6]]},
				{"chance": 25, "text": "The cart's guards are better than promised.",
					"effects": [["rep_house", 6], ["rep_rival", -6], ["fight", ["caravan_guard", "caravan_guard", "militia", "militia"], "bandits"]]},
			]},
			{"text": "Refuse, politely.", "outcomes": [
				{"text": "He shrugs, and finds another table.", "effects": []},
			]},
			{"text": "Sell his letter to {rival}'s men.", "outcomes": [
				{"text": "{rival}'s men are very interested, and pay well.", "effects": [["gold", 50], ["rep_rival", 6], ["rep_house", -10]]},
			]},
		],
	},
	"town_plague_gates": {
		"place": "town", "cooldown": 60, "needs": {"kinds": ["town", "city"]},
		"title": "Shut gates",
		"text": "The gates of {settlement} are shut, and somebody has chalked a cross on them. A guard on the wall, a rag over his face, shouts down: there is sickness in the town, nobody goes in, nobody comes out. Behind him, smoke from the pyres.",
		"choices": [
			{"text": "Wait outside until it passes.", "outcomes": [
				{"text": "Three days later the chalk is washed off and the gates open.", "effects": [["time", 3]]},
			]},
			{"text": "Bribe the guard (30 gold).", "cost": 30, "outcomes": [
				{"chance": 70, "picture": "town_plague_gates_inside", "text": "A side door opens. Inside, the streets are empty.", "effects": [["gold", -30]]},
				{"chance": 30, "picture": "town_plague_gates_inside", "text": "The door opens, and the sickness comes out with the company.", "effects": [["gold", -30], ["hurt_some", 0.33, 1, 3]]},
			]},
			{"text": "Go on to the next settlement.", "outcomes": [
				{"text": "The company turns its back on the smoke.", "effects": [["skip_town"]]},
			]},
			{"text": "{name2} knows a way over the wall.", "needs": {"background": ["thief"]}, "outcomes": [
				{"picture": "town_plague_gates_inside", "text": "{name2} finds the drain, the loose stones and the sleeping sentry, in that order.", "effects": [["rep", -3], ["mood", 3, "name2"]]},
			]},
		],
	},
	"town_saints_day": {
		"place": "town", "cooldown": 50, "needs": {"kinds": ["village", "town"]},
		"title": "The saint's day",
		"text": "{settlement} is keeping its saint's day: garlands across the street, tables out in the sun, a wooden saint carried round on a dozen shoulders. Someone puts a cup in {name}'s hand before the company has even stopped.",
		"choices": [
			{"text": "Join the feast.", "outcomes": [
				{"chance": 70, "text": "The company eats, drinks and dances, and is loved by everyone until the morning.", "effects": [["time", 1], ["mood_all", 6], ["rep", 3]]},
				{"chance": 30, "text": "The company eats, drinks and dances, and in the morning a purse is missing.", "effects": [["time", 1], ["mood_all", 5], ["gold", -25]]},
			]},
			{"text": "Give something for the saint (20 gold).", "cost": 20, "outcomes": [
				{"text": "The priest blesses the company's weapons, one by one, and is very slow about it.", "effects": [["gold", -20], ["rep", 5], ["mood_all", 2]]},
			]},
			{"text": "No time. Business first.", "outcomes": [
				{"text": "The company walks through the feast to the market. Nobody offers a second cup.", "effects": [["mood_all", -3]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 4: after a battle won
	"battle_humming_blade": {
		"place": "battle", "cooldown": 60, "needs": {"factions": ["bandits", "orcs", "goblins", "undead"]}, "states": {"good": 50, "cursed": 50},
		"title": "The humming blade",
		"text": "Among the dead, {name} finds a sword standing upright in the earth. Nobody saw who carried it. When {name} reaches for it, it hums, very low, like a bee in a jar.",
		"choices": [
			{"text": "Take it.", "outcomes": [
				{"if": "good", "text": "The hum stops in {name}'s hand. It is the best steel anyone in the company has held.", "effects": [["best_weapon"]]},
				{"if": "cursed", "text": "The hum gets into {name}'s teeth, and into {name}'s sleep.", "effects": [["best_weapon"], ["trait", "nervous"], ["mood", -10]]},
			]},
			{"text": "Leave it where it stands.", "outcomes": [
				{"text": "The humming follows the company for a mile, and then stops.", "effects": []},
			]},
			{"text": "{name2} says to leave it, and buries it.", "needs": {"background": ["barrow_warden", "stone_keeper"]}, "outcomes": [
				{"text": "{name2} buries it deep, point down, and says the words. The hum stops under the earth.", "effects": [["mood_all", 2], ["mood", 4, "name2"]]},
			]},
		],
	},
	"battle_captive_guide": {
		"place": "battle", "cooldown": 30, "needs": {"factions": ["bandits", "orcs", "goblins"], "lair_of_faction": true},
		"states": {"true": 60, "trap": 40},
		"title": "The captive",
		"text": "One of the beaten is still alive and not badly hurt, and he talks fast. \"I know where they keep the loot,\" he says. \"The camp. I'll take you. All I want is my life, and to be a long way from here after.\"",
		"choices": [
			{"text": "Let him lead.", "outcomes": [
				{"if": "true", "text": "He leads the company to a hill above their camp, and then he runs, as promised.", "effects": [["reveal_lair", "faction"]]},
				{"if": "trap", "picture": "battle_captive_guide_gully", "text": "He leads the company into a gully, and the gully is full of his friends.", "effects": [["fight_faction", {
					"bandits": ["raider", "raider", "raider", "raider_archer", "raider_archer"],
					"orcs": ["orc_warrior", "orc_warrior", "orc_shield_tusk", "orc_spear_hurler"],
					"goblins": ["goblin_skirmisher", "goblin_skirmisher", "goblin_skirmisher", "goblin_archer", "goblin_archer"]}]]},
			]},
			{"text": "Make him draw it in the dirt instead.", "outcomes": [
				{"if": "true", "text": "The drawing is good.", "effects": [["reveal_lair", "faction"]]},
				{"if": "trap", "text": "The drawing is a lie, but a careful one.", "effects": [["time", 1]]},
			]},
			{"text": "Let him go.", "outcomes": [
				{"text": "He runs before anyone can change their mind.", "effects": [["mood_all", 1]]},
			]},
		],
	},
	"battle_burial": {
		"place": "battle", "cooldown": 10, "needs": {"fell": true},
		"title": "A proper burial",
		"text": "{name} will not leave {fallen} for the crows. \"We dig,\" {name} says, already digging. \"A proper grave, and the words said. Then we go.\"",
		"choices": [
			{"text": "Everyone digs.", "outcomes": [
				{"text": "It takes the rest of the day. Nobody says much, but nobody leaves early.", "effects": [["time", 0.5], ["mood_all", 4], ["mood", 6]]},
			]},
			{"text": "A quick grave, and on.", "outcomes": [
				{"text": "It is shallow, and the words are short.", "effects": [["time", 0.2], ["mood", -3]]},
			]},
			{"text": "No time. Leave the dead.", "outcomes": [
				{"text": "{name} looks back the whole way down the road.", "effects": [["mood", -15], ["mood_all", -5]]},
			]},
			{"text": "{name2} says the old rites.", "needs": {"background": ["monk"]}, "outcomes": [
				{"text": "{name2} says the old words over {fallen}, and for once the whole company listens.", "effects": [["time", 0.5], ["mood_all", 6], ["mood", 4, "name2"]]},
			]},
		],
	},
	"battle_wounded_beast": {
		"place": "battle", "cooldown": 40, "needs": {"factions": ["wolves"]},
		"title": "The wounded beast",
		"text": "One of the wolves is still alive, a big grey female with a spear-cut in her flank. She cannot get up. She watches {name} come closer, and shows every tooth she has.",
		"choices": [
			{"text": "Kill her cleanly.", "outcomes": [
				{"text": "It is quick. Her pelt is a good one.", "effects": [["gold", 20]]},
			]},
			{"text": "Leave her.", "outcomes": [
				{"text": "She watches the company go.", "effects": []},
			]},
			{"text": "{name2} binds her wound.", "needs": {"background": ["hunter", "herbalist"]}, "outcomes": [
				{"chance": 60, "text": "She lets {name2} do it, growling the whole time. For three days a grey shape follows the company at a distance. Then it is gone, and the wolves of that wood leave the company alone.",
					"effects": [["mood", 6, "name2"], ["mood_all", 2]]},
				{"chance": 40, "text": "She bites.", "effects": [["injury", "wounded_arm", "name2"]]},
			]},
			{"text": "{name2} brings the cage up.", "needs": {"background": ["hunter", "trapper", "houndsman", "bear_leader"]}, "cage": true, "outcomes": [  # step 43e
				{"chance": 75, "text": "It takes four of them, two cloaks and most of an hour. By dark she lies on straw behind the bars with the wound washed, and has bitten the bucket in half.", "effects": [["cage", "wolf"], ["mood", 4, "name2"]]},
				{"chance": 25, "text": "She had one more leap in her, and had been keeping it. Afterwards she lies still, and this time it is true.", "effects": [["injury", "wounded_arm", "name2"], ["gold", 20]]},
			]},
		],
	},
	"battle_banshee": {
		"place": "battle", "cooldown": 40, "needs": {"region": ["west"], "hurt": true},
		"title": "The wail",
		"text": "As the company counts its wounded, a woman's wail rises over the field, from nowhere and everywhere, long and high and terrible. It goes on and on. Some of the company cover their ears. It doesn't help.",
		"choices": [
			{"text": "Leave this place, now.", "outcomes": [
				{"text": "The company marches through the night. The wail follows for hours.", "effects": [["mood_all", -6], ["time", 0.5]]},
			]},
			{"text": "Sing over it.", "outcomes": [
				{"chance": 50, "text": "Someone starts a marching song, and everyone joins, loud and off-key. The wail gives up first.", "effects": [["mood_all", -2]]},
				{"chance": 50, "text": "Nobody can find the tune.", "effects": [["mood_all", -6]]},
			]},
			{"text": "{name2} walks toward the sound.", "needs": {"background": ["stone_keeper"], "trait": ["brave"]}, "outcomes": [
				{"text": "{name2} walks out into the mist alone, and the wail stops. When {name2} comes back, {name2} will not say what was there. Someone in the company who was afraid is ashamed of it, and finds their nerve.",
					"effects": [["mood", 6, "name2"], ["lose_trait", "skittish"]]},
			]},
		],
	},
	"battle_legion_tomb": {
		"place": "battle", "cooldown": 60, "needs": {"region": ["south"], "terrain": ["hills"]}, "states": {"treasure": 60, "legion": 40},
		"title": "The legionary's tomb",
		"text": "The fighting has cracked open a door in the hillside: stone, carved with the letters of the old empire, and behind it stairs going down into the dark. The air that comes up smells of dust and bronze.",
		"choices": [
			{"text": "Go down with torches.", "outcomes": [
				{"if": "treasure", "picture": "battle_legion_tomb_pay", "text": "A legionary officer on a stone bed, and around him his pay, never spent.", "effects": [["gold", 120], ["item", "silver_ring"]]},
				{"if": "legion", "picture": "battle_legion_tomb_wakes", "text": "The officer sits up. So do the forty men around him.", "effects": [["fight", ["skeleton", "skeleton", "skeleton", "skeleton", "skeleton"], "undead"]]},
			]},
			{"text": "Seal it again.", "outcomes": [
				{"text": "The company rolls stones against the door. Somewhere below, something knocks, once.", "effects": [["mood_all", -1]]},
			]},
			{"text": "{name2} goes down alone, and quietly.", "needs": {"background": ["barrow_warden"]}, "outcomes": [
				{"picture": "battle_legion_tomb_pay", "text": "{name2} knows how to take from the dead without waking them.", "effects": [["gold", 120], ["item", "silver_ring"], ["mood", 4, "name2"]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 5 (step 30f-2): supplies
	"road_farmers_cart": {
		"place": "road", "cooldown": 25, "needs": {"road": true, "village": 6, "season": ["summer", "autumn"]},
		"title": "The farmer's cart",
		"text": "An ox stands in the road with its head down and one forefoot lifted, and behind it a cart heaped with sacks and a crock of butter. The farmer, a broad man with a sunburnt neck, is picking a stone out of the hoof while his daughter holds the lead. They are taking the harvest to {settlement}, and they look at the company's spears the way farmers do.",
		"choices": [
			{"text": "Buy a sack of grain and a loaf and cheese off the cart (20 gold).", "cost": 20, "outcomes": [
				{"text": "He takes the coin, counts it twice, and loads the sack onto the company's backs himself. \"Cheaper than the market,\" he says, \"and I'm spared the market's toll.\"",
					"effects": [["gold", -20], ["supply", "grain", 30], ["supply", "bread", 10]]},
			]},
			{"text": "{name2} talks crops with him.", "needs": {"background": ["farmer", "miller"]}, "cost": 10, "outcomes": [
				{"text": "Rain, rust, the price of seed and the reeve's thieving: by the time the hoof is clean they are old friends, and the sack goes for half. The daughter adds a second cheese when her father isn't looking.",
					"effects": [["gold", -10], ["supply", "grain", 30], ["supply", "bread", 10], ["mood", 4, "name2"]]},
			]},
			{"text": "Take the cart.", "outcomes": [
				{"text": "He does not fight. His daughter does, a little, and then stops. They walk back towards {settlement} without looking round, and {settlement} will hear all of it.",
					"effects": [["supply", "grain", 60], ["supply", "bread", 10], ["rep", -10], ["mood_all", -2]]},
			]},
			{"text": "Wish them a good market, and walk on.", "outcomes": [
				{"text": "The ox puts its foot down, tries it, and leans into the yoke. The cart creaks off behind you.", "effects": []},
			]},
		],
	},
	"road_smuggler": {
		"place": "road", "cooldown": 40, "needs": {"far": 3}, "states": {"real": 60, "chalk": 40},
		"title": "The smuggler's mule",
		"text": "A man in a good coat gone to rags leads a mule off the road as the company comes up, and then, seeing he is seen, leads it back on again with a smile. Strapped to the mule are two brass-cornered chests. \"Surgeon's goods,\" he says, and opens one: rolled linen, needles in a case, blue glass jars of powder, a bottle of poppy. \"Fell off a guild wagon. Yours for twenty-five, and we never met.\"",
		"choices": [
			{"text": "Buy a chest (25 gold).", "cost": 25, "outcomes": [
				{"if": "real", "text": "He is gone down the road before the coin has warmed in his hand. The chest is everything he said it was.",
					"effects": [["gold", -25], ["supply", "surgeon_chest", 30]]},
				{"if": "chalk", "text": "He is gone down the road before the coin has warmed in his hand. That night the jars turn out to hold chalk and sawdust, and the poppy is coloured water. The linen, at least, is linen.",
					"effects": [["gold", -25], ["supply", "bandages", 10], ["mood_all", -1]]},
			]},
			{"text": "{name2} opens a jar before any coin changes hands.", "needs": {"background": ["herbalist", "monk"]}, "outcomes": [
				{"if": "real", "text": "{name2} sniffs, tastes, and nods slowly. \"Willow, poppy, sulphur. Real.\" The man sighs and lets the second chest go for the same price as the first, to be done with it.",
					"effects": [["gold", -25], ["supply", "surgeon_chest", 30], ["supply", "herbs", 15], ["mood", 3, "name2"]]},
				{"if": "chalk", "text": "{name2} wets a finger, tastes, and spits. \"Chalk.\" The man is already running, and the mule, sensibly, stays with the company.",
					"effects": [["supply", "bandages", 10], ["mood", 4, "name2"], ["mood_all", 2]]},
			]},
			{"text": "Take the chests from him.", "outcomes": [
				{"if": "real", "text": "He does not argue with so many blades. He only asks, as he goes, that you remember he was robbed by honest men.",
					"effects": [["supply", "surgeon_chest", 30], ["rep", -4]]},
				{"if": "chalk", "text": "He does not argue with so many blades, and laughs as he goes. By the fire the company finds out why: chalk, sawdust and coloured water, and one honest roll of linen.",
					"effects": [["supply", "bandages", 10], ["rep", -4]]},
			]},
			{"text": "Send him on his way.", "outcomes": [
				{"text": "He tips his hat as if the company had done him a kindness, and perhaps it has.", "effects": []},
			]},
		],
	},
	"camp_wet_sack": {
		"place": "camp", "cooldown": 30, "season_weight": {"spring": 1.5, "autumn": 1.5, "winter": 0.5}, "needs": {"supply": {"food": 20}},
		"title": "The wet sack",
		"text": "It rained in the night, and the rain found the one place where the canvas had worn through. In the grey morning {name} lifts the food sack and it sags like a drowned dog: the bottom of it sour, swollen and furred green.",
		"choices": [
			{"text": "Throw out everything it touched.", "outcomes": [
				{"text": "A quarter of the stores go into a ditch. The crows are delighted. Nobody else is.",
					"effects": [["lose_supply", "food", 0.25], ["mood_all", -1]]},
			]},
			{"text": "Dry what can be dried and boil the rest.", "outcomes": [
				{"chance": 50, "text": "Spread on cloaks in the thin sun, most of it comes back to something like food. It tastes of wet canvas for a week.",
					"effects": [["lose_supply", "food", 0.1], ["time", 0.3]]},
				{"chance": 50, "text": "Most of it comes back to something like food, and some of it comes back up again that night.",
					"effects": [["lose_supply", "food", 0.1], ["time", 0.3], ["hurt_some", 0.2, 1, 3]]},
			]},
			{"text": "{name2} sorts the good from the bad, grain by grain.", "needs": {"trait": ["thrifty"], "background": ["miller"]}, "outcomes": [
				{"text": "{name2} sits cross-legged in the mud all morning, sifting, sniffing, sorting into two piles, and will not be hurried. The bad pile is very small.",
					"effects": [["lose_supply", "food", 0.05], ["time", 0.3], ["mood", 3, "name2"]]},
			]},
		],
	},
	"camp_rats": {
		"place": "camp", "cooldown": 30, "needs": {"supply": {"grain": 10}},
		"title": "Rats in the grain",
		"text": "Something squeals under the cart at dawn. When {name} drags the grain sack out, a dozen brown shapes pour out of the hole chewed in its bottom and are gone into the grass. Inside: droppings, chewed husks, and a warm nest of hairless pink young.",
		"choices": [
			{"text": "Sift out what is clean.", "outcomes": [
				{"text": "It takes half the morning and a good deal of swearing. Half the sack is fit to eat. Probably.",
					"effects": [["lose_supply", "grain", 0.5], ["time", 0.3]]},
			]},
			{"text": "Burn the sack, rats and all.", "outcomes": [
				{"text": "The sack goes on the fire with everything in it. It stinks, and it is the last of the grain, but nobody will be sick.",
					"effects": [["lose_supply", "grain", 1.0]]},
			]},
			{"text": "Shake it out and eat it as it is.", "outcomes": [
				{"chance": 50, "text": "Porridge is porridge. Nobody looks too closely at the bowl.",
					"effects": [["mood_all", -2]]},
				{"chance": 50, "text": "Porridge is porridge, until the fever comes two days later.",
					"effects": [["mood_all", -2], ["hurt_some", 0.33, 1, 3], ["time", 0.5]]},
			]},
			{"text": "{name2} has seen this a hundred times.", "needs": {"background": ["rat_catcher"]}, "outcomes": [
				{"text": "{name2} has the sack hung from a branch, the hole sewn shut and three of the rats on a stick before breakfast. \"Only the bottom went,\" says {name2}. \"They always start at the bottom.\"",
					"effects": [["lose_supply", "grain", 0.15], ["mood", 5, "name2"], ["mood_all", 1]]},
			]},
		],
	},
	"town_hungry_village": {
		"place": "town", "cooldown": 40, "season_weight": {"winter": 2.0, "spring": 1.5, "autumn": 0.3}, "needs": {"kinds": ["village"], "supply": {"food": 30}},
		"title": "Empty bellies",
		"text": "The harvest in {settlement} failed, and then the tax-men came anyway. Children with big eyes and thin arms watch the company's packs from the doorways. The reeve, a stooped woman with a ring of keys at her belt, comes to meet you with her hands open. \"We can't pay for it,\" she says. \"I'm asking anyway.\"",
		"choices": [
			{"text": "Give them a quarter of the food.", "outcomes": [
				{"text": "The sacks are opened in the square. Nobody in {settlement} will forget the company's name, and the company eats a little less proudly and a little more thinly for a while.",
					"effects": [["lose_supply", "food", 0.25], ["rep", 12], ["glory", 3], ["mood_all", 2]]},
			]},
			{"text": "Sell them some, at a fair price.", "outcomes": [
				{"text": "The reeve scrapes together what the village has: a few coins, a ring, a good knife. It is not much, and it is fair.",
					"effects": [["lose_supply", "food", 0.2], ["gold", 25], ["rep", 4]]},
			]},
			{"text": "{name2} shows them how to make bread out of acorns.", "needs": {"background": ["farmer", "shepherd", "monk"]}, "outcomes": [
				{"text": "{name2} has eaten acorn bread in a bad year and knows the trick of leaching out the bitterness. By evening there are loaves on every hearth, grey and heavy and filling.",
					"effects": [["lose_supply", "food", 0.1], ["rep", 8], ["mood", 5, "name2"]]},
			]},
			{"text": "We have our own to feed.", "outcomes": [
				{"text": "The reeve nods as though she expected nothing else. The children watch the company all the way out of the village.",
					"effects": [["rep", -4], ["mood_all", -2]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 6: trade (step 32f-2)
	"town_late_load": {
		"place": "town", "cooldown": 40, "needs": {"kinds": ["town", "city"]}, "states": {"honest": 65, "hunted": 35},
		"title": "Before the gates close",
		"text": "A merchant stands in the square of {settlement} beside three great wine jars, turning his hat in his hands. The sun is going down.\n\"I must be out of the gates before they close,\" he says, not quite looking at you, \"and I cannot take these with me. Three jars of the black southern. Eighty gold for the lot. It is worth twice that, and you know it.\"",
		"choices": [
			{"text": "Buy the three jars (80 gold).", "cost": 80, "outcomes": [
				{"if": "honest", "text": "He is gone before the last jar is roped down, running, his hat left lying on the stones. The wine is exactly what he said it was.", "effects": [["gold", -80], ["goods", "wine", 3]]},
				{"if": "hunted", "text": "He is gone before the last jar is roped down. A quarter of an hour later the watch comes round the corner, asking about a cellar broken into. They can prove nothing, and they look at the company for a long time.", "effects": [["gold", -80], ["goods", "wine", 3], ["rep", -5]]},
			]},
			{"text": "{name2} asks him who is coming after him.", "needs": {"background": ["thief", "drover"]}, "cost": 50, "outcomes": [
				{"if": "honest", "text": "\"My wife's brothers,\" the merchant admits. \"All five.\" {name2} laughs so hard, and so loudly, that the price comes down by thirty just to make it stop.", "effects": [["gold", -50], ["goods", "wine", 3], ["mood", 4, "name2"]]},
				{"if": "hunted", "text": "The merchant looks at {name2}, recognises a colleague, and simply runs. The jars stay. {name2} has a fair idea whose cellar they came from, and their owner is very glad to have them back.", "effects": [["gold", 40], ["rep", 6], ["mood", 4, "name2"]]},
			]},
			{"text": "Ask the watch to have a look at the jars first.", "outcomes": [
				{"if": "honest", "text": "The watch has no quarrel with him, but by the time they have said so the gates are shut. He sits down on his jars and tells you, at some length, what he thinks of careful people.", "effects": [["rep", 1]]},
				{"if": "hunted", "text": "The watch knows those jars. They were in the steward's cellar this morning. There is a reward, and a merchant with no hat being walked to the lock-up.", "effects": [["gold", 30], ["rep", 6]]},
			]},
			{"text": "Wish him luck.", "outcomes": [
				{"text": "He looks at the sun, and at the jars, and starts to roll the first of them towards the gate with his foot.", "effects": []},
			]},
		],
	},
	"town_hidden_grain": {
		"place": "town", "cooldown": 45, "season_weight": {"autumn": 2.0, "winter": 1.5}, "needs": {"kinds": ["village"], "house": true},
		"title": "Under the chapel floor",
		"text": "{name} leans on the wrong board in the chapel of {settlement}, and it tips. Underneath, sack upon sack of grain, dry and sweet-smelling, reaches back into the dark. When you look up, the whole village is standing in the door. The reeve is holding a hayfork, badly.\n\"The lord's men took their share,\" she says. \"Then they came back and took the next one. We told them that was all there was.\"",
		"choices": [
			{"text": "Put the board back. You saw nothing.", "outcomes": [
				{"text": "The hayfork comes down, slowly. That evening there is bread and cheese on the company's table that nobody remembers ordering, and nobody will take money for it.", "effects": [["supply", "bread", 10], ["rep", 10], ["mood_all", 2]]},
			]},
			{"text": "Point out that silence is worth a sack.", "outcomes": [
				{"text": "The reeve hands up a sack without a word. It is the quietest bargain the company has ever made, and none of you can find anything to say about it on the road.", "effects": [["supply", "grain", 30], ["rep", -6], ["mood_all", -2]]},
			]},
			{"text": "Tell the lord's steward.", "outcomes": [
				{"text": "The steward pays promptly, and sends carts. You are gone before they come, but not before the children have learned what the company looks like.", "effects": [["gold", 60], ["rep_house", 8], ["rep", -16], ["mood_all", -4]]},
			]},
			{"text": "{name2} shows them a better place.", "needs": {"background": ["thief", "farmer", "rat_catcher"]}, "outcomes": [
				{"text": "\"The chapel is the first place anyone looks,\" says {name2}, and leads the reeve to a dry well, a false bottom and a layer of clay. By morning the chapel floor is only a floor. The reeve kisses {name2} on both cheeks.", "effects": [["rep", 14], ["glory", 1], ["mood", 5, "name2"]]},
			]},
		],
	},
	"town_two_guilds": {
		"place": "town", "cooldown": 45, "needs": {"kinds": ["town", "city"]},
		"title": "One contract, two weavers",
		"text": "Two master weavers of {settlement} are bidding for one contract, new cloaks for the whole garrison, and tonight somebody is going to break somebody's looms. Both have had the same idea about what to do. They meet in front of your table, each with a purse, each pretending not to see the other.\n\"One night's watch at my door,\" says the tall one.\n\"At mine,\" says the wide one. \"And for more.\"",
		"choices": [
			{"text": "Stand at the tall one's door.", "outcomes": [
				{"chance": 60, "text": "Nobody comes. At dawn the tall one, who has not slept either, pays you in coin and in crimson.", "effects": [["gold", 25], ["goods", "dyed_cloth", 1], ["rep", 2]]},
				{"chance": 40, "text": "They come with mallets, six of them, apprentices mostly. It is short and noisy. {name} stops a mallet with an eyebrow, and the looms are saved.", "effects": [["gold", 25], ["goods", "dyed_cloth", 1], ["injury", "swollen_eye"], ["rep", 3]]},
			]},
			{"text": "Stand at the wide one's door.", "outcomes": [
				{"chance": 60, "text": "Nobody comes. The wide one pays what he said, coin by coin, watching each of them go.", "effects": [["gold", 55]]},
				{"chance": 40, "text": "They come over the roof. {name} goes up after them and comes down with them, faster than anyone meant to. The looms are saved.", "effects": [["gold", 55], ["injury", "concussion"], ["rep", 2]]},
			]},
			{"text": "Take both purses, and sit down exactly halfway.", "outcomes": [
				{"chance": 55, "text": "Each sees swords near his rival's door and keeps his boys at home. In the morning both thank you, separately, and warmly. The company laughs about it for a week.", "effects": [["gold", 85], ["mood_all", 3]]},
				{"chance": 45, "picture": "town_two_guilds_smashed", "text": "At midnight both workshops are smashed at once. At a quarter past, two master weavers come round the same corner, looking for you, and for the first time in years they are in agreement.", "effects": [["rep", -9], ["mood_all", -1]]},
			]},
			{"text": "{name2} gets them drunk in the same room.", "needs": {"background": ["mummer", "fair_champion"], "trait": ["drinker"]}, "cost": 5, "outcomes": [
				{"text": "By the third jug they have discovered that they both hate the garrison. By the fifth they have cut the contract down the middle. {name2} is carried to bed on a bolt of blue cloth, which the company is told to keep.", "effects": [["gold", -5], ["goods", "dyed_cloth", 1], ["goods", "fine_linen", 1], ["rep", 8], ["mood", 5, "name2"]]},
			]},
		],
	},
	"town_amber_seller": {
		"place": "town", "cooldown": 40, "needs": {"tavern": true}, "states": {"amber": 50, "resin": 50},
		"title": "The dragonfly",
		"text": "An old woman unties a kerchief on your table in {settlement}. In it lies a lump of amber as big as a goose egg, and in the amber, wings spread, a whole dragonfly.\n\"My mother found it,\" she says. \"My mother is dead. Sixty gold.\"\nIt is the finest piece anyone at the table has ever seen. That is what is wrong with it.",
		"choices": [
			{"text": "Buy it (60 gold).", "cost": 60, "outcomes": [
				{"if": "amber", "text": "She counts the coins twice and ties them in the kerchief where the dragonfly was. It never goes soft, never clouds, and every merchant you show it to goes very quiet.", "effects": [["gold", -60], ["goods", "amber", 1]]},
				{"if": "resin", "text": "By the fire that night it goes soft, and the dragonfly's leg comes off in {name}'s fingers. Pine resin. The dragonfly, at least, was real.", "effects": [["gold", -60], ["mood_all", -1]]},
			]},
			{"text": "{name2} rubs it on a sleeve and holds it to a straw.", "needs": {"background": ["herbalist", "monk", "salt_boiler"]}, "cost": 60, "outcomes": [
				{"if": "amber", "text": "The straw leaps to it and clings. {name2} says nothing at all, very carefully, until the woman has her gold, and then says a good deal.", "effects": [["gold", -60], ["goods", "amber", 1], ["mood", 4, "name2"]]},
				{"if": "resin", "text": "The straw lies there. {name2} looks at the old woman. The old woman looks at {name2}, sighs, buys the table a round, and leaves by the kitchen.", "effects": [["mood_all", 2], ["mood", 3, "name2"]]},
			]},
			{"text": "Give her five gold for the story, and leave her the stone.", "cost": 5, "outcomes": [
				{"text": "She looks at the coins for some time. Then she tells you about her mother, properly, and it is a better story than the first one. She has to be asked to leave when the tavern closes.", "effects": [["gold", -5], ["mood_all", 3], ["rep", 2]]},
			]},
			{"text": "Tell her to try the next table.", "outcomes": [
				{"text": "She ties up the dragonfly, wishes you good health, and tries the next table. They buy it.", "effects": []},
			]},
		],
	},
	"road_empty_cart": {
		"place": "road", "cooldown": 40, "needs": {"road": true},
		"title": "Nobody on the box",
		"text": "A merchant's cart comes down the road towards the company at a walk. The horse knows the way home and is taking it. The reins drag in the mud. There is a hat on the box, blood on the tailboard, and most of a load still under the canvas. There is nobody.",
		"choices": [
			{"text": "Lead it home to {settlement}.", "outcomes": [
				{"text": "The horse was right about the road. People run out when they see it, and stop running when they see the box. A woman takes the hat and goes back inside. The merchant's partner counts the load twice, and pays what honesty is worth.", "effects": [["gold", 40], ["rep", 10], ["time", 0.3]]},
			]},
			{"text": "Follow the blood back up the road.", "outcomes": [
				{"chance": 50, "picture": "road_empty_cart_alive", "text": "Half a league back, the hat's owner is sitting in a ditch, holding his own arm together and swearing without stopping for breath. He had thrown himself off when they came, and rolled. He insists the company take a block of his salt.", "effects": [["gold", 30], ["goods", "salt", 1], ["rep", 8], ["time", 0.3]]},
				{"chance": 50, "picture": "road_empty_cart_robbers", "text": "Half a league back, some men are dividing a purse beside something under a cloak. They look up. Nobody bothers to say anything.", "effects": [["rep", 6], ["fight", ["raider", "raider", "raider_archer"], "bandits"]]},
			]},
			{"text": "{name2} reads the road.", "needs": {"background": ["hunter", "trapper", "drover"]}, "outcomes": [
				{"picture": "road_empty_cart_alive", "text": "{name2} walks back a little way, bent double, touching nothing. \"Four of them. One limps. They went that way, and they are not hurrying.\" The merchant is found under a hedge, alive, and pays for it.", "effects": [["reveal_party"], ["gold", 30], ["rep", 8], ["xp", 20, "name2"], ["time", 0.2]]},
			]},
			{"text": "See what is under the canvas.", "outcomes": [
				{"text": "Salt, and tin, and a child's wooden horse wrapped in a shirt. The company takes the salt and the tin. The horse goes on down the road alone, pulling its hat.", "effects": [["goods", "salt", 1], ["goods", "tin", 1], ["rep", -12], ["mood_all", -2]]},
			]},
		],
	},
	"camp_grave_goods": {
		"place": "camp", "cooldown": 25, "needs": {"goods": ["old_coins", "arm_ring", "kings_comb", "burial_mask"]},
		"title": "What the dead keep",
		"text": "{name} wakes the camp before dawn. The things you took from the dead have moved. They were at the bottom of a pack, tied up in sacking. Now they lie in a neat row beside the embers, polished bright, facing the road you came by. Nobody will admit to having done it. The one on watch saw nothing, and is very white.",
		"choices": [
			{"text": "Bury them here, with whatever words anyone remembers.", "outcomes": [
				{"text": "It turns out everyone remembers some. The hole is small, and it is filled in very quickly. The company marches lighter all day, and not only by the weight.", "effects": [["lose_goods", ["old_coins", "arm_ring", "kings_comb", "burial_mask"], 99], ["mood_all", 5]]},
			]},
			{"text": "Tie them up again, tighter.", "outcomes": [
				{"chance": 55, "text": "Nothing more happens. Everybody lies awake to make sure of it.", "effects": [["mood_all", -3]]},
				{"chance": 45, "picture": "camp_grave_goods_polisher", "text": "The next morning {name} is found sitting by the embers, asleep, with raw red fingers and a rag, still polishing.", "effects": [["mood", -10], ["mood_all", -3], ["hurt", 0.15]]},
			]},
			{"text": "{name2} knows how such things are quieted.", "needs": {"background": ["barrow_warden", "monk"], "trait": ["superstitious", "pious"]}, "outcomes": [
				{"text": "Salt in a ring, an iron nail through the sacking, and a few low words that {name2} will not repeat afterwards. The things stay where they are put. Mostly.", "effects": [["mood", 4, "name2"], ["mood_all", 1], ["xp", 15, "name2"]]},
			]},
			{"text": "Sit up tonight and see who does it.", "outcomes": [
				{"chance": 60, "picture": "camp_grave_goods_polisher", "text": "It is {name}, eyes shut, humming, buffing away with a sleeve. Woken, {name} is furious with everyone. The laughing goes on until sunrise, rather higher than usual.", "effects": [["mood", -3], ["mood_all", 3]]},
				{"chance": 40, "text": "Towards the third hour every ember goes out at once. When somebody gets a flame lit, the row is there, polished, and one thing longer than it was.", "effects": [["goods", "old_coins", 1], ["mood_all", -5]]},
			]},
		],
	},
	"town_stolen_silver": {
		"place": "town", "cooldown": 35, "needs": {"goods": ["silver_spoons", "wedding_chain", "bishops_ring", "church_candlesticks"]},
		"title": "Names scratched in silver",
		"text": "One of the company's packs comes open on the steps of the inn at {settlement}, and something silver rolls into the gutter. An old man stops it with his stick. He looks at it for a long time without picking it up.\n\"There ought to be a scratch on the back of that,\" he says. \"My daughter did it, when she was six. We never told her we'd seen.\"\nThere is a scratch on the back.",
		"choices": [
			{"text": "Give it back to him.", "outcomes": [
				{"text": "He does not thank you. He puts it inside his shirt, and stands there, and then takes off his hat to the company, one by one. The innkeeper, who has been watching, does not charge for the beds.", "effects": [["lose_goods", ["silver_spoons", "wedding_chain", "bishops_ring", "church_candlesticks"], 1], ["rep", 10], ["glory", 2], ["mood_all", 3]]},
			]},
			{"text": "{name2} asks him who took it, and when.", "needs": {"background": ["watchman", "castle_guard", "border_veteran"], "trait": ["grudge_keeper"]}, "outcomes": [
				{"text": "He remembers everything: the day, the horses, the one with the split lip, the way they rode. {name2} asks good questions, gently. The silver goes back to the old man, and the company now knows where to look.", "effects": [["lose_goods", ["silver_spoons", "wedding_chain", "bishops_ring", "church_candlesticks"], 1], ["reveal_party"], ["rep", 10], ["xp", 15, "name2"]]},
			]},
			{"text": "Sell it to him, for what he has.", "outcomes": [
				{"text": "What he has is eleven gold and a good knife. He lays them on the step in a row, very carefully, and does not haggle. Several people have stopped to look.", "effects": [["lose_goods", ["silver_spoons", "wedding_chain", "bishops_ring", "church_candlesticks"], 1], ["gold", 14], ["rep", -4], ["mood_all", -2]]},
			]},
			{"text": "Tell him he is mistaken.", "outcomes": [
				{"text": "\"Yes,\" he says after a while. \"I expect there are a great many of them.\" He is still standing there when the company leaves in the morning.", "effects": [["rep", -6], ["mood_all", -3]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 7 (step 43e): beasts on the leash. {beast}: a tamed one somebody leads; {name}: who.
	"town_child_beast": {
		"place": "town", "cooldown": 40, "needs": {"beast": "led"},
		"title": "Somebody who is not afraid",
		"text": "The road before the gate of {settlement} empties round {beast}, as roads do. One child does not go. She is five, or six, with no shoes and a crust in her hand, and she walks straight up, looks {beast} in the eye, and holds out the crust.\n{name} has the leash in both hands and has stopped breathing. So has everybody else.",
		"choices": [
			{"text": "Let her.", "outcomes": [
				{"chance": 75, "text": "{beast} takes the crust as if it were made of glass, and stands there with it, not knowing what comes next. Somebody laughs, too loudly. By evening every child in {settlement} has been told to stay away, and has been.", "effects": [["rep", 8], ["mood_all", 3], ["beast_xp", 40]]},
				{"chance": 25, "text": "{beast} takes the crust, and the sleeve with it. The child is not hurt. She is furious about the sleeve. Her mother is furious about the rest.", "effects": [["rep", -6], ["gold", -5], ["mood", -4]]},
			]},
			{"text": "Shorten the leash, and carry her back.", "outcomes": [
				{"text": "{name} hands the leash to the nearest pair of hands, gets an arm round the child, and takes her to a woman the colour of whey. All the way there she holds the crust out over {name}'s shoulder.", "effects": [["rep", 3]]},
			]},
			{"text": "{name2} kneels down beside her.", "needs": {"background": ["shepherd", "farmer", "houndsman", "bear_leader"]}, "outcomes": [
				{"text": "\"Flat hand,\" says {name2}. \"Fingers together. Look at the ground, not at the eyes.\" She does it perfectly. When it is over she asks what the beast is called, and says the name twice over to herself, so as to have it.", "effects": [["rep", 10], ["mood", 4, "name2"], ["mood_all", 2], ["beast_xp", 40]]},
			]},
			{"text": "Say, so that everyone hears, that it has eaten already.", "outcomes": [
				{"text": "The company thinks this is very funny. Nobody else does. The road stays empty until you have gone, and so does the tavern.", "effects": [["rep", -4], ["mood_all", 2]]},
			]},
		],
	},
	"town_lord_beast": {
		"place": "town", "cooldown": 50, "needs": {"beast": "led", "house": true},
		"title": "Everybody has bears",
		"text": "A steward in good boots walks twice round {beast}, at the length of a spear, and then a third time.\n\"{house} has a pit,\" he says, \"and a wall round it, and guests at the end of the month. There are bears. Everybody has bears. It would be {offer} gold for this, today, and no questions about where it has been sleeping.\"\n{name} says nothing, and winds the leash once more round the hand.",
		"choices": [
			{"text": "Sell it ({offer} gold).", "outcomes": [
				{"text": "{name} takes off the collar, puts it in a pocket, and gives the steward the bare rope. {beast} goes along quite quietly, and looks back once, at the gate. Nobody asks {name} for anything that evening.", "effects": [["sell_beast"], ["rep_house", 6], ["mood", -15], ["mood_all", -3]]},
			]},
			{"text": "It is not for sale.", "outcomes": [
				{"text": "\"Everything is for sale,\" says the steward, not unkindly. Then he looks at {name}'s face. \"Ah,\" he says. \"In that case, keep it away from the walls at night. There are people here who hunt.\"", "effects": [["mood", 6], ["rep_house", -3]]},
			]},
			{"text": "Let the guests come and look at it, for a price.", "outcomes": [
				{"chance": 60, "text": "Eleven of them come, in furs, and stand behind the company's shields and squeal. {beast} yawns. It is the yawn they talk about afterwards.", "effects": [["gold", 45], ["glory", 2], ["mood_all", 2]]},
				{"chance": 40, "text": "One of the young ones throws a chicken bone, for a wager. {beast} brings back the bone. It also brings back the hat.", "effects": [["gold", 20], ["rep_house", -5], ["mood_all", 4], ["beast_xp", 30]]},
			]},
			{"text": "{name2} has a story to sell instead.", "needs": {"background": ["mummer", "drover"], "trait": ["grasping", "drinker"]}, "outcomes": [
				{"text": "\"It ate the last lord who bought it,\" says {name2}, and tells him how, with both arms. The steward goes home without the beast and thirty gold lighter, very pleased, with a tale that will be his own by Sunday.", "effects": [["gold", 30], ["rep_house", 3], ["mood", 5, "name2"]]},
			]},
		],
	},
	"road_sheep_gone": {
		"place": "road", "cooldown": 40, "needs": {"beast": "led", "village": 6}, "states": {"wolves": 65, "guilty": 35},
		"title": "Eleven sheep",
		"text": "Nine men with hayforks stand across the road, and a tenth with a lantern, though it is noon. They are from {settlement}. They have lost eleven sheep since Sunday, and on Sunday the company camped two hills away.\nNobody points at {beast}. Everybody is looking at it.",
		"choices": [
			{"text": "Pay for the sheep (60 gold).", "cost": 60, "outcomes": [
				{"if": "wolves", "text": "The oldest counts the coins along the shaft of his hayfork, twice. \"That's handsome,\" he says. Three days later, with the company far away, they lose the twelfth, and they feel badly about it for years.", "effects": [["gold", -60], ["rep", 12]]},
				{"if": "guilty", "text": "The oldest counts the coins along the shaft of his hayfork, twice. \"That's handsome,\" he says, and stands aside. {beast} does not look at the sheep in the next field in a way that {name} notices.", "effects": [["gold", -60], ["rep", 9], ["mood", -2]]},
			]},
			{"text": "Show them its jaws, and hold them against the bite.", "outcomes": [
				{"if": "wolves", "text": "They have brought a leg along, in a sack. The bite is too narrow by a thumb. \"Wolves, then,\" says the oldest, and takes his hat off to {beast}, which nobody has done before. He says where he thinks they lie up.", "effects": [["rep", 6], ["reveal_lair", "wolves"], ["mood_all", 2]]},
				{"if": "guilty", "text": "They have brought a leg along, in a sack. It fits. It fits very well. There is a silence, and then there is a bill.", "effects": [["gold", -40], ["rep", -8], ["mood", -5]]},
			]},
			{"text": "{name2} goes up to the fold with them.", "needs": {"background": ["hunter", "trapper", "shepherd", "houndsman"]}, "outcomes": [
				{"if": "wolves", "text": "{name2} walks once round the fold with both hands behind the back. \"Five of them. The big one is lame in front. They go home that way.\" The men look at the hill, and at their hayforks, and then at the company.", "effects": [["reveal_party"], ["rep", 10], ["xp", 20, "name2"]]},
				{"if": "guilty", "text": "{name2} looks at the tracks round the fold for a long time, and rubs out the clearest of them with a boot. \"Wolves,\" says {name2}. It is a week before {name2} laughs at anything.", "effects": [["rep", 4], ["mood", -6, "name2"], ["mood", -3]]},
			]},
			{"text": "Walk on, and let them move.", "outcomes": [
				{"text": "They move. They count the company as it goes by, and the beast, and they will remember both numbers.", "effects": [["rep", -12], ["mood_all", -1]]},
			]},
		],
	},
	"camp_beast_gift": {
		"place": "camp", "cooldown": 35, "needs": {"beast": "led"}, "states": {"deer": 45, "purse": 30, "boot": 25},
		"title": "What it brought",
		"text": "{name} wakes to a weight on the blankets. {beast} has been out in the dark, nobody knows how, because the knot is still tied; and it has come back with something. It has laid it on {name}'s feet, and it is waiting to be told.",
		"choices": [
			{"text": "See what it is.", "outcomes": [
				{"if": "deer", "text": "A young roebuck, hardly chewed. The cook is woken. Nobody minds.", "effects": [["supply", "game", 12], ["mood_all", 3]]},
				{"if": "purse", "text": "A purse, with the strap bitten through. There is most of a belt on the strap. There is nobody in the belt, and {name} decides, after some thought, not to go and look.", "effects": [["gold", 35], ["mood", -2]]},
				{"if": "boot", "text": "A boot, a good one, still warm. At first light its owner hops out of the trees with both hands in the air. He was sent to count the company, he says, and he is quite ready to say by whom.", "effects": [["reveal_party"], ["gold", 10], ["mood_all", 4]]},
			]},
			{"text": "Praise it, and give it the first of whatever it is.", "outcomes": [
				{"text": "{name} does it properly, with both hands and in a very stupid voice, and only then sees that half the camp is awake and listening. Nobody ever finds out what the thing was. {beast} has eaten it.", "effects": [["mood", 6], ["mood_all", 2], ["beast_xp", 60]]},
			]},
			{"text": "{name2} follows its tracks back.", "needs": {"background": ["hunter", "trapper", "houndsman"]}, "outcomes": [
				{"text": "They lead over two brooks and through a thorn hedge to a hollow full of hares, and a line of snares that somebody set last winter and never came back for. {name2} comes home at noon, torn to pieces, and very content.", "effects": [["supply", "game", 16], ["xp", 20, "name2"], ["mood", 3, "name2"]]},
			]},
			{"text": "Tie it up again, with a better knot.", "outcomes": [
				{"text": "{name} ties three, and a fourth that a sailor once taught. In the morning {beast} is asleep beside the rope. The rope has been coiled.", "effects": [["mood_all", 2]]},
			]},
		],
	},
	# ---------------------------------------------------------------- batch 8: the swamps (step 41h)
	"road_wisps": {
		"place": "road", "cooldown": 45, "needs": {"terrain": ["swamp"], "season": ["spring", "summer", "autumn"]},
		"title": "Lights over the water",
		"text": "Dusk does not come down on a swamp: it comes up out of it. Far off over the black water a small light is walking. Then there are three. They stop when the company stops. {name} has already taken two steps off the firm ground toward them, and does not seem to have noticed.",
		"choices": [
			{"text": "Follow them. Lights mean people.", "outcomes": [
				{"chance": 40, "text": "They lead over ground that should not carry a cat, and it carries the whole company. Where they go out, one after another, there is another light behind the reeds: a dull one, of a fire somebody would rather nobody saw.",
					"effects": [["reveal_lair"], ["time", 0.3]]},
				{"chance": 60, "text": "They lead in one great, patient circle, in to the knee and in to the waist, and at grey dawn they go out politely, all three, in sight of the place where they were lit.",
					"effects": [["time", 1.0], ["mood_all", -4], ["mood", -3]]},
			]},
			{"text": "Put an arrow through the nearest one.", "who": "best_aim", "outcomes": [
				{"chance": 50, "text": "{name}'s arrow goes in, and the light goes out with a yell and a splash. It was a lantern on a pole. The other two run for it, and leave the sack they meant to fill from lost travellers' pockets, already half full.",
					"effects": [["gold", 35], ["mood", 4], ["mood_all", 1]]},
				{"chance": 50, "text": "{name}'s arrow goes straight through the light and on into the dark. The light bobs a little, the way somebody does who is trying not to laugh. Nobody hears the arrow land.", "effects": [["mood", -4], ["mood_all", -2]]},
			]},
			{"text": "{name2} knows what they are, and what they want.", "needs": {"background": ["bargeman", "fisherman", "stone_keeper"], "trait": ["superstitious"]}, "outcomes": [
				{"text": "\"Somebody who drowned here and was never said goodbye to,\" says {name2}, drops a crust into the black water, and says goodbye to them, by no name in particular. The lights stand still for a moment. Then they go ahead of the company along the dry way, and wait at every bend.",
					"effects": [["xp", 15, "name2"], ["mood", 4, "name2"], ["mood_all", 1]]},
			]},
			{"text": "Eyes on your feet, a hand on the next belt, and walk.", "outcomes": [
				{"text": "It is slow, and nobody speaks. Every so often one of the lights comes quite close, as if to look at a face.", "effects": [["time", 0.2]]},
			]},
		],
	},
	"road_bog_man": {
		"place": "road", "cooldown": 70, "needs": {"terrain": ["swamp"], "village": 8},
		"title": "The man in the peat",
		"text": "The peat-cutters of {settlement} stand in a ring with their caps off. They have dug up a man. He is as brown as a saddle and perfect down to the eyelashes, as if he had lain down last night. But the cord round his neck is plaited from something nobody grows any more, and the ring on his arm is of a silver nobody works like that.\n\"He was here before the village,\" says the oldest of them. \"We don't know who to ask.\"",
		"choices": [
			{"text": "Take the ring. He has no more use for it.", "outcomes": [
				{"chance": 60, "text": "It slides off as if he had been holding out his arm for it. Nobody stops you. Nobody looks at you either, and as you go the whole ring of them turns, a little at a time, to keep facing you.",
					"effects": [["goods", "arm_ring", 1], ["rep", -6], ["mood_all", -2]]},
				{"chance": 40, "text": "It slides off as if he had been holding out his arm for it. Then the cut wall of peat behind him gives a long wet breath and falls open. He had not been put here alone, and the others have been waiting for somebody to take the first thing.",
					"effects": [["goods", "arm_ring", 1], ["rep", -3], ["fight", ["draugr", "skeleton", "skeleton", "skeleton"], "undead"]]},
			]},
			{"text": "{name2} knows what was done here, and why.", "needs": {"background": ["barrow_warden", "monk", "stone_keeper"], "trait": ["pious"]}, "outcomes": [
				{"text": "\"He wasn't murdered. He was given,\" says {name2}, \"in a bad year, so there'd be a better one. He was the best they had.\" {name2} finds the words, or near enough. They lay him back with bread in his hands, and cut their peat from the other end of the bog from then on.",
					"effects": [["rep", 7], ["xp", 20, "name2"], ["mood", 4, "name2"], ["time", 0.2]]},
			]},
			{"text": "Help them lay him back just as he was.", "outcomes": [
				{"text": "It takes four to lower him, though he weighs no more than a child. The oldest woman ties a new cap under his chin, because of the damp.", "effects": [["rep", 4], ["mood_all", 2], ["time", 0.2]]},
			]},
			{"text": "Buy him. Somebody in a city will pay to look at him.", "outcomes": [
				{"chance": 45, "text": "A barber-surgeon on the road pays well, and in haste, and asks whether there are more. The peat-cutters had asked only one thing, that he be kept out of the sun.",
					"effects": [["gold", 60], ["rep", -12], ["mood_all", -3]]},
				{"chance": 55, "text": "He keeps for one day. By the evening there is a brown stain through the sacking, by the morning a cord, a little hair, and a smell nobody will ever get out of the blankets.",
					"effects": [["rep", -12], ["mood_all", -5]]},
			]},
		],
	},
	"road_boginka": {
		"place": "road", "cooldown": 70, "needs": {"terrain": ["swamp"], "village": 8, "season": ["spring", "summer", "autumn"]}, "states": {"child": 50, "hag": 50},
		"title": "The cradle in the reeds",
		"text": "There is a child crying in the reeds, thin and tired, as if it had been at it a long time. Twenty paces from the firm ground a willow basket rocks on the black water, though there is no wind. The light is going. Nobody puts a child there. Then again, somebody might have.",
		"choices": [
			{"text": "Send the strongest swimmer to fetch it.", "who": "best_health", "outcomes": [
				{"if": "child", "text": "It is a real one, blue with cold and furious about it. In {settlement} a door opens before anybody has knocked. They had lost their boat, and thought they had lost everything that was in it.",
					"effects": [["rep", 10], ["mood_all", 4], ["time", 0.3]]},
				{"if": "hag", "picture": "road_boginka_hag", "text": "The basket is full of wet moss, tucked in with great care. {name} has just time to see it before two long arms come up out of the water and fold round {name} from behind, the way one picks up a child. It takes four to pull {name} out of them.",
					"effects": [["hurt", 0.4], ["injury", "cracked_ribs"], ["mood_all", -3]]},
			]},
			{"text": "Call to it first, by any name, and see what answers.", "outcomes": [
				{"if": "child", "text": "It goes on crying, and takes no notice whatever of names, and that settles it: nothing that wanted you to come would be so rude. They bring it in on a rope and a shield, and carry it to {settlement}, still complaining.",
					"effects": [["rep", 8], ["mood_all", 2], ["time", 0.5]]},
				{"if": "hag", "picture": "road_boginka_hag", "text": "It stops. Then it answers, in the voice that called, and says the name back, and then the names of the others, one after another, correctly. The company leaves at a walk that is very nearly a run.",
					"effects": [["mood_all", -3], ["time", 0.1]]},
			]},
			{"text": "{name2} throws an iron nail into the basket.", "needs": {"background": ["fisherman", "bargeman", "herbalist", "blacksmith"], "trait": ["superstitious"]}, "outcomes": [
				{"if": "child", "text": "There is a howl of pure indignation. {name2} is in the water to the neck before anyone else has moved, and apologises to it all the way to {settlement}.",
					"effects": [["rep", 10], ["mood", 3, "name2"], ["mood_all", 3], ["time", 0.3]]},
				{"if": "hag", "picture": "road_boginka_hag", "text": "The crying stops in the middle of a breath. Something long, brown and wet slides off the far side of the basket without a splash, and for a moment there is a face between the reeds, a mother's face, terribly disappointed. \"They can't abide iron,\" says {name2}, and wants the nail back.",
					"effects": [["xp", 25, "name2"], ["mood", 5, "name2"]]},
			]},
			{"text": "March on. Children do not float.", "outcomes": [
				{"if": "child", "text": "It cries for a good while behind you, and then it does not. Two days later a man from {settlement} asks everybody on the road whether they have seen a basket.",
					"effects": [["mood_all", -7], ["rep", -4]]},
				{"if": "hag", "text": "It cries behind you for a mile, always at the same distance. Then, from much closer, it clicks its tongue.", "effects": [["mood_all", -3]]},
			]},
		],
	},
	"camp_sinking": {
		"place": "camp", "cooldown": 35, "needs": {"terrain": ["swamp"]},
		"title": "The ground that moves",
		"text": "By midnight the tents are leaning. By the second watch the fire has gone down, hissing, through the ground it was lit on, and the provisions are following it a finger's breadth at a time. {name} gets up to see what the noise is, and goes in to the thigh.",
		"choices": [
			{"text": "Everybody on the rope: {name} first.", "outcomes": [
				{"text": "{name} comes out with a sound like a cork, without the left boot, and lands on three others. Behind them a barrel goes under quite slowly, turning its lid to look at the stars.",
					"effects": [["lose_supply", "food", 0.25], ["mood", 6], ["mood_all", 1]]},
			]},
			{"text": "The provisions first. {name} is only stuck.", "outcomes": [
				{"chance": 65, "text": "Not a loaf is lost. {name} stands there to the waist through all of it, handing up sacks to the others, and has nothing to say. {name} goes on having nothing to say the whole of the next day.", "effects": [["mood", -12], ["mood_others", -2]]},
				{"chance": 35, "text": "Not a loaf is lost. When they get round to {name}, the mire has got a good hold, and in the pulling something in the leg gives way before it does.",
					"effects": [["injury", "wounded_leg"], ["mood", -12], ["mood_others", -3]]},
			]},
			{"text": "{name2} knows how to stand on ground like this.", "needs": {"background": ["bargeman", "tunnel_digger", "fisherman", "woodcutter"]}, "distinct": true, "outcomes": [
				{"text": "\"Lie down, all of you! Flat!\" {name2} goes over the bog on hands and knees, laying tent-poles crosswise and reeds across the poles, and in an hour the camp is standing on a floor. It creaks all night like a ship, and stays up.",
					"effects": [["xp", 20, "name2"], ["mood", 4, "name2"], ["mood_all", 1]]},
			]},
			{"text": "Everyone up, and out of here, now.", "outcomes": [
				{"text": "They get {name} out by the collar and go, in the dark, with what they can carry. They sleep at last on the first stones they find, in a heap.", "effects": [["lose_supply", "food", 0.1], ["mood_all", -4]]},
			]},
		],
	},
	"camp_bolotnik": {
		"place": "camp", "cooldown": 70, "needs": {"terrain": ["swamp"], "season": ["spring", "summer", "autumn"], "supply": {"food": 4}},
		"title": "The master of the mire",
		"text": "An old man is sitting on the company's barrel, very fat and wet through, with duckweed in his beard and his feet in a puddle that was not there before. Not one of the watch saw him come. His eyes do not blink at the same time.\n\"You've lit a fire in my parlour,\" he says, quite kindly. \"What do you pay for it?\"",
		"choices": [
			{"text": "Set supper before him, and plenty of it.", "outcomes": [
				{"chance": 75, "text": "He eats everything, bones too, wipes his mouth on his beard and goes into the bog as other people go down a stair. In the morning a row of white stones runs from the camp to the firm ground, and on the last one lies a heap of old coins, green as frogs.",
					"effects": [["lose_supply", "food", 0.15], ["goods", "old_coins", 1], ["mood_all", 2]]},
				{"chance": 25, "text": "He eats everything, bones too, and asks what there is for afters. He is still there at dawn, asleep with his mouth open and a small frog in it. Nobody thinks it wise to wake him.",
					"effects": [["lose_supply", "food", 0.35], ["mood_all", 1]]},
			]},
			{"text": "{name2} offers to drink him for it.", "needs": {"trait": ["drinker"], "background": ["mummer", "bargeman"]}, "outcomes": [
				{"chance": 60, "text": "Towards dawn the old man goes over backwards into his own puddle, laughing, and does not come up. It is a very shallow puddle. {name2} feels about in it and brings out a lump of amber as big as an egg.",
					"effects": [["goods", "amber", 1], ["mood", 6, "name2"], ["mood_all", 3]]},
				{"chance": 40, "text": "They find {name2} at sunrise on a tussock a hundred paces out, barefoot, singing, and blue with cold. The old man won the boots fairly, says {name2}, and has promised to look after them.",
					"effects": [["hurt", 0.25, "name2"], ["mood", -5, "name2"], ["mood_all", 2]]},
			]},
			{"text": "Beg his pardon, put out the fire, and move.", "outcomes": [
				{"text": "\"Well brought up,\" he says to the barrel, as the last of them leaves. It is a cold night, and a long way to the next dry place. Nobody follows.", "effects": [["mood_all", -2], ["time", 0.3]]},
			]},
			{"text": "Tell him whose parlour it is now.", "outcomes": [
				{"text": "He sighs, as over a glass somebody has broken, and is not there any more. The puddle is, and it spreads. He does not trouble himself with such things. He has people for that, everybody who ever went under here.",
					"effects": [["fight", ["drowned_man", "drowned_man", "drowned_man", "drowned_man"], "drowned"]]},
			]},
		],
	},
	"battle_mire_keeps": {
		"place": "battle", "cooldown": 40, "needs": {"terrain": ["swamp"], "factions": ["bandits", "orcs", "goblins"]},
		"title": "What the mire keeps",
		"text": "The fight is over, and the bog is already tidying up. The dead go down slowly, without lying down, with their purses on. Their chest is going too, one corner first, ten paces out on ground that trembles like a pudding. A rope is still tied to its handle. The other end of the rope is out there as well.",
		"choices": [
			{"text": "{name} crawls out to it over the shields of the dead.", "outcomes": [
				{"chance": 60, "text": "Flat on the belly, one shield, then the next, then the one behind moved to the front. {name} gets the rope in the teeth and comes back backwards. The chest comes after, sulking.", "effects": [["gold", 70], ["mood", 4], ["mood_all", 1]]},
				{"chance": 40, "text": "The third shield tips. They haul {name} back by the ankles, black to the hair, coughing up bog, with one fist shut. In the fist is as much as a fist holds.",
					"effects": [["gold", 30], ["hurt", 0.3], ["mood", -6]]},
			]},
			{"text": "Throw a hook, and haul from the bank.", "outcomes": [
				{"chance": 50, "text": "At the ninth throw it bites. The lid comes off on the way, and half of what was in there stays in there.", "effects": [["gold", 45], ["time", 0.2]]},
				{"chance": 50, "text": "At the ninth throw it bites. At the tenth heave the whole company sits down at once, holding a handle.",
					"effects": [["time", 0.2], ["mood_all", -1]]},
			]},
			{"text": "{name2} fetches it, without so much as getting wet.", "needs": {"background": ["bargeman", "fisherman"], "trait": ["light_footed", "flight", "hollow_boned"]}, "distinct": true, "outcomes": [
				{"text": "{name2} looks at the ground for a while, as one looks at a horse, then goes out to the chest in eleven quick steps and comes back in eleven others. \"You just mustn't stop,\" says {name2}, and will not explain it further.",
					"effects": [["gold", 70], ["xp", 15, "name2"], ["mood", 4, "name2"]]},
			]},
			{"text": "Leave it. Nobody drowns for a box.", "outcomes": [
				{"text": "They stand and watch it go. At the very last the lid rises a little, as if to say something, and then there is only the black water, quite flat. Everybody is there to see it, and that is worth something too.", "effects": [["mood_all", 2]]},
			]},
		],
	},
	# ---------------------------------------------------------------- the Chudo-Yudo (batch 9, step 46d; Kalinov)
	"kalinov_rumour": {
		"place": "town", "cooldown": 0, "priority": true, "needs": {"kalinov": "rumour"},
		"title": "The bridge nobody crosses",
		"text": "The carters at the next table have stopped talking, and carters do not. It is about a bridge, they say in the end, the one by {village}, {way}. Nobody crosses it after dark now. The river under it has begun to burn. Not the reeds, not a boat. The river.\n\"And there is something on the far bank,\" says the youngest. \"My brother counted its heads. He got to six, and ran.\"",
		"choices": [
			{"text": "\"Where exactly is this bridge?\"", "outcomes": [
				{"text": "They draw it on the table in beer: a river, a line across it, and a small wet ring for {village}. \"They have a hut there, and an elder with some sense,\" says the oldest. \"They had a watchman, too.\"", "effects": [["kalinov", "heard"]]},
			]},
			{"text": "Buy them a jug, and hear the rest (10 gold).", "cost": 10, "outcomes": [
				{"text": "The jug brings out the oldest, who has not said a word. \"There were three brothers who kept watch on such a bridge. Six heads the first night. Nine the second. Twelve. And it is no use cutting them off, they come back. You have to put fire to the place.\" He looks into his cup. \"Two of the brothers slept through it.\"", "effects": [["gold", -10], ["kalinov", "heard"]]},
			]},
		],
	},
	"kalinov_rumour_again": {
		"place": "town", "picture_of": "kalinov_rumour", "cooldown": 0, "priority": true, "needs": {"kalinov": "rumour_again"},
		"title": "It had a brother",
		"text": "Nobody in {settlement} says good evening. They look at the pail with the lid on it that one of the company carries, and make room.\n\"You will want to hear this from us,\" the innkeeper says. \"There is another. By {village}, {way}. The river has been burning for two nights, and the storks have gone.\"",
		"choices": [
			{"text": "\"We know how this goes.\"", "outcomes": [
				{"text": "\"That is what we hoped,\" says the innkeeper, and does not take money for the beer. In the pail, something turns over.", "effects": [["kalinov", "heard"], ["mood_all", 1]]},
			]},
			{"text": "\"How many of them are there?\"", "outcomes": [
				{"text": "The old people in the corner talk it over. They agree on three, or on twelve, or on as many as there are bridges. They also agree that the mother has not been seen yet.", "effects": [["kalinov", "heard"]]},
			]},
		],
	},
	"kalinov_elder": {
		"place": "town", "cooldown": 1, "priority": true, "needs": {"kalinov": "elder"},
		"title": "The village by the bridge",
		"text": "In {settlement} the shutters are nailed up at noon. The elder is a small woman with flour to the elbows who has not slept, and she walks once round the company before she speaks. She looks at hands, and at scars, and counts under her breath.\n\"You might do,\" she says. \"It comes over the bridge in the dark. Six heads the first night, nine the second, twelve the third, and what you cut off grows again unless you burn it. If it gets over, we are what is on this side. There is a hut by the bridge, {way}. We have no money to speak of. We have pitch.\"",
		"choices": [
			{"text": "\"We will hold your bridge.\"", "outcomes": [
				{"text": "She nods, as if a price had been named and were fair, and has three pots of pitch carried out, stopped with rag. \"It comes {when},\" she says. \"Be there when the light goes. And do not all sit down at once. The last ones who came to watch sat down.\"", "effects": [["kalinov", "accept"], ["item", "fire_pot"], ["item", "fire_pot"], ["item", "fire_pot"]]},
			]},
			{"text": "\"Not yet. There are things to buy first.\"", "outcomes": [
				{"text": "\"Then buy them,\" says the elder. \"It is still looking at us from over there. When it has looked enough, it will not ask whether you are ready.\"", "effects": []},
			]},
			{"text": "\"No. That is not work for anybody.\"", "outcomes": [
				{"text": "She does not argue. She goes back in, and through the door you can see that she has been baking: loaves for a long road, one beside another on every bench in the house. They will not have been enough.", "effects": [["kalinov", "refuse"], ["mood_all", -4]]},
			]},
		],
	},
	"kalinov_elder_again": {
		"place": "town", "picture_of": "kalinov_elder", "cooldown": 1, "priority": true, "needs": {"kalinov": "elder_again"},
		"title": "The next bridge",
		"text": "The elder of {settlement} is a man with one ear, and he has the pitch ready in the yard. He has heard it all from the East: the six, the nine, the twelve, the finger.\n\"They say you did this once before,\" he says. \"They say you threw a boot.\" He seems to find some comfort in the boot. \"The bridge is {way}. There is a hut. We mended the roof.\"",
		"choices": [
			{"text": "\"We will hold your bridge.\"", "outcomes": [
				{"text": "\"It comes {when},\" he says, and shakes every hand there is, one after another, claws and all. Behind him the children have been put up on the roofs to see you go.", "effects": [["kalinov", "accept"], ["item", "fire_pot"], ["item", "fire_pot"], ["item", "fire_pot"]]},
			]},
			{"text": "\"Not yet. There are things to buy first.\"", "outcomes": [
				{"text": "\"Of course,\" he says. \"You know better than we do what a night there costs.\"", "effects": []},
			]},
			{"text": "\"Not again.\"", "outcomes": [
				{"text": "He looks at the pail with the lid on it for a while. \"No,\" he says. \"I would not, either.\" By evening there are carts on the road, but not enough of them.", "effects": [["kalinov", "refuse"], ["mood_all", -4]]},
			]},
		],
	},
	"kalinov_elder_weak": {
		"place": "town", "picture_of": "kalinov_elder", "cooldown": 3, "priority": true, "needs": {"kalinov": "elder_weak"},
		"title": "Not enough of you",
		"text": "The elder of {settlement} walks once round the company, counting under her breath, and stops too soon.\n\"No,\" she says, not unkindly. \"There have been some of your size already. Come back at least {least}, all of you whole, and seasoned: level {least_level}, one with another. Then I will ask you. I will not ask you now.\"",
		"choices": [
			{"text": "\"What is it that comes?\"", "outcomes": [
				{"text": "She holds up both hands, then two fingers more. \"That many, on the third night. On the first, six. You cut one off and it is there again, unless you burn the place.\" She lowers the hands and looks at them. \"Bring fire.\"", "effects": [["kalinov", "heard"]]},
			]},
			{"text": "\"We will be back.\"", "outcomes": [
				{"text": "\"So they said,\" says the elder, and goes to see whether the next shutter holds.", "effects": [["kalinov", "heard"]]},
			]},
		],
	},
	"kalinov_night_one": {
		"place": ["road", "camp"], "cooldown": 0, "priority": true, "needs": {"kalinov": "night_1"},
		"title": "The first night",
		"text": "The sun goes into the river, and the river takes fire. It runs along the water from bank to bank without a sound, and in the middle of it the bridge lies black. From the hut you can hear the planks begin to drum: not steps, there are no feet in it. A belly.\nThen a head comes up out of the dark on the far side, as big as an ox, and beside it another. They all look the same way. Six of them.",
		"choices": [
			{"text": "Out onto the bridge.", "outcomes": [
				{"text": "The braziers are lit. {name} spits on both hands. The first plank is still warm from the day, and the second is warm from something else.", "effects": [["kalinov", "fight"]]},
			]},
			{"text": "Leave the bridge to it.", "outcomes": [
				{"text": "The company takes the road the other way, and nobody sings. After a while there is light behind you, more than a river makes.", "effects": [["kalinov", "leave"], ["mood_all", -8]]},
			]},
		],
	},
	"kalinov_night_two": {
		"place": ["road", "camp"], "cooldown": 0, "priority": true, "needs": {"kalinov": "night_2"},
		"title": "The second night",
		"text": "They have brought soup from the village, and nobody eats it. The fire comes down the river earlier than yesterday, as if it knew the way.\nNine heads tonight. And low down, over the edge of the planks, something is feeling its way along the bridge: a hand with four fingers like tree roots, and a fifth that burns like a candle. Where a neck from last night still hangs in rags, it strokes it, quite gently, the way one strokes a cat.",
		"choices": [
			{"text": "Out onto the bridge. The hand first.", "outcomes": [
				{"text": "\"The hand first,\" {name} says again, to nobody, to the brand in the brazier. Then the drumming starts, and nobody can hear what anybody says.", "effects": [["kalinov", "fight"]]},
			]},
			{"text": "Leave the bridge to it.", "outcomes": [
				{"text": "One night is more than anybody else gave them, says somebody. It is true, and it helps for about a league. Then the light comes up behind you.", "effects": [["kalinov", "leave"], ["mood_all", -8]]},
			]},
		],
	},
	"kalinov_night_three": {
		"place": ["road", "camp"], "cooldown": 0, "priority": true, "needs": {"kalinov": "night_3"},
		"title": "The third night",
		"text": "They only wanted to get the boots off for a moment. Now half the company lies before the hut as it sat down, with the straps half undone, and sleeps like the dead: two nights on their feet, and the day between spent mending. {name} has called them, and shaken one, who said something friendly and slept on.\nOn the far side of the bridge the heads come up, one beside another beside another. You stop counting at twelve, because there are no more.",
		"choices": [
			{"text": "Out onto the bridge, whoever is awake.", "outcomes": [
				{"text": "\"Somebody throw something at that hut,\" says {name}, and picks up a shield. There is not much to throw. A mitten. A cap.", "effects": [["kalinov", "fight"]]},
			]},
			{"text": "Carry the sleepers away, and leave the bridge to it.", "outcomes": [
				{"text": "They wake one after another over somebody's shoulder, on a road they do not know, with a red sky in the wrong place. Nobody asks. That is worse than if they had.", "effects": [["kalinov", "leave"], ["mood_all", -8]]},
			]},
		],
	},
	"kalinov_morning": {
		"place": ["battle", "road", "camp"], "cooldown": 0, "priority": true, "needs": {"kalinov": "morning"},
		"title": "What lay under it",
		"text": "In the morning it is a river again, brown and cold, with ducks on it. The thing lies across the bridge like a hill that has changed its mind, and is already going: the scales let go one by one, and the planks groan. The village has come with saws, and with the elder, who bakes nothing today.\nUnder the breast, where the fire was, lie the things of all who stood here before you, melted into one lump. There is time to get one out before the bridge goes. The finger they have put in a pail. It is still burning.",
		"choices": [
			{"text": "The sword that stands upright in it.", "shows": "kladenets", "outcomes": [
				{"text": "It comes out as if somebody had pushed from below. The hilt is warm. {name} swings it once at the air, and three ducks look round.", "effects": [["kalinov", "kladenets"], ["mood_all", 10]]},
			]},
			{"text": "The iron mace, if enough of you pull.", "shows": "bogatyrs_mace", "outcomes": [
				{"text": "It takes six, a rope and the elder's ox. When it is out, a hole as deep as a well fills with water where it lay, and the smallest of the six says he could have done it alone.", "effects": [["kalinov", "bogatyrs_mace"], ["mood_all", 10]]},
			]},
			{"text": "Nothing out of it. The skin from under the twelve jaws.", "shows": "coat_of_twelve_necks", "outcomes": [
				{"text": "The women of the village take it without a word, and by evening the first strips are on the frame. They will not hear of money. They ask to be allowed to keep the boot.", "effects": [["kalinov", "coat_of_twelve_necks"], ["mood_all", 10]]},
			]},
		],
	},
}


# ------------------------------------------------------------------ choosing an event

## Do the event's conditions hold where the company is now? "ctx": {"town": the settlement nearby (or entered),
## "faction" and "chief" (after a battle)}. "needs": "road" (on a road, track or bridge), "terrain" (forest, hills, swamp or
## snow within two cells), "far" (leagues at least from any settlement), "kinds" (the settlement's kind), "tavern"
## (a settlement with a tavern), "levels" ([a, b]: someone of level a or more and someone of level b or less),
## "factions" (the beaten faction), "chief" (the beaten warband had a chief), "village" (a village within so many
## leagues; it becomes the event's settlement); step 15c: "members" (at least so many in the company), "region"
## (the region the company is in: heartlands, north, west, east, south, desert), "visited" (the settlement entered
## was visited before this visit), "not_start" (not the settlement the campaign started from); step 30f-2: "supply" ({kind or type: units at least}
## carried); step 31d: "season" (the seasons it comes in, Seasons.KEYS). An event's "season_weight" ({season: factor})
## makes it likelier or rarer in a season. An event about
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
	if e.has("returns") and _due(str(e["returns"])) == null:
		return false
	if e.get("kept", false) and _kept_ready() == null:
		return false
	for key in e.get("needs", {}):
		var want = e["needs"][key]
		match key:
			"kalinov":  # step 46d: where the tale of the Chudo-Yudo has got to
				if not Kalinov.holds(str(want), town):
					return false
			"flag":
				# {name: at least so many days old}: one of these flags, set long enough ago.
				if want.keys().all(func(n): return find_flag(str(n), -2, int(want[n])) == ""):
					return false
			"no_flag":
				if want.any(func(n): return find_flag(str(n)) != ""):
					return false
			"flag_here":
				if town == null or want.all(func(n): return find_flag(str(n), town.id) == ""):
					return false
			"ore_ground":
				if not (_terrain_near(world, cell, ["hills", "mountains"]) or str(ctx.get("faction", "")) == "goblins"):
					return false
			"room":
				pass  # (step 44b: there always is)
			"water":
				# Step 15e: a river, a ford or a bridge within a cell (the Nøkk).
				if not _near_cells(world, cell, 1, func(c): return world.river.has(c) or world.fords.has(c) or world.bridges.has(c)):
					return false
			"bridge":
				if not _near_cells(world, cell, 1, func(c): return world.bridges.has(c)):
					return false
			"near_town":
				var near_t := Game.nearest_town(world.player_pos)
				if near_t == null or _leagues(world.player_pos, world.cell_center(near_t.cell)) > float(want):
					return false
			"house_seat":
				if house_seat_near(float(want)) == null:
					return false
			"rival":
				if _rival_of(town) == null:
					return false
			"fell":
				if ctx.get("fallen", []).is_empty():
					return false
			"hurt":
				if ctx.get("fallen", []).is_empty() and int(ctx.get("injured", 0)) <= 0:
					return false
			"lair_of_faction":
				if _nearest_lair(str(ctx.get("faction", ""))) == null:
					return false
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
			"season":
				# Step 31d: only in these seasons (Seasons.KEYS).
				if not want.has(Seasons.key(Game.day())):
					return false
			"supply":
				# Step 30f-2: {kind or type: at least so many units carried}.
				if want.keys().any(func(k): return Game.supply_units(str(k)) < int(want[k])):
					return false
			"goods":
				# Step 32f-2: one of these trade goods or valuables is carried.
				if not want.any(func(g): return Game.goods.has(str(g))):
					return false
			"beast":
				# Step 43e: somebody leads a tamed beast.
				if led_beasts().is_empty():
					return false
			"house":
				# Step 32f-2: the settlement belongs to a noble house.
				if town == null or town.house_id < 0:
					return false
	return true


## Step 43e: the tamed beasts somebody leads: [[who, the animal], ...].
static func led_beasts() -> Array:
	var out: Array = []
	for m in Game.company:
		for p in m.animals():
			if Pets.is_tamed(p):
				out.append([m, p])
	return out


## The beast a running event is about (null: gone).
static func beast_of(ev: Dictionary) -> Combatant:
	for led in led_beasts():
		if led[1].display_name == str(ev.get("beast", "")):
			return led[1]
	return null


## The events that could come up at this place now: their conditions hold and their cooldown is over. "priority": 1
## only those marked "priority" (step 15d), 0 only the others, -1 all.
static func available(place: String, ctx: Dictionary, priority := -1) -> Array:
	var out: Array = []
	for id in EVENTS:
		if not places_of(id).has(place):
			continue
		if priority >= 0 and bool(EVENTS[id].get("priority", false)) != (priority == 1):
			continue
		var last := int(Game.event_days.get(id, -9999))
		if Game.day() - last < int(EVENTS[id].get("cooldown", 30)):
			continue
		if holds(id, ctx):
			out.append(id)
	return out


## Step 31d: an event's weight among those that could come, its "weight" times its "season_weight" for today's season.
static func weight_now(id: String) -> float:
	var e: Dictionary = EVENTS.get(id, {})
	return float(e.get("weight", 1.0)) * float(e.get("season_weight", {}).get(Seasons.key(Game.day()), 1.0))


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
	if e.get("needs", {}).has("house_seat"):
		town = house_seat_near(float(e["needs"]["house_seat"]))
	if e.has("town_flag"):
		# Step 15d: a chain's settlement is the one its flag remembers (the widow's village, the smith's town).
		var key := find_flag(str(e["town_flag"]))
		var at := _town_by_id(int(flag_parts(key)["town"])) if key != "" else null
		if at != null:
			town = at
	if town == null and Game.world != null:
		town = Game.nearest_town(Game.world.player_pos)
	var who: Combatant = null
	var away_days := 0
	if e.has("returns"):
		var a = _due(str(e["returns"]))
		if a == null:
			return {}
		who = a["member"]
		away_days = maxi(1, Game.day() - int(a.get("left", int(a["back"]) - 20)))
	elif e.get("kept", false):
		var k = _kept_ready()
		if k == null:
			return {}
		who = k["member"]
	elif e.has("who_flag"):
		# The member a flag names, if still in the company; else anyone.
		var key := find_flag(str(e["who_flag"]))
		var named := str(flag_parts(key)["member"]) if key != "" else ""
		for m in Game.company:
			if m.display_name == named:
				who = m
		if who == null:
			who = _pick_who("random", rng)
	elif e.get("who") is Dictionary:
		var fits := _candidates(id, e["who"])
		if fits.is_empty():
			return {}
		match str(e["who"].get("pick", "")):
			"lowest_mood":
				who = _best(fits, func(m): return -m.mood)
			"best_attack":
				who = _best(fits, func(m): return m.melee_skill)
			_:
				who = fits[rng.randi() % fits.size()]
	else:
		who = _pick_who(str(e.get("who", "random")), rng)
	var beast := ""
	if e.get("needs", {}).has("beast"):  # step 43e: about whoever leads it
		var led := led_beasts()
		if led.is_empty():
			return {}
		var pick: Array = led[rng.randi() % led.size()]
		who = pick[0]
		beast = pick[1].display_name
	var state := ""
	if e.has("states"):
		state = _weighted(e["states"], rng)
	for f in e.get("states_flag", {}):
		# The state a chain carried on: which of these flags the settlement has.
		if find_flag(str(f), town.id if town != null else -2) != "":
			state = str(e["states_flag"][f])
	var text := str(e["text"])
	if e.has("texts"):
		text = str(e["texts"].get(state, text))
	var ev := {
		"id": id, "name": who.display_name, "town_id": town.id if town != null else -1, "state": state,
		"choices": [], "text": text, "ctx": {"faction": ctx.get("faction", ""), "loot": ctx.get("loot", 0)},
		"days": away_days, "picture": str(e.get("pictures", {}).get(state, "")),
	}
	if beast != "":
		ev["beast"] = beast
	if not ctx.get("fallen", []).is_empty():
		ev["fallen"] = str(ctx["fallen"][0])
	var rival := _rival_of(town)
	if rival != null:
		ev["rival_id"] = rival.id
	for f in e.get("extra", {}):
		# A line more when a flag carries something (the spared raider brings back the weapon he took).
		var key := find_flag(str(f))
		if key != "" and str(flag_parts(key)["item"]) != "":
			ev["_item"] = str(flag_parts(key)["item"])
			ev["_extra"] = str(e["extra"][f])
	if str(e.get("who2", "")) == "other":
		var others: Array = Game.company.filter(func(m): return m != who)
		if others.is_empty():
			return {}
		ev["name2"] = others[rng.randi() % others.size()].display_name
	if str(e.get("recruit", "")) == "kin":
		ev["recruit"] = make_kin(who, rng)
	elif e.has("recruit"):
		ev["recruit"] = make_stranger(e["recruit"], rng, e)
	if e.get("crimes", false):
		ev["crime"] = str(CRIMES.get(who.background_id, CRIMES["thief"]))
	ev["amounts"] = _amounts(ev)
	ev["choices"] = open_choices(e["choices"], ev)
	if e.has("on_start"):
		var lines: Array = []
		for effect in e["on_start"]:
			apply(effect, ev, {"lines": lines, "fight": {}, "reveal": {}}, rng)
		for line in lines:
			Game.add_log(line)
	return ev


## A stranger an event brings ({recruit}): made like a tavern recruit of one of these backgrounds, at a level near
## the company's best.
## Step 15d, from the event ("e"): "recruit_level" ([a, b]: that level instead; or "above": one above the company's
## best), "recruit_traits" (gained), "recruit_name" (and "recruit_sex": a named stranger, the widow's son).
static func make_stranger(backgrounds: Array, rng: RandomNumberGenerator, e := {}) -> Combatant:
	var r := Combatant.create_recruit(str(backgrounds[rng.randi() % backgrounds.size()]), rng)
	# "recruit_sex" without a name: made again until the sex fits, so the name fits too (step 15e: the runaway).
	var tries := 0
	while e.has("recruit_sex") and not e.has("recruit_name") and r.sex != str(e["recruit_sex"]) and tries < 20:
		r = Combatant.create_recruit(str(backgrounds[rng.randi() % backgrounds.size()]), rng)
		tries += 1
	var best := 1
	for m in Game.company:
		best = maxi(best, m.level)
	var target := maxi(1, best - rng.randi_range(0, 1))
	var lv = e.get("recruit_level")
	if lv is Array:
		target = rng.randi_range(int(lv[0]), int(lv[1]))
	elif str(lv) == "above":
		target = best + 1
	_grow_to(r, target, rng)
	for t in e.get("recruit_traits", []):
		r.gain_trait(str(t))
	if e.has("recruit_name"):
		r.sex = str(e.get("recruit_sex", r.sex))
		r.display_name = Loc.t(str(e["recruit_name"]))
	return r


## A kinsman of a member (step 15d: the married one's brother or sister): the same race and background, a level or
## two below, the sex by chance.
static func make_kin(m: Combatant, rng: RandomNumberGenerator) -> Combatant:
	var r := Combatant.create_recruit(m.background_id, rng, m.race_id)
	_grow_to(r, maxi(1, m.level - rng.randi_range(1, 2)), rng)
	return r


static func _grow_to(r: Combatant, target: int, rng: RandomNumberGenerator) -> void:
	var guard := 0
	while r.level < target and guard < 20:
		r.gain_xp(maxi(1, GameData.XP_FOR_LEVEL[mini(r.level + 1, GameData.XP_FOR_LEVEL.size() - 1)] - r.xp), rng)
		guard += 1


## The worked-out amounts of a running event, for its texts and costs: {raise} (a quarter more of {name}'s wage a
## day, at least 2), {bonus} (a week of {name}'s wage), {fine} (what an accuser takes to go away: 30, and 10 for each
## level of {name}), {price} (what {recruit} asks to sign, as in a tavern).
static func _amounts(ev: Dictionary) -> Dictionary:
	var m := member(ev)
	var wage := m.wage if m != null else 5
	var out := {"raise": maxi(2, ceili(wage / 4.0)), "bonus": wage * 7, "toll": 10 * Game.company.size(),
		"fine": 30 + 10 * (m.level if m != null else 1), "price": 0, "days": int(ev.get("days", 0))}
	var r = ev.get("recruit")
	if r is Combatant:
		out["price"] = r.hire_price
	var beast := beast_of(ev)
	if beast != null:  # step 43e: a third more than its worth, twice what a kennel gives and more
		out["offer"] = roundi(int(Pets.KINDS[beast.kit_id]["price"]) * (1.0 + Pets.LEVEL_WORTH * (beast.level - 1)) * 1.33 / 10.0) * 10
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
			"family":
				if not want.has(str(m.weapon().get("family", ""))):
					return false
			"upgradable":
				if not REFORGE.has(m.gear("right_hand")):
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
		if choice.has("if") and str(choice["if"]) != str(ev.get("state", "")):
			continue  # a choice of another hidden state (step 15d: the married one back, or a kinsman)
		if cost_of(choice, ev) > Game.gold:
			continue  # the company cannot pay for it: not shown
		if choice.get("cage", false) and not Taming.cage_ready():
			continue  # step 43e: no cage, or somebody is in it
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


## Step 21e: a choice's tooltip: only who takes it (by name, and what opens it to them, or how they are picked). What it
## costs, the odds and what it may bring or cost stay hidden until the outcome (the owner, 2026-12-14).
static func choice_tip(choice: Dictionary, ev: Dictionary) -> String:
	var who := ""
	if choice.has("_who"):
		var m := member(ev, str(choice["_who"]))
		if m != null:
			who = "%s (%s)" % [m.display_name, choice_label(choice, ev).strip_edges().trim_prefix("[").trim_suffix("]")]
	elif choice.has("who"):
		who = Loc.t(str(WHO_WORDS.get(str(choice["who"]), ""))) if WHO_WORDS.has(str(choice["who"])) else ""
	elif str(choice.get("text", "")).contains("{name}") and member(ev) != null:
		who = member(ev).display_name
	if choice.has("shows") and not GameData.item(str(choice["shows"])).is_empty():  # step 46d: the piece it is about
		return "%s\n%s" % [GameData.item_name(str(choice["shows"])), GameData.item_details(str(choice["shows"]))]
	return Loc.t("Who: %s.") % who if who != "" else ""


## How a choice's "who" picks {name}, for its tooltip.
const WHO_WORDS := {"random": "anyone in the company", "lowest_resolve": "the faintest heart", "best_aim": "the best shot",
	"best_health": "the strongest", "best_attack": "the best blade", "veteran": "the most seasoned",
	"hot_headed_first": "a hot head, if there is one"}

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
	for k in Game.kept:
		if k["member"].display_name == name:
			return k["member"]
	var gone = ev.get("_gone")
	if gone is Combatant and gone.display_name == name:
		return gone
	return null


static func title(ev: Dictionary) -> String:
	return fill(Loc.t(str(EVENTS[ev["id"]]["title"])), ev)


## The picture the event shows now (a name in PlacePictures.EVENT_DIR): its scene's own once that is painted, else the
## event's first one.
static func picture(ev: Dictionary) -> String:
	var scene := str(ev.get("picture", ""))
	if scene != "" and PlacePictures.path(scene, PlacePictures.EVENT_DIR) != "":
		return scene
	var id := str(ev.get("id", ""))
	if PlacePictures.path(id, PlacePictures.EVENT_DIR) == "":
		return str(EVENTS.get(id, {}).get("picture_of", id))  # step 46d: a tale's second telling shows the first one's picture until it has its own
	return id


## Every picture the events can show: one named after each event, and its other scenes' (for the pictures' test).
static func all_pictures() -> Array:
	var out: Array = EVENTS.keys()
	for id in EVENTS:
		out.append_array(EVENTS[id].get("pictures", {}).values())
		_scene_pictures(EVENTS[id]["choices"], out)
	return out


static func _scene_pictures(choices: Array, out: Array) -> void:
	for c in choices:
		for o in c["outcomes"]:
			if o.has("picture") and not out.has(o["picture"]):
				out.append(o["picture"])
			if o.has("page"):
				_scene_pictures(o["page"]["choices"], out)


## The page's text, in the language played, with the names filled in.
static func page_text(ev: Dictionary) -> String:
	var text := fill(Loc.t(str(ev["text"])), ev)
	if ev.has("_extra"):
		text += "\n" + fill(Loc.t(str(ev["_extra"])), ev)
	return text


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
	if ev.has("rival_id") and Game.world != null:
		var rival := Game.world.house_by_id(int(ev["rival_id"]))
		if rival != null:
			text = text.replace("{rival}", rival.display_name)
	text = text.replace("{fallen}", str(ev.get("fallen", "")))
	if str(ev.get("id", "")).begins_with("kalinov"):  # step 46d (filled in on each PC, in its own language)
		var words := Kalinov.words()
		for key in words:
			text = text.replace("{%s}" % key, str(words[key]))
	text = text.replace("{beast}", str(ev.get("beast", "")))  # step 43e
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
	if outcome.has("picture"):
		ev["picture"] = str(outcome["picture"])
	for effect in outcome.get("effects", []):
		apply(effect, ev, result, rng)
	if outcome.has("page"):
		ev["choices"] = open_choices(outcome["page"]["choices"], ev)
		ev["text"] = str(outcome.get("text", ""))
		ev.erase("_extra")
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
## the Health, {name} or a slot), "hurt_some" (a share, from and to how many members). Step 30f-2: "supply" (a kind, units),
## "lose_supply" (a kind or type, the share lost).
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
			# A second word "keep": they parted on good terms and may turn up again (step 15d).
			if m != null:
				ev["_gone"] = m
				Game.lose_member(m, effect.size() > 1 and str(effect[1]) == "keep")
				lines.append(Loc.t("%s leaves the company for good") % m.display_name)
		"flag":
			# A third word "item": the flag carries what this event just took (the spared raider's weapon).
			var key := str(effect[1]) + (":" + m.display_name if m != null else "")
			if effect.size() > 2 and str(effect[2]) == "item" and str(ev.get("_lost", "")) != "":
				key += "#" + str(ev["_lost"])
			Game.flags[key] = Game.day()
		"flag_here":
			if town != null:
				Game.flags["%s@%d" % [str(effect[1]), town.id]] = Game.day()
		"clear_flag":
			clear_flags(effect[1])
		"back":
			# One away (or a kept deserter) rejoins with that mood.
			if m != null:
				Game.bring_back(m, int(effect[1]))
				lines.append(Loc.t("%s is back with the company") % m.display_name)
		"stay_gone":
			if m != null:
				var items := Game.stay_gone(m)
				lines.append(Loc.t("%s leaves the company for good") % m.display_name)
				if not items.is_empty():
					lines.append(Loc.t("To the stash: %s") % ", ".join(items.map(func(i): return GameData.item_name(str(i)))))
		"forget":
			for k in Game.kept.duplicate():
				if k["member"] == m:
					Game.kept.erase(k)
		"wage_down":
			if m != null:
				var cut := mini(int(ev.get("amounts", {}).get("raise", 2)), m.wage - 1)
				m.wage -= cut
				lines.append(Loc.t("%s: wage %+d a day (now %d)") % [m.display_name, -cut, m.wage])
		"skill_point":
			if m != null:
				m.skill_points += 1
				lines.append(Loc.t("%s: +1 skill point") % m.display_name)
		"master_skill":
			# The first skill of the branch of {recruit}'s weapon, if {name} lacks it.
			var master = ev.get("recruit")
			if m != null and master is Combatant:
				var skill := _first_skill_of(str(master.weapon().get("family", "")))
				if skill != "" and not m.has_skill(skill):
					m.skills.append(skill)
					m._apply_skill(skill)
					lines.append(Loc.t("%s learns %s") % [m.display_name, Loc.t(str(GameData.SKILLS[skill]["name"]))])
		"upgrade_weapon":
			var who := _target(effect, 1, ev)
			if who != null:
				var old := who.gear("right_hand")
				if not REFORGE.has(old):
					_gold(25, lines)
					return
				var shield := who.gear("left_hand")
				who.set_gear("right_hand", str(REFORGE[old]))
				if who.is_two_handed() and shield != "":
					who.set_gear("left_hand", "")
					Game.stash.append(shield)
					lines.append(Loc.t("To the stash: %s") % GameData.item_name(shield))
				lines.append(Loc.t("%s: %s becomes %s") % [who.display_name, GameData.item_name(old), GameData.item_name(str(REFORGE[old]))])
		"plain_weapon":
			if m != null:
				var family := str(m.weapon().get("family", ""))
				if PLAIN_WEAPON.has(family):
					Game.stash.append(str(PLAIN_WEAPON[family]))
					lines.append(Loc.t("To the stash: %s") % GameData.item_name(str(PLAIN_WEAPON[family])))
		"beast_xp":  # step 43e
			var beast := beast_of(ev)
			if beast != null:
				_xp(beast, int(effect[1]), lines, rng)
		"sell_beast":
			var beast := beast_of(ev)
			if beast != null and m != null:
				Game.forget_pet(m, beast)
				_gold(int(ev.get("amounts", {}).get("offer", 0)), lines)
				lines.append(Loc.t("%s is gone.") % beast.display_name)
		"kalinov":  # step 46d
			Kalinov.effect(str(effect[1]), result)
		"cage":  # [cage, a wild kit]
			if Taming.put_in(Combatant.create(str(effect[1]), rng, true)):
				lines.append(Loc.t("In the cage: %s") % Pets.wild_name(Game.cage["beast"].kit_id).to_lower())
		"supply":
			# Step 30f-2: [supply, kind, units]: to the supplies.
			Game.gain_supply(str(effect[1]), int(effect[2]))
			lines.append(Loc.t("Supplies: +%d %s") % [int(effect[2]), Supplies.kind_name(str(effect[1])).to_lower()])
		"lose_supply":
			# Step 30f-2: [lose_supply, kind or type, share]: that share of what is carried of it is lost (rounded up).
			var what := str(effect[1])
			var lost := Game.lose_supply(what, ceili(Game.supply_units(what) * float(effect[2])))
			if lost > 0:
				var name := Supplies.type_name(what) if Supplies.TYPES.has(what) else Supplies.kind_name(what)
				lines.append(Loc.t("Supplies: -%d %s") % [lost, name.to_lower()])
		"goods":
			# Step 32f-2: [goods, id, loads]: trade goods or valuables.
			Game.gain_goods({str(effect[1]): int(effect[2])})
			lines.append(Loc.t("Goods: +%d %s") % [int(effect[2]), Goods.good_name(str(effect[1])).to_lower()])
		"lose_goods":
			# Step 32f-2: [lose_goods, [ids], how many]: of those carried, in this order.
			var left := int(effect[2])
			for id in effect[1]:
				var gone := Game.lose_goods(str(id), left)
				left -= gone
				if gone > 0:
					lines.append(Loc.t("Goods: -%d %s") % [gone, Goods.good_name(str(id)).to_lower()])
		"give_item":
			var item := str(ev.get("_item", ""))
			if item != "" and GameData.item(item).size() > 0:
				Game.stash.append(item)
				lines.append(Loc.t("To the stash: %s") % GameData.item_name(item))
		"item":
			# Step 15e: [item, id]: that item to the stash.
			Game.stash.append(str(effect[1]))
			lines.append(Loc.t("To the stash: %s") % GameData.item_name(str(effect[1])))
		"lose_trait":
			# [lose_trait, trait]: the first member with it loses it (a race trait never goes).
			for c in Game.company:
				var merc: Combatant = c
				if merc.lose_trait(str(effect[1])):
					lines.append(Loc.t("%s loses the trait %s") % [merc.display_name, GameData.trait_name(str(effect[1]), merc.is_female())])
					break
		"trait_random":
			var pool: Array = Game.company.filter(func(c): return not c.has_trait(str(effect[1])))
			if not pool.is_empty():
				var who: Combatant = pool[rng.randi() % pool.size()]
				who.gain_trait(str(effect[1]))
				if who.has_trait(str(effect[1])):
					lines.append(Loc.t("%s gains the trait %s") % [who.display_name, GameData.trait_name(str(effect[1]), who.is_female())])
		"rep_rival":
			if ev.has("rival_id"):
				var rival := Game.world.house_by_id(int(ev["rival_id"]))
				Game._change_house(int(ev["rival_id"]), int(effect[1]))
				if rival != null:
					lines.append(Loc.t("Reputation with %s: %+d") % [rival.display_name, int(effect[1])])
		"mood_bg":
			# [mood_bg, amount, background]: the members of that background.
			for c in Game.company:
				if c.background_id == str(effect[2]):
					c.change_mood(int(effect[1]))
					lines.append(Loc.t("%s: mood %+d") % [c.display_name, int(effect[1])])
		"xp_all":
			for c in Game.company:
				_xp(c, int(effect[1]), lines, rng)
		"escort":
			# Walking with pilgrims to the event's settlement: slower until there (see arrive()).
			if town != null:
				Game.flags["%s@%d" % [ESCORT_FLAG, town.id]] = Game.day()
				lines.append(Loc.t("The company travels slower until %s") % town.display_name)
		"skip_town":
			result["skip_town"] = true
		"best_weapon":
			var item := better_weapon()
			if item != "":
				Game.stash.append(item)
				lines.append(Loc.t("To the stash: %s") % GameData.item_name(item))
			else:
				_gold(60, lines)
		"fight_faction":
			# [fight_faction, {faction: kits}]: the beaten faction's own (the captive's friends).
			var by: Dictionary = effect[1]
			var faction := str(ev["ctx"].get("faction", "bandits"))
			if not by.has(faction):
				faction = str(by.keys()[0])
			result["fight"] = {"kits": by[faction], "faction": faction, "name": Loc.t("the ambushers")}
			lines.append(Loc.t("A fight!"))
		"lose_item":
			var dearest := ""
			for id in Game.stash:
				if dearest == "" or int(GameData.item(id).get("price", 0)) > int(GameData.item(dearest).get("price", 0)):
					dearest = str(id)
			if dearest != "":
				Game.stash.erase(dearest)
				lines.append(Loc.t("Lost from the stash: %s") % GameData.item_name(dearest))
			else:
				_gold(-40, lines)
		"hire":
			var stranger = ev.get("recruit")
			if not stranger is Combatant:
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
			var r := Combatant.create_recruit(str(effect[1]), rng)
			if effect.size() > 2:
				_injure(r, str(effect[2]), [], rng)
			r.hire_price = 0
			Game.join_company(r)
			Game.add_log(Loc.t("%s (%s) joined the company.") % [r.display_name, r.full_title()])
			lines.append(Loc.t("%s (%s) joins the company") % [r.display_name, r.full_title()])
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
			if effect.size() > 1 and str(effect[1]) != "faction":
				faction = str(effect[1])  # a faction by name (step 15d: the spared raider's friends)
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
				ev["_lost"] = cheapest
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
	if rule.begins_with("trait_first:"):
		# Step 15e: someone with one of these traits if there is one, else anyone.
		var wanted := rule.substr(12).split(",")
		var with_trait: Array = people.filter(func(m): return Array(wanted).any(func(t): return m.has_trait(t)))
		if not with_trait.is_empty():
			return with_trait[rng.randi() % with_trait.size()]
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
					or (kinds.has("swamp") and t == WorldState.Terrain.SWAMP) \
					or (kinds.has("mountains") and t == WorldState.Terrain.MOUNTAIN) \
					or (kinds.has("snow") and world.climate_now(c) == WorldState.Climate.SNOW):  # step 31d: winter's snow too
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


# ------------------------------------------------------------------ chains (step 15d)

## A flag's key is its name, then "@town id" (tied to a settlement), ":Name" (a member) and "#item" (something it
## carries, the weapon the spared raider took): "widow_son@12", "spared_raider:Ada#sword". Its value is the day set.
static func flag_parts(key: String) -> Dictionary:
	var re := RegEx.create_from_string("^([^@:#]+)(?:@(-?\\d+))?(?::([^#]*))?(?:#(.+))?$")
	var found := re.search(key)
	if found == null:
		return {"name": key, "town": -1, "member": "", "item": ""}
	return {"name": found.get_string(1), "town": int(found.get_string(2)) if found.get_string(2) != "" else -1,
		"member": found.get_string(3), "item": found.get_string(4)}


## The key of a flag of that name ("" if none): tied to that settlement (town_id -2: any), set at least so many days
## ago.
static func find_flag(name: String, town_id := -2, min_days := 0) -> String:
	for key in Game.flags:
		var p := flag_parts(str(key))
		if p["name"] != name or (town_id != -2 and int(p["town"]) != town_id):
			continue
		if Game.day() - int(Game.flags[key]) >= min_days:
			return str(key)
	return ""


## Clears every flag of these names (a chain ends).
static func clear_flags(names: Array) -> void:
	for key in Game.flags.keys():
		if names.has(flag_parts(str(key))["name"]):
			Game.flags.erase(key)


## Does someone away for this reason come back through an event?
static func has_return(why: String) -> bool:
	return RETURNS.has(why)


## The first one away for this reason whose day has come (Game.away "due"), or null.
static func _due(why: String):
	for a in Game.away:
		if str(a["why"]) == why and a.get("due", false):
			return a
	return null


## The first kept deserter who left long enough ago to turn up again, or null.
static func _kept_ready():
	for k in Game.kept:
		if Game.day() - int(k["day"]) >= KEPT_FROM:
			return k
	return null


# ------------------------------------------------------------------ step 15e

## Arriving at a settlement: pilgrims walked here are home, and thankful (the "escort" effect).
static func arrive(town: Town) -> void:
	var key := find_flag(ESCORT_FLAG, town.id)
	if key == "":
		return
	Game.flags.erase(key)
	Game.change_reputation(town, ESCORT_REP, 0, Loc.t("an event"))
	for m in Game.company:
		m.change_mood(ESCORT_MOOD)
	Game.add_log(Loc.t("The pilgrims are home in %s, and bless the company.") % town.display_name)


## The nearest castle or city of a house within so many leagues, or null.
static func house_seat_near(leagues: float) -> Town:
	var best: Town = null
	var best_d := INF
	for t in Game.world.towns:
		if not ["castle", "city"].has(t.kind) or t.house_id < 0:
			continue
		var d := _leagues(Game.world.player_pos, Game.world.cell_center(t.cell))
		if d <= leagues and d < best_d:
			best = t
			best_d = d
	return best


## The first rival of a settlement's house, or null.
static func _rival_of(town: Town) -> NobleHouse:
	if town == null or town.house_id < 0 or Game.world == null:
		return null
	var house := Game.world.house_by_id(town.house_id)
	if house == null or house.rivals().is_empty():
		return null
	return Game.world.house_by_id(int(house.rivals()[0]))


## A weapon dearer than any the company owns (worn or in the stash), the cheapest such that is sold or looted; ""
## if none is.
static func better_weapon() -> String:
	var top := 0
	var owned: Array = Game.stash.duplicate()
	for m in Game.company:
		owned.append(m.gear("right_hand"))
	for id in owned:
		if GameData.WEAPONS.has(str(id)):
			top = maxi(top, int(GameData.WEAPONS[str(id)].get("price", 0)))
	var best := ""
	for id in GameData.WEAPONS:
		var price := int(GameData.WEAPONS[id].get("price", 0))
		if price > top and (best == "" or price < int(GameData.WEAPONS[best].get("price", 0))):
			best = str(id)
	return best


static func _near_cells(world: WorldState, cell: Vector2i, r: int, test: Callable) -> bool:
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if test.call(cell + Vector2i(dx, dy)):
				return true
	return false


## The first skill of the branch for this weapon family ("sword" -> Sword drills), or "".
static func _first_skill_of(family: String) -> String:
	for b in GameData.SKILL_BRANCHES:
		if str(GameData.SKILL_BRANCHES[b].get("when", "")) != family:
			continue
		for id in GameData.SKILLS:
			if GameData.skill_branch(id) == b and GameData.skill_tier(id) == 1:
				return str(id)
	return ""


static func _town_by_id(id: int) -> Town:
	if Game.world == null:
		return null
	for t in Game.world.towns:
		if t.id == id:
			return t
	return null


static func _region_key(region: int) -> String:
	return ["heartlands", "north", "west", "east", "south", "desert"][clampi(region, 0, 5)]


## Every text an event can show (for the translation test).
static func all_texts() -> Array:
	var out: Array = CRIMES.values().duplicate()
	for id in EVENTS:
		out.append(str(EVENTS[id]["title"]))
		out.append(str(EVENTS[id]["text"]))
		out.append_array(EVENTS[id].get("texts", {}).values())
		out.append_array(EVENTS[id].get("extra", {}).values())
		if EVENTS[id].has("recruit_name"):
			out.append(str(EVENTS[id]["recruit_name"]))
		_choice_texts(EVENTS[id]["choices"], out)
	return out


static func _choice_texts(choices: Array, out: Array) -> void:
	for c in choices:
		out.append(str(c["text"]))
		for o in c["outcomes"]:
			out.append(str(o.get("text", "")))
			if o.has("page"):
				_choice_texts(o["page"]["choices"], out)
