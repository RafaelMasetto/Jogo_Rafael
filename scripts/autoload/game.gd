extends Node
## Campaign state.
##
## It is an "autoload" (Project > Project Settings > Globals): it exists all the time,
## even when the scene changes between the world map and a battle. That is why the company,
## the gold and the map are kept here. Use it from any script: Game.gold, Game.company...
##
## Debug options (write them after "--" on the command line):
##   --seed=N             same campaign/battle every time; --seeds=1,2,3: a standalone battle with each, in one go; --fast: drawing nothing (36f)
##   --speed=N            speeds up game time
##   --autoplay           the AI controls your company in battles
##   --auto-travel        on the map, the company hunts the nearest warband on its own
##   --negotiator-ai      the negotiator's AI on for this run (step 28d; it needs the plugin and the model)
##   --tips=ID            shows only that tip (Tips.TIPS), at once (screenshots, which show none otherwise; step 39a)
##   --open-town          opens the first town at start
##   --open-town=KIND     opens the first settlement of that kind (village, town, city, castle) at start
##   --quit-on-end        (standalone battle) quits when the battle ends
##   --quit-after=S       quits after S seconds and prints a summary
##   --screenshot=FILE    saves a screenshot (see --screenshot-delay=S) and quits
##   --new-game           skips the main menu and starts a new campaign
##   --load=SLOT          skips the main menu and loads a save (autosave, slot_1, slot_2, slot_3)
##   --save-dir=FOLDER    uses another save folder (default: user://saves; with --auto-travel: user://saves_teste)
##   --open-menu=WHICH    opens a window at start (for screenshots): pause, save, load,
##                        company, skills (the company's skill tree), quest (the contract window), relations,
##                        market, contract_offer or contract_paid (together with --open-town: the market, or the
##                        giver's talk about the board's first offer, or its closing talk, that offer taken and
##                        done; step 28a; contract_sign, the signing page with a sample signature on it, and
##                        contract_signed, the same signed and sealed; step 28b; contract_table, the negotiation
##                        table after a round; step 28c), retreat or sheet (in battle: the first enemy's
##                        full sheet), encounter (the nearest warband's), lair (the nearest lair's) or
##                        game_over (the company's end window, the campaign going on)
##                        or options (in the main menu, or with --new-game on the map)
##   --lang=CODE          plays in that language this time only (en, pt_BR), without changing the setting
##   --retreat-round=N    (with --autoplay) the company retreats on round N of every battle
##   --battle-log         prints the combat log to the console (for tests)
##   --autoplay-rounds=N  the AI plays for the company only in the first N rounds (for screenshots)
##   --mouse=X,Y          puts the mouse at that screen point before the screenshot (see --screenshot)
##   --world=PRESET       world preset for new campaigns: small, medium (default), large,
##                        frozen_north, civilized, wild_lands
##   --players=NAME,NAME  a new campaign, or the standalone battle, shared between them (step 40a)
##   --replay=FILE        (standalone battle) plays a recorded battle again and says whether it came out the same (step 40c)
##   --cart-attack        a merchant's cart near the company, bandits upon it (for screenshots, step 32b)
##   --trouble            the start settlement's first attachments held by a band and burnt (for screenshots, step 32c)
##   --world-seed=N       generates the same world every time (like --seed, for the map only)
##   --houses=N           number of noble houses in new worlds
##   --enemies=FACTION[:TIER]  (standalone battle) fights that faction (bandits, orcs, goblins,
##                        undead, wolves, spiders) at that strength (0-3; default 2)
##   --allies[=CLASS,CLASS...]  (standalone battle) allies fight beside the company (see Allies;
##                        default: militia, militia, militia_archer)
##   --vip                (standalone battle, with --allies) the first ally must survive
##   --hold-alt           (battle) acts as if Alt were held: the odds over the enemies and their reach
##                        (for screenshots)
##   --map-zoom=Z         the world map starts at zoom Z (0.5, 1 or 2; for screenshots)
##   --map-focus=X,Y      the world map camera starts on that cell and stays there (for screenshots)
##   --battle-climate=C   (standalone battle) temperate, snow or desert ground
##   --battle-terrain=K   (standalone battle) field, forest, hills or lair
##   --battle-zoom=Z      a battle opens close up (1) instead of on the whole board (step 34-0; screenshots)
##   --company-armor=B    (standalone battle) the company in a light, medium or heavy build (step 35b; balance runs)
##   --no-fog             battles without the fog of war (step 34a; tests only, not a player's option)
##   --ambush             the standalone battle begins with the company ambushed (step 36c); --ambush=ours: with its own ambush (36e)
##   --camp=STATE         the standalone battle is at a camp by night: up, asleep or lair (step 36d; with --battle-hour=23)
##   --no-hiding          the AI never lies low (step 36a; tests only: the balance runs compare); --no-hiding=company: the enemy still does
##   --battle-hour=H      (standalone battle) the hour it is fought at, 0-23 (step 34d: 22 for a night battle; noon by default)
##   --window-size=WxH    opens a window of that size this time only (to test screen sizes; see
##                        tools/window_shots.ps1), ignoring the saved display settings
##   --ui-scale=F         interface size this time only (1, 0.9, 0.8 or 0.7; see DisplaySettings)
##   --grant-xp=N         a new campaign starts with N XP for every mercenary (for testers and
##                        screenshots of level-ups and the skill tree; 450 XP = level 4)
##   --glory=N            a new campaign starts with N Glory (Glory.TIERS: 350 = Sung in the halls)
##   --mood=N             a new campaign's company starts at that mood (0-100)
##   --hungry=N           a new campaign's company starts hungry for N nights, with no food (step 30b)
##   --stash=IDS          a new campaign's stash starts with these items (comma-separated ids; step 21b's shots)
##   --bag=IDS            a new campaign's first member's bag starts with these items (step 23h-1's shots)
##   --show-tip=NAME      the tooltip of the control of that name shows, as if hovered (step 21f's window shots)
##   --away=WHY           a new campaign's last member is away for that reason (harvest, married, held,
##                        training), their return due now; "keep": a deserter kept 20 days ago (step 15d)
##   --reputation=N       a new campaign starts with standing N (-100 to 100) with every settlement and
##                        house (Reputation: 10 = Liked, so their militia join the company's fights)
##   --take-contract[=N]  a new campaign starts with N contracts taken (default 1, at most 3): the
##                        starting settlement's first offers, then the nearest settlements' (for testers
##                        and screenshots of the contracts journal)
##   --contract-types=A,B with --take-contract: only offers of those kinds, one of each (warband, hunt,
##                        bounty, lair, stolen, rescue, caravan, escort, cargo, defense; see ContractTypes)

signal log_added(text: String)

const MENU_SCENE := "res://scenes/main_menu.tscn"
const WORLD_SCENE := "res://scenes/world_map.tscn"
const BATTLE_SCENE := "res://scenes/battle.tscn"
## Step 44b (the owner, 2026-12-23): the company has no limit but what it can pay and feed. This is only how many another PC's message, or a
## tester's option, may speak of.
const MOST_TOLD := 200
const START_GOLD := 350
## Fraction of max health recovered per day (traveling / camping).
const HEAL_PER_DAY := 0.2
const HEAL_PER_DAY_CAMPING := 0.4
## Step 22b: wounds and injuries heal this much faster with a Herbalist in the company (one is enough).
const HERBALIST_HEAL := 1.25
## Inn cost per wounded mercenary.
const REST_COST_PER_WOUNDED := 6
## The fewest and the most days a contract allows (see contract_days).
const CONTRACT_MIN_DAYS := 4
const CONTRACT_MAX_DAYS := 10
## The most contracts the company can hold at once.
const MAX_CONTRACTS := 3
## Days an offer stays on a contract board before it is taken down.
const OFFER_DAYS := 5

var rng := RandomNumberGenerator.new()
var world: WorldState = null
## Step 40e: the campaign open here is the captain's, on a friend's PC (CampaignLink): only looked at, and never saved.
var borrowed := false
var company: Array = []
## Step 40a: the names of the people playing this company together (Players), the captain first; empty when somebody plays alone.
var players: Array = []
## Stash: stored items (ids from GameData.WEAPONS / ARMORS) that nobody is using.
var stash: Array = []
## Step 30: the company's food, tools and medicine (Supplies: entries of {kind, units, spoils}), apart from the gear.
var supplies: Array = []
## Step 30b: the kinds of food eaten each of the last nights (Supplies.VARIETY_DAYS, newest last), and how far the
## journal's food warnings have gone (0 none, 1 running low, 2 gone).
var food_log: Array = []
var food_warning := 0
## Step 30d: the medicine spent but not yet taken out of the supplies (a part of a unit; not saved).
var medicine_owed := 0.0
## Step 30e: the company's beasts of burden (Supplies.BEASTS ids: "mule", "cart"; one of each at most).
var beasts: Array = []
## Step 32d: the company's kit (Gifts.KIT ids), bought once and for good.
var kit: Array = []
## Step 32f: the trade goods and valuables the company carries, {id (Goods): how many}.
var goods: Dictionary = {}
## Tests only: the supplies weigh nothing (a test that feeds the company for months tests the contracts' paces, not loads).
var debug_weightless := false
var gold := 0
var time_days := 1.25
## The company's contracts (see accept_contract), at most MAX_CONTRACTS.
var contracts: Array = []
## The id the next offer gets (offers keep it when they become contracts).
var next_contract_id := 1
## What the company did that settlements and houses remember, newest last (at most
## Reputation.KEEP_EVENTS): {"town_id", "house_id", "change", "house_change", "day", "why"}.
var reputation_events: Array = []
## The company's standing (Reputation) with each settlement (Town.id -> value) and noble house
## (NobleHouse.id -> value); missing means 0, Neutral.
var town_rep: Dictionary = {}
var house_rep: Dictionary = {}
## The company's fame (Glory): only ever grows.
var glory := 0
var log_lines: Array = []
## Step 46d: the Chudo-Yudo of this campaign (Kalinov): where, how far it has got, when the next may come.
var kalinov := {}
## --kalinov=STAGE (word, nights, won): a new campaign with one already there, for tests and pictures.
var debug_kalinov := ""
var pending_battle: Dictionary = {}
var encounter_grace := 0.0
## Step 36c: when the company was last ambushed (time_days), for Ambush.GAP_DAYS.
var last_ambush := -100.0
## Step 42c (Comforts): the company's fallen no mass has been said for, [{"name", "day"}], and the last day it bathed (0: never).
var unmourned: Array = []
var bathed_day := 0
## Step 36d: who keeps the night watch: whom the captain picked, or (watch_auto) the freshest each night; the night "watch" was last set for
## (NightWatch.night_of).
var watch: Array = []
var watch_auto := true
var watch_night := -1
var game_over := false
var battles_won := 0
## The last day the company was in a settlement (a long march away from one lowers the mood, see Mood).
var last_town_day := 1
## Events (step 15b, see Events): the one being played ({} when none), the day each last came, the days since the
## last of any, and their own dice (so events never change what the rest of a seeded campaign rolls).
var event_now: Dictionary = {}
## Step 28d: the negotiator's AI (an option; the table falls back to the keyword labeller and written lines without it).
var ai: NegotiatorAI = null
## Step 40d: playing with a friend from another PC.
var net: Net = null
var event_days: Dictionary = {}
var days_since_event := 0.0
var event_rng := RandomNumberGenerator.new()
## Step 15c: members away for a while, kept with their gear, level and skills ({"member": Combatant, "back": the day
## they come back, "why": "harvest", "married", "held"..., "mood": their mood on coming back}); how many times the
## company entered each settlement (Town.id -> count); marks for later events (flag, or "flag:Name" -> the day);
## the members each "once_each" event has already been about (event id -> names).
var away: Array = []
## Step 15d: deserters who parted on good terms, kept in case they turn up again (Events "town_deserter_back"):
## {"member": Combatant, "day": the day they left}; forgotten after KEPT_DAYS. An entry of "away" whose day has come
## but whose return event (Events "returns") has not yet has "due": true; after RETURN_WAIT days it rejoins plainly.
var kept: Array = []
const KEPT_DAYS := 60
const RETURN_WAIT := 7
var town_visits: Dictionary = {}
var flags: Dictionary = {}
## Step 23c: the named pieces already found in this campaign (GameData.is_unique ids): each turns up once.
var found_uniques: Array = []
## Step 23c: the chance that the chief of a deadly or legendary warband carries a named piece not found yet.
const CHIEF_UNIQUE_CHANCE := 0.5
## Step 23c: the strength of a lair, or a warband, from which named pieces turn up (Deadly).
const UNIQUE_MIN_TIER := 4
var event_people: Dictionary = {}
## --event=ID: opens that event on the map (tests and screenshots).
var debug_event := ""
## --event-choice=N: picks that choice (counted from 1) of the event --event opened, to show its result page.
var debug_event_choice := 0

var debug_seed := -1
var autoplay := false
var auto_travel := false
var open_town := false
## --open-town=KIND: the first settlement of that kind (village, town, city, castle) rather than the first one.
var open_town_kind := ""
## --open-place=ID (step 42a): with --open-town, the page of that place ("tavern", "inn", "smith", "surgeon"...).
var open_place := ""
var quit_on_end := false
## Step 36f, for the balance runs: --seeds=1,2,3 plays the standalone battle again with each seed in one go (no starting the game each time);
## --fast draws nothing and keeps no side panel nor log window, which took most of a headless battle's time. The battles are the same.
var debug_seeds: Array = []
var debug_fast := false
var screenshot_path := ""
var screenshot_delay := 1.5
var start_new_game := false
var start_load_slot := ""
var open_menu := ""
var debug_retreat_round := 0
var print_battle_log := false
## --plain-ai (step 17e, for balance runs): the AI fights as before step 17, with the plain blow, the Shield Wall
## and the War Cry only.
var debug_plain_ai := false
var autoplay_rounds := 0
## --mouse=X,Y: the battle pretends the mouse is there (to capture the tooltips).
var screenshot_mouse := Vector2(-1, -1)
## --world=, --world-seed=, --houses=: the world of new campaigns started without the setup screen.
var debug_world_preset := "medium"
var debug_world_seed := 0
var debug_houses := -1
var debug_enemy_faction := ""
var debug_enemy_tier := 2
## --allies[=CLASS,CLASS...]: the standalone battle's allies (class ids).
var debug_allies: Array = []
## --skills=ID,ID...: (standalone battle) everyone in the company knows these skills (the abilities, to try them).
var debug_skills: Array = []
## --company-level=N (step 18h): the standalone battle's company grows to level N and spends its points from its pool.
var debug_company_level := 1
## --company-size=N (step 23e): the standalone battle's company has N people (the five backgrounds over again), up to MOST_TOLD.
var debug_company_size := 0
## --company-race=R (2026-12-23): the standalone battle's company are all of this people ("centaur"...); with --new-game, those --company-size adds.
var debug_company_race := ""
## --band-size=KIND (step 44a): the standalone battle's enemies are as many as a band of that size (BandSize.KINDS) against its company; "":
## the list as it is.
var debug_band_size := ""
## --pets=KIND,KIND:LEVEL,KIND:LEVEL:SKILL+SKILL (steps 43a and 43c, Pets.KINDS; with a level, these skills, then others at random): the first of the company who shoot nothing lead these, in the standalone battle and with --new-game.
var debug_pets: Array = []
## --flasks (step 42c): the first of the company who shoot nothing and lead no animal each carry one of the alchemist's flasks, and another in the bag; in the
## standalone battle and with --new-game.
var debug_flasks := false
## --cage (step 43d): the company has the catch-pole and its cage empty, in the standalone battle and with --new-game; --cage=full: a wolf is in it already,
## and a piglet is being raised.
var debug_cage := false
var debug_cage_full := false
## --bout=N (step 42f, with --open-place=fighting_pit): the pit's bout N (from 0) begins at once, with whoever may go in first.
var debug_bout := -1
## --chudo=NIGHT (1 to 3): the standalone battle is a night on the Kalinov bridge (step 46a).
var debug_chudo := 0
## --fortunes (step 42e, with --new-game): in every settlement something is being built and something has shut, for the window shots.
var debug_fortunes := false
## --company-gear=N (step 23e): every piece of the standalone battle's company is upgraded N steps (GameData.UPGRADES),
## as a company buys it in the market: 1 the middle game's gear, 2 the late game's masterwork where it has some.
var debug_company_gear := 0
## --company-armor=B (standalone battle, step 35b): the company in one armor build, light, medium or heavy, at the grade of
## --company-gear, its learned armor skills turned to the same tiers of that build's branch (the balance runs).
var debug_company_armor := ""
## --vip: the standalone battle's first ally must survive (an escort's client).
var debug_vip := false
## --hold-alt: the battle shows its Alt overlay all the time (for screenshots).
var debug_hold_alt := false
## --map-zoom=Z: the world map starts at this zoom (0.5 shows a whole small map; for screenshots).
var debug_map_zoom := 0.0
## --map-focus=X,Y: the world map camera starts on this cell instead of following the company.
var debug_map_focus := Vector2i(-1, -1)
var debug_cart_attack := false
var debug_trouble := false
## --battle-climate=C, --battle-terrain=K: the standalone battle's battlefield (for screenshots).
var debug_battle_climate := "temperate"
var debug_battle_terrain := "field"
## --battle-zoom=Z: a battle opens close up (Z at least 1) instead of showing the whole board (step 34-0, screenshots).
var debug_battle_zoom := 0.0
## --no-fog: battles without the fog of war (step 34a): every fighter sees the whole field, as before. Tests only.
var debug_no_fog := false
## --no-hiding: the AI never lies low (step 36a), to compare the same battles with and without it. Tests only.
var debug_no_hiding := false
## --ambush: the standalone battle begins with the company ambushed (step 36c).
var debug_ambush := false
var debug_laid := false  # --ambush=ours: the company's own (step 36e)
## --camp=STATE: the standalone battle is at a camp by night (step 36d: "up", "asleep" or "lair").
var debug_camp := ""
var debug_no_company_hiding := false  # (step 36b: only the company's side does not)
## --battle-hour=H: the standalone battle's hour (step 34d; a campaign's battle takes the world's).
var debug_battle_hour := 12
## --grant-xp=N: XP every mercenary of a new campaign starts with.
var debug_grant_xp := 0
## --glory=N: the Glory a new campaign starts with.
var debug_glory := 0
## --mood=N: a new campaign's company starts at that mood (the desertion event needs someone below 20).
var debug_mood := -1
## --hungry=N: a new campaign's company starts N nights hungry, with no food (step 30b: the screenshots).
var debug_hungry := 0
## --day=N: a new campaign starts on day N (step 31a: the seasons' screenshots; day 181 is the first of winter).
var debug_day := 0
## --stash=IDS: items a new campaign's stash starts with.
var debug_stash: Array = []
## --players=NAME,NAME: a new campaign, or the standalone battle, is shared between them (step 40a).
var debug_players: Array = []
## --replay=FILE: the battle scene plays a recorded battle again (BattleRecord, step 40c).
var debug_replay := ""
## --bag=IDS: items a new campaign's first member carries in the bag (step 23h-1).
var debug_bag: Array = []
## --show-tip=NAME: the control whose tooltip the HUD shows as if hovered (window shots).
var debug_show_tip := ""
## --away=WHY: a new campaign's last member is away for that reason with the return due ("keep": a kept deserter).
var debug_away := ""
## --reputation=N: the standing a new campaign starts with, with every settlement and house (0 = none).
var debug_reputation := 0
## --take-contract[=N]: a new campaign starts with N contracts taken.
var debug_take_contract := 0
## --contract-types=A,B: the kinds of contract --take-contract takes.
var debug_contract_types: Array = []


func _ready() -> void:
	var quit_after := 0.0
	var save_dir_given := false
	Loc.load_language()
	BattleSettings.load_settings()
	Tips.load_settings()  # step 39a
	NegotiatorAI.load_settings()  # step 28d
	ai = NegotiatorAI.new()
	ai.name = "NegotiatorAI"
	add_child(ai)
	Net.load_settings()  # step 40d
	net = Net.new()
	net.name = "Net"
	add_child(net)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lang="):
			Loc.set_language(arg.get_slice("=", 1), false)
		elif arg == "--autoplay":
			autoplay = true
		elif arg == "--auto-travel":
			auto_travel = true
		elif arg == "--negotiator-ai":  # step 28d: the negotiator's AI on, this run only (the setting is not saved)
			NegotiatorAI.enabled = true
		elif arg == "--open-town":
			open_town = true
		elif arg.begins_with("--open-place="):
			open_place = arg.get_slice("=", 1)
		elif arg.begins_with("--open-town="):
			open_town = true
			open_town_kind = arg.get_slice("=", 1)
		elif arg == "--quit-on-end":
			quit_on_end = true
		elif arg == "--new-game":
			start_new_game = true
		elif arg.begins_with("--load="):
			start_load_slot = arg.get_slice("=", 1)
		elif arg.begins_with("--open-menu="):
			open_menu = arg.get_slice("=", 1)
		elif arg.begins_with("--kalinov="):
			debug_kalinov = arg.get_slice("=", 1)  # step 46d
		elif arg.begins_with("--event="):
			debug_event = arg.get_slice("=", 1)
		elif arg.begins_with("--event-choice="):
			debug_event_choice = int(arg.get_slice("=", 1))
		elif arg.begins_with("--save-dir="):
			SaveSystem.save_dir = arg.get_slice("=", 1)
			save_dir_given = true
		elif arg.begins_with("--autoplay-rounds="):
			autoplay_rounds = int(arg.get_slice("=", 1))
		elif arg.begins_with("--mouse="):
			var xy := arg.get_slice("=", 1).split(",")
			if xy.size() == 2:
				screenshot_mouse = Vector2(float(xy[0]), float(xy[1]))
		elif arg == "--battle-log":
			print_battle_log = true
		elif arg == "--plain-ai":
			debug_plain_ai = true
		elif arg.begins_with("--world="):
			debug_world_preset = arg.get_slice("=", 1)
		elif arg.begins_with("--grant-xp="):
			debug_grant_xp = maxi(0, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--glory="):
			debug_glory = maxi(0, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--hungry="):
			debug_hungry = maxi(0, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--day="):
			debug_day = maxi(0, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--mood="):
			debug_mood = clampi(int(arg.get_slice("=", 1)), 0, Mood.MAX)
		elif arg.begins_with("--tips="):  # step 39a
			Tips.only = arg.get_slice("=", 1)
			Tips.read = {}
		elif arg.begins_with("--show-tip="):
			debug_show_tip = arg.get_slice("=", 1)
		elif arg.begins_with("--stash="):
			debug_stash = Array(arg.get_slice("=", 1).split(",", false)).filter(func(id): return Goods.is_known(str(id)) or not GameData.item(str(id)).is_empty())
		elif arg.begins_with("--replay="):  # step 40c
			debug_replay = arg.get_slice("=", 1)
		elif arg.begins_with("--players="):  # step 40a
			debug_players = Players.clean(Array(arg.get_slice("=", 1).split(",")))
		elif arg.begins_with("--bag="):
			debug_bag = Array(arg.get_slice("=", 1).split(",", false)).filter(func(id): return not GameData.item(str(id)).is_empty())
		elif arg.begins_with("--away="):
			debug_away = arg.get_slice("=", 1)
		elif arg.begins_with("--reputation="):
			debug_reputation = clampi(int(arg.get_slice("=", 1)), Reputation.MIN, Reputation.MAX)
		elif arg == "--take-contract":
			debug_take_contract = 1
		elif arg.begins_with("--take-contract="):
			debug_take_contract = clampi(int(arg.get_slice("=", 1)), 0, MAX_CONTRACTS)
		elif arg.begins_with("--contract-types="):
			debug_contract_types = Array(arg.get_slice("=", 1).split(",", false))
		elif arg.begins_with("--world-seed="):
			debug_world_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--houses="):
			debug_houses = int(arg.get_slice("=", 1))
		elif arg.begins_with("--enemies="):
			var spec := arg.get_slice("=", 1)
			debug_enemy_faction = spec.get_slice(":", 0)
			if spec.contains(":"):
				debug_enemy_tier = int(spec.get_slice(":", 1))
		elif arg == "--vip":
			debug_vip = true
		elif arg == "--hold-alt":
			debug_hold_alt = true
		elif arg == "--allies":
			debug_allies = ["militia", "militia", "militia_archer"]
		elif arg.begins_with("--allies="):
			debug_allies = Array(arg.get_slice("=", 1).split(",", false))
		elif arg.begins_with("--skills="):
			debug_skills = Array(arg.get_slice("=", 1).split(",", false))
		elif arg.begins_with("--company-level="):
			debug_company_level = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--company-size="):
			debug_company_size = clampi(int(arg.get_slice("=", 1)), 1, MOST_TOLD)
		elif arg.begins_with("--company-race="):
			debug_company_race = arg.get_slice("=", 1)
		elif arg == "--flasks":
			debug_flasks = true
		elif arg.begins_with("--bout="):
			debug_bout = int(arg.get_slice("=", 1))
		elif arg == "--fortunes":
			debug_fortunes = true
		elif arg == "--cage" or arg == "--cage=full":
			debug_cage = true
			debug_cage_full = arg == "--cage=full"
		elif arg.begins_with("--pets="):
			debug_pets = Array(arg.get_slice("=", 1).split(",", false)).filter(func(k): return Pets.is_kind(k.get_slice(":", 0)))
		elif arg.begins_with("--band-size="):
			debug_band_size = arg.get_slice("=", 1)
		elif arg.begins_with("--company-gear="):
			debug_company_gear = maxi(0, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--company-armor="):
			debug_company_armor = arg.get_slice("=", 1)
		elif arg == "--trouble":
			debug_trouble = true
		elif arg == "--cart-attack":
			debug_cart_attack = true
		elif arg.begins_with("--map-zoom="):
			debug_map_zoom = float(arg.get_slice("=", 1))
		elif arg.begins_with("--map-focus="):
			var cell := arg.get_slice("=", 1).split(",")
			if cell.size() == 2:
				debug_map_focus = Vector2i(int(cell[0]), int(cell[1]))
		elif arg.begins_with("--battle-hour="):
			debug_battle_hour = clampi(int(arg.get_slice("=", 1)), 0, 23)
		elif arg == "--no-fog":
			debug_no_fog = true
		elif arg == "--ambush":
			debug_ambush = true
		elif arg == "--ambush=ours":
			debug_laid = true
		elif arg.begins_with("--chudo="):
			debug_chudo = clampi(int(arg.get_slice("=", 1)), 0, BattleBridge.NIGHTS.size())
		elif arg.begins_with("--camp="):
			debug_camp = arg.get_slice("=", 1)
		elif arg == "--no-hiding=company":
			debug_no_company_hiding = true
		elif arg == "--no-hiding":
			debug_no_hiding = true
		elif arg.begins_with("--battle-zoom="):
			debug_battle_zoom = float(arg.get_slice("=", 1))
		elif arg.begins_with("--battle-climate="):
			debug_battle_climate = arg.get_slice("=", 1)
		elif arg.begins_with("--battle-terrain="):
			debug_battle_terrain = arg.get_slice("=", 1)
		elif arg.begins_with("--retreat-round="):
			debug_retreat_round = int(arg.get_slice("=", 1))
		elif arg.begins_with("--seeds="):
			debug_seeds = Array(arg.get_slice("=", 1).split(",")).map(func(s): return int(s))
			debug_seed = debug_seeds.pop_front()
		elif arg == "--fast":
			debug_fast = true
		elif arg.begins_with("--seed="):
			debug_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--speed="):
			Engine.time_scale = float(arg.get_slice("=", 1))
		elif arg.begins_with("--screenshot="):
			screenshot_path = arg.get_slice("=", 1)
		elif arg.begins_with("--screenshot-delay="):
			screenshot_delay = float(arg.get_slice("=", 1))
		elif arg.begins_with("--quit-after="):
			quit_after = float(arg.get_slice("=", 1))
		elif arg.begins_with("--window-size="):
			DisplaySettings.forced_size = DisplaySettings.parse_size(arg.get_slice("=", 1))
		elif arg.begins_with("--ui-scale="):
			DisplaySettings.forced_ui_scale = float(arg.get_slice("=", 1))
	# The test robot must never overwrite the saves of whoever is playing.
	if auto_travel and not save_dir_given:
		SaveSystem.save_dir = "user://saves_teste"
	# Window mode, size and interface size. Screenshot runs keep a plain 1280x720 window unless a test
	# option asks for another size, so their pictures can be compared.
	if screenshot_path == "":
		DisplaySettings.load_and_apply()
	elif DisplaySettings.forced_size != Vector2i.ZERO:
		DisplaySettings.apply()
	elif DisplaySettings.forced_ui_scale > 0.0:
		DisplaySettings.apply_ui_scale()
	# Dragging the window bigger or smaller changes the smallest interface size it allows.
	get_tree().root.size_changed.connect(DisplaySettings.apply_ui_scale)
	if screenshot_path != "":
		_take_screenshot_later()
	if quit_after > 0.0:
		get_tree().create_timer(quit_after, true, false, true).timeout.connect(_quit_with_summary)



# ------------------------------------------------------------------ campaign

## Starts a new campaign in a world made from "settings" (null: the --world flags or the Medium preset).
## A fixed seed in the settings (or --seed) gives the same world every time.
## "names": the people playing it together (step 40a; none: somebody alone, or the --players flag's).
func new_campaign(settings: WorldSettings = null, names: Array = []) -> void:
	borrowed = false
	if settings == null:
		settings = debug_world_settings()
	if settings.world_seed > 0:
		rng.seed = settings.world_seed
	elif debug_seed >= 0:
		rng.seed = debug_seed
	else:
		rng.randomize()
	world = WorldState.new()
	world.generate(rng, settings)
	Trade.run_in(world, 1)  # step 32a: a month of trade behind it, so the markets look lived in
	company.clear()
	# Step 22b: four humans of the region the campaign starts in, on dice of their own.
	var start_dice := RandomNumberGenerator.new()
	start_dice.seed = hash([rng.seed, "start_company"])
	for background_id in GameData.roll_start_company(WorldNames.region_key(region_here()), start_dice):
		company.append(Combatant.create_recruit(background_id, rng))
		company[-1].display_name = _own_name(company[-1])  # step 44b
	for m in company:
		m.home_region = region_here()  # step 22a: where the Homesick long to be
	players = Players.clean(names if not names.is_empty() else debug_players)
	Players.share_out(company)  # step 40a
	if debug_grant_xp > 0:
		# Its own dice, so the world and the company stay the same as without the flag.
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([rng.seed, "grant_xp"])
		for m in company:
			m.gain_xp(debug_grant_xp, dice)
			m.add_practice({"melee_skill": dice.randi_range(0, 8), "melee_defense": dice.randi_range(0, 5),  # step 22c
				"max_hp": dice.randi_range(0, 40), "initiative": dice.randi_range(0, 8), "endurance": dice.randi_range(40, 160)})
	stash.clear()
	stash_wear = {}
	gold = START_GOLD
	time_days = 1.25 if debug_day <= 1 else float(debug_day) + 0.25
	update_season()  # step 31a
	start_supplies()  # step 30a
	contracts = []
	next_contract_id = 1
	reputation_events = []
	town_rep = {}
	house_rep = {}
	log_lines.clear()
	pending_battle = {}
	encounter_grace = 0.0
	last_ambush = -100.0
	unmourned = []
	bathed_day = 0
	watch = []
	watch_auto = true
	watch_night = -1
	game_over = false
	battles_won = 0
	Tips.happened = {}  # step 39c
	last_town_day = day()
	event_now = {}
	event_days = {}
	days_since_event = 0.0
	event_rng.seed = hash([rng.seed, "events"])
	away = []
	kept = []
	town_visits = {}
	flags = {}
	found_uniques = []
	kalinov = {}
	event_people = {}
	glory = debug_glory
	if debug_hungry > 0:
		supplies = supplies.filter(func(e): return Supplies.type_of(str(e["kind"])) != "food")
		for m in company:
			m.hungry_days = debug_hungry
	if debug_mood >= 0:
		for m in company:
			m.mood = debug_mood
	for id in debug_stash:
		if Goods.is_known(str(id)):  # step 32f
			gain_goods({id: 1})
		else:
			stash.append(str(id))
	if not company.is_empty():
		for id in debug_bag:
			company[0].bag_put(str(id))
	while debug_company_size > company.size():  # --company-size=N with --new-game (step 44b): a large company at once
		var ids: Array = GameData.BACKGROUNDS.keys()
		var more := Combatant.create_recruit(str(ids[rng.randi() % ids.size()]), rng, debug_company_race if debug_company_race != "" else "human")
		more.gain_xp(rng.randi_range(0, 2500), rng)
		join_company(more)
	give_debug_pets(company, rng.seed)
	give_debug_flasks(company)
	if debug_cage and not kit.has(Taming.POLE):
		kit.append(Taming.POLE)  # step 43d
	if debug_fortunes:  # step 42e
		for t in world.towns:
			t.fortune = {"contract": 6.0, "cart": 1.5, "burnt": -4.0}
			if t.facilities.size() >= 2:
				t.shut = [t.facilities.pop_back()]
				t.works = [{"id": t.facilities.pop_back(), "opens": day() + 12, "again": false}]
	if debug_cage_full:
		Taming.put_in(Combatant.create("wolf", rng, true))
		Taming.take_young("tame_boar")
	if debug_away != "" and company.size() > 1:
		var last: Combatant = company.pop_back()
		if debug_away == "keep":
			kept.append({"member": last, "day": day() - 20})
		else:
			away.append({"member": last, "back": day(), "why": debug_away, "mood": 60, "left": day() - 20, "due": true})
	if debug_reputation != 0:  # --reputation=N (no dice: the world stays the same)
		for t in world.towns:
			town_rep[t.id] = debug_reputation
		for h in world.houses:
			house_rep[h.id] = debug_reputation
	add_log(tr("The company sets out from %s in search of fortune.") % world.towns[0].display_name)
	if debug_take_contract > 0 and not world.towns.is_empty():
		# No dice are rolled here, so the world and the company stay the same as without the flag.
		var start_pos := world.cell_center(world.towns[0].cell)
		var by_distance: Array = world.towns.duplicate()
		by_distance.sort_custom(func(a, b): return world.cell_center(a.cell).distance_to(start_pos) < world.cell_center(b.cell).distance_to(start_pos))
		for t in by_distance:
			_refresh_contract_offers(t)
			# --contract-types: only offers of those kinds, one of each.
			var i := 0
			while contracts.size() < debug_take_contract and i < t.contract_offers.size():
				var type := ContractTypes.type_of(t.contract_offers[i])
				var wanted := debug_contract_types.is_empty() or (debug_contract_types.has(type) \
					and not contracts.any(func(c): return ContractTypes.type_of(c) == type))
				if not (wanted and accept_contract(t, i, SignaturePad.sample())):  # step 28b: signed, for the journal's pictures
					i += 1
			if contracts.size() >= debug_take_contract:
				break
	autosave()


## World settings from the --world, --world-seed and --houses flags (Medium by default).
func debug_world_settings() -> WorldSettings:
	var s := WorldSettings.from_preset(debug_world_preset)
	if debug_world_seed > 0:
		s.world_seed = debug_world_seed
	if debug_houses >= 0:
		s.houses = debug_houses
		s.castles = maxi(s.castles, debug_houses)
	s.clamp_values()
	return s


## Step 40f: who asked for what is being done, when it is a friend: the journal says so.
var log_by := ""


func add_log(text: String) -> void:
	if log_by != "":
		text += " (%s)" % log_by
	write_line("[color=#9a8a70]%s[/color]  %s" % [tr("Day %d") % day(), text])


## A line of the journal, ready made.
func write_line(line: String) -> void:
	log_lines.append(line)
	if log_lines.size() > 200:
		log_lines.pop_front()
	log_added.emit(line)


func day() -> int:
	return floori(time_days)


func hour() -> int:
	return floori(fposmod(time_days, 1.0) * 24.0)


func period_name() -> String:
	var h := hour()
	if h < 5:
		return tr("before dawn")
	if h < 12:
		return tr("morning")
	if h < 18:
		return tr("afternoon")
	if h < 21:
		return tr("evening")
	return tr("night")


## Step 44c (docs/company_size.md, *Money and food*): a company of up to COMPANY_ALONE looks after itself; past that, cooks, wagoners and grooms follow
## it, and ask FOLLOWERS_SHARE of the members' wages for each member more. What keeps a large company from paying for itself, with the contracts.
const COMPANY_ALONE := 10
const FOLLOWERS_SHARE := 0.02


## What the company pays a day: its members, and whoever follows its camp.
func total_wages() -> int:
	return member_wages() + followers_pay()


func member_wages() -> int:
	return company.reduce(func(sum, m): return sum + m.wage, 0)


## The camp followers' pay a day; with somebody more ("wage"), what it would be.
func followers_pay(joining := 0, wage := 0) -> int:
	return roundi((member_wages() + wage) * FOLLOWERS_SHARE * maxi(0, company.size() + joining - COMPANY_ALONE))


## What each day costs more once somebody who asks "wage" has joined, the followers they bring with them included.
func joining_cost(wage: int) -> int:
	return wage + followers_pay(1, wage) - followers_pay()


func wounded_count() -> int:
	var n := 0
	for m in company:
		if m.hp < m.max_hp:
			n += 1
	return n


## Makes time pass: heals the wounded, pays wages on each new day
## and lets the world spawn new warbands.
func advance_time(dd: float, camping: bool, at_inn := false) -> void:
	var old_day := day()
	time_days += dd
	days_since_event += dd
	encounter_grace = maxf(0.0, encounter_grace - dd)
	var tending := healing_pace()
	var dark := NightWatch.night_share(time_days - dd, time_days) if camping and not at_inn else 0.0  # step 36d: the watch heals nothing at night
	var awake: Array = _keep_watch() if dark > 0.0 else []
	var rate := (HEAL_PER_DAY_CAMPING if camping else HEAL_PER_DAY) * tending
	if camping and not at_inn and has_kit("felt_tent"):
		rate *= Gifts.TENT_HEALING  # step 32d
	# Step 30d: healing spends medicine; without it wounds heal at half speed and injuries only at the inn.
	var medicine := supply_total("medicine") > 0
	if not medicine:
		rate *= Supplies.NO_MEDICINE_PACE
	var healed := 0
	# The company, and the people of an escort walking with it.
	var healing: Array = company.duplicate()
	for c in contracts:
		healing.append_array(escort_people(c))
	healing.append_array(all_pets())  # step 43a
	for m in healing:
		var merc: Combatant = m
		if merc.hp >= merc.max_hp:
			merc.heal_buffer = 0.0
			continue
		if merc.hungry_days > 0:  # step 30b: no healing while hungry
			continue
		merc.heal_buffer += merc.max_hp * rate * (GameData.CAMPAIGNER_HEALING if merc.has_skill("old_campaigner") else 1.0) * dd * (1.0 - dark if awake.has(merc) else 1.0)
		var whole := floori(merc.heal_buffer)
		if whole > 0:
			healed += mini(whole, merc.max_hp - merc.hp)
			merc.hp = mini(merc.max_hp, merc.hp + whole)
			merc.heal_buffer -= whole
	# Step 20a-1: the company mends its worn armor a little each day, more in camp; step 30c: spending tools.
	var mend := floori(time_days) - floori(time_days - dd)
	if mend > 0:
		mend_with_tools(mend * (MEND_PER_DAY_CAMPING if camping else MEND_PER_DAY))
	# Injuries heal with time (twice as fast when camping); step 30d: on the road only with medicine, a unit a day each.
	var injury_days := 0.0
	if medicine or at_inn:
		for m in company:
			var merc: Combatant = m
			var rest := dd * (1.0 - dark if awake.has(merc) else 1.0)
			if not at_inn:
				injury_days += merc.injuries.size() * rest
			for recovered in merc.tick_injuries(rest * (2.0 if camping else 1.0) * tending):
				add_log(tr("%s has recovered: %s.") % [merc.display_name, recovered])
	Taming.pass_time(dd, camping)  # step 43d
	use_medicine(float(healed) / medicine_health() + injury_days / medicine_injury_days(), not medicine and not at_inn)
	if day() > old_day:
		update_season()  # step 31a: the snow creeps on (or melts) a day at a time
	for d in range(old_day + 1, day() + 1):
		var arrival := Seasons.arrival(d)  # step 31a: a new season
		if arrival != "":
			add_log("[color=#a8c8e0]%s[/color]" % arrival)
		if world != null:
			Trade.daily(world, d)  # step 32a
			Fortunes.daily(world, d)  # step 42e
		_eat(d)  # step 30b
		if game_over:
			break
		Taming.daily(d)  # step 43d
		_daily_mood(d)
		if camping and not at_inn:
			_mummers_night()
			_cold_night(d)  # step 31d
			_live_off_the_land(d)  # step 30f-1
		_pay_wages(d)
		_come_back(d)
	if world != null:
		_move_carts(dd)  # step 32b
		world.update_spawns(time_days, rng, glory)
		Kalinov.pass_time()  # step 46d
	if day() > old_day:
		if world != null:
			_check_contracts()
		autosave()


## Step 30d: the Health a unit of medicine heals (Supplies.MEDICINE_HEALTH, twice as much with a Herbalist).
func medicine_health() -> int:
	return Supplies.MEDICINE_HEALTH * (2 if _has_herbalist() else 1)


## Step 30d: the days of an injury's healing a unit of medicine pays for (twice as many with a Herbalist).
func medicine_injury_days() -> int:
	return Supplies.MEDICINE_INJURY_DAYS * (2 if _has_herbalist() else 1)


func _has_herbalist() -> bool:
	return company.any(func(m): return m.background_id == "herbalist")


## Step 30d: spends "units" of medicine (a part of a unit waits in medicine_owed). The journal says when it runs out, and
## once, when someone is left to heal without it ("lacking": the healing was slowed for want of it).
func use_medicine(units: float, lacking := false) -> void:
	if lacking:
		var hurt := company.any(func(m): return m.hp < m.max_hp or not m.injuries.is_empty())
		if hurt and not bool(flags.get("no_medicine_told", 0)):
			add_log("[color=#ff8a70]%s[/color]" % tr("No medicine: wounds heal at half speed, and injuries heal only at an inn or with a surgeon."))
			flags["no_medicine_told"] = 1
		return
	if units <= 0.0:
		return
	medicine_owed += units
	var whole := floori(medicine_owed)
	if whole <= 0:
		return
	medicine_owed -= whole
	spend_supply("medicine", whole)
	flags.erase("no_medicine_told")
	if supply_total("medicine") <= 0:
		medicine_owed = 0.0
		flags["no_medicine_told"] = 1
		add_log("[color=#ff8a70]%s[/color]" % tr("The medicine is used up: wounds heal at half speed, and injuries heal only at an inn or with a surgeon."))


## Step 31a: the world as the day's season has it: how far winter's snow has come (WorldState.snow_cover).
## Step 31c: and the season the march goes by; the pathfinding is refreshed when either changes.
func update_season() -> void:
	if world == null:
		return
	var cover := Seasons.snow_cover(day())
	var now := Seasons.season(day())
	if is_equal_approx(world.snow_cover, cover) and world.season == now:
		return
	world.snow_cover = cover
	world.season = now
	world.refresh_travel()


## How fast the company heals (step 22b): HERBALIST_HEAL with a Herbalist among them, else 1.
func healing_pace() -> float:
	return HERBALIST_HEAL if company.any(func(m): return m.background_id == "herbalist") else 1.0


## Step 31d: a winter night in camp is cold: Seasons.COLD_NIGHT mood for everyone but the Winter-born (not at the inn).
func _cold_night(on_day: int) -> void:
	if Seasons.season(on_day) != Seasons.Season.WINTER or has_kit("felt_tent") or has_kit(Kalinov.FINGER):  # step 32d: the tent
		return
	for m in company:
		if not m.has_trait("winter_born"):
			_mood(m, Seasons.COLD_NIGHT)


## Step 22b: a night at camp with a Mummer lifts everyone who is less than Content (one Mummer is enough).
func _mummers_night() -> void:
	if not company.any(func(m): return m.background_id == "mummer"):
		return
	for m in company:
		if Mood.level(m.mood) != Mood.CONTENT:
			_mood(m, Mood.MUMMER_NIGHT)


## Payday (step 15a): each member is paid in the company's order while the gold lasts. Those paid are a little
## happier; those left unpaid lose mood sharply (Mood.UNPAID). Nobody leaves because the gold ran out: one who sinks
## to Ready to quit gets the desertion event (step 15c, Events "camp_desertion"), which offers ways to keep them.
## Those away are not paid.
func _pay_wages(on_day: int) -> void:
	if company.is_empty():
		return
	var total := total_wages()
	var followers := followers_pay()  # step 44c
	if gold >= total:
		gold -= total
		add_log(tr("Wages for day %d paid: %d gold.") % [on_day, total] if followers <= 0
			else tr("Wages for day %d paid: %d gold, %d of it to the camp followers.") % [on_day, total, followers])
		for m in company:
			_mood(m, Mood.PAID, "pay")
		return
	var unpaid: Array = []
	var paid := mini(gold, followers)  # they take theirs first, or nobody cooks
	gold -= paid
	for m in company:
		var merc: Combatant = m
		if gold >= merc.wage:
			gold -= merc.wage
			paid += merc.wage
			_mood(merc, Mood.PAID, "pay")
		else:
			unpaid.append(merc)
	add_log("[color=#ff8a70]%s[/color]" % tr("Not enough gold for the wages of day %d (%d paid): %s went unpaid.") % [
		on_day, paid, ", ".join(unpaid.map(func(m): return m.display_name))])
	for m in unpaid:
		_mood(m, Mood.UNPAID, "pay")


## Step 44b: a name nobody else in the company has: "Simon Lightfoot II" for the second of them. A large company has such pairs, and what a battle
## reports of its people (who was hurt, who rose a level) goes by their names.
func _own_name(m: Combatant) -> String:
	var taken: Array = company.filter(func(o): return o != m).map(func(o): return o.display_name)
	if not taken.has(m.display_name):
		return m.display_name
	const NUMERALS := ["II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
	for n in NUMERALS:
		if not taken.has("%s %s" % [m.display_name, n]):
			return "%s %s" % [m.display_name, n]
	return "%s %d" % [m.display_name, company.size() + 1]


## Someone joins the company (hired, or brought by an event): from today.
func join_company(m: Combatant) -> void:
	m.display_name = _own_name(m)
	m.joined_day = day()
	m.home_region = region_here()  # step 22a: where the Homesick long to be
	m.days_from_home = 0
	m.player = Players.fewest()  # step 40a
	company.append(m)
	if company.size() == COMPANY_ALONE + 1:
		add_log(tr("The company has grown past %d: cooks, wagoners and grooms follow its camp now, and ask for pay.") % COMPANY_ALONE)  # step 44c


## Step 40a: who plays this campaign from now on (the Players window). Another number of players shares everybody out
## again, those away too; the same number only changes the names.
func set_players(names: Array) -> void:
	var before := players.size()
	players = Players.clean(names)
	if players.size() != before:
		Players.share_out(company + away.map(func(a): return a["member"]) + kept.map(func(k): return k["member"]))


## Step 40a: hands a fighter over to another player.
func give_fighter(m: Combatant, player: int) -> void:
	if player >= 0 and player < players.size():
		m.player = player


## The region the company is in (-1 without a world): step 22a's Homesick.
func region_here() -> int:
	if world == null:
		return -1
	return world.region_at(world.world_to_cell(world.player_pos))


## A member leaves for some days with the company's blessing (an event, step 15c), kept as they are, and comes back
## on the day set with that mood (see _come_back).
# ------------------------------------------------------------------ the company's animals (step 43a, Pets)

## Those nobody leads: with the wagon.
var pets: Array = []
## Step 43d (Taming): the wild beast in the cage ({}: empty), the young being raised, and the day each settlement last paid to see a beast dance (id -> day).
var cage := {}
var young: Array = []
var danced := {}
## Step 43e (Taming.arrive): the last day each settlement's watch was paid for the monsters outside its gate, and its people last talked about the others (id -> day).
var gate_days := {}
var stare_days := {}


## Every animal of the company's, led or resting (those of members away are away with them).
func all_pets() -> Array:
	return company.reduce(func(all, m): return all + m.animals(), []) + pets


## --pets: on dice of their own, so the rest comes out as without them.
func give_debug_flasks(who: Array) -> void:
	if not debug_flasks:
		return
	var kinds := GameData.flasks()
	var free := who.filter(func(m): return m.has_slot("usable") and m.pet == null and m.ammo_needed() == "")
	for i in free.size():
		free[i].set_gear("usable", str(kinds[i % kinds.size()]))
		free[i].bag_put(str(kinds[(i + 1) % kinds.size()]), 0)


func give_debug_pets(who: Array, seed_value: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([seed_value, "pets"])
	var free := who.filter(func(m): return m.can_lead() and m.ammo_needed() == "")
	for i in mini(debug_pets.size(), free.size()):
		free[i].set_gear("usable", "")
		free[i].pet = Pets.make(str(debug_pets[i]).get_slice(":", 0), dice, who.filter(func(m): return m.pet != null).map(func(m): return m.pet.display_name))
		if str(debug_pets[i]).contains(":"):
			var first := Array(str(debug_pets[i]).get_slice(":", 2).split("+", false)) if str(debug_pets[i]).count(":") > 1 else []
			Pets.raise(free[i].pet, int(str(debug_pets[i]).get_slice(":", 1)), dice, first)  # step 43c


## Step 44d: who guards the camp while the others fight the battle at hand (Combatants; none once it is over), and whom the player left out the
## last time they chose, so that the next choice begins there (not saved).
var staying: Array = []
## Step 42f: the settlement whose fighting pit the company is still in when the map comes back from a bout (-1: none).
var back_in_town := -1
var left_out: Array = []


## Step 44d: who goes into the battle at hand.
func going() -> Array:
	return company.filter(func(m): return m.hp > 0 and not staying.has(m))


## How large a company a band meets (BandSize): its people, and half as many again for the animals they lead; without those who stay behind.
func strength_in_numbers() -> int:
	var them := company.filter(func(m): return not staying.has(m)) if not staying.is_empty() else company
	return them.size() + roundi(them.reduce(func(n, m): return n + m.animals().reduce(func(s, p): return s + Pets.fighter_share(p.kit_id), 0.0), 0.0))  # (step 43e: the great ones whole)


## "m" takes the resting animal at "index": a quiver comes off to the stash, and an animal they led goes to rest.
## "second": on the Second leash, in the accessory slot (step 43d).
func lead_pet(m: Combatant, index: int, second := false) -> bool:
	if index < 0 or index >= pets.size() or not (m.can_lead_second() if second else m.can_lead()):
		return false
	unequip_to_stash(m, "accessory" if second else "usable")
	var p: Combatant = pets.pop_at(index)
	rest_pet(m, second)
	if second:
		m.second_pet = p
	else:
		m.pet = p
	return true


## The animal "m" leads goes to rest with the wagon.
func rest_pet(m: Combatant, second := false) -> bool:
	var p := m.second_pet if second else m.pet
	if p == null:
		return false
	pets.append(p)
	forget_pet(m, p)
	return true


## "m" leads this one no more.
func forget_pet(m: Combatant, p: Combatant) -> void:
	if m.pet == p:
		m.pet = null
	elif m.second_pet == p:
		m.second_pet = null


## Both of them, when "m" goes.
func rest_pets(m: Combatant) -> void:
	rest_pet(m)
	rest_pet(m, true)


func pet_price(town: Town, p: Combatant) -> int:
	return maxi(1, roundi(int(Pets.KINDS[p.kit_id]["price"]) / price_factor(town)))


func pet_sell_price(town: Town, p: Combatant) -> int:
	return maxi(1, roundi((int(Pets.KINDS[p.kit_id]["price"]) * (1.0 + Pets.LEVEL_WORTH * (p.level - 1)) + Pets.gear_worth(p)) * Pets.SELL_SHARE * price_factor(town)))


## Buys the kennel's animal at "index": it goes with the wagon until somebody leads it.
func buy_pet(town: Town, index: int) -> bool:
	if not Facilities.has(town, "kennel") or index < 0 or index >= town.kennel.size() or gold < pet_price(town, town.kennel[index]):
		return false
	var p: Combatant = town.kennel[index]
	gold -= pet_price(town, p)
	town.kennel.remove_at(index)
	var taken := all_pets().map(func(o): return o.display_name)
	if taken.has(p.display_name):
		p.display_name = str((Pets.NAMES.filter(func(n): return not taken.has(n)) + [p.display_name])[0])
	pets.append(p)
	add_log(tr("Bought %s, a %s, for %d gold.") % [p.display_name, Pets.kind_name(p.kit_id).to_lower(), pet_price(town, p)])
	return true


## Sells the resting animal at "index".
func sell_pet(town: Town, index: int) -> bool:
	if not Facilities.has(town, "kennel") or index < 0 or index >= pets.size():
		return false
	var p: Combatant = pets.pop_at(index)
	gold += pet_sell_price(town, p)
	add_log(tr("Sold %s for %d gold.") % [p.display_name, pet_sell_price(town, p)])
	return true


## Step 43b: what a collar or a coat costs for this animal: half of what it wears in its place is taken off.
func pet_gear_price(town: Town, p: Combatant, id: String) -> int:
	var old := str(p.trappings.get(Pets.GEAR[id]["slot"], ""))
	var back := int(Pets.GEAR[old]["price"]) * Pets.SELL_SHARE * price_factor(town) if old != "" else 0.0
	return maxi(0, roundi(int(Pets.GEAR[id]["price"]) / price_factor(town) - back))


## Buys a collar or a coat for an animal of the company's, led or resting, and puts it on.
func dress_pet(town: Town, p: Combatant, id: String) -> bool:
	if not Facilities.has(town, "kennel") or town.is_sacked(day()) or not all_pets().has(p) or not Pets.gear_fits(id, p) or p.trappings.values().has(id) or gold < pet_gear_price(town, p, id):
		return false
	var cost := pet_gear_price(town, p, id)
	gold -= cost
	p.trappings[Pets.GEAR[id]["slot"]] = id
	add_log(tr("%s wears a new %s (%d gold).") % [p.display_name, Pets.gear_name(id).to_lower(), cost])
	return true


## What the kennel asks to mend every hurt animal of the company's.
func mend_pets_cost(town: Town) -> int:
	var hurt: int = all_pets().reduce(func(sum, p): return sum + p.max_hp - p.hp, 0)
	return ceili(hurt * Pets.MEND_PRICE / price_factor(town))


func mend_pets(town: Town) -> bool:
	var cost := mend_pets_cost(town)
	if not Facilities.has(town, "kennel") or cost <= 0 or gold < cost:
		return false
	gold -= cost
	for p in all_pets():
		p.hp = p.max_hp
	add_log(tr("The kennel tended the company's animals (%d gold).") % cost)
	return true


## After a battle: what became of each animal ("animals", Battle.animals_after): the fallen and those left behind are gone, one whose handler died
## goes with the wagon.
func _animals_after_battle(animals: Array) -> void:
	for a in animals:
		var owner: Combatant = a["owner"]
		var p: Combatant = a["pet"]
		match str(a["fate"]):
			"fell":
				forget_pet(owner, p)
				add_log("[color=#ff8a70]%s[/color]" % tr("%s fell in the battle. %s buried it.") % [p.display_name, owner.display_name])
				_mood(owner, Pets.FELL_MOOD, "pet")
			"lost":
				forget_pet(owner, p)
				add_log("[color=#ff8a70]%s[/color]" % tr("%s was left behind on the field.") % p.display_name)
				_mood(owner, Pets.LOST_MOOD, "pet")
			"orphan":
				forget_pet(owner, p)
				pets.append(p)
				add_log(tr("%s has nobody to lead it now, and goes with the wagon.") % p.display_name)


func send_away(m: Combatant, days: int, why: String, mood_back: int) -> void:
	if not company.has(m):
		return
	company.erase(m)
	away.append({"member": m, "back": day() + days, "why": why, "mood": mood_back, "left": day()})
	add_log(tr("%s left the company for %d days.") % [m.display_name, days])
	if company.is_empty():
		game_over = true


## A member leaves for good (a desertion event), with what they wear; the stash keeps the rest. "keep": they parted
## on good terms and may turn up again (step 15d, see kept).
func lose_member(m: Combatant, keep := false) -> void:
	rest_pets(m)  # step 43a: the animal is the company's
	company.erase(m)
	if keep:
		kept.append({"member": m, "day": day()})
	add_log("[color=#ff8a70]%s[/color]" % tr("%s left the company for good.") % m.display_name)
	if company.is_empty():
		game_over = true


## Each new day: those away whose day has come rejoin. Step 15d: one who
## left for a reason with a return event (Events.has_return) waits for it instead ("due"), at the next camp, and
## rejoins plainly after RETURN_WAIT days if it never comes. Kept deserters are forgotten after KEPT_DAYS.
func _come_back(on_day: int) -> void:
	for a in away.duplicate():
		if int(a["back"]) > on_day:
			continue
		if Events.has_return(str(a["why"])) and on_day - int(a["back"]) < RETURN_WAIT:
			a["due"] = true
			continue
		bring_back(a["member"], int(a["mood"]))
		var taught := int(a.get("xp", 0))  # step 42d: the training ground
		if taught > 0 and company.has(a["member"]):
			var m: Combatant = a["member"]
			if m.gain_xp(taught, rng) > 0:
				add_log("[color=#e0b060]%s[/color]" % tr("%s has learned: level %d! Open the Company [I] to choose what to improve.") % [m.display_name, m.level])
	kept = kept.filter(func(k): return on_day - int(k["day"]) <= KEPT_DAYS)


## One who was away (or a kept deserter) rejoins the company with that mood.
func bring_back(m: Combatant, mood_back: int) -> void:
	for a in away.duplicate():
		if a["member"] == m:
			away.erase(a)
	for k in kept.duplicate():
		if k["member"] == m:
			kept.erase(k)
	if company.has(m):
		return
	m.mood = clampi(mood_back, 0, Mood.MAX)
	m.display_name = _own_name(m)  # step 44b
	company.append(m)
	_store_misfits(m)
	add_log("[color=#a0e0a0]%s[/color]" % tr("%s is back with the company.") % m.display_name)


## One who was away stays gone for good (step 15d: the married one who sends a kinsman); their gear comes to the stash.
func stay_gone(m: Combatant) -> Array:
	for a in away.duplicate():
		if a["member"] == m:
			away.erase(a)
	var items: Array = []
	for slot in m.equipment:
		var id := str(m.equipment[slot])
		if id != "":
			items.append(id)
			stash_add(id, int(m.armor_wear.get(slot, 0)))
	for e in m.bag:  # step 23h-1: and what was in their bag
		items.append(str(e["id"]))
		stash_add(str(e["id"]), int(e.get("lost", 0)))
	m.bag.clear()
	rest_pets(m)  # step 43a
	add_log("[color=#ff8a70]%s[/color]" % tr("%s left the company for good.") % m.display_name)
	return items


## Moves a member's mood, and says so in the log when it sinks to Unhappy or Ready to quit.
func _mood(m: Combatant, amount: int, kind := "") -> void:
	var before := Mood.level(m.mood)
	m.change_mood(amount, kind)
	var after := Mood.level(m.mood)
	if after > before and after >= Mood.UNHAPPY:
		add_log("[color=#ff8a70]%s[/color]" % tr("%s is now %s.") % [m.display_name, Mood.level_name(m.mood).to_lower()])


## What a battle does to the survivors' mood: the outcome (a hard win lifts more; the Brave shrug off a loss),
## each comrade killed, their own wound, a new level.
func _battle_mood(outcome: int, fallen: int, injured: Array, promoted: Array, hard: bool, kills := {}, guards: Array = []) -> void:
	for m in company:
		var merc: Combatant = m
		if guards.has(merc):  # step 44d: neither the victory nor the flight was theirs, but the dead are
			if fallen > 0:
				_mood(merc, Mood.COMRADE_FELL * fallen, "comrade")
			continue
		match outcome:
			GameData.Outcome.VICTORY:
				_mood(merc, Mood.HARD_VICTORY if hard else Mood.VICTORY)
				if merc.has_trait("blood_hungry") and int(kills.get(merc.display_name, 0)) == 0:
					_mood(merc, Mood.BLOOD_NO_KILL)  # step 22a: a win without blood on their blade
			GameData.Outcome.RETREAT:
				_mood(merc, Mood.RETREAT, "defeat")
			_:
				_mood(merc, Mood.DEFEAT, "defeat")
		if merc.has_trait("blood_hungry") and int(kills.get(merc.display_name, 0)) > 0:
			_mood(merc, Mood.BLOOD_KILL * int(kills[merc.display_name]))
		if fallen > 0:
			_mood(merc, Mood.COMRADE_FELL * fallen, "comrade")
		if injured.has(merc.display_name):
			_mood(merc, Mood.WOUNDED)
		if promoted.has(merc.display_name):
			_mood(merc, Mood.LEVEL_UP)


# ------------------------------------------------------------------ events (step 15b, see Events)

## On the road or at camp, while time runs: may start an event (the chance grows with the days since the last).
## Returns true when one starts (Game.event_now holds it).
func roll_travel_event(dd: float, camping: bool) -> bool:
	if not event_now.is_empty() or not pending_battle.is_empty():
		return false
	# Step 15d: a return or a chain's next link comes first, whatever the clock says.
	if _begin_event("camp" if camping else "road", {}, true):
		return true
	if days_since_event < Events.MIN_GAP:
		return false
	var rate := (days_since_event - Events.MIN_GAP) * Events.RATE_PER_DAY
	if event_rng.randf() >= 1.0 - exp(-rate * dd):
		return false
	return _begin_event("camp" if camping else "road", {})


## Entering a settlement or after a battle won: a chance (Events.PLACE_CHANCE) of an event there.
func roll_place_event(place: String, ctx: Dictionary) -> bool:
	if not event_now.is_empty():
		return false
	if _begin_event(place, ctx, true):
		return true
	if days_since_event < Events.MIN_GAP or event_rng.randf() >= Events.PLACE_CHANCE:
		return false
	return _begin_event(place, ctx)


## Picks one of the events that can come here, by weight; "urgent": only those marked "priority" (step 15d: the
## returns and the chains' next links), which come without the dice.
func _begin_event(place: String, ctx: Dictionary, urgent := false) -> bool:
	var ids := Events.available(place, ctx, 1 if urgent else 0)
	if ids.is_empty():
		return false
	var weights := {}
	for id in ids:
		weights[id] = roundi(10.0 * Events.weight_now(id))  # step 31d: by season too
	return start_event(str(Events._weighted(weights, event_rng)), ctx)


## Starts that event now, whatever the clock says (--event=ID uses it too). Returns false if it cannot run.
func start_event(id: String, ctx: Dictionary = {}) -> bool:
	var ev := Events.start(id, ctx, event_rng)
	if ev.is_empty():
		return false
	event_now = ev
	event_days[id] = day()
	if Events.EVENTS[id].get("once_each", false):
		var done: Array = event_people.get(id, [])
		done.append(str(ev["name"]))
		event_people[id] = done
	days_since_event = 0.0
	return true


## Plays a choice of the event shown; the result (see Events.choose) goes to the window. The log keeps a line.
func event_choose(index: int) -> Dictionary:
	if event_now.is_empty():
		return {}
	var choice := str(Events.choice_texts(event_now)[index]) if index < event_now["choices"].size() else ""
	var result := Events.choose(event_now, index, event_rng)
	var said := choice + (" (" + "; ".join(result["lines"]) + ")" if not result["lines"].is_empty() else "")
	add_log("[color=#e0b060]%s:[/color] %s" % [Events.title(event_now), said])
	return result


## The event is over (its window closed).
func end_event() -> void:
	event_now = {}


## A fight an event started: the event's enemies, where the company stands (see start_battle).
func start_event_battle(fight: Dictionary) -> void:
	if not pending_battle.is_empty() or world == null:
		return
	event_now = {}
	staying = []  # step 44d: nobody asks first
	autosave()
	if fight.get("chudo", false):  # step 46d
		Kalinov.start_battle()
		get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)
		return
	var list: Array = fight.get("kits", [])
	var kits := BandSize.field(list, BandSize.count(list.size(), Events.FIGHT_TIER, strength_in_numbers()))  # step 44a
	pending_battle = {
		"party_id": -1, "lair_id": -1, "event": true,
		"faction": str(fight.get("faction", "bandits")),
		"party_name": str(fight.get("name", tr("the warband"))),
		"enemies": kits.duplicate(),
		"tier": Events.FIGHT_TIER,
		"terrain": world.battle_terrain(world.player_pos),
		"climate": world.battle_climate(world.player_pos),
		"loot": _roll_gold_loot(kits),
		"battle_seed": rng.randi(),
	}
	_add_militia(pending_battle)
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Moves everyone's mood.
func _mood_all(amount: int, kind := "") -> void:
	for m in company:
		_mood(m, amount, kind)


## Each new day: moods drift back toward the middle, and sink on a long march away from any settlement.
func _daily_mood(on_day: int) -> void:
	Comforts.daily(on_day)  # step 42c
	var marching := on_day - last_town_day > Mood.LONG_MARCH_DAYS
	for m in company:
		var merc: Combatant = m
		if merc.mood > Mood.DRIFT_TO:
			merc.mood = maxi(Mood.DRIFT_TO, merc.mood - Mood.DRIFT)
		elif merc.mood < Mood.DRIFT_TO:
			merc.mood = mini(Mood.DRIFT_TO, merc.mood + Mood.DRIFT)
		if marching:
			_mood(merc, Mood.LONG_MARCH, "march")
		# Step 22a: the Thrifty fret over a full chest; the Homesick count the days away from home.
		if merc.has_trait("thrifty") and gold > GameData.THRIFTY_GOLD:
			_mood(merc, Mood.THRIFTY_WORRY)
		if merc.home_region >= 0:
			merc.days_from_home = 0 if region_here() == merc.home_region else merc.days_from_home + 1
			if merc.has_trait("homesick") and merc.days_from_home > GameData.HOMESICK_DAYS:
				_mood(merc, Mood.HOMESICK)


# ------------------------------------------------------------------ towns

func visit_town(town: Town) -> void:
	last_town_day = day()
	town_visits[town.id] = int(town_visits.get(town.id, 0)) + 1
	_arrive_with_escort(town)
	Events.arrive(town)
	if town.is_sacked(day()):
		pass  # nothing to hire or buy until it recovers
	elif day() - town.recruits_day >= 3:
		town.refresh_recruits(rng, day(), Glory.extra_recruits(glory), Glory.recruit_xp(glory))
	if not town.is_sacked(day()):
		Goods.restock(town, day())  # step 32f
	if not town.is_sacked(day()) and day() - town.market_day >= 3:
		town.refresh_market(rng, day(), WorldState.stage(time_days, glory))
	if not town.is_sacked(day()):
		town.refresh_shops(rng, day(), WorldState.stage(time_days, glory))  # step 42b
	if Facilities.has(town, "trophy_house") and not town.is_sacked(day()):
		Trophies.refresh(town, day())  # step 42d
	if Facilities.has(town, "fighting_pit") and not town.is_sacked(day()):
		Pit.refresh(town, rng, day())  # step 42f
	if Facilities.has(town, "merchants_hall") and not town.is_sacked(day()):
		Goods.restock_hall(town, day())
	if Facilities.has(town, "kennel") and not town.is_sacked(day()) and day() - town.kennel_day >= Pets.STOCK_DAYS:
		town.refresh_kennel(rng, day())  # step 43a
	Taming.arrive(town)  # step 43e
	_dance(town)  # step 43d
	_refresh_contract_offers(town)
	town.remember_wares(day())  # step 32a
	Facilities.remember(town)  # step 42e
	_hear_news(town)  # step 32c
	autosave()


## Step 43d, Dancing bear: a settlement pays to see a tamed beast dance, once in DANCE_DAYS, by its size.
const DANCE_DAYS := 5
const DANCE_COIN := {"village": 8, "castle": 12, "town": 16, "city": 24}


func _dance(town: Town) -> void:
	if town.is_sacked(day()) or day() - int(danced.get(town.id, -DANCE_DAYS)) < DANCE_DAYS:
		return
	for m in company:
		var beasts_led: Array = m.animals().filter(func(p): return Pets.is_tamed(p))
		if beasts_led.is_empty() or not m.has_skill("dancing_bear"):
			continue
		var coin := int(DANCE_COIN.get(town.kind, 8))
		gold += coin
		danced[town.id] = day()
		add_log(tr("%s makes %s dance in the square of %s, and the hat comes back with %d gold in it.") % [m.display_name, beasts_led[0].display_name, town.display_name, coin])
		return


func hire(town: Town, index: int) -> void:
	if index < 0 or index >= town.recruits.size():
		return
	var recruit: Combatant = town.recruits[index]
	var cost := hire_cost(town, recruit)
	if gold < cost:
		return
	gold -= cost
	join_company(recruit)
	town.recruits.remove_at(index)
	add_log(tr("%s (%s) joined the company for %d gold.") % [recruit.display_name, recruit.full_title(), cost])


# ------------------------------------------------------------------ gear, levels and market

## Puts an item from the stash on a mercenary; what they were using goes back to the stash.
## Wielding a two-handed weapon also sends the shield to the stash.
## "in_slot": "left_hand" for a second weapon (step 18d).
func equip_from_stash(merc: Combatant, stash_index: int, in_slot := "") -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	if not merc.can_equip(item_id, in_slot):
		return false
	var second := merc.has_two_weapons()
	var old_shield := merc.gear("left_hand")
	var slot := GameData.item_slot(item_id) if in_slot == "" else in_slot
	var old_lost := int(merc.armor_wear.get(slot, 0))  # step 20a-1: each piece keeps its wear
	var shield_lost := int(merc.armor_wear.get("left_hand", 0))
	var lost := take_stash_wear(stash_index)
	stash.remove_at(stash_index)
	var old := merc.equip(item_id, in_slot)
	merc.set_wear(slot, lost)
	if old != "":
		stash_add(old, old_lost)
	_spill_bag(merc)
	if old_shield != "" and merc.gear("left_hand") == "" and GameData.item_slot(item_id) == "right_hand":
		stash_add(old_shield, shield_lost)
		add_log((tr("%s put the second weapon away: the new one needs both hands.") if second \
			else tr("%s put the shield away: the new weapon needs both hands.")) % merc.display_name)
	return true


## Takes off what is in a slot (any but the right hand) and stores it in the stash, as worn as it was.
func unequip_to_stash(merc: Combatant, slot: String) -> bool:
	var lost := int(merc.armor_wear.get(slot, 0))
	var old := merc.unequip(slot)
	if old == "":
		return false
	stash_add(old, lost)
	_spill_bag(merc)
	return true


## Step 45a: saddlebags taken off, what the bag no longer holds goes to the stash.
func _spill_bag(merc: Combatant) -> void:
	var over := merc.bag_spill()
	for e in over:
		stash_add(str(e["id"]), int(e.get("lost", 0)))
	if not over.is_empty():
		add_log(tr("%s's bag holds less now. In the stash: %s.") % [merc.display_name, ", ".join(over.map(func(e): return GameData.item_name(str(e["id"]))))])


# ------------------------------------------------------------------ the bag (step 23h-1)

## Puts the stash's item at "stash_index" in a mercenary's bag, as worn as it was. False if the bag is full.
func stash_to_bag(merc: Combatant, stash_index: int) -> bool:
	if stash_index < 0 or stash_index >= stash.size() or not merc.has_bag() or merc.bag_full():
		return false
	var lost := take_stash_wear(stash_index)
	var id: String = stash[stash_index]
	stash.remove_at(stash_index)
	merc.bag_put(id, lost)
	return true


## Puts the bag's item at "bag_index" back in the stash.
func bag_to_stash(merc: Combatant, bag_index: int) -> bool:
	var e := merc.bag_take(bag_index)
	if e.is_empty():
		return false
	stash_add(str(e["id"]), int(e.get("lost", 0)))
	return true


## Outside a fight: swaps the bag's item at "bag_index" with what is worn in its slot, for nothing.
func bag_swap(merc: Combatant, bag_index: int) -> bool:
	var done := merc.swap_from_bag(bag_index)
	_spill_bag(merc)
	return done


## Puts what is worn in a slot (any but the right hand) in the bag. False if it is full.
func wear_to_bag(merc: Combatant, slot: String) -> bool:
	var done := merc.wear_to_bag(slot)
	_spill_bag(merc)
	return done


# ------------------------------------------------------------------ worn armor (step 20a-1)

## The armor points each worn piece in the stash has lost: item id -> [points, ...], one entry per worn copy (the
## other copies of that id are whole). The stash itself keeps plain ids, so everything that adds or takes items works
## as before; _tidy_stash_wear drops the entries of copies that left (the most worn first).
var stash_wear := {}
## Points mended a day, for each worn piece of the company's (worn or in the stash): on the road, and in camp (step 33b-1:
## a point of a weapon's or shield's durability, or GameData.ARMOR_SCALE points of armor).
const MEND_PER_DAY := 3
const MEND_PER_DAY_CAMPING := 8
## A smith (towns and cities) mends everything at once: this share of a piece's price for all of its points.
const SMITH_SHARE := 0.5
## A worn piece sells for this share of its price at least, the rest by the points it has left.
const WORN_SELL_LEAST := 0.2
## Loot comes off the fallen worn: between these shares of its points lost.
const LOOT_WEAR := Vector2(0.2, 0.7)


## Puts an item in the stash, "lost" armor points worn.
func stash_add(item_id: String, lost := 0) -> void:
	stash.append(item_id)
	lost = mini(lost, GameData.item_points(item_id))  # armor, or durability (step 20a-2)
	if lost > 0:
		if not stash_wear.has(item_id):
			stash_wear[item_id] = []
		stash_wear[item_id].append(lost)


## Step 33b-1: a save from before version 55 counted armor wear in the old points; the armor's points were tripled
## (GameData.ARMOR_SCALE), so its wear is too (the company's, those away and kept, their bags, the stash), each piece as
## worn as it was.
func _scale_old_armor_wear() -> void:
	var people: Array = company.duplicate()
	for a in away:
		people.append(a["member"])
	for k in kept:
		people.append(k["member"])
	for m in people:
		m.scale_armor_wear(GameData.ARMOR_SCALE)
	for id in stash_wear:
		if GameData.mend_scale(id) > 1:
			stash_wear[id] = stash_wear[id].map(func(n): return mini(int(n) * GameData.ARMOR_SCALE, GameData.item_points(id)))


## Armor that is not cut for them goes to the stash, as worn as it was (the owner, 2026-12-22: orcs' and goblins' armor fits
## only their own; saves from before may have someone in it). Called on loading, and for whoever comes back.
func _store_misfits(m: Combatant) -> void:
	var stored := false
	for slot in GameData.CUT_TO_BODY_SLOTS:
		var id := m.gear(slot)
		if id == "" or GameData.fits_race(id, m.race_id):
			continue
		unequip_to_stash(m, slot)
		add_log(tr("%s does not fit %s: it is in the stash now.") % [GameData.item_name(id), m.display_name])
		stored = true
	if stored:
		m.put_on_basic_pair()


## Drops the wear of copies no longer in the stash (the most worn go first), and empty lists.
func _tidy_stash_wear() -> void:
	for id in stash_wear.keys():
		var list: Array = stash_wear[id]
		list.sort()
		while list.size() > stash.count(id):
			list.pop_back()
		if list.is_empty():
			stash_wear.erase(id)


## The armor points the stash's item at "index" has lost: of the copies of its id, the first ones (in stash order) are the
## whole ones, then the worn from the least worn.
func stash_entry_wear(index: int) -> int:
	_tidy_stash_wear()
	if index < 0 or index >= stash.size():
		return 0
	var id: String = stash[index]
	var list: Array = stash_wear.get(id, [])
	var nth := stash.slice(0, index).count(id)
	var whole := stash.count(id) - list.size()
	return 0 if nth < whole else int(list[nth - whole])


## Takes the wear of the item at "index" out of the list, as it leaves the stash (call before stash.remove_at). Returns it.
func take_stash_wear(index: int) -> int:
	var lost := stash_entry_wear(index)
	if lost > 0:
		stash_wear[stash[index]].erase(lost)
	return lost


## Step 30c: mending on the road and in camp spends tools: a unit for every Supplies.TOOL_POINTS points mended (twice as
## many with a Blacksmith in the company). Each worn piece mends up to "points" (as _mend_all), fewer when the tools do
## not reach, none without them. Returns the points mended.
func mend_with_tools(points: int) -> int:
	var rate := tool_points()
	var budget := supply_total("tools") * rate
	var per := points
	while per > 0 and _mend_need(per) > budget:
		per -= 1
	var need := _mend_need(per)
	if need <= 0:
		if _mend_need(points) > 0 and supply_total("tools") <= 0 and not bool(flags.get("no_tools_told", 0)):
			add_log("[color=#ff8a70]%s[/color]" % tr("No tools: the worn gear is not mended on the road until the company buys more or finds a smith."))
			flags["no_tools_told"] = 1
		return 0
	_mend_all(per)
	spend_supply("tools", ceili(float(need) / rate))
	flags.erase("no_tools_told")
	if supply_total("tools") <= 0:
		add_log("[color=#ff8a70]%s[/color]" % tr("The tools are used up: no more mending on the road."))
	return need


## The points of mending a tool unit buys: Supplies.TOOL_POINTS, twice that with a Blacksmith in the company.
func tool_points() -> int:
	var blacksmith := company.any(func(m): return m.background_id == "blacksmith")
	return Supplies.TOOL_POINTS * (2 if blacksmith else 1)


## How many points _mend_all(points) would mend (the company's worn pieces, their bags, the stash).
func _mend_need(points: int) -> int:
	if points <= 0:
		return 0
	var n := 0
	for m in company:
		n += mini(points * m.armor_wear.size(), m.wear_units())  # step 33b-1: armor points count a third
		for e in m.bag:
			n += mini(points, ceili(float(e.get("lost", 0)) / GameData.mend_scale(str(e["id"]))))
	_tidy_stash_wear()
	for id in stash_wear:
		for lost in stash_wear[id]:
			n += mini(points, ceili(float(lost) / GameData.mend_scale(id)))
	return n


## Takes "units" of a type out of the supplies, the smallest entries first (scrap iron before a whole tool roll); the
## emptied ones go. Returns the units taken.
func spend_supply(type: String, units: int) -> int:
	var taken := 0
	var entries := supplies.filter(func(e): return Supplies.type_of(str(e["kind"])) == type)
	entries.sort_custom(func(a, b): return int(a["units"]) < int(b["units"]))
	for e in entries:
		if taken >= units:
			break
		var take := mini(units - taken, int(e["units"]))
		e["units"] = int(e["units"]) - take
		taken += take
	supplies = supplies.filter(func(e): return int(e["units"]) > 0)
	return taken


## Every worn piece of the company's, worn or in the stash, mends "points" (on the road, in camp: advance_time).
func _mend_all(points: int) -> void:
	for m in company:
		m.mend_armor(points * m.armor_wear.size())  # each worn piece its share
		for e in m.bag:  # step 23h-1: what is in the bag mends too (step 33b-1: armor three points to one)
			e["lost"] = maxi(0, int(e.get("lost", 0)) - points * GameData.mend_scale(str(e["id"])))
	_tidy_stash_wear()
	for id in stash_wear:
		var scale := GameData.mend_scale(id)
		stash_wear[id] = stash_wear[id].map(func(lost): return maxi(0, int(lost) - points * scale)).filter(func(lost): return lost > 0)
	_tidy_stash_wear()


## What a smith asks to mend everything: SMITH_SHARE of each piece's price for all of its points, by the points lost; less
## where a gift does a smith's work (step 32d).
func smith_cost(town: Town = null) -> int:
	var total := 0.0
	var pieces: Array = []  # [id, lost]
	for m in company:
		for slot in m.armor_wear:
			pieces.append([m.gear(slot), int(m.armor_wear[slot])])
		for e in m.bag:  # step 23h-1
			if int(e.get("lost", 0)) > 0:
				pieces.append([str(e["id"]), int(e["lost"])])
	_tidy_stash_wear()
	for id in stash_wear:
		for lost in stash_wear[id]:
			pieces.append([id, int(lost)])
	for p in pieces:
		var item := GameData.item(p[0])
		total += float(item.get("price", 0)) * SMITH_SHARE * float(p[1]) / float(maxi(1, GameData.item_points(p[0])))
	return 0 if pieces.is_empty() else maxi(1, roundi(total * (Gifts.factor(town, "smith") if town != null else 1.0)))


## Whether a settlement has a smith: towns and cities, and where a gift does a smith's work (step 32d).
static func has_smith(town: Town) -> bool:
	return town.kind == "town" or town.kind == "city" or Gifts.has_key(town, "smith")


# ---- step 20e: the surgeon (docs/fatigue_and_injuries.md, *The surgeon*)

## The surgeon's price: SURGEON_DAY_PRICE gold a day saved (divided by the settlement's price factor, like its goods); to heal
## at once, SURGEON_NOW_FACTOR times that for every day left. A treated fighter's mood rises SURGEON_MOOD.
const SURGEON_DAY_PRICE := 15
const SURGEON_NOW_FACTOR := 2.0
const SURGEON_MOOD := 3


## Whether a settlement has a surgeon: cities and castles always, towns and villages when one was drawn (step 42a, Facilities), and where a
## gift does a surgeon's work.
static func has_surgeon(town: Town) -> bool:
	return town.kind == "city" or town.kind == "castle" or town.facilities.has("surgeon") or Gifts.has_key(town, "surgeon")  # step 32d


## Why the surgeon here will not treat the company ("" if it will): a castle's surgeon tends only a company Liked or better
## by its house (the owner, 2026-12-11), at the town price.
func surgeon_refusal(town: Town) -> String:
	if not has_surgeon(town):
		return tr("There is no surgeon here.")
	if town.kind == "castle":
		var house := world.house_by_id(town.house_id) if world != null else null
		var standing := house_reputation(house.id) if house != null else 0
		if Reputation.level(standing) < Reputation.LIKED:
			return tr("The house's surgeon is not for hire: only for a company Liked or better by %s.") % (house.display_name if house != null else tr("the house"))
	return ""


## What the surgeon asks for an injury of "m": to halve its days left ("now" false; once an injury), or to heal it at once.
## 0 if it cannot be done (an injury already halved can only be healed at once).
func surgeon_cost(town: Town, m: Combatant, index: int, now: bool) -> int:
	if index < 0 or index >= m.injuries.size():
		return 0
	var inj: Dictionary = m.injuries[index]
	if not now and bool(inj.get("treated", false)):
		return 0
	var days := float(inj["days_left"])
	var price := (days * SURGEON_DAY_PRICE * SURGEON_NOW_FACTOR) if now else (days / 2.0 * SURGEON_DAY_PRICE)
	return maxi(1, ceili(price * Gifts.factor(town, "surgeon") / price_factor(town)))


## The surgeon treats an injury: halves its days left, or heals it now. Returns false if it cannot (no surgeon, refused,
## nothing to do, not enough gold).
func treat_injury(town: Town, m: Combatant, index: int, now: bool) -> bool:
	if surgeon_refusal(town) != "":
		return false
	var cost := surgeon_cost(town, m, index, now)
	if cost <= 0 or gold < cost:
		return false
	gold -= cost
	var inj: Dictionary = m.injuries[index]
	var name := Combatant.injury_name(str(inj["id"]))
	if now:
		m.heal_injury(index)
		add_log(tr("The surgeon healed %s's %s (%d gold).") % [m.display_name, name.to_lower(), cost])
	else:
		inj["days_left"] = float(inj["days_left"]) / 2.0
		inj["treated"] = true
		add_log(tr("The surgeon tended %s's %s: half the days left (%d gold).") % [m.display_name, name.to_lower(), cost])
	m.change_mood(SURGEON_MOOD)
	return true


## The smith mends everything worn, for smith_cost().
func mend_at_smith(town: Town) -> bool:
	var cost := smith_cost(town)
	if cost <= 0 or gold < cost or not has_smith(town):
		return false
	gold -= cost
	for m in company:
		m.armor_wear.clear()
		for e in m.bag:  # step 23h-1
			e["lost"] = 0
	stash_wear.clear()
	add_log(tr("The smith mended the company's gear (%d gold).") % cost)
	return true


## Step 20a-1: the loot of a won battle comes worn: each piece with armor loses LOOT_WEAR of its points.
func stash_loot(items: Array) -> void:
	for id in items:
		if GameData.is_unique(str(id)):  # step 23c: a named piece comes whole, and is found for good
			mark_unique_found(str(id))
			stash_add(str(id), 0)
			continue
		var points := GameData.item_points(str(id))  # armor, or a weapon's or shield's durability (step 20a-2)
		stash_add(str(id), roundi(points * rng.randf_range(LOOT_WEAR.x, LOOT_WEAR.y)) if points > 0 else 0)


func level_up(merc: Combatant, fields: Array) -> bool:
	if not merc.apply_level_up(fields, rng):
		return false
	add_log(tr("%s grew stronger (level %d).") % [merc.display_name, merc.level])
	return true


func learn_skill(merc: Combatant, skill_id: String) -> bool:
	if not merc.learn_skill(skill_id):
		return false
	add_log(tr("%s learned the skill %s.") % [merc.display_name, GameData.skill_name(skill_id)])
	return true


## "shop": one of the arms shops there (step 42b, Facilities.TRADES), or "" for the market.
func buy_item(town: Town, index: int, shop := "") -> bool:
	if shop != "" and not Facilities.has(town, shop):
		return false
	var laid := town.wares_of(shop)
	if index < 0 or index >= laid.size():
		return false
	var item_id: String = laid[index]
	var price := buy_price(town, item_id, shop)
	if gold < price:
		return false
	gold -= price
	laid.remove_at(index)
	if shop == "" and item_id == town.find:
		town.find = ""
	if Gifts.has_key(town, "blade") and item_id == Gifts.season_blade(town, day()):  # step 32d: one a season
		town.blade_sold = Gifts.season_of(day())
	stash.append(item_id)
	add_log(tr("Bought %s for %d gold.") % [GameData.item_name(item_id), price])
	return true


## Sells an item from the stash (at half price). It goes on sale in the town.
## Nobody buys the basic trousers and boots everyone is born in.
## Step 42b: a shop buys only what is of its trade.
func sell_item(town: Town, stash_index: int, shop := "") -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	if GameData.is_basic(item_id) or (shop != "" and (not Facilities.has(town, shop) or not town.shops.has(shop) or Facilities.trade_of(item_id) != shop)):
		return false
	var price := sell_price(town, item_id, stash_entry_wear(stash_index))
	take_stash_wear(stash_index)
	stash.remove_at(stash_index)
	gold += price
	town.wares_of(shop).append(item_id)
	add_log(tr("Sold %s for %d gold.") % [GameData.item_name(item_id), price])
	return true


## How many mercenaries have levels or skills to spend.
func pending_level_ups() -> int:
	var n := 0
	for m in company:
		if m.level_ups > 0 or m.skill_points > 0 or m.pet_pending():
			n += 1
	return n


# ---- step 30: supplies (docs/supplies.md)

## The company sets out with Supplies.START (a new campaign, or an older save's company).
func start_supplies() -> void:
	food_log = []
	food_warning = 0
	medicine_owed = 0.0
	kit = []
	goods = {}
	beasts = []
	pets = []  # step 43a
	cage = {}  # step 43d
	young = []
	danced = {}
	gate_days = {}  # step 43e
	stare_days = {}
	supplies = []
	for id in Supplies.START:
		supplies.append(Supplies.entry(id, day()))


## The units of a type the company carries (food, tools, medicine).
func supply_total(type: String) -> int:
	return Supplies.total(supplies, type)


## Who eats each day: the company and the people of an escort walking with it.
func mouths() -> int:
	var n := company.size()
	for c in contracts:
		n += escort_people(c).size()
	return n


## How many days the food lasts at one unit a day for each mouth.
func food_days() -> int:
	return supply_total("food") / maxi(1, mouths() + beast_mouths())


## Step 30f-1: adds "units" of a kind to the supplies (as whole entries and a part one), good from "on_day".
func gain_supply(id: String, units: int, on_day := -1) -> void:
	if units > 0 and Supplies.is_kind(id):
		var on := day() if on_day < 0 else on_day
		supplies.append_array(Supplies.entries_of(id, units, on).map(func(e): return _wrapped(e, on)))


## Step 32d: a supply new in the packs, its food keeping longer in the stone-wool wraps.
func _wrapped(e: Dictionary, on_day: int) -> Dictionary:
	if has_kit("stone_wool_wraps") and int(e["spoils"]) >= 0 and Supplies.type_of(str(e["kind"])) == "food":
		e["spoils"] = on_day + ceili((int(e["spoils"]) - on_day) * Gifts.WRAPS_KEEP)
	return e


## Step 32f: trade goods and valuables, come by and gone.
func gain_goods(haul: Dictionary) -> void:
	for id in haul:
		if Goods.is_known(str(id)) and int(haul[id]) > 0:
			goods[str(id)] = int(goods.get(str(id), 0)) + int(haul[id])


func lose_goods(id: String, n := 1) -> int:
	var lost := mini(n, int(goods.get(id, 0)))
	if lost > 0:
		goods[id] = int(goods[id]) - lost
		if goods[id] <= 0:
			goods.erase(id)
	return lost


## Step 42d: "shop": the merchants' hall, with a stock of its own.
func buy_good(town: Town, id: String, shop := "") -> bool:
	if shop != "" and (shop != "merchants_hall" or not Facilities.has(town, shop)):
		return false
	var laid: Dictionary = town.goods if shop == "" else town.hall
	var price := Goods.buy_price(town, id, day(), price_factor(town)) if Goods.is_known(id) else 0
	if int(laid.get(id, 0)) <= 0 or town.is_sacked(day()) or gold < price:
		return false
	gold -= price
	laid[id] = int(laid[id]) - 1
	if laid[id] <= 0:
		laid.erase(id)
	gain_goods({id: 1})
	add_log(tr("Bought %s for %d gold.") % [Goods.good_name(id).to_lower(), price])
	return true


## Sells a load or a valuable. Some things tell where they come from: a banner brought back to noble hands, a robbed grave.
## Steps 42c, 42d: "shop": one that buys goods or valuables on its own terms (Goods.shop_buys).
func sell_good(town: Town, id: String, shop := "") -> bool:
	if town.is_sacked(day()) or int(goods.get(id, 0)) <= 0 or (shop != "" and not Facilities.has(town, shop)) or not Goods.shop_buys(shop, id):
		return false
	var price := Goods.sell_price(town, id, day(), price_factor(town), shop)
	lose_goods(id)
	gold += price
	Goods.note_sale(town, id, day())
	add_log(tr("Sold %s for %d gold.") % [Goods.good_name(id).to_lower(), price])
	var g := Goods.info(id)
	if g.has("house") and town.house_id >= 0:
		change_reputation(town, 0, int(g["house"]), "banner_returned")
	if g.has("offends") and town.kind != "castle" and (g["offends"] as Array).has(town.favored_race):
		change_reputation(town, Goods.OFFENCE, 0, "grave_goods")
	return true


## Step 32d: the company's kit.
func has_kit(id: String) -> bool:
	return kit.has(id)


## The piece of kit on sale in a settlement that the company does not have yet (Gifts), or "".
func kit_for_sale(town: Town) -> String:
	for g in Gifts.at(town):
		if g.has("kit") and not kit.has(g["kit"]):
			return str(g["kit"])
	return ""


func kit_price(town: Town, id: String) -> int:
	return maxi(1, roundi(int(Gifts.KIT[id]["price"]) / price_factor(town)))


func buy_kit(town: Town, id: String) -> bool:
	var kennels := id == Taming.POLE and Facilities.has(town, "kennel") and not town.is_sacked(day()) and not kit.has(id)  # step 43d
	if (kit_for_sale(town) != id and not kennels) or id == "" or gold < kit_price(town, id):
		return false
	var cost := kit_price(town, id)
	gold -= cost
	kit.append(id)
	add_log(tr("Bought %s for %d gold.") % [Gifts.kit_name(id).to_lower(), cost])
	return true


## Step 30f-2: the units carried of a kind, or of a type (food, tools, medicine).
func supply_units(kind_or_type: String) -> int:
	if Supplies.TYPES.has(kind_or_type):
		return supply_total(kind_or_type)
	var n := 0
	for e in supplies:
		if str(e["kind"]) == kind_or_type:
			n += int(e["units"])
	return n


## Step 30f-2: loses "units" of a kind or a type (spoiled, eaten by rats, given away), the fullest entries first.
## Returns the units lost.
func lose_supply(kind_or_type: String, units: int) -> int:
	var lost := 0
	var entries := supplies.filter(func(e): return str(e["kind"]) == kind_or_type or Supplies.type_of(str(e["kind"])) == kind_or_type)
	entries.sort_custom(func(a, b): return int(a["units"]) > int(b["units"]))
	for e in entries:
		if lost >= units:
			break
		var take := mini(units - lost, int(e["units"]))
		e["units"] = int(e["units"]) - take
		lost += take
	supplies = supplies.filter(func(e): return int(e["units"]) > 0)
	return lost


## Step 30f-1: a won battle's supplies (Supplies.LOOT, by faction and foes), into the supplies; returns them.
func take_battle_supplies(faction: String, foes: int) -> Dictionary:
	var haul := Supplies.loot(faction, foes, rng)
	for id in haul:
		gain_supply(id, int(haul[id]))
	if not haul.is_empty():
		add_log(tr("Supplies taken: %s.") % Supplies.haul_text(haul))
	return haul


## Step 30f-1: who of the company hunts at camp (Supplies.HUNTERS: a Hunter, a Trapper), at most Supplies.HUNT_MOST.
func hunters() -> Array:
	return company.filter(func(m): return Supplies.HUNTERS.has(m.background_id) and m.hungry_days < Supplies.TIRED_FROM).slice(0, Supplies.HUNT_MOST)


## Step 30f-1: what a night in camp at the company's place brings: {"game": units, "forage": units} (0 where the land
## gives none: hunting in a forest, the hills or a swamp (step 41d: duck and heron) out of the desert, foraging on grass or in a forest of a temperate land).
## Step 31b: by the season of "on_day" (today by default): Seasons.hunt_units a hunter, Seasons.forage's least and most
## ("forage_least"); nothing in winter, nor where winter's snow still lies.
func land_yield(on_day := -1) -> Dictionary:
	var out := {"game": 0, "forage": 0, "forage_least": 0}
	if world == null:
		return out
	var d := day() if on_day < 0 else on_day
	var cell := world.world_to_cell(world.player_pos)
	if world.snowed(cell):
		return out
	var terrain := world.terrain_at(cell)
	var climate := world.climate_at(cell)
	if (terrain == WorldState.Terrain.FOREST or terrain == WorldState.Terrain.HILLS or terrain == WorldState.Terrain.SWAMP) and climate != WorldState.Climate.DESERT:
		out["game"] = hunters().size() * Seasons.hunt_units(d)
	if (terrain == WorldState.Terrain.GRASS or terrain == WorldState.Terrain.FOREST) and climate == WorldState.Climate.TEMPERATE:
		var f: Array = Seasons.forage(d)
		out["forage"] = int(f[1])
		out["forage_least"] = int(f[0])
	return out


## Step 30f-1: a night in camp: the hunters bring fresh meat, and the company forages (see land_yield).
func _live_off_the_land(on_day: int) -> void:
	var y := land_yield(on_day)
	var haul := {}
	if int(y["game"]) > 0:
		haul["game"] = int(y["game"])
	if int(y["forage"]) > 0:
		haul["forage"] = rng.randi_range(int(y["forage_least"]), int(y["forage"]))
	for id in haul:
		gain_supply(id, int(haul[id]), on_day)
	if not haul.is_empty():
		add_log(tr("From the land around the camp: %s.") % Supplies.haul_text(haul))
	var diggers := company.filter(func(m): return m.animals().any(func(p): return p.kit_id == "tame_ant")).slice(0, Pets.DIGGERS)  # step 43e
	if not diggers.is_empty():
		var dug := 0
		for _m in diggers:
			dug += rng.randi_range(Pets.DUG.x, Pets.DUG.y)
		gold += dug
		add_log(tr("In the morning there is a little heap of earth by %s's blanket, and %d gold in dust on top of it.") % [diggers[0].display_name, dug])


## Step 30e: the units of food the beasts eat a night (the mule 1, the cart's horse 2).
func beast_mouths() -> int:
	var n := 0
	for p in all_pets():
		n += Pets.eats(p)  # step 43a
	for id in beasts:
		n += int(Supplies.BEASTS[id]["eats"])
	return n + Taming.mouths()  # step 43d


## Step 30e: the weight the company can carry: Supplies.CARRY_PER_MEMBER a member, and what the beasts carry.
func carry_limit() -> int:
	var n := company.size() * Supplies.CARRY_PER_MEMBER
	for id in beasts:
		n += roundi(int(Supplies.BEASTS[id]["carry"]) * (Gifts.HARNESS_CARRY if has_kit("centaur_harness") else 1.0))  # step 32d
	return n


## Step 30e: what the supplies weigh (gear does not count: everyone carries their own).
func carried_weight() -> float:
	return 0.0 if debug_weightless else Supplies.total_weight(supplies) + Goods.weight(goods)  # step 32f


func overloaded() -> bool:
	return carried_weight() > carry_limit()


## Step 30e: the march's pace for the load (1, down to Supplies.OVERLOAD_PACE when far over the limit).
func load_pace() -> float:
	return Supplies.load_pace(carried_weight(), carry_limit())


## Step 30e: what a beast costs in a settlement: its worth, by its ware's level there (step 32a) and the standing; 0 if it is
## not sold there.
## Step 42d: a stables sells every kind, whatever the settlement has of its ware.
func beast_price(town: Town, id: String) -> int:
	var stables := Facilities.has(town, "stables") and not town.is_sacked(day())
	if not Supplies.BEASTS.has(id) or not (stables or (Supplies.BEASTS[id]["sold_in"] as Array).has(town.kind)):
		return 0
	if not stables and Trade.level(town, Supplies.ware_of(id)) == Trade.Level.NONE:
		return 0
	return maxi(1, roundi(int(Supplies.BEASTS[id]["price"]) * Trade.price_factor(town, Supplies.ware_of(id)) * Gifts.supply_factor(town, id)
		/ price_factor(town)))


## What a settlement pays for one of the company's beasts: half its worth there.
func beast_sell_price(town: Town, id: String) -> int:
	return maxi(1, roundi(int(Supplies.BEASTS.get(id, {"price": 0})["price"]) * Trade.price_factor(town, Supplies.ware_of(id))
		/ price_factor(town) * Supplies.SELL_SHARE))


func buy_beast(town: Town, id: String) -> bool:
	var cost := beast_price(town, id)
	if cost <= 0 or beasts.has(id) or gold < cost:
		return false
	gold -= cost
	beasts.append(id)
	add_log(tr("Bought %s for %d gold.") % [Supplies.beast_name(id).to_lower(), cost])
	return true


func sell_beast(town: Town, id: String) -> bool:
	if not beasts.has(id):
		return false
	var price := beast_sell_price(town, id)
	beasts.erase(id)
	gold += price
	add_log(tr("Sold %s for %d gold.") % [Supplies.beast_name(id).to_lower(), price])
	return true


## Step 30e: after a retreat, each beast may be left behind (Supplies.BEASTS' "lost"). Returns the ids lost.
func lose_beasts_in_retreat() -> Array:
	var lost: Array = []
	for id in beasts.duplicate():
		if rng.randf() < float(Supplies.BEASTS[id]["lost"]):
			beasts.erase(id)
			lost.append(id)
			add_log("[color=#ff8a70]%s[/color]" % tr("In the retreat the company left %s behind.") % Supplies.beast_name(id).to_lower())
	return lost


## Step 30b: midnight, going into "on_day". Every mouth eats a unit of food: one kind after another, the soonest to spoil
## first and the kinds eaten least lately before the others, so a stash of several kinds gives variety by itself. The
## company eats first, in its order, then an escort's people. Those of the company who ate are fed (their hunger over)
## and their mood moves by the variety of the last nights; those who did not go hungry (Supplies, *Hunger*). Then what
## has spoiled is thrown out, and the journal warns when the food runs low or out.
func _eat(on_day: int) -> void:
	if company.is_empty():
		return
	var need := mouths()
	var eaten := {}
	var fed := 0
	var recent := {}
	for night in food_log:
		for k in night:
			recent[k] = int(recent.get(k, 0)) + 1
	while fed < need:
		var kinds: Array = []
		for e in supplies:
			if Supplies.type_of(str(e["kind"])) == "food" and int(e["units"]) > 0 and not kinds.has(str(e["kind"])):
				kinds.append(str(e["kind"]))
		if kinds.is_empty():
			break
		kinds.sort_custom(func(a, b):
			var sa := _soonest_spoil(a)
			var sb := _soonest_spoil(b)
			return sa < sb if sa != sb else int(recent.get(a, 0)) < int(recent.get(b, 0)))
		for k in kinds:
			if fed >= need:
				break
			_take_unit(k)
			eaten[k] = true
			fed += 1
	# Step 30e: the beasts eat what is left, whatever it is (they graze when there is none).
	var fodder := beast_mouths()
	var animals := all_pets()  # step 43a: the company's own animals before the mule
	while fodder > 0:
		var any := supplies.filter(func(e): return Supplies.type_of(str(e["kind"])) == "food" and int(e["units"]) > 0)
		if any.is_empty():
			break
		any.sort_custom(func(a, b): return _soonest_spoil(str(a["kind"])) < _soonest_spoil(str(b["kind"])))
		_take_unit(str(any[0]["kind"]))
		fodder -= 1
	var portions := beast_mouths() - fodder
	for p in animals:
		portions -= Pets.eats(p)
		p.hungry_days = 0 if portions >= 0 else p.hungry_days + 1  # (hungry, it does not heal)
	Taming.feed(portions)  # step 43d: then the cage and the young
	supplies = supplies.filter(func(e): return int(e["units"]) > 0)
	food_log.append(eaten.keys())
	while food_log.size() > Supplies.VARIETY_DAYS:
		food_log.pop_front()
	var kinds_lately := {}
	for night in food_log:
		for k in night:
			kinds_lately[k] = true
	var treat := 0  # step 32d: a supper worth remembering
	for k in eaten:
		treat = maxi(treat, int(Supplies.kind(k).get("mood", 0)))
	var hungry: Array = []
	for i in company.size():
		var m: Combatant = company[i]
		if i < fed:
			m.hungry_days = 0
			_mood(m, Supplies.variety_mood(kinds_lately.size()) + treat)
		else:
			m.hungry_days += 1
			hungry.append(m)
	if not hungry.is_empty():
		add_log("[color=#ff8a70]%s[/color]" % tr("No food for %s tonight.") % ", ".join(hungry.map(func(m): return m.display_name)))
	for m in hungry:
		_go_hungry(m)
	# What has spoiled is thrown out (it was good through its day).
	for e in supplies.duplicate():
		if int(e["spoils"]) >= 0 and int(e["spoils"]) < on_day:
			supplies.erase(e)
			add_log(tr("%s spoiled and was thrown out (%d units of food).") % [Supplies.kind_name(str(e["kind"])), int(e["units"])])
	_food_warnings()


## How many kinds of food the company ate over the last nights (Supplies.VARIETY_DAYS).
func food_kinds_lately() -> int:
	var kinds := {}
	for night in food_log:
		for k in night:
			kinds[k] = true
	return kinds.size()


## The day the soonest-spoiling food of a kind spoils (a big number for food that keeps).
func _soonest_spoil(kind_id: String) -> int:
	var best := 1 << 30
	for e in supplies:
		if str(e["kind"]) == kind_id and int(e["units"]) > 0 and int(e["spoils"]) >= 0:
			best = mini(best, int(e["spoils"]))
	return best


## Takes a unit of a kind from its soonest-spoiling entry.
func _take_unit(kind_id: String) -> void:
	var pick: Dictionary = {}
	for e in supplies:
		if str(e["kind"]) != kind_id or int(e["units"]) <= 0:
			continue
		var spoils := int(e["spoils"]) if int(e["spoils"]) >= 0 else 1 << 30
		if pick.is_empty() or spoils < (int(pick["spoils"]) if int(pick["spoils"]) >= 0 else 1 << 30):
			pick = e
	if not pick.is_empty():
		pick["units"] = int(pick["units"]) - 1


## A night without food for one of the company (hungry_days already counted): the mood falls; from Supplies.WASTING_FROM
## nights on they waste away; from DEADLY_FROM on, at 1 health they may die, and if Ready to quit they desert.
func _go_hungry(m: Combatant) -> void:
	_mood(m, Supplies.HUNGRY_MOOD, "hunger")
	if m.hungry_days >= Supplies.WASTING_FROM:
		m.hp = maxi(1, m.hp - ceili(m.max_hp * Supplies.WASTING_SHARE))
	if m.hungry_days < Supplies.DEADLY_FROM:
		return
	if m.hp <= 1 and rng.randf() < Supplies.DEATH_CHANCE:
		_starve(m)
	elif Mood.level(m.mood) == Mood.READY_TO_QUIT:
		add_log("[color=#ff8a70]%s[/color]" % tr("%s slipped away in the night, too hungry to stay.") % m.display_name)
		lose_member(m)


## One of the company dies of hunger: what they wore goes to the stash, and the others grieve as for one fallen.
func _starve(m: Combatant) -> void:
	company.erase(m)
	for slot in m.equipment:
		var id := str(m.equipment[slot])
		if id != "":
			stash_add(id, int(m.armor_wear.get(slot, 0)))
	for e in m.bag:
		stash_add(str(e["id"]), int(e.get("lost", 0)))
	m.bag.clear()
	add_log("[color=#ff8a70]%s[/color]" % tr("%s starved to death in the night.") % m.display_name)
	for other in company:
		_mood(other, Mood.COMRADE_FELL, "comrade")
	if company.is_empty():
		game_over = true


## The journal warns once when the food runs low (under Supplies.LOW_DAYS days) and once when it is gone.
func _food_warnings() -> void:
	if food_days() >= Supplies.LOW_DAYS:
		food_warning = 0
		return
	if supply_total("food") <= 0:
		if food_warning < 2:
			add_log("[color=#ff8a70]%s[/color]" % tr("The food is gone. Tomorrow night the company goes hungry."))
			food_warning = 2
	elif food_warning < 1:
		add_log("[color=#e0b060]%s[/color]" % tr("Food for less than two days left."))
		food_warning = 1


## What a kind costs in a settlement's market (Supplies.price: by how much of its ware the settlement has, step 32a).
func supply_price(town: Town, id: String) -> int:
	return Supplies.price(town, id, day(), price_factor(town))


## What the market pays for a supply entry of the company's.
func supply_sell_price(town: Town, index: int) -> int:
	if index < 0 or index >= supplies.size():
		return 0
	return Supplies.sell_price(town, supplies[index], day(), price_factor(town))


## Buys a whole one of a kind in a settlement's market (as many as wanted: the market does not run out yet).
func buy_supply(town: Town, id: String) -> bool:
	if not Supplies.sold_at(town, day()).has(id):
		return false
	var cost := supply_price(town, id)
	if gold < cost:
		return false
	gold -= cost
	supplies.append(_wrapped(Gifts.kept(town, Supplies.entry(id, day()), day()), day()))  # step 32d: some things from here keep longer
	add_log(tr("Bought %s for %d gold.") % [Supplies.kind_name(id), cost])
	return true


## Sells a supply entry in a settlement's market.
func sell_supply(town: Town, index: int) -> bool:
	if index < 0 or index >= supplies.size():
		return false
	var price := supply_sell_price(town, index)
	var id := str(supplies[index]["kind"])
	supplies.remove_at(index)
	gold += price
	add_log(tr("Sold %s for %d gold.") % [Supplies.kind_name(id), price])
	return true


func rest_cost() -> int:
	return REST_COST_PER_WOUNDED * wounded_count()


## A night at the inn: heals everyone and moves on to 7:00 the next day.
func rest() -> void:
	var cost := rest_cost()
	if cost <= 0 or gold < cost:
		return
	gold -= cost
	for m in company:
		m.hp = m.max_hp
		m.heal_buffer = 0.0
	for p in all_pets():
		p.hp = p.max_hp  # step 43a: there is straw in the yard
	for c in contracts:
		for m in escort_people(c):
			m.hp = m.max_hp
			m.heal_buffer = 0.0
	add_log(tr("The company rested at the inn (%d gold). Everyone is healed.") % cost)
	_mood_all(Mood.INN, "inn")
	var morning := floorf(time_days) + 1.0 + 7.0 / 24.0
	# A night in bed counts as camping for injuries (they heal twice as fast).
	advance_time(morning - time_days, true, true)


## A contract (see accept_contract) holds its offer's fields and:
##   "town" and "town_id": the settlement that gave it (its name and its index in world.towns);
##   "accepted_day": the day it was taken; "due_day": the last day to do it;
##   "army_size": how many fighters the target had then (to count those the company cut down);
##   "done": the deed is done (the warband beaten, the lair destroyed, the treasure taken back, the
##     captives freed) and the pay waits in the giver's settlement; "done_day": when.
## An offer (see _make_offer) has "id", "type" (ContractTypes), "party_id" (a warband) or "lair_id" (a
## lair; the other is -1), "party_name" (the target's name), "reward", "tier", "leagues", "direction",
## "days", "faction", "est_tier", "est_size", "posted_day" and "expires_day"; by type: "chief" and
## "chief_class" (bounty), "treasure" and "sale" (stolen goods), "captives" (rescue), "lair_kind" (lairs).

## Why the company cannot take an offer, or "" if it can.
func accept_refusal(offer: Dictionary) -> String:
	if contracts.size() >= MAX_CONTRACTS:
		return tr("The company already holds %d contracts, as many as it can take on.") % MAX_CONTRACTS
	var name := str(offer.get("party_name", ""))
	if ContractTypes.is_escort(offer):
		var escort := escort_contract()
		if not escort.is_empty():
			return tr("The company is already on the road with %s: one at a time.") % str(escort.get("client_name", ""))
		if not _target_exists(offer):
			return tr("%s is no more.") % name
		return ""
	if ContractTypes.is_bring(offer):  # step 32c
		if not open_contract_for(offer).is_empty():
			return tr("The company is already bringing %s here.") % name
		return "" if _target_exists(offer) else tr("They have enough of it again.")
	if not open_contract_for(offer).is_empty():
		return tr("The company is already under contract against %s.") % name
	if not _target_exists(offer):
		if ContractTypes.targets_lair(offer):
			return tr("The %s is no more.") % name.to_lower()
		return tr("%s has not been seen for a while.") % name
	return ""


## Takes the offer at "index" on a settlement's board; false if it cannot (see accept_refusal). Step 28b: "signature",
## the captain's strokes on the contract (SignaturePad.to_save), kept on it for the journal.
func accept_contract(town: Town, index := 0, signature: Array = []) -> bool:
	if index < 0 or index >= town.contract_offers.size():
		return false
	if accept_refusal(town.contract_offers[index]) != "":
		return false
	# Step 28c: the terms the table left (the pay, more days, a third paid now).
	var offer: Dictionary = Deal.applied(town.contract_offers[index])
	var c: Dictionary = offer.duplicate()
	c.erase("posted_day")
	c.erase("expires_day")
	if not c.has("id"):
		c["id"] = _new_contract_id()
	c["type"] = ContractTypes.type_of(offer)
	c["town"] = town.display_name
	c["town_id"] = town.id
	c["done"] = false
	c["accepted_day"] = day()
	c["due_day"] = day() + int(offer.get("days", contract_days(int(offer.get("leagues", 3)))))
	if not signature.is_empty():
		c["signature"] = SignaturePad.strokes_to_save(SignaturePad.from_save(signature))  # whole numbers, inside the pad
	var lair := world.lair_by_id(int(c.get("lair_id", -1)))
	if ContractTypes.is_escort(c):
		_start_escort(c, town)
	elif ContractTypes.is_defense(c):
		_start_raid(c, town)
	elif ContractTypes.is_bring(c):
		c["army_size"] = 0
	elif lair != null:
		c["army_size"] = lair.headcount()
		c["faction"] = lair.faction()
	else:
		var target := world.party_by_id(int(offer["party_id"]))
		c["army_size"] = target.headcount()
		c["faction"] = target.faction
	_keep_estimate(c)
	contracts.append(c)
	town.contract_offers.remove_at(index)
	add_log("[color=#e0b060]%s[/color]" % tr("Contract accepted (%s): %s, %d gold.") % [
		ContractTypes.type_name(c["type"]).to_lower(), contract_deed(c), c["reward"]])
	if int(c.get("advance", 0)) > 0:
		gold += int(c["advance"])
		add_log("[color=#e0b060]%s[/color]" % tr("A third of the pay at signing: %d gold.") % int(c["advance"]))
	if c.get("supplies") is Dictionary and not c["supplies"].is_empty():  # step 30f-3: granted at the table
		for id in c["supplies"]:
			gain_supply(str(id), int(c["supplies"][id]))
		add_log("[color=#e0b060]%s[/color]" % tr("Supplies at signing: %s.") % Supplies.haul_text(c["supplies"]))
	return true


## Step 28c: what a contract still pays when it is done (the pay, less what was paid at signing).
static func pay_due(c: Dictionary) -> int:
	return maxi(0, int(c.get("reward", 0)) - int(c.get("advance", 0)))


## Step 28c: what the table needs to know about an offer: its kind, whether the target is strong (its rumoured strength
## 2 or more, or a lair or a bounty), and the company's Glory tier.
func deal_context(offer: Dictionary, town: Town = null) -> Dictionary:
	var type := ContractTypes.type_of(offer)
	var strong := int(offer.get("est_tier", offer.get("tier", 1))) >= 2 or type == "lair" or type == "bounty"
	return {"type": type, "danger": strong, "glory_tier": Glory.tier(glory), "sacked": town != null and town.is_sacked(day())}


## Step 28c: one round at the table about the offer at "index": the line is read (the keyword labeller, Deal.label) and
## the giver's rules answer it (Deal.play). Returns the round's result ({} if there is no such offer or the talk is over).
func negotiate(town: Town, index: int, line: String) -> Dictionary:
	if index < 0 or index >= town.contract_offers.size():
		return {}
	var offer: Dictionary = town.contract_offers[index]
	var g := Givers.of(town)
	var d := Deal.of(offer, g, town_reputation(town))
	if d.get("over", false):
		return {}
	return Deal.play(d, Deal.label(line, int(d["base"])), g, deal_context(offer, town), line)


## Step 28d: a round with the negotiator's AI, when it is on: the model reads the line (else the keyword labeller), the
## giver's rules decide as always, and the model says the reply ("reply_text"; else the written lines, Deal.reply_text).
## "ai_read" and "ai_voice" say which parts the model did. Await it.
func negotiate_with_ai(town: Town, index: int, line: String) -> Dictionary:
	if index < 0 or index >= town.contract_offers.size():
		return {}
	var offer: Dictionary = town.contract_offers[index]
	var g := Givers.of(town)
	var d := Deal.of(offer, g, town_reputation(town))
	if d.get("over", false):
		return {}
	var labels: Dictionary = {}
	if ai != null and ai.in_use():
		if ai.state != "ready":
			ai.warm_up()
			while ai.state == "loading":
				await get_tree().process_frame
		labels = await ai.read_line(line, int(d["base"]))
	var read_by_ai := not labels.is_empty()
	if labels.is_empty():
		labels = Deal.label(line, int(d["base"]))
	# The offer may be gone if the board changed while waiting (it cannot on the map, but be safe).
	if index >= town.contract_offers.size() or town.contract_offers[index] != offer:
		return {}
	var result := Deal.play(d, labels, g, deal_context(offer, town), line)
	result["ai_read"] = read_by_ai
	var said := ""
	if ai != null and ai.in_use() and ai.state == "ready":
		said = await ai.voice_reply("%d:%d" % [town.id, int(offer.get("id", index))], g, town, offer, d, line, result)
	result["ai_voice"] = said != ""
	if said != "":
		result["reply_text"] = said  # the voice was told the terms; the table states them itself
	return result


## The pay for every fulfilled contract the settlement gave; returns the gold received.
func claim_contracts(town: Town) -> int:
	var total := 0
	for c in contracts_to_claim(town):
		total += claim_contract(town, int(c.get("id", -1)))
	return total


## Step 28a: the pay for one fulfilled contract the settlement gave (its closing talk); returns the gold received (0
## if it is not one to claim here).
func claim_contract(town: Town, contract_id: int) -> int:
	var c := contract_by_id(contract_id)
	if c.is_empty() or not contracts_to_claim(town).has(c):
		return 0
	var pay := pay_due(c)  # step 28c: less any third paid at signing
	match ContractTypes.type_of(c):
		"stolen":
			add_log("[color=#e0b060]%s[/color]" % tr("%s is back where it belongs. Contract reward received: %d gold.") % [
				_capitalized(contract_deed(c)), pay])
		"rescue":
			add_log("[color=#e0b060]%s[/color]" % tr("The captives are home with their kin. Contract reward received: %d gold.") % pay)
		_:
			add_log("[color=#e0b060]%s[/color]" % tr("Contract reward received: %d gold.") % pay)
	if c.get("in_kind") is Dictionary and not c["in_kind"].is_empty():  # step 30f-3: a village pays part in kind
		for id in c["in_kind"]:
			gain_supply(str(id), int(c["in_kind"][id]))
		add_log("[color=#e0b060]%s[/color]" % tr("Paid in kind: %s.") % Supplies.haul_text(c["in_kind"]))
	contracts.erase(c)
	_reputation_for_contract(c, town)
	add_glory(Glory.CONTRACT + Glory.CONTRACT_PER_TIER * int(c.get("tier", 1)) + (Glory.BOUNTY if ContractTypes.type_of(c) == "bounty" else 0))
	_mood_all(Mood.CONTRACT_PAID, "contract")  # the pay is shared out
	gold += pay
	return pay


## Fulfilled contracts whose pay waits in a settlement.
func contracts_to_claim(town: Town) -> Array:
	return contracts.filter(func(c): return c.get("done", false) and contract_town(c) == town)


## Stolen treasures the company carries that a buyer in this settlement would take: any settlement
## but the one they were taken from.
func treasures_to_sell(town: Town) -> Array:
	return contracts.filter(func(c): return c.get("done", false) and ContractTypes.type_of(c) == "stolen" \
		and contract_town(c) != town)


## Sells a stolen treasure the company carries (a contract, see treasures_to_sell) instead of bringing
## it back: more gold than the pay, but the settlement that was owed it never forgets (a reputation
## event, see reputation_events). Returns the gold received (0 if it cannot be sold here).
func sell_treasure(town: Town, contract_id: int) -> int:
	var c := contract_by_id(contract_id)
	if c.is_empty() or not treasures_to_sell(town).has(c):
		return 0
	var price := int(c.get("sale", int(c.get("reward", 0)) * ContractTypes.SALE_FACTOR))
	gold += price
	contracts.erase(c)
	add_log("[color=#ff8a70]%s[/color]" % tr("The company sold %s in %s for %d gold. %s will not forget it.") % [
		contract_deed(c), town.display_name, price, str(c.get("town", ""))])
	change_reputation(contract_town(c), Reputation.SOLD_TREASURE, Reputation.SOLD_TREASURE_HOUSE, "sold_treasure", int(c.get("town_id", -1)))
	return price


# ------------------------------------------------------------------ escorts (step 6b)

## The open escort (a caravan, or a bodyguard's client, walking with the company), or {}. The company
## takes one at a time.
func escort_contract() -> Dictionary:
	for c in contracts:
		if ContractTypes.is_escort(c):
			return c
	return {}


## How much farther than usual thieves notice the company (EnemyParty.update): more while it carries a
## valuable cargo (ContractTypes.CARGO_DETECT).
func detect_factor() -> float:
	for c in contracts:
		if ContractTypes.type_of(c) == "cargo":
			return ContractTypes.CARGO_DETECT
	return 1.0


## An escort's destination, or null.
func escort_dest(c: Dictionary) -> Town:
	var id := int(c.get("dest_id", -1))
	if world == null or id < 0 or id >= world.towns.size():
		return null
	return world.towns[id]


## An escort's client while they walk with the company (a Combatant), or null.
static func escort_client(c: Dictionary) -> Combatant:
	var client = c.get("client")
	return client if client is Combatant else null


## Who an escort brings into a battle: the client first, then their guards still alive.
static func escort_people(c: Dictionary) -> Array:
	var out: Array = []
	var client := escort_client(c)
	if client != null and client.hp > 0:
		out.append(client)
	for g in c.get("guards", []):
		if g is Combatant and g.hp > 0:
			out.append(g)
	return out


## Taking an escort: the client (made with the offer) and their guards join the company's march, and
## word gets out: a warband of the road's watchers (the offer's "faction") waits halfway to the
## destination ("ambush_id"; its size is the contract's "army_size").
func _start_escort(c: Dictionary, giver: Town) -> void:
	var type := ContractTypes.type_of(c)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([int(c.get("id", 0)), "escort"])
	var client: Combatant = null
	if c.get("client") is Dictionary:
		client = Combatant.from_dict(c["client"])
	if client == null:
		var fallback := {"caravan": "merchant", "escort": "noble", "cargo": "cargo_wagon"}
		client = Combatant.create(str(fallback.get(type, "noble")), dice, false, giver.roll_race(dice))
	c["client"] = client
	if not c.has("client_name"):
		c["client_name"] = client.display_name
	var info: Array = ContractTypes.ESCORT_GUARDS[type]
	var guards: Array = []
	for i in (int(c.get("guard_count", info[1].x)) if str(info[0]) != "" else 0):
		guards.append(Combatant.create(str(info[0]), dice, false, giver.roll_race(dice)))
	c["guards"] = guards
	c["guard_count"] = guards.size()
	c["army_size"] = 0
	var dest := escort_dest(c)
	if dest == null:
		return
	if type == "caravan":  # step 32b: the caravan is one of the settlement's own carts, when one is at home
		var cart := Trade.hire(world, giver, dest, int(c.get("id", 0)))
		if cart != null:
			c["cart"] = cart.id
			add_log(tr("The caravan carries %s for the market of %s.") % [Trade.load_text(cart.load), dest.display_name])
	var from := world.cell_center(giver.cell)
	var path := world.find_path(from, dest.cell)
	var mid: Vector2 = path[path.size() / 2] if not path.is_empty() else from.lerp(world.cell_center(dest.cell), 0.5)
	var party := world.spawn_party_near(rng, int(c.get("tier", 1)), str(c.get("faction", "bandits")), world.world_to_cell(mid))
	if party != null:
		c["ambush_id"] = party.id
		c["army_size"] = party.headcount()


## Arriving at an escort's destination: the client is safe and pays at once; the settlement that
## gave the contract and its house think better of the company, as for any contract paid, and Glory.
func _arrive_with_escort(town: Town) -> void:
	for i in range(contracts.size() - 1, -1, -1):
		var c: Dictionary = contracts[i]
		if not ContractTypes.is_escort(c) or int(c.get("dest_id", -1)) != town.id or escort_client(c) == null:
			continue
		var reward := pay_due(c)  # step 28c: less any third paid at signing
		gold += reward
		contracts.remove_at(i)
		var name := str(c.get("client_name", ""))
		if ContractTypes.type_of(c) == "caravan":
			add_log("[color=#e0b060]%s[/color]" % tr("The caravan of %s reaches %s safely. Contract reward received: %d gold.") % [
				name, town.display_name, reward])
			Trade.deliver(world, int(c.get("id", 0)), day())  # step 32b: what it carried is in the market
		elif ContractTypes.type_of(c) == "cargo":
			add_log("[color=#e0b060]%s[/color]" % tr("%s reaches %s safely. Contract reward received: %d gold.") % [
				_capitalized(name), town.display_name, reward])
		else:
			add_log("[color=#e0b060]%s[/color]" % tr("%s reaches %s safely. Contract reward received: %d gold.") % [
				name, town.display_name, reward])
		_reputation_for_contract(c, contract_town(c))
		add_glory(Glory.CONTRACT + Glory.CONTRACT_PER_TIER * int(c.get("tier", 1)))


## After a battle: the guards who fell are gone, and a fallen client loses the contract at once (as a
## failed one, for the standing). A cargo is lost when its wagon is broken open, or left behind
## ("abandoned": the company did not win a battle the wagon was in).
func _escorts_after_battle(abandoned := false) -> void:
	for i in range(contracts.size() - 1, -1, -1):
		var c: Dictionary = contracts[i]
		if not ContractTypes.is_escort(c):
			continue
		c["guards"] = c.get("guards", []).filter(func(g): return g is Combatant and g.hp > 0)
		var client := escort_client(c)
		var cargo := ContractTypes.type_of(c) == "cargo"
		var left_behind := cargo and abandoned and client != null and client.hp > 0
		if client != null and client.hp > 0 and not left_behind:
			continue
		contracts.remove_at(i)
		var name := str(c.get("client_name", ""))
		if left_behind:
			add_log("[color=#ff8a70]%s[/color]" % tr("The company left %s behind as it withdrew: the contract from %s is lost.") % [name, str(c.get("town", ""))])
		elif cargo:
			add_log("[color=#ff8a70]%s[/color]" % tr("The wagon was broken open and %s carried off: the contract from %s is lost.") % [name, str(c.get("town", ""))])
		else:
			add_log("[color=#ff8a70]%s[/color]" % tr("%s fell. The contract from %s is lost.") % [name, str(c.get("town", ""))])
		change_reputation(contract_town(c), Reputation.CONTRACT_FAILED, Reputation.CONTRACT_FAILED_HOUSE, "contract_failed",
			int(c.get("town_id", -1)))


## An escort offer from a settlement to another (ContractTypes.ESCORTS): the pay grows with the
## distance and the danger on the road. The client is made now, so the board can name them.
func _make_escort_offer(town: Town, dest: Town, type: String) -> Dictionary:
	var town_pos := world.cell_center(town.cell)
	var dest_pos := world.cell_center(dest.cell)
	var leagues := maxi(1, roundi(dest_pos.distance_to(town_pos) / WorldState.TILE / 3.0))
	var key := absi(hash([town.id, dest.id, type, day()]))
	var tier := mini(clampi(floori(leagues / 3.0), 0, 2), maxi(0, Glory.max_target_tier(glory, town.kind)))
	var watchers := WorldState.open_factions(ContractTypes.ROAD_WATCHERS, time_days, glory)  # step 23g: who roams yet
	var faction: String = watchers[key % watchers.size()]
	var info: Dictionary = ContractTypes.TYPES[type]
	var reward := int(round(((80 + 30 * leagues + 100 * tier) * float(info["pay"]) + int(info["bonus"])) * price_factor(town) * Glory.pay_factor(glory)))
	var size := BandSize.count((GameData.FACTIONS[faction]["tiers"][tier] as Array).size(), tier, strength_in_numbers())  # step 44a
	var est := rough_estimate(tier, size, key)
	var dice := RandomNumberGenerator.new()
	dice.seed = key
	var clients: Array = ContractTypes.ESCORT_CLIENTS.get(town.kind, ["reeve"])
	var client_class: String = {"caravan": "merchant", "cargo": "cargo_wagon"}.get(type, str(clients[key % clients.size()]))
	var client := Combatant.create(client_class, dice, false, town.roll_race(dice))
	# A cargo: what it is ("the tax chest"), in the language being played, like a warband's name.
	var cargo := key % ContractTypes.CARGOES.size()
	var client_name := ContractTypes.cargo_name(cargo) if type == "cargo" else client.display_name
	var guards: Vector2i = ContractTypes.ESCORT_GUARDS[type][1]
	return {
		"id": _new_contract_id(),
		"type": type,
		"party_id": -1,
		"lair_id": -1,
		"dest_id": dest.id,
		"party_name": dest.display_name,
		"client": client.to_dict(),
		"client_name": client_name,
		"cargo": cargo,
		"guard_count": dice.randi_range(guards.x, guards.y),
		"reward": reward,
		"tier": tier,
		"leagues": leagues,
		"direction": _direction_index(dest_pos - town_pos),
		"days": contract_days(leagues) + int(info["extra_days"]),
		"faction": faction,
		"est_tier": est["tier_low"],
		"est_size": est["size_band"],
		"posted_day": day(),
		"expires_day": day() + OFFER_DAYS,
	}


## "Aldric, a dwarf priest": an escort's client as the offer or contract knows them.
func escort_client_text(d: Dictionary) -> String:
	if ContractTypes.type_of(d) == "cargo":
		return str(d.get("client_name", ""))
	var client := escort_client(d)
	if client == null and d.get("client") is Dictionary:
		client = Combatant.from_dict(d["client"])
	if client == null:
		return str(d.get("client_name", ""))
	return tr("%s, %s") % [client.display_name, client.full_title().to_lower()]


# ------------------------------------------------------------------ town defense (step 6d)

## The open defense contract of a settlement (a raid coming on it), or {}.
func defense_of(town: Town) -> Dictionary:
	for c in contracts:
		if ContractTypes.is_defense(c) and not c.get("done", false) and int(c.get("dest_id", -1)) == town.id:
			return c
	return {}


## A settlement fears a raid: the warband (a tier by the settlement's kind, raiders of
## ContractTypes.RAIDERS) does not exist yet; it sets out when the contract is taken, and arrives on
## the last day. Only rumours about it, as for any warband.
func _make_defense_offer(town: Town) -> Dictionary:
	var key := absi(hash([town.id, "raid", day()]))
	var top := 1 if town.kind == "village" else 2
	var tier := mini(top - (key % 2), maxi(0, Glory.max_target_tier(glory, town.kind)))
	var raiders := WorldState.open_factions(ContractTypes.RAIDERS, time_days, glory)  # step 23g: who roams yet
	var faction: String = raiders[key % raiders.size()]
	# Step 44a: the raiders' own size, never a host nor a number of their own: the pay is settled before they come.
	var list: int = (GameData.FACTIONS[faction]["tiers"][tier] as Array).size()
	var size_dice := RandomNumberGenerator.new()
	size_dice.seed = hash([key, "size"])
	var its_size := BandSize.roll(size_dice, tier, list, false, true)
	var size := BandSize.count(list, tier, strength_in_numbers(), its_size["share"])
	var paid := BandSize.paid_count(list, tier, strength_in_numbers(), its_size["share"])
	var info: Dictionary = ContractTypes.TYPES["defense"]
	var reward := contract_gold(paid, tier, info, town)
	var est := rough_estimate(tier, size, key)
	var days := ContractTypes.RAID_DAYS.x + key % (ContractTypes.RAID_DAYS.y - ContractTypes.RAID_DAYS.x + 1)
	return {
		"id": _new_contract_id(),
		"type": "defense",
		"party_id": -1,
		"lair_id": -1,
		"dest_id": town.id,
		"party_name": town.display_name,
		"reward": reward,
		"tier": tier,
		"leagues": 0,
		"direction": 0,
		"days": days,
		"faction": faction,
		"band_size": its_size["size"],
		"band_share": its_size["share"],
		"est_tier": est["tier_low"],
		"est_size": est["size_band"],
		"posted_day": day(),
		"expires_day": day() + OFFER_DAYS,
	}


## Taking a defense: the raiders set out ContractTypes.RAID_LEAGUES away and march on the settlement,
## to arrive on the contract's last day ("raid_day"); the contract is then against them, like any
## warband: beaten on the road or at the walls, it is done.
func _start_raid(c: Dictionary, town: Town) -> void:
	var town_pos := world.cell_center(town.cell)
	var party: EnemyParty = null
	for tries in 30:
		var leagues := rng.randf_range(ContractTypes.RAID_LEAGUES.x, ContractTypes.RAID_LEAGUES.y)
		var angle := rng.randf() * TAU
		var cell := world.world_to_cell(town_pos + Vector2.from_angle(angle) * leagues * 3.0 * WorldState.TILE)
		if not world.in_bounds(cell) or not world.is_walkable(cell) or world.astar.get_id_path(cell, town.cell).is_empty():
			continue
		party = world.spawn_party_near(rng, int(c.get("tier", 1)), str(c.get("faction", "bandits")), cell)
		if party != null:
			break
	if party == null:  # nowhere to come from: it sets out next to the settlement
		party = world.spawn_party_near(rng, int(c.get("tier", 1)), str(c.get("faction", "bandits")), town.cell)
	if party == null:
		return
	if BandSize.KINDS.has(c.get("band_size")):  # step 44a
		party.set_size({"size": c["band_size"], "share": float(c.get("band_share", 1.0)), "own": 0})
	party.raid_cell = town.cell
	party.raid_day = float(c.get("due_day", day())) + 0.5
	party.mode = EnemyParty.Mode.RAID
	c["party_id"] = party.id
	c["party_name"] = party.display_name
	c["army_size"] = party.headcount()
	c["leagues"] = maxi(1, roundi(party.pos.distance_to(town_pos) / WorldState.TILE / 3.0))
	c["direction"] = _direction_index(party.pos - town_pos)


## A raid that reached its settlement with nobody there to stop it sacks it (called as the map moves).
func check_raids() -> void:
	if world == null:
		return
	for i in range(contracts.size() - 1, -1, -1):
		var c: Dictionary = contracts[i]
		if not ContractTypes.is_defense(c) or c.get("done", false):
			continue
		var party := world.party_by_id(int(c.get("party_id", -1)))
		var town := escort_dest(c)
		if party == null or town == null:
			continue
		if party.pos.distance_to(world.cell_center(town.cell)) < WorldState.TILE * 0.75:
			_sack(c, town, party)


## A settlement sacked (by raiders, or step 46d by the Chudo-Yudo): nobody to hire and nothing to buy for ContractTypes.SACK_DAYS days.
func burn_town(town: Town) -> void:
	town.sacked_until = day() + ContractTypes.SACK_DAYS
	Trade.sack(town)  # step 32a: its food gone, the rest short
	town.recruits.clear()
	town.market.clear()
	town.find = ""
	town.shops.clear()  # step 42b
	town.recruits_day = -100  # both come back on the first visit once it has recovered
	town.market_day = -100


## The raiders sack the settlement: no recruits or market for ContractTypes.SACK_DAYS days, the
## contract fails (as a failed one, for the standing) and the raiders ride off with their plunder.
func _sack(c: Dictionary, town: Town, party: EnemyParty) -> void:
	burn_town(town)
	contracts.erase(c)
	world.remove_party(party.id)
	add_log("[color=#ff8a70]%s[/color]" % tr("%s fell on %s with nobody to stop them and sacked it. The contract from %s is lost.") % [
		party.display_name, town.display_name, town.display_name])
	change_reputation(town, Reputation.CONTRACT_FAILED, Reputation.CONTRACT_FAILED_HOUSE, "contract_failed")


## A fight with the raiders within a league of the settlement they march on is fought at its walls:
## among its fences and huts ("terrain" settlement), with its militia beside the company whatever its
## standing ("defended_id", see _add_militia).
func _raid_at_walls(battle: Dictionary, party: EnemyParty) -> void:
	var c := open_contract_against(party.id)
	if not ContractTypes.is_defense(c):
		return
	var town := escort_dest(c)
	if town == null or world.player_pos.distance_to(world.cell_center(town.cell)) > Allies.MILITIA_RANGE * 3.0 * WorldState.TILE:
		return
	battle["terrain"] = "settlement"
	battle["defended_id"] = town.id


# ------------------------------------------------------------------ Glory (step 5d)

## Adds Glory; a new tier goes in the journal.
func add_glory(points: int) -> void:
	if points <= 0:
		return
	var before := Glory.tier(glory)
	glory += points
	if Glory.tier(glory) > before:
		add_log("[color=#e0b060]%s[/color]" % tr("The company's name spreads: they are %s now. %s.") % [
			Glory.tier_name(glory), _capitalized(Glory.tier_text(Glory.tier(glory)))])


# ------------------------------------------------------------------ reputation (step 5c)

func town_reputation(town: Town) -> int:
	return int(town_rep.get(town.id, 0)) if town != null else 0


func house_reputation(house_id: int) -> int:
	return int(house_rep.get(house_id, 0))


## The price factor of a settlement (Reputation.factor): contract pay is multiplied by it, what the
## company buys there divided by it, what it sells there multiplied by it.
func price_factor(town: Town) -> float:
	return Reputation.factor(town_reputation(town))


## What a recruit costs to hire in a settlement.
func hire_cost(town: Town, recruit: Combatant) -> int:
	return maxi(1, roundi(recruit.hire_price / price_factor(town)))


## What an item costs in a settlement's market: its worth times the market's markup on gear (GameData.buy_markup, the
## owner's price pass of 2026-12-19), divided by the standing's factor. Step 42b: the market's rare find dearer still.
func buy_price(town: Town, item_id: String, shop := "") -> int:
	var rare := Town.FIND_PRICE if shop == "" and item_id != "" and item_id == town.find else 1.0
	return maxi(1, roundi(int(GameData.item(item_id).get("price", 0)) * GameData.buy_markup(item_id) * Trade.gear_factor(town, item_id)
		* Gifts.gear_factor(town, item_id) * rare / price_factor(town)))  # step 32d: by its ware here, and the gifts


## What a settlement's market pays for an item; a worn one ("lost" armor points, step 20a-1) less, by what it has left.
func sell_price(town: Town, item_id: String, lost := 0) -> int:
	var share := 1.0
	var points := GameData.item_points(item_id)
	if lost > 0 and points > 0:
		share = WORN_SELL_LEAST + (1.0 - WORN_SELL_LEAST) * float(points - lost) / float(points)
	return maxi(1, roundi(GameData.sell_price(item_id) * Trade.gear_factor(town, item_id) * price_factor(town) * share))


## Changes the company's standing with a settlement by "change" and with its house by "house_change"
## (a free settlement has none), remembers the deed ("why", see Reputation.why_text) and tells the
## journal when a standing reaches another level. "town_id" names the settlement when "town" is gone.
func change_reputation(town: Town, change: int, house_change: int, why: String, town_id := -1) -> void:
	var id := town.id if town != null else town_id
	var house_id := town.house_id if town != null else -1
	if id >= 0 and change != 0:
		var before := int(town_rep.get(id, 0))
		town_rep[id] = clampi(before + change, Reputation.MIN, Reputation.MAX)
		if town != null:
			_tell_level(town.display_name, before, town_rep[id])
	if house_id >= 0 and house_change != 0:
		_change_house(house_id, house_change)
	reputation_events.append({"town_id": id, "house_id": house_id, "change": change, "house_change": house_change,
		"day": day(), "why": why})
	while reputation_events.size() > Reputation.KEEP_EVENTS:
		reputation_events.pop_front()


func _change_house(house_id: int, change: int) -> void:
	var house := world.house_by_id(house_id)
	var before := house_reputation(house_id)
	house_rep[house_id] = clampi(before + change, Reputation.MIN, Reputation.MAX)
	if house != null:
		_tell_level(house.display_name, before, house_rep[house_id])


## "Your standing with Ashford is now Liked."
func _tell_level(name: String, before: int, after: int) -> void:
	if Reputation.level(before) == Reputation.level(after):
		return
	var color := "#a8d080" if after > before else "#ff8a70"
	add_log("[color=%s]%s[/color]" % [color, tr("Your standing with %s is now %s.") % [name, Reputation.level_name(after)]])


## A contract paid: its settlement and house think better of the company, the house's rivals a
## little worse. Dangerous work counts more.
func _reputation_for_contract(c: Dictionary, town: Town) -> void:
	var bonus := 2 * maxi(0, int(c.get("tier", 1)) - 1)
	if town != null:
		Fortunes.note(town, "contract")  # step 42e
	change_reputation(town, Reputation.CONTRACT_DONE + bonus, Reputation.CONTRACT_DONE_HOUSE, "contract_done", int(c.get("town_id", -1)))
	var house := world.house_by_id(town.house_id) if town != null else null
	if house != null:
		for rival in house.rivals():
			_change_house(rival, Reputation.RIVALS_COOL)


## A lair destroyed: Glory for the company, and every settlement within Reputation.LAIR_RANGE leagues
## breathes easier.
func _lair_destroyed(lair: Lair) -> void:
	add_glory(Glory.LAIR + Glory.LAIR_PER_TIER * lair.tier)
	var pos := world.cell_center(lair.cell)
	for t in world.towns:
		var town: Town = t
		if world.cell_center(town.cell).distance_to(pos) <= Reputation.LAIR_RANGE * 3.0 * WorldState.TILE:
			change_reputation(town, Reputation.LAIR_NEARBY, 0, "lair_destroyed")


## Saves before version 14 had no standings: they are worked out from the deeds remembered then
## (only stolen treasures sold, whose house change was not stored).
func _load_reputation(d: Dictionary) -> void:
	town_rep = {}
	house_rep = {}
	var saved = d.get("reputation")
	if saved is Dictionary:
		for key in saved.get("towns", {}):
			town_rep[int(key)] = clampi(int(saved["towns"][key]), Reputation.MIN, Reputation.MAX)
		for key in saved.get("houses", {}):
			house_rep[int(key)] = clampi(int(saved["houses"][key]), Reputation.MIN, Reputation.MAX)
		return
	for e in reputation_events:
		var id := int(e.get("town_id", -1))
		if id >= 0:
			town_rep[id] = clampi(int(town_rep.get(id, 0)) + int(e.get("change", 0)), Reputation.MIN, Reputation.MAX)
		var house_id := int(e.get("house_id", -1))
		if house_id >= 0:
			var house_change := int(e.get("house_change", int(e.get("change", 0)) / 2))
			e["house_change"] = house_change
			house_rep[house_id] = clampi(int(house_rep.get(house_id, 0)) + house_change, Reputation.MIN, Reputation.MAX)


## JSON keys are text: {3: 10} is saved as {"3": 10}.
## The days by settlement of a save: {"3": 12.0} -> {3: 12}.
static func _days_from(saved) -> Dictionary:
	var out := {}
	if saved is Dictionary:
		for k in saved:
			if str(k).is_valid_int() and (saved[k] is float or saved[k] is int):
				out[int(str(k))] = int(saved[k])
	return out


static func _keys_to_text(values: Dictionary) -> Dictionary:
	var out := {}
	for key in values:
		out[str(key)] = int(values[key])
	return out


## How fast the company travels: slower while freed captives walk with it (ContractTypes.CAPTIVE_PACE), or
## a caravan or a client it escorts (ContractTypes.ESCORT_PACE).
func travel_pace() -> float:
	var pace := 1.0
	for c in contracts:
		if c.get("done", false) and ContractTypes.type_of(c) == "rescue":
			pace = minf(pace, ContractTypes.CAPTIVE_PACE)
		if ContractTypes.is_escort(c):
			pace = minf(pace, ContractTypes.ESCORT_PACE)
	# Step 15e: walking with pilgrims (Events "escort").
	if Events.find_flag(Events.ESCORT_FLAG) != "":
		pace = minf(pace, Events.ESCORT_PACE)
	for id in beasts:
		pace *= float(Supplies.BEASTS[id].get("pace", 1.0))  # step 42d: oxen
	if has_kit("marching_boots"):  # step 32d
		pace *= Gifts.BOOTS_PACE
	if has_kit("fur_cloaks") and world != null and world.climate_now(world.world_to_cell(world.player_pos)) == WorldState.Climate.SNOW:
		pace *= Gifts.CLOAKS_PACE
	return pace * load_pace()  # step 30e: an overloaded company is slower still


## What a contract is about, in a few words: the warband, the chief, the lair, the treasure or the captives.
func contract_deed(c: Dictionary) -> String:
	match ContractTypes.type_of(c):
		"caravan", "escort":
			return tr("%s to %s") % [str(c.get("client_name", "")), str(c.get("party_name", ""))]
		"defense":
			return tr("the raid on %s") % str(c.get("town", c.get("dest_name", "")))
		"bounty":
			return str(c.get("chief", c.get("party_name", "")))
		"stolen":
			return ContractTypes.treasure_name(int(c.get("treasure", 0)))
		"rescue":
			return tr("the captives held by %s") % target_phrase(c)
		"lair":
			return tr("the %s") % str(c.get("party_name", "")).to_lower()
		"clear":  # step 32c
			return Attachments.place_name(str(c.get("place", "")))
		"bring":
			return tr("%d units of %s") % [int(c.get("units", 0)), Trade.ware_name(str(c.get("ware", ""))).to_lower()]
	return str(c.get("party_name", ""))


## What is left to do about a fulfilled contract: "Collect the pay in X", "Carry the silver chalice to X"...
func contract_done_text(c: Dictionary) -> String:
	var town := str(c.get("town", ""))
	match ContractTypes.type_of(c):
		"stolen":
			return tr("Carry %s to %s") % [contract_deed(c), town]
		"rescue":
			return tr("Bring the captives home to %s") % town
	return tr("Collect the pay in %s") % town


## The top bar's line about the contracts: the one that needs the company most.
func contract_status() -> String:
	if contracts.is_empty():
		return tr("No contract")
	var c := urgent_contract()
	if contracts.size() == 1:
		if c.get("done", false):
			return "%s (%s)" % [contract_done_text(c), tr("%d gold") % int(c["reward"])]
		return "%s  ·  %s" % [tr("%s: %s (%d gold)") % [ContractTypes.type_name(ContractTypes.type_of(c)), c["party_name"], c["reward"]],
			days_left_text(contract_days_left(c))]
	if c.get("done", false):
		return tr("%d contracts fulfilled: collect the pay") % contracts.size()
	return tr("%d contracts  ·  %s: %s") % [contracts.size(), c["party_name"], days_left_text(contract_days_left(c))]


## The contract that needs the company most: the open one with the fewest days left, or else the
## first one whose pay waits ({} without contracts).
func urgent_contract() -> Dictionary:
	var best: Dictionary = {}
	for c in contracts:
		if c.get("done", false):
			continue
		if best.is_empty() or contract_days_left(c) < contract_days_left(best):
			best = c
	if best.is_empty() and not contracts.is_empty():
		best = contracts[0]
	return best


func contract_by_id(id: int) -> Dictionary:
	for c in contracts:
		if int(c.get("id", -1)) == id:
			return c
	return {}


## The open (not yet fulfilled) contract against a warband, or {}.
func open_contract_against(party_id: int) -> Dictionary:
	if party_id < 0:
		return {}
	for c in contracts:
		if not c.get("done", false) and int(c.get("party_id", -1)) == party_id:
			return c
	return {}


## The open (not yet fulfilled) contract against a lair, or {}.
func open_contract_at(lair_id: int) -> Dictionary:
	if lair_id < 0:
		return {}
	for c in contracts:
		if not c.get("done", false) and int(c.get("lair_id", -1)) == lair_id:
			return c
	return {}


## The open contract against an offer's or contract's target (its warband or its lair), or {}.
func open_contract_for(d: Dictionary) -> Dictionary:
	if ContractTypes.is_bring(d):  # step 32c: the same ware for the same settlement
		for c in contracts:
			if ContractTypes.is_bring(c) and c.get("ware") == d.get("ware") and int(c.get("town_id", -1)) == int(d.get("dest_id", -2)):
				return c
		return {}
	if ContractTypes.targets_lair(d):
		return open_contract_at(int(d.get("lair_id", -1)))
	return open_contract_against(int(d.get("party_id", -1)))


func _target_exists(d: Dictionary) -> bool:
	if world == null:
		return false
	if ContractTypes.is_bring(d):  # step 32c: an offer stands while they lack it; once taken, a deal is a deal
		var asks := escort_dest(d)
		return asks != null and (d.has("accepted_day") or Trade.level(asks, str(d.get("ware", ""))) <= Trade.Level.SHORT)
	if ContractTypes.is_defense(d):
		# The offer: the settlement; the contract: the raiders marching on it.
		if int(d.get("party_id", -1)) >= 0:
			return world.party_by_id(int(d["party_id"])) != null
		return escort_dest(d) != null
	if ContractTypes.is_escort(d):
		return escort_dest(d) != null
	if ContractTypes.targets_lair(d):
		return world.lair_by_id(int(d.get("lair_id", -1))) != null
	return world.party_by_id(int(d.get("party_id", -1))) != null


## What the rumours say about a warband: never its exact strength or size, but two neighbouring
## strengths ("medium to strong": tier_low and the next, always including the true one) and a word for
## its size ("size_band": GameData.SIZE_WORDS, "few", "some", "many"...). "blur" picks the strengths the
## same way each time, so an offer always reads the same.
static func rough_estimate(tier: int, size: int, blur: int) -> Dictionary:
	var top := EnemyParty.TIER_NAMES.size() - 1
	var tier_low := clampi(tier - absi(blur) % 2, 0, top - 1)
	return {"tier_low": tier_low, "size_band": GameData.size_band(size)}


## The rumours about an offer's or a contract's warband (rough_estimate), as the offer stored them
## ("est_tier", "est_size"); offers and contracts from older saves work them out from what they have.
func offer_estimate(d: Dictionary) -> Dictionary:
	var size := int(d.get("army_size", 0))
	var party := world.party_by_id(int(d.get("party_id", -1))) if world != null else null
	if size <= 0 and party != null:
		size = party.headcount()
	var est := rough_estimate(int(d.get("tier", 1)), maxi(1, size), hash([int(d.get("party_id", 0)), str(d.get("town", ""))]))
	if d.has("est_tier"):
		est["tier_low"] = int(d["est_tier"])
	if d.has("est_size"):
		est["size_band"] = int(d["est_size"])
	return est


## "medium to strong, few of them": no numbers.
static func estimate_text(est: Dictionary) -> String:
	var top := EnemyParty.TIER_NAMES.size() - 1
	var low := clampi(int(est.get("tier_low", 0)), 0, top - 1)
	var strength := Loc.t("%s to %s") % [Loc.t(EnemyParty.TIER_NAMES[low]).to_lower(), Loc.t(EnemyParty.TIER_NAMES[low + 1]).to_lower()]
	return Loc.t("%s, %s of them") % [strength, GameData.size_band_word(int(est.get("size_band", 0))).to_lower()]


## Days a contract allows to beat its warband: 3, and one more for every 2 leagues to it.
static func contract_days(leagues: int) -> int:
	return clampi(3 + ceili(leagues / 2.0), CONTRACT_MIN_DAYS, CONTRACT_MAX_DAYS)


## Days left to do a contract: 0 on the last day (-1 for no contract).
func contract_days_left(c: Dictionary) -> int:
	if c.is_empty():
		return -1
	return int(c.get("due_day", day())) - day()


## "5 days left", "1 day left", "last day".
static func days_left_text(days: int) -> String:
	if days <= 0:
		return Loc.t("last day")
	if days == 1:
		return Loc.t("1 day left")
	return Loc.t("%d days left") % days


## The warband a contract is after, while it is still out there (null once it is beaten, or when
## the contract is against a lair).
func contract_target(c: Dictionary) -> EnemyParty:
	if c.is_empty() or c.get("done", false) or world == null or ContractTypes.targets_lair(c):
		return null
	return world.party_by_id(int(c.get("party_id", -1)))


## The lair a contract is after, while it stands (null once it is destroyed, or for a warband).
func contract_lair(c: Dictionary) -> Lair:
	if c.is_empty() or c.get("done", false) or world == null or not ContractTypes.targets_lair(c):
		return null
	return world.lair_by_id(int(c.get("lair_id", -1)))


## Where a contract's target is on the map, or Vector2.INF once it is gone.
func contract_target_pos(c: Dictionary) -> Vector2:
	if ContractTypes.is_escort(c) or ContractTypes.is_bring(c):
		var dest := escort_dest(c)
		return world.cell_center(dest.cell) if dest != null and contracts.has(c) else Vector2.INF
	var lair := contract_lair(c)
	if lair != null:
		return world.cell_center(lair.cell)
	var party := contract_target(c)
	return party.pos if party != null else Vector2.INF


## The settlement that gave a contract (and pays for it), or null.
func contract_town(c: Dictionary) -> Town:
	if c.is_empty() or world == null:
		return null
	var id := int(c.get("town_id", -1))
	var name := str(c.get("town", ""))
	if id >= 0 and id < world.towns.size() and world.towns[id].display_name == name:
		return world.towns[id]
	return town_named(name)


func town_named(name: String) -> Town:
	for t in world.towns:
		if t.display_name == name:
			return t
	return null


## The settlement closest to a map point (null on a map without any).
func nearest_town(pos: Vector2) -> Town:
	var best: Town = null
	var best_dist := INF
	for t in world.towns:
		var d := pos.distance_to(world.cell_center(t.cell))
		if d < best_dist:
			best_dist = d
			best = t
	return best


## "some 4 leagues to the northeast", "about a league to the south" or "close by": where a map
## point lies seen from another (a league is three map cells).
static func direction_text(from: Vector2, to: Vector2) -> String:
	var leagues := roundi(from.distance_to(to) / WorldState.TILE / 3.0)
	if leagues < 1:
		return Loc.t("close by")
	var where := _direction_name(_direction_index(to - from))
	if leagues == 1:
		return Loc.t("about a league to the %s") % where
	return Loc.t("some %d leagues to the %s") % [leagues, where]


## Each new day: a contract whose time ran out, or whose target is gone, ends without pay.
func _check_contracts() -> void:
	for i in range(contracts.size() - 1, -1, -1):
		var c: Dictionary = contracts[i]
		if c.get("done", false):
			continue
		if not _target_exists(c):
			add_log("[color=#ff8a70]%s[/color]" % tr("%s was not seen again: the contract from %s is void.") % [
				c["party_name"], c["town"]])
			contracts.remove_at(i)
		elif ContractTypes.is_defense(c):
			continue  # it ends when the raiders are beaten or sack the settlement (check_raids)
		elif day() > int(c.get("due_day", day())):
			if ContractTypes.is_bring(c):  # step 32c
				add_log("[color=#ff8a70]%s[/color]" % tr("Time ran out: %s waited for %s in vain. No pay.") % [c["town"], contract_deed(c)])
			elif ContractTypes.is_escort(c):
				add_log("[color=#ff8a70]%s[/color]" % tr("Time ran out on the contract from %s: %s hires other blades for the road. No pay.") % [
					c["town"], str(c.get("client_name", ""))])
			else:
				add_log("[color=#ff8a70]%s[/color]" % tr("Time ran out on the contract from %s: %s is still at large. No pay.") % [
					c["town"], c["party_name"]])
			contracts.remove_at(i)
			change_reputation(contract_town(c), Reputation.CONTRACT_FAILED, Reputation.CONTRACT_FAILED_HOUSE, "contract_failed",
				int(c.get("town_id", -1)))


## A bounty's chief fell in the battle just fought: none of its class is among those who got away.
func _chief_fell(c: Dictionary, report: Dictionary) -> bool:
	var chief_class := str(c.get("chief_class", ""))
	if ContractTypes.type_of(c) != "bounty" or chief_class == "" or not report.has("enemies_left"):
		return false
	return not report["enemies_left"].has(chief_class)


## A contract whose target fell in the battle just fought: its deed is done.
func _fulfil_contract(c: Dictionary) -> void:
	c["done"] = true
	c["done_day"] = day()
	var town := str(c.get("town", ""))
	var reward := pay_due(c)
	var text := ""
	match ContractTypes.type_of(c):
		"bounty":
			text = tr("%s is dead! Return to %s to collect the bounty of %d gold.") % [contract_deed(c), town, reward]
		"stolen":
			text = tr("The company took back %s! Carry it to %s to collect %d gold, or sell it elsewhere for more.") % [
				contract_deed(c), town, reward]
		"rescue":
			text = tr("The captives are free! Bring them home to %s to collect %d gold; they slow the company a little.") % [town, reward]
		"defense":
			text = tr("The raid is broken! %s is safe: collect %d gold there.") % [town, reward]
		"clear":  # step 32c
			text = tr("%s is free of them! Return to %s to collect %d gold.") % [contract_deed(c), town, reward]
		_:
			text = tr("Contract fulfilled! Return to %s to collect %d gold.") % [town, reward]
	add_log("[color=#e0b060]%s[/color]" % text)


## Contracts from saves before version 11 had no deadline, giver id, warband size or faction:
## they get a fresh deadline from the day they are loaded. Before version 12 they had no id, and
## before version 13 no type (they were all against a warband).
func _upgrade_contract(c: Dictionary) -> void:
	var target := world.party_by_id(int(c.get("party_id", -1)))
	if not c.has("id"):
		c["id"] = _new_contract_id()
	if not c.has("type"):
		c["type"] = "warband"
	if not c.has("town_id"):
		var giver := town_named(str(c.get("town", "")))
		c["town_id"] = giver.id if giver != null else -1
	if not c.has("accepted_day"):
		c["accepted_day"] = day()
	if not c.has("due_day"):
		c["due_day"] = day() + contract_days(int(c.get("leagues", 6)))
	if not c.has("army_size"):
		c["army_size"] = target.headcount() if target != null else 0
	if not c.has("faction"):
		c["faction"] = target.faction if target != null else "bandits"
	_keep_estimate(c)


## Stores the rumours about the warband in an offer or contract that has none yet (older saves).
func _keep_estimate(d: Dictionary) -> void:
	if d.has("est_tier") and d.has("est_size"):
		return
	var est := offer_estimate(d)
	d["est_tier"] = est["tier_low"]
	d["est_size"] = est["size_band"]


func _new_contract_id() -> int:
	next_contract_id += 1
	return next_contract_id - 1


## On a visit: the board drops offers that expired (OFFER_DAYS after they were posted), whose target
## is gone or already under contract, and posts new ones up to Town.offer_count(), against the nearest
## targets it does not offer yet, of the kinds this settlement posts (ContractTypes.BY_SETTLEMENT),
## a kind not on the board yet when it can.
func _refresh_contract_offers(town: Town) -> void:
	var kept: Array = []
	for o in town.contract_offers:
		var offer: Dictionary = o
		if not offer.has("id"):
			offer["id"] = _new_contract_id()
		if not offer.has("expires_day"):
			offer["posted_day"] = day()
			offer["expires_day"] = day() + OFFER_DAYS
		if day() > int(offer["expires_day"]) or not _target_exists(offer) or not open_contract_for(offer).is_empty():
			continue
		kept.append(offer)
	town.contract_offers = kept
	var want := offers_wanted(town)
	if want <= 0:
		town.contract_offers = []
		return
	_offer_help(town, kept)  # step 32c: trouble goes up on top of the rest
	kept = town.contract_offers.duplicate()
	want += kept.filter(func(o): return ContractTypes.HELP.has(ContractTypes.type_of(o))).size()
	if kept.size() >= want:
		return
	var town_pos := world.cell_center(town.cell)
	var allowed: Array = ContractTypes.BY_SETTLEMENT.get(town.kind, ["warband"])
	var taken := {}
	var on_board := {}
	for o in kept:
		taken[_target_key(o)] = true
		on_board[ContractTypes.type_of(o)] = true
	# Every (kind, target) pair this board could post, nearest first.
	# Stronger targets only for a famous company (Glory.max_target_tier).
	var max_tier := Glory.max_target_tier(glory, town.kind)
	var candidates: Array = []
	for p in world.parties:
		var party: EnemyParty = p
		if not open_contract_against(party.id).is_empty():
			continue
		if party.tier > max_tier:
			continue
		for type in ContractTypes.party_types(party.faction, party.chief_class() != ""):
			if allowed.has(type):
				candidates.append({"type": type, "party": party, "dist": party.pos.distance_to(town_pos)})
	for l in world.lairs:
		var lair: Lair = l
		if not open_contract_at(lair.id).is_empty():
			continue
		if lair.tier > max_tier:
			continue
		if not WorldState.faction_open(lair.faction(), time_days, glory):
			continue  # step 23g: nobody asks to clear a lair whose people do not roam yet
		for type in ContractTypes.lair_types(lair.faction()):
			if allowed.has(type):
				candidates.append({"type": type, "lair": lair, "dist": world.cell_center(lair.cell).distance_to(town_pos)})
	# Escorts: to another settlement within reach, by land (never a caravan to a castle). They rank as if
	# half again as far, so they do not crowd the warbands off the board. A board that posts both kinds
	# offers one or the other, by turns (by its id and the day).
	var escort_kinds: Array = ContractTypes.ESCORTS.filter(func(e): return allowed.has(e))
	if escort_kinds.size() > 1:
		escort_kinds = [escort_kinds[posmod(town.id + day(), escort_kinds.size())]]
	# Step 32e: in winter two caravans in three stay home; in summer and autumn they come before the other escorts.
	var season := Seasons.season(day())
	if season == Seasons.Season.WINTER and escort_kinds.has("caravan") and absi(hash([town.id, day() / OFFER_DAYS, "caravan"])) % 3 != 0:
		escort_kinds.erase("caravan")
	for type in escort_kinds:
		if max_tier < 0:
			continue
		for t in world.towns:
			var dest: Town = t
			if dest == town or (type == "caravan" and dest.kind == "castle"):
				continue
			var d := world.cell_center(dest.cell).distance_to(town_pos)
			var leagues := d / WorldState.TILE / 3.0
			if leagues < ContractTypes.ESCORT_MIN_LEAGUES or leagues > ContractTypes.ESCORT_MAX_LEAGUES:
				continue
			if world.astar.get_id_path(town.cell, dest.cell).is_empty():
				continue
			candidates.append({"type": type, "dest": dest,
				"dist": d * (1.0 if type == "caravan" and [Seasons.Season.SUMMER, Seasons.Season.AUTUMN].has(season) else 1.5)})
	# A raid on the settlement itself is news, not a target found nearby: now and then (RAID_CHANCE, the
	# same each OFFER_DAYS) it goes up first; never while one is on the board or coming, nor while the
	# settlement is still sacked.
	if allowed.has("defense") and max_tier >= 0 and not town.is_sacked(day()) and defense_of(town).is_empty() \
			and not on_board.has("defense") and absi(hash([town.id, "raid news", floori(day() / float(OFFER_DAYS))])) % 100 < int(ContractTypes.RAID_CHANCE * 100):
		taken["r%d" % town.id] = true
		on_board["defense"] = true
		town.contract_offers.append(_make_defense_offer(town))
		pay_in_kind(town, town.contract_offers[-1], rng.randf())  # step 30f-3
	candidates.sort_custom(func(a, b): return a["dist"] < b["dist"])
	while town.contract_offers.size() < want:
		var pick: Dictionary = {}
		for cand in candidates:
			if taken.has(_target_key(cand)):
				continue
			# One escort on a board at a time.
			if ContractTypes.is_escort(cand) and ContractTypes.ESCORTS.any(func(e): return on_board.has(e)):
				continue
			if not on_board.has(cand["type"]):
				pick = cand
				break
			if pick.is_empty():
				pick = cand
		if pick.is_empty():
			break
		taken[_target_key(pick)] = true
		on_board[pick["type"]] = true
		if pick.get("raid") is Town:
			town.contract_offers.append(_make_defense_offer(town))
		elif pick.get("dest") is Town:
			town.contract_offers.append(_make_escort_offer(town, pick["dest"], pick["type"]))
		else:
			town.contract_offers.append(_make_offer(town, pick.get("party"), pick["type"], pick.get("lair")))
		pay_in_kind(town, town.contract_offers[-1], rng.randf())  # step 30f-3


## Step 32c: what troubles the settlement itself goes on its board besides the usual work, one of each kind at a time: a band
## that holds one of its attachments, and a ware it lacks (Trade.wanted).
func _offer_help(town: Town, kept: Array) -> void:
	var on_board := {}
	for o in kept:
		on_board[ContractTypes.type_of(o)] = true
	var max_tier := Glory.max_target_tier(glory, town.kind)
	if not on_board.has("clear"):
		for a in town.attachments:
			var band := Trade.place_band(world, a)
			if Trade.place_state(world, a, day()) != "held" or band.tier > max_tier or not open_contract_against(band.id).is_empty():
				continue
			if kept.any(func(o): return int(o.get("party_id", -1)) == band.id):
				continue
			var offer := _make_offer(town, band, "clear")
			offer["place"] = str(a["id"])
			town.contract_offers.append(offer)
			break
	if on_board.has("bring"):
		return
	for want in Trade.wanted(town, day()):
		var offer := _make_bring_offer(town, want)
		if open_contract_for(offer).is_empty():
			town.contract_offers.append(offer)
			return


## Step 32c: "Bring us grain": a load of what the settlement lacks ("ware", "units"), for well over its price.
func _make_bring_offer(town: Town, want: Dictionary) -> Dictionary:
	return {
		"id": _new_contract_id(),
		"type": "bring",
		"party_id": -1,
		"lair_id": -1,
		"dest_id": town.id,
		"ware": str(want["ware"]),
		"units": int(want["units"]),
		"party_name": Trade.ware_name(str(want["ware"])).to_lower(),
		"reward": roundi(int(want["reward"]) * price_factor(town) * Glory.pay_factor(glory)),
		"tier": 0,
		"leagues": 0,
		"direction": 0,
		"days": ContractTypes.BRING_DAYS,
		"faction": "",
		"est_tier": 0,
		"est_size": 0,
		"posted_day": day(),
		"expires_day": day() + OFFER_DAYS,
	}


## Step 32c: the units of supplies made of a ware the company carries.
func ware_units(ware: String) -> int:
	return supplies.reduce(func(n, e): return n + (int(e["units"]) if Supplies.ware_of(str(e["kind"])) == ware else 0), 0)


## Step 32c: hands over what a "bring" contract asks for (what spoils soonest first); the settlement has it at once, and the
## contract is done. False if the company does not carry enough.
func hand_over(town: Town, contract_id: int) -> bool:
	var c := contract_by_id(contract_id)
	if c.is_empty() or c.get("done", false) or not ContractTypes.is_bring(c) or contract_town(c) != town:
		return false
	var ware := str(c["ware"])
	var left := int(c["units"])
	if ware_units(ware) < left:
		return false
	var mine := supplies.filter(func(e): return Supplies.ware_of(str(e["kind"])) == ware)
	mine.sort_custom(func(a, b): return (int(a["spoils"]) if int(a["spoils"]) >= 0 else 999999) < (int(b["spoils"]) if int(b["spoils"]) >= 0 else 999999))
	for e in mine:
		var take := mini(left, int(e["units"]))
		e["units"] = int(e["units"]) - take
		left -= take
		if left <= 0:
			break
	supplies = supplies.filter(func(e): return int(e["units"]) > 0)
	Trade.receive(town, ware, int(c["units"]))
	town.remember_wares(day())
	c["done"] = true
	c["done_day"] = day()
	add_log("[color=#e0b060]%s[/color]" % tr("Handed over in %s: %s.") % [town.display_name, contract_deed(c)])
	return true


## Step 32c: the news of the road about other settlements that has reached this one (Trade.news_at), as lines for its window, at
## most three (what befell its own, the window says itself).
func road_talk(town: Town) -> Array:
	return Trade.news_at(world, town, day()).filter(func(n): return int(n["town"]) != town.id).slice(0, 3).map(func(n): return Trade.news_text(world, n))


## Step 32c: what the company had not heard yet goes into the journal.
func _hear_news(town: Town) -> void:
	for n in Trade.news_at(world, town, day()).slice(0, 3):
		if not n["told"]:
			n["told"] = true
			Fortunes.heard(world.towns[int(n["town"])], n)  # step 42e
			add_log(tr("They say in %s: %s") % [town.display_name, Trade.news_text(world, n)])


## How many offers a board wants: Town.offer_count(), one more where the company is Trusted or better,
## none where it is Hostile or Hated (Reputation).
func offers_wanted(town: Town) -> int:
	var rep := town_reputation(town)
	if not Reputation.offers_work(rep):
		return 0
	if Glory.max_target_tier(glory, town.kind) < 0:
		return 0
	return town.offer_count(day()) + (1 if Reputation.level(rep) >= Reputation.TRUSTED else 0)


## "p12" for a warband, "l3" for a lair, "d5" for an escort's destination: one offer per target on a board.
func _target_key(d: Dictionary) -> String:
	if d.get("raid") is Town:
		return "r%d" % d["raid"].id
	if ContractTypes.is_bring(d):
		return "w" + str(d.get("ware", ""))
	if ContractTypes.is_defense(d):
		return "r%d" % int(d.get("dest_id", -1))
	if d.get("dest") is Town:
		return "d%d" % d["dest"].id
	if ContractTypes.is_escort(d):
		return "d%d" % int(d.get("dest_id", -1))
	if d.get("lair") is Lair:
		return "l%d" % d["lair"].id
	if d.get("party") is EnemyParty:
		return "p%d" % d["party"].id
	if ContractTypes.targets_lair(d):
		return "l%d" % int(d["lair_id"])
	return "p%d" % int(d.get("party_id", -1))


## The gold a contract against "paid" fighters (BandSize.paid_count) of a strength pays, by its kind, the settlement's standing and the Glory.
func contract_gold(paid: int, tier: int, info: Dictionary, town: Town) -> int:
	return int(round(((90 + 45 * paid + 100 * maxi(0, tier - 1)) * float(info["pay"]) + int(info["bonus"])) * price_factor(town) * Glory.pay_factor(glory)))


## An offer of a kind (ContractTypes) against a warband or a lair; the pay grows with the target's
## size and strength and the kind's pay.
func _make_offer(town: Town, party: EnemyParty, type := "warband", lair: Lair = null) -> Dictionary:
	var town_pos := world.cell_center(town.cell)
	var pos := world.cell_center(lair.cell) if lair != null else party.pos
	var size: int = lair.headcount() if lair != null else party.headcount()
	var paid: int = lair.paid_count() if lair != null else party.paid_count()  # step 44a
	var tier: int = lair.tier if lair != null else party.tier
	var target_id: int = lair.id if lair != null else party.id
	var info: Dictionary = ContractTypes.TYPES.get(type, ContractTypes.TYPES["warband"])
	var leagues := maxi(1, int(round(pos.distance_to(town_pos) / WorldState.TILE / 3.0)))
	# Standing with the settlement changes the pay (Reputation.factor).
	var reward := contract_gold(paid, tier, info, town)
	# The text is written when it is shown (contract_offer_text), in the player's language.
	# Only rumours about its strength and size (see rough_estimate), the same each time it is read.
	var est := rough_estimate(tier, size, hash([target_id, town.id, type]))
	var offer := {
		"id": _new_contract_id(),
		"type": type,
		"party_id": party.id if lair == null else -1,
		"lair_id": lair.id if lair != null else -1,
		"party_name": lair.kind_name() if lair != null else party.display_name,
		"reward": reward,
		"tier": tier,
		"leagues": leagues,
		"direction": _direction_index(pos - town_pos),
		"days": contract_days(leagues) + int(info["extra_days"]),
		"faction": lair.faction() if lair != null else party.faction,
		"est_tier": est["tier_low"],
		"est_size": est["size_band"],
		"posted_day": day(),
		"expires_day": day() + OFFER_DAYS,
	}
	if lair != null:
		offer["lair_kind"] = lair.kind
	match type:
		"bounty":
			offer["chief"] = party.leader.display_name
			offer["chief_class"] = party.chief_class()
		"stolen":
			offer["treasure"] = absi(hash([target_id, town.id, day()])) % ContractTypes.TREASURES.size()
			offer["sale"] = int(reward * ContractTypes.SALE_FACTOR)
		"rescue":
			offer["captives"] = 2 + absi(hash([town.id, target_id])) % 4
	return offer


## Step 30f-3: a village short of gold pays part of a contract in kind (Supplies.IN_KIND_CHANCE, by the "roll" 0-1): a
## share of the pay (IN_KIND_SHARE) in grain and herbs worth as much at their market price, the gold less by it. Never
## an escort (the client pays) nor elsewhere than a village.
func pay_in_kind(town: Town, offer: Dictionary, roll: float) -> void:
	if town.kind != "village" or ContractTypes.is_escort(offer) or offer.has("in_kind") or roll >= Supplies.IN_KIND_CHANCE:
		return
	var cut := roundi(int(offer.get("reward", 0)) * Supplies.IN_KIND_SHARE)
	var goods := {}
	for pair in Supplies.IN_KIND:
		var k := Supplies.kind(str(pair[0]))
		var units := roundi(cut * float(pair[1]) / float(k["price"]) * int(k["units"]))
		if units > 0:
			goods[str(pair[0])] = units
	if goods.is_empty():
		return
	offer["in_kind"] = goods
	offer["reward"] = int(offer["reward"]) - cut


## An offer on a settlement's contract board, in the current language.
## (Saves before version 8 only have the text written when the offer was made.)
func contract_offer_text(town: Town, offer: Dictionary) -> String:
	if not offer.has("leagues"):
		return str(offer.get("text", ""))
	var giver := town.giver_title()
	var reward := int(offer["reward"])
	var name := str(offer["party_name"])
	var est := estimate_text(offer_estimate(offer))
	var leagues := int(offer["leagues"])
	var where := _direction_name(int(offer.get("direction", 0)))
	var text := ""
	match ContractTypes.type_of(offer):
		"hunt":
			text = tr("%s of %s pays %d gold to hunt down %s (%s), last seen some %d leagues to the %s.") % [
				giver, town.display_name, reward, name.to_lower(), est, leagues, where]
		"bounty":
			text = tr("%s of %s puts a price of %d gold on the head of %s, who leads %s (%s), last seen some %d leagues to the %s.") % [
				giver, town.display_name, reward, str(offer.get("chief", "")), name, est, leagues, where]
		"lair":
			text = tr("%s of %s pays %d gold to destroy the %s some %d leagues to the %s (%s).") % [
				giver, town.display_name, reward, name.to_lower(), leagues, where, est]
		"stolen":
			text = tr("%s carried off %s from %s. %s pays %d gold to have it back; the thieves (%s) were last seen some %d leagues to the %s.") % [
				name, ContractTypes.treasure_name(int(offer.get("treasure", 0))), town.display_name, giver, reward, est, leagues, where]
		"rescue":
			text = tr("%s took people from %s. %s pays %d gold to bring them home; they are held by %s (%s), some %d leagues to the %s.") % [
				_capitalized(target_phrase(offer)), town.display_name, giver, reward, target_phrase(offer), est, leagues, where]
		"defense":
			text = tr("%s of %s pays %d gold to defend it: raiders (%s, %s) will fall on it in %d days. Meet them on the road, or wait at the walls with the militia.") % [
				giver, town.display_name, reward, GameData.faction_name(str(offer.get("faction", "bandits"))).to_lower(), est,
				int(offer.get("days", 3))]
		"clear":  # step 32c
			text = tr("%s of %s pays %d gold to drive %s (%s) out of %s, close by.") % [
				giver, town.display_name, reward, name, est, contract_deed(offer)]
		"bring":
			text = tr("%s of %s pays %d gold for %s: the settlement has hardly any left.") % [giver, town.display_name, reward, contract_deed(offer)]
		"caravan":
			text = tr("%s of %s pays %d gold to guard the caravan of %s to %s, some %d leagues to the %s. The road is watched: %s (%s).") % [
				giver, town.display_name, reward, escort_client_text(offer), name, leagues, where,
				GameData.faction_name(str(offer.get("faction", "bandits"))).to_lower(), est]
		"cargo":
			text = tr("%s of %s pays %d gold to carry %s safely to %s, some %d leagues to the %s. Thieves will hear of it; the road is watched: %s (%s).") % [
				giver, town.display_name, reward, escort_client_text(offer), name, leagues, where,
				GameData.faction_name(str(offer.get("faction", "bandits"))).to_lower(), est]
		"escort":
			text = tr("%s of %s pays %d gold to bring %s safely to %s, some %d leagues to the %s. The road is watched: %s (%s).") % [
				giver, town.display_name, reward, escort_client_text(offer), name, leagues, where,
				GameData.faction_name(str(offer.get("faction", "bandits"))).to_lower(), est]
		_:
			text = tr("%s of %s pays %d gold to deal with %s (%s), last seen some %d leagues to the %s.") % [
				giver, town.display_name, reward, name, est, leagues, where]
	var days := int(offer.get("days", contract_days(leagues)))
	if offer.get("in_kind") is Dictionary and not offer["in_kind"].is_empty():  # step 30f-3
		text += " " + tr("On top of the gold, the village pays in kind: %s.") % Supplies.haul_text(offer["in_kind"])
	return "%s %s" % [text, tr("The company would have %d days to do it.") % days]


## The short line under an offer on the board: the rumours and where the target is.
func offer_where_text(offer: Dictionary) -> String:
	if ContractTypes.is_bring(offer):  # step 32c
		return tr("bring it here; the company carries %d") % ware_units(str(offer.get("ware", "")))
	if ContractTypes.type_of(offer) == "clear":
		return tr("%s: %s") % [str(offer["party_name"]), estimate_text(offer_estimate(offer))]
	if ContractTypes.is_defense(offer):
		return tr("%s: %s; they arrive in %d days") % [GameData.faction_name(str(offer.get("faction", "bandits"))),
			estimate_text(offer_estimate(offer)), int(offer.get("days", 3))]
	if ContractTypes.is_escort(offer):
		return tr("to %s, some %d leagues to the %s; the road is watched: %s (%s)") % [str(offer["party_name"]), int(offer["leagues"]),
			_direction_name(int(offer.get("direction", 0))), GameData.faction_name(str(offer.get("faction", "bandits"))).to_lower(),
			estimate_text(offer_estimate(offer))]
	if ContractTypes.targets_lair(offer):
		return tr("%s; some %d leagues to the %s") % [estimate_text(offer_estimate(offer)), int(offer["leagues"]),
			_direction_name(int(offer.get("direction", 0)))]
	return tr("%s; last seen some %d leagues to the %s") % [estimate_text(offer_estimate(offer)), int(offer["leagues"]),
		_direction_name(int(offer.get("direction", 0)))]


## A target's name inside a sentence: "the orc warcamp" for a lair, a warband's name as it is.
func target_phrase(d: Dictionary) -> String:
	if ContractTypes.targets_lair(d):
		return tr("the %s") % str(d.get("party_name", "")).to_lower()
	return str(d.get("party_name", ""))


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1) if text != "" else text


## 0 = east, then counterclockwise in steps of 45 degrees.
static func _direction_index(v: Vector2) -> int:
	return posmod(int(round(rad_to_deg(atan2(-v.y, v.x)) / 45.0)), 8)


## "north", "southeast"... for a direction index (see _direction_index), in the current language.
static func direction_name(index: int) -> String:
	return _direction_name(index)


static func _direction_name(index: int) -> String:
	var names := [Loc.t("east"), Loc.t("northeast"), Loc.t("north"), Loc.t("northwest"), Loc.t("west"),
		Loc.t("southwest"), Loc.t("south"), Loc.t("southeast")]
	return names[posmod(index, 8)]


# ------------------------------------------------------------------ battles

## Step 36d: who keeps watch tonight: whom the captain picked, still in the company; else the freshest, the same all night.
func watchers() -> Array:
	if not _watch_places.is_empty():  # a loaded game's, once its company is there
		watch = _watch_places.filter(func(i): return int(i) >= 0 and int(i) < company.size()).map(func(i): return company[int(i)])
		_watch_places = []
	watch = watch.filter(func(m): return company.has(m) and m.hp > 0)
	if watch_auto and (watch_night != NightWatch.night_of(time_days) or watch.is_empty()):
		return NightWatch.freshest(company, NightWatch.quarter(company.size()))
	return watch


var _watch_places: Array = []


## Step 36d: the captain picks someone for the watch, or sends them to sleep.
func set_on_watch(m: Combatant, on: bool) -> void:
	var now := watchers().duplicate()
	now.erase(m)
	if on:
		now.append(m)
	watch = now
	watch_auto = false


func leave_watch_to_company() -> void:
	watch_auto = true
	watch = []


## Step 36d: the night goes by in camp: the watch is set, and whoever is on it is short of sleep until the next evening. Returns them.
func _keep_watch() -> Array:
	var night := NightWatch.night_of(time_days)
	var up := watchers()
	watch = up
	watch_night = night
	for m in up:
		m.last_watch = night
		m.tired_until = night + 21.0 / 24.0
	return up


## Step 36d: a band has reached the camp at night: {"state": "up" | "asleep", "odds"}. Never asleep when no ambush could be (_may_surprise).
func roll_camp(party: EnemyParty) -> Dictionary:
	var o := NightWatch.odds(where_now(), party.faction, watchers(), company.size())
	if not _may_surprise(party):
		o["spared"] = true
		return {"state": "up", "odds": o}
	return {"state": "up" if rng.randi_range(1, 100) <= int(o["chance"]) else "asleep", "odds": o}


## Step 36d: the chance that "lair" sees the company come, in % (100: it is awake).
func lair_sees(lair: Lair) -> int:
	return NightWatch.lair_sees(lair.faction(), hour(), time_days < lair.on_guard_until)


## Where the company stands, for the chances of an ambush and of the watch: {"ground", "road", "night"}.
func where_now() -> Dictionary:
	var where := {"ground": "field", "road": false, "night": NightWatch.is_night(hour())}
	if world != null:
		var c := world.world_to_cell(world.player_pos)
		where["road"] = world.road.has(c) or world.track.has(c)
		match world.terrain_at(c):
			WorldState.Terrain.FOREST:
				where["ground"] = "forest"
			WorldState.Terrain.HILLS:
				where["ground"] = "hills"
			WorldState.Terrain.SWAMP:
				where["ground"] = "bog"  # step 41d
	return where


## Can "party" take the company by surprise at all? Not in the first days, nor soon after another surprise, nor while it is busy with a cart or
## an attachment, nor near a settlement whose militia comes, nor at the walls it raids.
func _may_surprise(party: EnemyParty) -> bool:
	if party.size == "host" and WorldState.stage(time_days, glory) == 0:
		return false  # step 44a: a host is heard from afar while the land is quiet
	var walls := {}
	_raid_at_walls(walls, party)
	return time_days >= Ambush.FIRST_DAYS and time_days - last_ambush >= Ambush.GAP_DAYS and not party.at_place \
		and cart_under(party) == null and militia_town(world.player_pos) == null and walls.is_empty()


## Step 36c: how likely "party" is to have laid an ambush if it catches the company where it stands now (Ambush.odds; no chance: "base" 0).
func ambush_odds(party: EnemyParty) -> Dictionary:
	return Ambush.odds(where_now(), party.faction, party.tier if _may_surprise(party) else -1, company)


## Step 36c: a band has caught the company: "caught" (ambushed), "seen" (an ambush somebody saw in time) or "" (none was laid), on one
## roll. {"state", "odds"}.
func roll_ambush(party: EnemyParty) -> Dictionary:
	var o := ambush_odds(party)
	if int(o["base"]) <= 0:
		return {"state": "", "odds": o}
	var roll := rng.randi_range(1, 100)
	return {"state": "caught" if roll <= int(o["chance"]) else "seen" if roll <= int(o["base"]) else "", "odds": o}


## Step 36e: why the company cannot lie in wait where it stands ("" = it can).
func ambush_block_reason() -> String:
	if not Ambush.HIDING.has(str(where_now()["ground"])):
		return tr("Only in a forest, in the hills or in a swamp: there has to be something to hide behind.")
	if not escort_contract().is_empty():
		return tr("Not with people or cargo to escort: they cannot lie in wait.")
	if company.size() < 2:
		return tr("One fighter alone is no ambush.")
	return ""


## Step 36e: a band has come near the company lying in wait: does it walk in? {"in", "odds"}.
func roll_laid(party: EnemyParty) -> Dictionary:
	var o := Ambush.laid_odds(where_now(), party.faction, company)
	return {"in": rng.randi_range(1, 100) <= int(o["chance"]), "odds": o}


## "night": the camp's state when it is fought at one (roll_camp). "laid": the company's own ambush (step 36e).
func start_battle(party: EnemyParty, ambushed := false, night := "", laid := false) -> void:
	if not pending_battle.is_empty():
		return
	if ambushed or night != "" or going().is_empty():
		staying = []  # step 44d: no choosing in an ambush, or at night in the camp
	autosave()  # if the game closes mid-fight, it goes back to just before it
	if ambushed or night == "asleep":
		last_ambush = time_days  # step 36c
	var foes := party.fielded()  # step 44a: as many as this company meets
	_count_target(open_contract_against(party.id), foes.size(), party.numbered)
	pending_battle = {
		"party_id": party.id,
		"lair_id": -1,
		"faction": party.faction,
		"party_name": party.display_name,
		"enemies": foes,
		"tier": party.tier,
		"terrain": world.battle_terrain(party.pos),
		"climate": world.battle_climate(party.pos),
		"loot": _roll_gold_loot(foes),
		"battle_seed": rng.randi(),
		"ambush": ambushed,
		"camp": night,
		"laid": laid,
		"stayed": staying.size(),  # step 44d
	}
	_set_valuables(pending_battle)
	_raid_at_walls(pending_battle, party)
	_add_escort(pending_battle)
	_add_cart(pending_battle, party)  # step 32b
	if party.at_place:  # step 32c
		pending_battle["place"] = [party.place_town, party.place_index, party.place_deed]
	_add_militia(pending_battle)
	print("BATTLE: day=%.2f | %s (%s) | enemies=%d | company=%d | allies=%d" % [
		time_days, party.display_name, party.strength_name(), foes.size(), company.size(),
		pending_battle.get("allies", []).size()])
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Step 44a: how many a contract's target had when the company first met it, for the journal's word about the fallen.
func _count_target(c: Dictionary, there: int, numbered: bool) -> void:
	if not c.is_empty() and not numbered:
		c["army_size"] = there


## Attacks a lair: the battle is against its garrison, on a crowded field; winning destroys it
## and wins its hoard on top of the usual loot.
func start_lair_battle(lair: Lair) -> void:
	if not pending_battle.is_empty():
		return
	if going().is_empty():
		staying = []
	autosave()
	var pos := world.cell_center(lair.cell)
	var foes := lair.fielded()  # step 44a
	_count_target(open_contract_at(lair.id), foes.size(), lair.numbered)
	pending_battle = {
		"party_id": -1,
		"lair_id": lair.id,
		"faction": lair.faction(),
		"party_name": tr("the %s") % lair.kind_name().to_lower(),
		"enemies": foes,
		"tier": lair.fight_tier(),  # step 33g: a people's lair fights as the warband it sends
		"terrain": str(Lair.KINDS.get(lair.kind, {}).get("ground", "lair")),  # step 41j: a mill-pond's is its water
		"climate": world.battle_climate(pos),
		"loot": _roll_gold_loot(foes) + LAIR_HOARD * lair.tier * int(Lair.KINDS.get(lair.kind, {}).get("hoard", 1)),  # step 29: the ant hill's gold
		"battle_seed": rng.randi(),
		"stayed": staying.size(),  # step 44d
	}
	if rng.randi_range(1, 100) > lair_sees(lair):  # step 36d
		pending_battle["camp"] = "lair"
	lair.on_guard_until = time_days + NightWatch.ALERT_DAYS
	_set_valuables(pending_battle)
	_add_escort(pending_battle)
	_add_militia(pending_battle)
	print("BATTLE: day=%.2f | %s (lair, %s) | enemies=%d | company=%d | allies=%d" % [
		time_days, lair.kind_name(), lair.strength_name(), foes.size(), company.size(),
		pending_battle.get("allies", []).size()])
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Step 32f: part of what a band carries is not coin: pelts, stolen silver, grave goods ("valuables", Goods.loot).
func _set_valuables(battle: Dictionary) -> void:
	var haul := Goods.loot(str(battle.get("faction", "")), int(battle.get("tier", 0)), int(battle.get("loot", 0)), int(battle.get("battle_seed", 0)))
	battle["loot"] = haul["gold"]
	battle["valuables"] = haul["goods"]


## Gold a lair keeps on top of what its garrison carries, per tier.
const LAIR_HOARD := 60


## The client and the guards of an escort walking with the company fight beside it ("allies": the same
## Combatants, so their wounds stay); the client is the battle's VIP ("vip"), who must live.
func _add_escort(battle: Dictionary) -> void:
	var c := escort_contract()
	var people := escort_people(c)
	if people.is_empty():
		return
	battle["allies"] = people
	battle["vip"] = escort_client(c)


## Step 32b: the cart this warband is robbing, or null.
func cart_under(party: EnemyParty) -> TradeCart:
	if world == null or party == null:
		return null
	for c in world.carts:
		if c.attacker == party.id:
			return c
	return null


## Step 32b: the cart's merchant and guards fight beside a company that comes to help ("cart": TradeCart.id).
func _add_cart(battle: Dictionary, party: EnemyParty) -> void:
	battle["booty"] = party.booty.duplicate()
	var cart := cart_under(party)
	if cart == null:
		return
	var people := cart.people(world)
	battle["cart"] = cart.id
	battle["cart_merchant"] = people[0]
	battle["allies"] = battle.get("allies", []) + people


## Step 32b, after a battle: a cart being robbed is saved when its robbers are gone (its merchant pays, if they live, and
## two settlements hear of it), or lost to them; and what the band had robbed before is the company's.
func _cart_after_battle(battle: Dictionary, outcome: int) -> void:
	var party := world.party_by_id(int(battle.get("party_id", -1)))
	var beaten := party == null and outcome != GameData.Outcome.DEFEAT
	if beaten and outcome == GameData.Outcome.VICTORY:
		var taken := Trade.booty_supplies(battle.get("booty", {}))
		for id in taken:
			gain_supply(id, int(taken[id]))
		var raw := Trade.booty_goods(battle.get("booty", {}))  # step 32f: hides and timber
		gain_goods(raw)
		if not raw.is_empty():
			add_log(tr("Off a cart they had robbed: %s.") % Goods.haul_text(raw))
		if not taken.is_empty():
			add_log(tr("Off a cart they had robbed: %s.") % Supplies.haul_text(taken))
	var cart_id := int(battle.get("cart", -1))
	if cart_id < 0 or cart_id >= world.carts.size():
		return
	var cart: TradeCart = world.carts[cart_id]
	if not beaten:
		if party != null and cart.attacker == party.id:
			Trade.rob(world, cart, party)
			party.leave_carts(time_days)
			add_log("[color=#ff8a70]%s[/color]" % tr("%s made off with everything on %s's cart.") % [party.display_name, cart.merchant])
		return
	cart.attacker = -1
	var home: Town = world.towns[cart.home]
	var other: Town = world.towns[cart.dest]
	var merchant = battle.get("cart_merchant")
	if merchant is Combatant and merchant.hp > 0:
		var reward := roundi((Trade.RESCUE_GOLD + Trade.RESCUE_GOLD_PER_TIER * int(battle.get("tier", 0))) * price_factor(home))
		gold += reward
		add_log("[color=#e0b060]%s[/color]" % tr("%s's cart is saved, and %s hears of it: %d gold for the company.") % [cart.merchant, home.display_name, reward])
	else:
		add_log("[color=#e0b060]%s[/color]" % tr("%s fell beside the cart, but it goes on: %s will remember who came.") % [cart.merchant, home.display_name])
		cart.bury_merchant(world)
	change_reputation(home, Trade.RESCUE_STANDING, 0, "cart_saved")
	change_reputation(other, Trade.RESCUE_STANDING_OTHER, 0, "cart_saved")


## Step 32c, after a battle with a band upon an attachment: if it is gone, the place is saved or free, and its settlement thinks
## better of the company (a contract for it brings its own standing).
func _place_after_battle(battle: Dictionary) -> void:
	var at: Array = battle.get("place", [])
	if at.size() < 3 or world.party_by_id(int(battle.get("party_id", -1))) != null:
		return
	var town: Town = world.towns[int(at[0])]
	var a: Dictionary = town.attachments[int(at[1])]
	a.erase("held_by")
	var place := Attachments.place_name(str(a["id"]))
	if str(at[2]) == "burn":
		add_log("[color=#e0b060]%s[/color]" % tr("The fire is out: %s, by %s, is saved.") % [place, town.display_name])
	else:
		add_log("[color=#e0b060]%s[/color]" % tr("%s, by %s, is free: its people go back to work.") % [place, town.display_name])
	if open_contract_against(int(battle.get("party_id", -1))).is_empty():
		change_reputation(town, Trade.SAVED_STANDING, 0, "place_saved")
		Fortunes.note(town, "saved")  # step 42e


## Step 32b: the merchants' carts go on, and those of a caravan contract that came to nothing are lost.
func _move_carts(dd: float) -> void:
	for c in world.carts:
		if c.contract >= 0 and contract_by_id(c.contract).is_empty():
			Trade.lose(world, c, day())
	Trade.move_carts(world, dd, day())


## How near the company must be, in tiles, to see what befalls a cart on the road.
const CART_NEWS_TILES := 9.0


## Step 32b: what has just befallen the carts the company can see (the map asks at each step): written in the journal. Returns
## the last line, for a hint on the screen.
func tell_cart_news() -> String:
	var said := ""
	for n in world.cart_news:
		if world.player_pos.distance_to(n["pos"]) > CART_NEWS_TILES * WorldState.TILE:
			continue
		var from := world.player_pos.direction_to(n["pos"])
		if n.has("place"):  # step 32c
			var place := Attachments.place_name(str(n["place"]))
			var town: String = world.towns[int(n["town"])].display_name
			match str(n["what"]):
				"burning":
					said = tr("Smoke over %s, by %s, to the %s: %s set fire to it! Hurry, and it can be saved.") % [place, town, direction_name(_direction_index(from)), n["party"]]
				"burnt":
					said = tr("%s, by %s, has burnt down.") % [place, town]
				"held":
					said = tr("%s, by %s, to the %s, has fallen into the hands of %s.") % [place, town, direction_name(_direction_index(from)), n["party"]]
			for told in world.news:
				if told["place"] == n["place"] and int(told["town"]) == int(n["town"]):
					told["told"] = true
			add_log("[color=#e0b060]%s[/color]" % said)
			continue
		var cart: TradeCart = world.carts[int(n["cart"])]
		match str(n["what"]):
			"attacked":
				said = tr("%s fell upon %s's cart, to the %s! Hurry, and it can be saved.") % [n["party"], cart.merchant, direction_name(_direction_index(from))]
			"robbed":
				said = tr("%s robbed %s's cart.") % [n["party"], cart.merchant]
			"driven_off":
				said = tr("The guards of %s's cart drove off %s.") % [cart.merchant, n["party"]]
		add_log("[color=#e0b060]%s[/color]" % said)
	world.cart_news.clear()
	return said


## A settlement that likes the company sends its militia to a fight near its walls (see Allies and
## militia_town): their races are its people's, rolled from the battle's seed (the campaign's dice
## do not move).
func _add_militia(battle: Dictionary) -> void:
	var town := militia_town(world.player_pos)
	var defended := int(battle.get("defended_id", -1))
	if defended >= 0 and defended < world.towns.size():
		town = world.towns[defended]  # its own walls: its people fight whatever they think of the company
	if town == null:
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([int(battle.get("battle_seed", 0)), "militia"])
	var militia := Allies.militia_for(town, dice)
	battle["allies"] = battle.get("allies", []) + militia
	battle["militia_count"] = militia.size()
	battle["allies_kind"] = Allies.militia_kind(town.kind)
	battle["allies_from"] = town.display_name


## The settlement whose militia would fight beside the company at "pos": the nearest one within
## Allies.MILITIA_RANGE leagues (a league is three map cells) where the company is Liked or better
## (Reputation.LIKED), or null.
func militia_town(pos: Vector2) -> Town:
	if world == null:
		return null
	var best: Town = null
	var best_dist := Allies.MILITIA_RANGE * 3.0 * WorldState.TILE
	for t in world.towns:
		var town: Town = t
		var d := world.cell_center(town.cell).distance_to(pos)
		if d <= best_dist and Reputation.level(town_reputation(town)) >= Reputation.LIKED:
			best = town
			best_dist = d
	return best


## Gold the enemies leave behind (each class has an average; beasts leave pelts and trophies).
func _roll_gold_loot(classes: Array) -> int:
	var loot := 0
	for kit_id in classes:
		var base: int = GameData.KITS[kit_id].get("loot", 15)
		loot += base + rng.randi_range(0, int(base * 0.5))
	return loot


## Days without encounters after retreating (so the company can get away from the warband).
const RETREAT_GRACE := 0.5


## The enemies who are left after a battle the company did not win hold their lair, or stop a while where they stand; with none left, they are gone.
func _they_hold(report: Dictionary, lair_id: int, party_id: int) -> void:
	var left: Array = report.get("enemies_left", []).filter(func(id): return GameData.KITS.has(str(id)))
	var lair := world.lair_by_id(lair_id)
	if lair != null:
		if left.is_empty():
			world.remove_lair(lair_id)
			_lair_destroyed(lair)
		else:
			lair.left_with(left)  # (the fallen are not replaced)
	var party := world.party_by_id(party_id)
	if party != null:
		if left.is_empty():
			world.remove_party(party_id)
		else:
			party.left_with(left)
			party.mode = EnemyParty.Mode.IDLE
			party.idle_left = 0.6
			party.path = []


## Called by the battle when the player goes back to the map. "outcome": GameData.Outcome.
## "report" may bring: "items" (gear collected), "promoted" (who leveled up),
## "injured" (who fell and survived wounded) and "enemies_left" (classes of the enemies who
## got away alive; on a retreat, the warband stays on the map with only them) and "allies_fallen"
## (how many of the allies fell).
## "go_to_map" = false only in the automated tests.
func finish_battle(outcome: int, report: Dictionary = {}, go_to_map := true) -> void:
	if pending_battle.has("bout"):  # step 42f
		Pit.finish(outcome == GameData.Outcome.VICTORY, report.get("promoted", []))
		if go_to_map:
			get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)
		return
	var items: Array = report.get("items", [])
	var promoted: Array = report.get("promoted", [])
	var injured: Array = report.get("injured", [])
	var fallen: Array = []
	var guards := staying  # step 44d
	staying = []
	_animals_after_battle(report.get("animals", []))  # step 43a: before the dead are gone
	if report.get("caught") is Combatant:
		Taming.put_in(report["caught"])  # step 43d
	for m in company.duplicate():
		var merc: Combatant = m
		if merc.hp <= 0:
			fallen.append(merc.display_name)
			Comforts.remember(merc.display_name)  # step 42c
			rest_pets(merc)  # step 43a
			company.erase(merc)
	for m in company:
		if not guards.has(m):
			m.blessed = 0  # step 42c: it was for this one
	var party_id: int = pending_battle.get("party_id", -1)
	var lair_id: int = pending_battle.get("lair_id", -1)
	var party_name: String = pending_battle.get("party_name", tr("the warband"))
	encounter_grace = 0.2
	var bounty := int(report.get("bounty", 0))  # step 18g: Paid by the head
	if bounty > 0 and outcome != GameData.Outcome.DEFEAT:
		gold += bounty
		add_log(tr("Paid by the head: %d gold.") % bounty)
	match outcome:
		GameData.Outcome.VICTORY:
			battles_won += 1
			if lair_id < 0:
				var fame := Glory.VICTORY + Glory.VICTORY_PER_TIER * int(pending_battle.get("tier", 1))
				if pending_battle.get("ambush", false):  # step 36c: a third more
					fame = roundi(fame * Glory.AMBUSH_SHARE)
					add_log(tr("They ambushed the company and lost: the tale is worth %d Glory.") % fame)
				add_glory(fame)
			var loot: int = pending_battle.get("loot", 0)
			gold += loot
			world.remove_party(party_id)
			if not pending_battle.has("chudo"):  # (step 46d: its own words)
				add_log(tr("Victory against %s! Loot: %d gold.") % [party_name, loot])
			take_battle_supplies(str(pending_battle.get("faction", "")), (pending_battle.get("enemies", []) as Array).size())  # step 30f-1
			var finds: Dictionary = pending_battle.get("valuables", {})  # step 32f
			gain_goods(finds)
			if not finds.is_empty():
				add_log(tr("Among what they carried: %s.") % Goods.haul_text(finds))
			var lair := world.lair_by_id(lair_id)
			if lair != null:
				world.remove_lair(lair_id)
				_lair_destroyed(lair)
				add_log("[color=#e0b060]%s[/color]" % tr("The %s is destroyed!") % lair.kind_name().to_lower())
				if not company.is_empty():
					Taming.litter(lair)  # step 43d
				var hoard := lair_hoard(lair, rng)  # step 23c
				if hoard != "":
					items.append(hoard)
					add_log("[color=#e0b060]%s[/color]" % tr("In the lair's hoard: %s!") % GameData.item_name(hoard))
			if not items.is_empty():
				stash_loot(items)  # step 20a-1: worn
				var names: Array = items.map(func(id): return GameData.item_name(id))
				add_log(tr("Items collected: %s.") % ", ".join(names))
		GameData.Outcome.RETREAT:
			_they_hold(report, lair_id, party_id)
			add_log("[color=#e0b060]%s[/color]" % tr("The company retreated from %s.") % party_name)
			encounter_grace = RETREAT_GRACE
			lose_beasts_in_retreat()
		GameData.Outcome.DEFEAT when not company.is_empty():  # step 44d: whoever guarded the camp is all that is left
			_they_hold(report, lair_id, party_id)
			add_log("[color=#ff8a70]%s[/color]" % tr("Nobody who went to fight %s came back. Those who guarded the camp carry on.") % party_name)
			encounter_grace = RETREAT_GRACE
	_cart_after_battle(pending_battle, outcome)  # step 32b
	_place_after_battle(pending_battle)  # step 32c
	# A contract's target is gone: the warband beaten, or every one of it fell before the company
	# withdrew; the lair destroyed. A bounty only needs its chief dead, even if the rest got away.
	if outcome != GameData.Outcome.DEFEAT:
		var against_band := open_contract_against(party_id)
		if not against_band.is_empty() and (world.party_by_id(party_id) == null or _chief_fell(against_band, report)):
			_fulfil_contract(against_band)
		var against_lair := open_contract_at(lair_id)
		if not against_lair.is_empty() and world.lair_by_id(lair_id) == null:
			_fulfil_contract(against_lair)
	for m in company:
		if promoted.has(m.display_name):
			add_log("[color=#e0b060]%s[/color]" % tr("%s reached level %d! Open the Company [I] to choose what to improve.") % [
				m.display_name, m.level])
		if injured.has(m.display_name):
			add_log("[color=#ff8a70]%s[/color]" % Loc.tg("%s fell, but was carried off alive: %s.", m.is_female()) % [m.display_name, m.injury_names()])
	if not fallen.is_empty() or not injured.is_empty():
		Tips.happened["fallen"] = true  # step 39c
	if not fallen.is_empty():
		add_log("[color=#ff8a70]%s[/color]" % tr("Killed in battle: %s.") % ", ".join(fallen))
	_battle_mood(outcome, fallen.size(), injured, promoted, lair_id >= 0 or int(pending_battle.get("tier", 1)) >= 2,
		report.get("kills", {}), guards)
	# Step 22a: the Grudge-keepers remember who hurt them.
	var hurt: Array = report.get("hurt", [])
	var faction := str(pending_battle.get("faction", ""))
	if faction != "":
		for m in company:
			if hurt.has(m.display_name):
				m.grudge = faction
	# The allies who fell: an escort's people (the same Combatants, still in the contract) and the militia.
	var escort_fallen := 0
	for a in pending_battle.get("allies", []):
		if a is Combatant and a.hp <= 0 and not a.is_object():
			escort_fallen += 1
	var militia_fallen := int(report.get("allies_fallen", 0)) - escort_fallen
	var allies_from := str(pending_battle.get("allies_from", ""))
	if militia_fallen > 0 and allies_from != "":
		add_log(Allies.losses_text(str(pending_battle.get("allies_kind", "")), allies_from, militia_fallen))
	# A cargo's wagon in a battle the company did not win is left behind.
	var vip = pending_battle.get("vip")
	_escorts_after_battle(outcome != GameData.Outcome.VICTORY and vip is Combatant and vip.is_object())
	if pending_battle.has("chudo") and not company.is_empty():
		Kalinov.after_battle(outcome == GameData.Outcome.VICTORY)  # step 46d
	if company.is_empty():
		game_over = true
		add_log("[color=#ff8a70]%s[/color]" % tr("The company was wiped out by %s.") % party_name)
	elif outcome == GameData.Outcome.VICTORY:
		# An event on the field (step 15b): it opens when the map comes back.
		var enemies: Array = pending_battle.get("enemies", [])
		roll_place_event("battle", {"faction": str(pending_battle.get("faction", "")), "loot": int(pending_battle.get("loot", 0)),
			"chief": enemies.any(func(k): return bool(GameData.KITS.get(str(k), {}).get("leader", false))),
			"fallen": fallen.duplicate(), "injured": injured.size()})
	pending_battle = {}
	autosave()
	var top_level := 0
	for m in company:
		top_level = maxi(top_level, m.level)
	print("POST-BATTLE: result=%s | gold=%d | company=%d | day=%.2f | items=%d | stash=%d | max_level=%d | leveled=%d | injured=%d | dead=%d" % [
		["VICTORY", "RETREAT", "DEFEAT"][outcome], gold, company.size(), time_days, items.size(), stash.size(),
		top_level, promoted.size(), injured.size(), fallen.size()])
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)


# ------------------------------------------------------------------ saving and loading

## Saving is only possible on the world map, with the company alive and out of battle.
func can_save() -> bool:
	return world != null and not borrowed and not game_over and pending_battle.is_empty()


func save_game(slot: String) -> bool:
	if not can_save():
		return false
	var data := to_save_dict()
	data["meta"] = _save_meta()
	return SaveSystem.write(slot, data)


func autosave() -> void:
	if can_save():
		save_game(SaveSystem.AUTOSAVE)


## Loads a save and (by default) opens the world map. If the save is broken,
## returns false and leaves the current campaign untouched.
func load_game(slot: String, go_to_map := true) -> bool:
	var data := SaveSystem.read(slot)
	if data.is_empty() or not apply_save_dict(data):
		return false
	borrowed = false
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)
	return true


## Snapshot of the whole campaign, ready to become JSON.
func to_save_dict(with_world := true) -> Dictionary:
	var members: Array = []
	for m in company:
		members.append(m.to_dict())
	return {
		# The random state goes along: after loading, "chance" carries on from where it stopped.
		# It goes as text because JSON would lose precision on such big numbers.
		"rng_seed": str(rng.seed),
		"rng_state": str(rng.state),
		"world": world.to_dict() if with_world else {},
		"company": members,
		"players": players.duplicate(),  # step 40a (version 66)
		"gold": gold,
		"time_days": time_days,
		"contracts": contracts.map(_contract_to_save),
		"next_contract_id": next_contract_id,
		"reputation_events": reputation_events.duplicate(true),
		"reputation": {"towns": _keys_to_text(town_rep), "houses": _keys_to_text(house_rep)},
		"log_lines": log_lines.duplicate(),
		"encounter_grace": encounter_grace,
		"battles_won": battles_won,
		"last_town_day": last_town_day,
		"event_days": event_days.duplicate(),
		"days_since_event": days_since_event,
		"event_rng_seed": str(event_rng.seed),
		"event_rng_state": str(event_rng.state),
		"away": away.map(func(a): return {"member": a["member"].to_dict(), "back": a["back"], "why": a["why"], "mood": a["mood"],
			"due": bool(a.get("due", false)), "left": int(a.get("left", int(a["back"]))), "xp": int(a.get("xp", 0))}),
		"kept": kept.map(func(k): return {"member": k["member"].to_dict(), "day": k["day"]}),
		"town_visits": _keys_to_text(town_visits),
		"flags": flags.duplicate(),
		"kalinov": kalinov.duplicate(),  # step 46d (version 82)
		"found_uniques": found_uniques.duplicate(),  # step 23c (version 45)
		"event_people": event_people.duplicate(true),
		"glory": glory,
		"stash": stash.duplicate(),
		"stash_wear": stash_wear.duplicate(true),  # step 20a-1 (version 41)
		"supplies": supplies.duplicate(true),  # step 30a (version 51)
		"food_log": food_log.duplicate(true),  # step 30b (version 52)
		"food_warning": food_warning,
		"beasts": beasts.duplicate(),
		"pets": Pets.to_list(pets),  # step 43a (version 69)
		"cage": Taming.cage_to_dict(),  # step 43d (version 75)
		"young": Taming.young_to_list(),
		"danced": _keys_to_text(danced),
		"gate_days": _keys_to_text(gate_days),  # step 43e (version 76)
		"stare_days": _keys_to_text(stare_days),
		"kit": kit.duplicate(),
		"goods": goods.duplicate(),
		"last_ambush": last_ambush,  # step 36c (version 63)
		"unmourned": unmourned.duplicate(true),  # step 42c (version 73)
		"bathed_day": bathed_day,
		"watch": [] if watch_auto else watch.map(func(m): return company.find(m)),  # step 36d (version 64)
		"watch_auto": watch_auto,
		"watch_night": watch_night,
	}


## "with_world": false keeps the world that is open and reads only the rest (step 40e).
func apply_save_dict(d: Dictionary, with_world := true) -> bool:
	var world_data = d.get("world")
	if with_world and not world_data is Dictionary:
		return false
	var new_world := WorldState.from_dict(world_data) if with_world else world
	if new_world == null:
		return false
	var new_company: Array = []
	for md in d.get("company", []):
		if md is Dictionary:
			var merc := Combatant.from_dict(md)
			if merc != null:
				new_company.append(merc)
	# From here on the data has been validated: the current campaign can be replaced.
	world = new_world
	company = new_company
	var meta = d.get("meta")
	if meta is Dictionary and int(meta.get("version", SaveSystem.SAVE_VERSION)) < 31:
		for m in company:  # step 22a: saves before version 31 knew nobody's home; where the company is now
			if m.home_region < 0:
				m.home_region = region_here()
	if meta is Dictionary and int(meta.get("version", SaveSystem.SAVE_VERSION)) < 47:
		for m in company:  # step 23h-2: before version 47 bows needed nothing; each archer gets the plain quiver
			m.supply_ammo()
	rng.seed = str(d.get("rng_seed", "0")).to_int()  # the seed must come before the state
	rng.state = str(d.get("rng_state", "0")).to_int()
	gold = int(d.get("gold", 0))
	time_days = float(d.get("time_days", 1.25))
	# Saves before version 12 held one contract at most ("contract").
	var saved_contracts: Array = d.get("contracts") if d.get("contracts") is Array else [d.get("contract")]
	next_contract_id = maxi(1, int(d.get("next_contract_id", 1)))
	contracts = []
	for sc in saved_contracts:
		var c := SaveSystem.clean_offer(sc)
		if c.has("signature"):  # step 28b: JSON gives back numbers as floats
			c["signature"] = SignaturePad.strokes_to_save(SignaturePad.from_save(c["signature"]))
		if not c.is_empty():
			next_contract_id = maxi(next_contract_id, int(c.get("id", 0)) + 1)
			contracts.append(c)
	for t in world.towns:
		for o in t.contract_offers:
			next_contract_id = maxi(next_contract_id, int(o.get("id", 0)) + 1)
	for c in contracts:
		_upgrade_contract(c)
	# An escort whose client cannot be read is dropped (the client is gone).
	contracts = contracts.filter(_load_escort)
	reputation_events = []
	for e in d.get("reputation_events", []):
		if e is Dictionary:
			reputation_events.append(SaveSystem.clean_offer(e))
	_load_reputation(d)
	log_lines.clear()
	for line in d.get("log_lines", []):
		log_lines.append(str(line))
	pending_battle = {}
	encounter_grace = float(d.get("encounter_grace", 0.0))
	battles_won = int(d.get("battles_won", 0))
	Tips.happened = {}  # step 39c
	# Saves before version 25 had no mood: as if the company had just left a settlement.
	last_town_day = int(d.get("last_town_day", day()))
	# Saves before version 26 had no events: none came yet, and their dice start from the campaign's.
	event_now = {}
	event_days = {}
	var saved_days = d.get("event_days", {})
	if saved_days is Dictionary:
		for id in saved_days:
			if Events.EVENTS.has(str(id)):
				event_days[str(id)] = int(saved_days[id])
	days_since_event = float(d.get("days_since_event", 0.0))
	if d.has("event_rng_state"):
		event_rng.seed = str(d.get("event_rng_seed", "0")).to_int()
		event_rng.state = str(d.get("event_rng_state", "0")).to_int()
	else:
		event_rng.seed = hash([rng.seed, "events"])
	# Saves before version 27 had nobody away, no visits counted (a settlement counts as visited before once it is
	# entered twice after loading), no flags and no once-each event yet.
	away = []
	for a in d.get("away", []):
		if a is Dictionary and a.get("member") is Dictionary:
			var m := Combatant.from_dict(a["member"])
			if m != null:
				away.append({"member": m, "back": int(a.get("back", day())), "why": str(a.get("why", "")),
					"mood": int(a.get("mood", Mood.START)), "due": bool(a.get("due", false)),
					"left": int(a.get("left", int(a.get("back", day())) - 20)), "xp": int(a.get("xp", 0))})
				if meta is Dictionary and int(meta.get("version", SaveSystem.SAVE_VERSION)) < 47:
					m.supply_ammo()  # step 23h-2, as the company's above
	# Saves before version 28 kept no deserters (step 15d).
	kept = []
	for k in d.get("kept", []):
		if k is Dictionary and k.get("member") is Dictionary:
			var m := Combatant.from_dict(k["member"])
			if m != null:
				kept.append({"member": m, "day": int(k.get("day", day()))})
	# Step 40a (version 66): who plays it; an older save is played alone, and every fighter must be somebody's.
	players = Players.clean(d.get("players"))
	for m in company + away.map(func(a): return a["member"]) + kept.map(func(k): return k["member"]):
		m.player = clampi(m.player, 0, maxi(0, players.size() - 1))
	town_visits = {}
	var saved_visits = d.get("town_visits", null)
	if saved_visits is Dictionary:
		for k in saved_visits:
			town_visits[int(k)] = int(saved_visits[k])
	found_uniques = []  # step 23c: older saves found none
	for id in d.get("found_uniques", []):
		if GameData.is_unique(str(id)):
			found_uniques.append(str(id))
	flags = {}
	var saved_flags = d.get("flags", {})
	if saved_flags is Dictionary:
		for k in saved_flags:
			flags[str(k)] = int(saved_flags[k])
	event_people = {}
	var saved_people = d.get("event_people", {})
	if saved_people is Dictionary:
		for id in saved_people:
			if Events.EVENTS.has(str(id)) and saved_people[id] is Array:
				event_people[str(id)] = saved_people[id].map(func(n): return str(n))
	# Saves before version 15 had no Glory: some for each battle won.
	glory = maxi(0, int(d.get("glory", battles_won * 3)))
	stash.clear()
	for item_id in d.get("stash", []):
		if GameData.item_slot(str(item_id)) != "":
			stash.append(str(item_id))
	stash_wear = {}  # step 20a-1 (version 41; older saves: everything whole)
	var saved_wear = d.get("stash_wear", {})
	if saved_wear is Dictionary:
		for id in saved_wear:
			if saved_wear[id] is Array:
				stash_wear[str(id)] = saved_wear[id].map(func(n): return int(n)).filter(func(n): return n > 0)
	_tidy_stash_wear()
	if meta is Dictionary and int(meta.get("version", SaveSystem.SAVE_VERSION)) < 55:
		_scale_old_armor_wear()  # step 33b-1
	for m in company:
		_store_misfits(m)
	# Step 30a (version 51): the supplies; an older save's company is given what a new one sets out with.
	supplies = []
	if d.get("supplies") is Array:
		for e in d["supplies"]:
			var entry := Supplies.clean(e)
			if not entry.is_empty():
				supplies.append(entry)
	elif meta is Dictionary and int(meta.get("version", SaveSystem.SAVE_VERSION)) < 51:
		start_supplies()
	# Step 30b (version 52): the last nights' kinds of food and the warnings given; older saves start afresh.
	food_log = []
	if d.get("food_log") is Array:
		for night in d["food_log"]:
			if night is Array:
				food_log.append(night.map(func(k): return str(k)).filter(func(k): return Supplies.is_kind(k)))
	food_warning = clampi(int(d.get("food_warning", 0)), 0, 2)
	medicine_owed = 0.0
	goods = Goods.clean(d.get("goods"))  # step 32f (save version 62)
	last_ambush = float(d.get("last_ambush", -100.0))
	kalinov = Kalinov.clean(d.get("kalinov"), world)  # step 46d (save version 82)
	unmourned = Comforts.names_from(d.get("unmourned"))  # step 42c
	bathed_day = int(d.get("bathed_day", 0))
	watch_auto = bool(d.get("watch_auto", true))  # step 36d (save version 64)
	watch_night = int(d.get("watch_night", -1))
	_watch_places = d.get("watch", [])
	kit = []
	for id in d.get("kit", []):  # step 32d (save version 61)
		if Gifts.KIT.has(str(id)) and not kit.has(str(id)):
			kit.append(str(id))
	pets = Pets.from_list(d.get("pets"))  # step 43a (version 69); older saves have none
	cage = Taming.cage_from(d.get("cage"))  # step 43d (version 75)
	young = Taming.young_from(d.get("young"))
	danced = _days_from(d.get("danced"))
	gate_days = _days_from(d.get("gate_days"))  # step 43e (version 76)
	stare_days = _days_from(d.get("stare_days"))
	beasts = []
	for id in d.get("beasts", []):  # step 30e (save version 53)
		if Supplies.BEASTS.has(str(id)) and not beasts.has(str(id)):
			beasts.append(str(id))
	for m in company:  # step 18d: a second weapon whose skill is gone (the tree was reworked since) waits in the stash
		if m.has_two_weapons() and not m.can_hold_second():
			stash.append(m.unequip("left_hand"))
	game_over = company.is_empty()
	update_season()  # step 31a: the snow of the day loaded
	return true


## A contract as saved: an escort's client and guards (Combatants) as dictionaries.
static func _contract_to_save(c: Dictionary) -> Dictionary:
	var d: Dictionary = {}
	for key in c:
		d[key] = c[key]
	if c.get("client") is Combatant:
		d["client"] = c["client"].to_dict()
	if c.get("guards") is Array:
		d["guards"] = c["guards"].map(func(g): return g.to_dict() if g is Combatant else g)
	return d.duplicate(true)


## A loaded escort gets its client and guards back as Combatants; false if the client is unreadable.
## Other contracts pass as they are.
static func _load_escort(c: Dictionary) -> bool:
	if not ContractTypes.is_escort(c):
		return true
	var client: Combatant = Combatant.from_dict(c["client"]) if c.get("client") is Dictionary else null
	if client == null:
		return false
	c["client"] = client
	var guards: Array = []
	for g in c.get("guards", []):
		var guard: Combatant = Combatant.from_dict(g) if g is Dictionary else null
		if guard != null:
			guards.append(guard)
	c["guards"] = guards
	return true


## Summary shown on the load screens (not used to rebuild the campaign).
func _save_meta() -> Dictionary:
	var now := Time.get_datetime_dict_from_system()
	var n := company.size()
	return {
		"version": SaveSystem.SAVE_VERSION,
		"saved_unix": Time.get_unix_time_from_system(),
		"saved_text": "%04d-%02d-%02d %02d:%02d" % [now["year"], now["month"], now["day"], now["hour"], now["minute"]],
		# The raw numbers let the load screens write the summary in the player's language.
		"day": day(),
		"gold": gold,
		"members": n,
		"summary": SaveSystem.summary_text(day(), gold, n),
		"leader": company[0].display_name if n > 0 else "",
	}


## Goes back to the main menu (saving first).
func leave_to_menu() -> void:
	autosave()
	net.close()  # step 40d: whoever plays along is told
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)
	# Only after the scene change: until then the map may still draw one more frame.
	clear_campaign.call_deferred()


func clear_campaign() -> void:
	world = null
	back_in_town = -1
	Pit.last_word = ""
	staying = []
	left_out = []
	borrowed = false
	company.clear()
	players = []
	pending_battle = {}


func quit_game() -> void:
	autosave()
	get_tree().quit()


func _notification(what: int) -> void:
	# Closing the window with the "X" also saves.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()


# ------------------------------------------------------------------ debugging

func _take_screenshot_later() -> void:
	await get_tree().create_timer(screenshot_delay, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(screenshot_path)
	print("Screenshot saved to: ", screenshot_path)
	get_tree().quit()


func _quit_with_summary() -> void:
	print("SUMMARY: day=%.2f | gold=%d | company=%d | victories=%d | game_over=%s" % [
		time_days, gold, company.size(), battles_won, game_over])
	get_tree().quit()

# ------------------------------------------------------------------ step 23c: named pieces

## A named piece not found yet in this campaign (and not held by the company), of one of these slots ([] = any), or "".
## "maker" (step 23f): "*" any; otherwise only the named pieces of that maker (an orc chief carries an orc's, never a man's).
func pick_unique(dice: RandomNumberGenerator, slots: Array = [], ranged := -1, maker := "*") -> String:
	var held := stash.duplicate()
	for m in company:
		for slot in GameData.GEAR_SLOTS:
			held.append(m.gear(slot))
		held.append_array(m.bag_ids())  # step 23h-1
	var pool: Array = []
	for id in GameData.unique_ids():
		if found_uniques.has(id) or held.has(id) or GameData.item(id).get("tale", false):  # (step 46d: a tale's own piece comes only of it)
			continue
		var slot := GameData.item_slot(id)
		if not slots.is_empty() and not slots.has(slot):
			continue
		if GameData.is_centaur_gear(id) and not company.any(func(m): return m.has_slot(slot)):
			continue  # step 45a: a hoard holds one only for a company that has a centaur
		if ranged >= 0 and slot == "right_hand" and bool(GameData.item(id).get("ranged", false)) != (ranged == 1):
			continue  # a bow only for a bowman
		if maker != "*" and str(GameData.item(id).get("faction", "")) != maker:
			continue
		pool.append(id)
	return "" if pool.is_empty() else str(pool[dice.randi() % pool.size()])


## The named piece in a destroyed lair's hoard: one for a deadly or legendary lair (while any is left to find), else "".
func lair_hoard(lair: Lair, dice: RandomNumberGenerator) -> String:
	if lair == null or lair.tier < UNIQUE_MIN_TIER:
		return ""
	return pick_unique(dice)


func mark_unique_found(id: String) -> void:
	if GameData.is_unique(id) and not found_uniques.has(id):
		found_uniques.append(id)
