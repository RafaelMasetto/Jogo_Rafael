class_name Tips
extends RefCounted
## Step 39 (docs/tutorial.md): the tips, small windows that explain a thing the first time it matters. Here: their
## texts, which have been read, and whether they are on, kept in user://settings.cfg (section "tips"), apart from the
## saves: each comes once for the player, not once a campaign. TipView draws one; WorldMap and Battle (due_tip) decide when one is due.

const SECTION := "tips"

## The groups, in the order the Help window lists them.
const GROUPS := {"first": "First steps", "battle": "In battle", "company": "The company", "trouble": "Trouble", "later": "Later on"}

## Each tip, in the order the Help window lists them: its group, where it comes ("map": over the map, which waits; "battle":
## on a turn of the player's; else the window it stands beside), its title and text (35 words at most: what to do and why; the numbers stay in the tooltips).
## "soon": it answers what has just happened, so it does not wait its turn (GAP_DAYS).
const TIPS := {
	"map": {"group": "first", "where": "map", "soon": true, "title": "Where to begin",
		"text": "Click on the map to travel; Space stops and goes on. Start in a settlement, where contracts are paid work: every midnight your people eat and want their wages."},
	"town": {"group": "first", "where": "town", "soon": true, "title": "In a settlement",
		"text": "The contract board is how the company earns: press Talk to hear an offer. The tiles lead to the tavern, for hiring, the market, for food and gear, and the inn, for the wounded."},
	"contract": {"group": "first", "where": "contract", "soon": true, "title": "Before you sign",
		"text": "You hear who, how much and by when; hover over Accept for how strong they may be. Negotiate may raise the pay. Nothing binds you until you sign; failing then costs standing."},
	"signed": {"group": "first", "where": "map", "soon": true, "title": "Your contract",
		"text": "Press J: it says where to look and how many days are left, and shows the place on the map. Once it is done, the pay waits in the settlement that gave it."},
	"warband": {"group": "first", "where": "map", "soon": true, "title": "A warband",
		"text": "Hover over it for what they are, how many and how strong. A click on it attacks. If they look too strong, keep your distance: come close enough, and they will hunt you."},
	"won": {"group": "first", "where": "map", "soon": true, "title": "After a battle",
		"text": "What you won is in the stash: press I to put it on someone, or sell it in a market. Tools mend worn gear on the road and in camp; a smith at once."},
	"sight": {"group": "battle", "where": "battle", "title": "Nobody in sight",
		"text": "You see only what one of yours sees, and trees and rocks block the view. Blue tiles are where this fighter can walk. Every step costs action points; they all come back next turn."},
	"strike": {"group": "battle", "where": "battle", "title": "Your turn",
		"text": "Pick an action first (1, 2... or its button), then click an enemy. Hover over one for the chance to hit and what lowers it. Blue tiles are for walking. It all costs action points."},
	"edge": {"group": "battle", "where": "battle", "title": "An amber edge",
		"text": "An enemy stands beside this fighter. Walking away from a tile edged in amber gives them a free attack. Strike them down or hold your ground; leave only when it is worth a blow."},
	"armor": {"group": "battle", "where": "battle", "title": "Armor takes the blow",
		"text": "Armor is a second layer of health: it takes most of a blow until it is worn through. Hover over an enemy with an attack picked: it says how much armor they have left."},
	"gear": {"group": "battle", "where": "battle", "title": "What the hands hold",
		"text": "Actions come from the gear: this one's shield gives Shield Wall, and every weapon has its own. The tired can Catch breath. Space ends the turn; W waits until later in the round."},
	"shoot": {"group": "battle", "where": "battle", "title": "A clear shot",
		"text": "Trees and rocks stop a shot, and everyone standing in its path, friend or foe, makes it less sure. Every shot spends an arrow or a bolt from the quiver or the case."},
	"morale": {"group": "battle", "where": "battle", "title": "Nerves break",
		"text": "Somebody's nerve has gone. The shaken strike less surely and are hit more often; the fleeing run and obey nobody. Friends beside them steady them; a chief's death shakes a whole band."},
	"level": {"group": "company", "where": "map", "title": "Ready to grow",
		"text": "An arrow marks whoever has something to choose. Press I: pick the stats to raise (the flames mark a gift) and spend the skill points. New skills open new ways to fight."},
	"hurt": {"group": "company", "where": "map", "title": "The wounded",
		"text": "Health comes back a little each day, faster in camp (R), at once at an inn. An injury lowers a stat until it heals. Both spend medicine; markets sell it."},
	"fallen": {"group": "company", "where": "map", "soon": true, "title": "Those who fall",
		"text": "Not everyone who falls is dead: about half come back after a victory, one in four after a retreat, injured or scarred for good. When a fight goes badly, Retreat saves whoever still stands."},
	"event": {"group": "company", "where": "event", "soon": true, "title": "Something happens",
		"text": "The choices say what the company does, not how it ends. Hover over one for who does it. Some are there only because of who is with you: other people, other choices."},
	"food": {"group": "trouble", "where": "map", "title": "Food runs low",
		"text": "Your people eat once a night, and little is left. Markets sell food; good land feeds a camp a little. The hungry do not heal, their mood falls, and in the end they leave."},
	"gold": {"group": "trouble", "where": "map", "title": "The purse is thin",
		"text": "There is gold for two days of wages or less. A missed payday sours the mood, but nobody leaves at once. Take a contract near by, or sell what lies in the stash."},
	"unhappy": {"group": "trouble", "where": "map", "title": "Somebody is unhappy",
		"text": "Battles won, contracts paid, a new level and a night at an inn lift the mood. Missed pay, hunger, defeats and long marches lower it, and whoever is ready to quit may go."},
	"goods": {"group": "later", "where": "town", "title": "Goods to trade",
		"text": "This market sells goods that serve only to be sold elsewhere: cheap where they are made, dear where they are wanted. Hover over one for both. They weigh, so mind the load."},
	"season": {"group": "later", "where": "map", "title": "The season turns",
		"text": "It changes the pace on the road, what a camp finds to eat, the price of food and who is about. Hover over the day, at the top, for what this one brings."},
	"standing": {"group": "later", "where": "map", "title": "Word gets around",
		"text": "Settlements and their houses remember what you do. Press H for what each thinks of you: it changes the pay, the prices and the work. Serving a house cools its rivals."},
}
## Over the map several may be due at once: the most pressing first.
const PRESSING := ["warband", "signed", "fallen", "won", "map", "food", "gold", "hurt", "level", "unhappy", "standing", "season"]
## The same for a battle (step 39b), where one turn brings one at most, and one battle BATTLE_MOST.
const IN_BATTLE := ["strike", "edge", "morale", "armor", "shoot", "gear", "sight"]
const BATTLE_MOST := 4
## Those not "soon" wait this long (days of the game) after the last tip read, so they never come in a row.
const GAP_DAYS := 0.5

## The most words a tip's text may have.
const MOST_WORDS := 35

static var on := true
## The tips read: id -> true.
static var read := {}
## The tests' switch: tips come even without a screen; nothing is written to the settings.
static var forced := false
## --tips=ID: only this tip, at once, for the screenshots; nothing is written to the settings.
static var only := ""
## When the last tip was read (Game.time_days).
static var last_read := -1000.0
## What a tip waits for and nothing else remembers ("fallen": somebody fell in the last battle). Forgotten with the campaign.
static var happened := {}


## At startup (Game._ready).
static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Loc.SETTINGS_PATH) == OK:
		on = bool(cfg.get_value(SECTION, "on", on))
		read = {}
		for id in cfg.get_value(SECTION, "read", []):
			read[str(id)] = true


static func save() -> void:
	if forced or only != "" or _nobody_watches():
		return
	var cfg := ConfigFile.new()
	cfg.load(Loc.SETTINGS_PATH)  # keeps the language, the display and any other setting
	cfg.set_value(SECTION, "on", on)
	cfg.set_value(SECTION, "read", read.keys())
	cfg.save(Loc.SETTINGS_PATH)


## No player to read them: the tests, the AI playing by itself, a screenshot (a tip would lie over every picture).
static func _nobody_watches() -> bool:
	return DisplayServer.get_name() == "headless" or Game.autoplay or Game.auto_travel or Game.screenshot_path != ""


## Whether this tip is still to be shown.
static func wants(id: String) -> bool:
	if not TIPS.has(id):
		return false
	if only != "":
		return id == only and not read.has(id)
	return on and not read.has(id) and (forced or not _nobody_watches())


## The tips of a place ("map", "battle" or a window's), in the order they are offered.
static func at(place: String) -> Array:
	if place == "battle":
		return IN_BATTLE
	return PRESSING if place == "map" else TIPS.keys().filter(func(id): return where(id) == place)


## Whether this one has to wait: it is no answer to what just happened, and another was read a moment ago.
static func too_soon(id: String) -> bool:
	var since := Game.time_days - last_read
	return not bool(TIPS[id].get("soon", false)) and since >= 0.0 and since < GAP_DAYS


static func in_group(group: String) -> Array:
	return TIPS.keys().filter(func(id): return str(TIPS[id]["group"]) == group)


static func group_name(group: String) -> String:
	return Loc.t(str(GROUPS[group]))


static func where(id: String) -> String:
	return str(TIPS.get(id, {}).get("where", ""))


static func title(id: String) -> String:
	return Loc.t(str(TIPS[id]["title"]))


## A label with a tip's title: hovering one that is a game term too (food, gold, goods, armor, morale) explains the term.
static func explain_title(l: Label, id: String) -> void:
	if Glossary.TERMS.has(id):
		l.tooltip_text = Glossary.tip(id)
		l.mouse_filter = Control.MOUSE_FILTER_PASS


static func text(id: String) -> String:
	return Loc.t(str(TIPS[id]["text"]))


static func mark_read(id: String) -> void:
	last_read = Game.time_days
	if not read.has(id):
		read[id] = true
		save()


static func set_on(value: bool) -> void:
	on = value
	save()


## Options, *Show them all again*: as if none had been read.
static func show_all_again() -> void:
	read = {}
	on = true
	save()
