class_name Tips
extends RefCounted
## Step 39a (docs/tutorial.md): the tips, small windows that explain a thing the first time it matters. Here: their
## texts, which have been read, and whether they are on, kept in user://settings.cfg (section "tips"), apart from the
## saves: each comes once for the player, not once a campaign. TipView draws one; WorldHUD decides when one is due.

const SECTION := "tips"

## Each tip: where it comes ("map": over the map, which waits; else the window it stands beside), its title and text
## (35 words at most: what to do and why; the numbers stay in the tooltips). On the map the first one due goes first.
const TIPS := {
	"warband": {"where": "map", "title": "A warband",
		"text": "Hover over it for what they are, how many and how strong. A click on it attacks. If they look too strong, keep your distance: come close enough, and they will hunt you."},
	"signed": {"where": "map", "title": "Your contract",
		"text": "Press J: it says where to look and how many days are left, and shows the place on the map. Once it is done, the pay waits in the settlement that gave it."},
	"won": {"where": "map", "title": "After a battle",
		"text": "What you won is in the stash: press I to put it on someone, or sell it in a market. Tools mend worn gear on the road and in camp; a smith at once."},
	"map": {"where": "map", "title": "Where to begin",
		"text": "Click on the map to travel; Space stops and goes on. Start in a settlement, where contracts are paid work: every midnight your people eat and want their wages."},
	"town": {"where": "town", "title": "In a settlement",
		"text": "The contract board, further down, is how the company earns: press Talk to hear an offer. The tavern has people to hire, the market food and gear, and the inn heals the wounded."},
	"contract": {"where": "contract", "title": "Before you sign",
		"text": "You hear who, how much and by when; hover over Accept for how strong they may be. Negotiate may raise the pay. Nothing binds you until you sign; failing then costs standing."},
}

## The most words a tip's text may have.
const MOST_WORDS := 35

static var on := true
## The tips read: id -> true.
static var read := {}
## The tests' switch: tips come even without a screen; nothing is written to the settings.
static var forced := false
## --tips=ID: only this tip, at once, for the screenshots; nothing is written to the settings.
static var only := ""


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


static func where(id: String) -> String:
	return str(TIPS.get(id, {}).get("where", ""))


static func title(id: String) -> String:
	return Loc.t(str(TIPS[id]["title"]))


static func text(id: String) -> String:
	return Loc.t(str(TIPS[id]["text"]))


static func mark_read(id: String) -> void:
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
