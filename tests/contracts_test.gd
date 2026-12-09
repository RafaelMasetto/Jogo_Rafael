extends Node
## Automated test of the company's contract: the offer and the days it allows, taking it, the
## warband it is after (and how many of it fell in a retreat), fulfilling it, getting paid,
## running out of time, a warband that vanishes, saves (and older contracts without a deadline),
## the rumours about the warband and the words for how many enemies there are (never a number)
## and the contract window (QuestView) in each state, in English and Portuguese.
##
## Run (uses a separate save folder, never the real saves; not at the same time as save_roundtrip,
## progression_test or combat_test, which use the same folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/contracts_test.tscn
## With "-- --showcase", leaves two campaigns in user://saves_teste for screenshots of the window
## (--load=slot_1 --open-menu=quest --save-dir=user://saves_teste): slot 1, a contract whose warband
## lost fighters in a retreat; slot 2, a fulfilled contract waiting for its pay.

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)  # the checks read English texts
	_test_offer_and_accept()
	_test_texts()
	_test_estimates()
	_test_retreat_and_victory()
	_test_wiped_in_retreat()
	_test_deadline()
	_test_vanished_target()
	_test_saves()
	_test_window()
	if OS.get_cmdline_user_args().has("--showcase"):
		_make_showcase()
	Loc.set_language("en", false)
	if _failures.is_empty():
		print("CONTRACTS TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("CONTRACTS TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


## A new campaign, with the starting settlement visited (so its board has an offer). Plenty of gold,
## so wages never make anyone desert while days go by.
func _start(seed_value: int) -> Town:
	Game.debug_seed = seed_value
	Game.new_campaign()
	Game.gold = 100000
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	return town


## The battle against the contract's warband ends: "left" = the classes still standing (a retreat).
func _fight_target(outcome: int, left: Array = []) -> void:
	var target := Game.contract_target()
	Game.pending_battle = {"party_id": target.id, "lair_id": -1, "party_name": target.display_name, "loot": 0}
	Game.finish_battle(outcome, {"enemies_left": left}, false)


func _last_log(lines: int) -> String:
	var n := Game.log_lines.size()
	return "\n".join(Game.log_lines.slice(maxi(0, n - lines), n))


# ------------------------------------------------------------------ the offer and taking it

func _test_offer_and_accept() -> void:
	var town := _start(31)
	var offer := town.contract_offer
	_check(not offer.is_empty(), "the starting settlement offers a contract")
	if offer.is_empty():
		return
	var days := int(offer.get("days", 0))
	_check(days >= Game.CONTRACT_MIN_DAYS and days <= Game.CONTRACT_MAX_DAYS, "the offer allows 4 to 10 days (%d)" % days)
	_check(days == Game.contract_days(int(offer["leagues"])), "the days follow the distance to the warband")
	_check(Game.contract_days(0) == Game.CONTRACT_MIN_DAYS and Game.contract_days(100) == Game.CONTRACT_MAX_DAYS,
		"a contract allows between CONTRACT_MIN_DAYS and CONTRACT_MAX_DAYS")
	_check(Game.contract_days(10) > Game.contract_days(2), "a farther warband allows more days")
	_check(Game.contract_offer_text(town).contains("%d days" % days), "the board says how many days: %s" % Game.contract_offer_text(town))
	var target := Game.world.party_by_id(int(offer["party_id"]))
	_check(target != null and str(offer.get("faction", "")) == target.faction, "the offer names the warband's faction")
	_check(Game.contract_status() == "No contract", "the top bar without a contract")
	_check(Game.contract_target() == null and Game.contract_town() == null and Game.contract_days_left() == -1,
		"no target, giver or days without a contract")

	Game.accept_contract(town)
	var c := Game.contract
	_check(not c.is_empty() and town.contract_offer.is_empty(), "taken: the board is empty now")
	_check(int(c.get("town_id", -1)) == town.id and c.get("town") == town.display_name, "the giver is recorded")
	_check(int(c.get("accepted_day", -1)) == Game.day(), "the day it was taken")
	_check(int(c.get("due_day", -1)) == Game.day() + days, "the deadline: today + the days allowed")
	_check(target != null and int(c.get("army_size", -1)) == target.army.size(), "the warband's size when taken")
	_check(Game.contract_target() == target, "contract_target() is the warband")
	_check(Game.contract_town() == town, "contract_town() is the giver")
	_check(Game.contract_days_left() == days, "days left on the first day")
	_check(Game.contract_status().contains("%d days left" % days), "the top bar shows the days left: %s" % Game.contract_status())

	var other: Town = Game.world.towns[1]
	Game.visit_town(other)
	Game.accept_contract(other)
	_check(int(Game.contract["town_id"]) == town.id, "one contract at a time")
	var gold := Game.gold
	Game.claim_contract(town)
	_check(Game.gold == gold and not Game.contract.is_empty(), "no pay before the warband is beaten")


func _test_texts() -> void:
	_check(Game.days_left_text(0) == "last day" and Game.days_left_text(-2) == "last day", "the last day")
	_check(Game.days_left_text(1) == "1 day left" and Game.days_left_text(3) == "3 days left", "days left")
	var p := Vector2(400, 400)
	var league := WorldState.TILE * 3.0
	_check(Game.direction_text(p, p + Vector2(10, 0)) == "close by", "a few steps away is close by")
	_check(Game.direction_text(p, p + Vector2(league, 0)) == "about a league to the east", "one league east")
	_check(Game.direction_text(p, p + Vector2(0, -4 * league)) == "some 4 leagues to the north", "four leagues north")
	_check(Game.direction_text(p, p + Vector2(-3 * league, 3 * league)) == "some 4 leagues to the southwest", "southwest")


# ------------------------------------------------------------------ rumours, never the exact numbers

func _test_estimates() -> void:
	# How many enemies: a word for each band, never a number.
	var bands := [[1, 3, "Few"], [4, 8, "Some"], [9, 14, "Many"], [15, 20, "Lots"], [21, 30, "Throngs"], [31, 50, "Hordes"],
		[51, 500, "Legions"]]
	for b in bands:
		_check(GameData.size_word(b[0]) == b[2] and GameData.size_word(b[1]) == b[2], "%d to %d enemies: %s" % [b[0], b[1], b[2]])
	var top := EnemyParty.TIER_NAMES.size() - 1
	var always_true := true
	var tiers_seen := {}
	for tier in top + 1:
		for size in range(1, 40):
			for blur in [0, 1, 7, 12345, -987654, hash([3, 4])]:
				var est := Game.rough_estimate(tier, size, blur)
				var low_tier := int(est["tier_low"])
				if low_tier < 0 or low_tier + 1 > top or tier < low_tier or tier > low_tier + 1:
					always_true = false
				if int(est["size_band"]) != GameData.size_band(size):
					always_true = false
				if _has_digit(Game.estimate_text(est)):
					always_true = false
				if tier == 1:
					tiers_seen[low_tier] = true
	_check(always_true, "the rumours always include the true strength, give the size as a word, and show no number")
	_check(tiers_seen.size() == 2, "the rumoured strengths vary from warband to warband")
	_check(Game.estimate_text({"tier_low": 1, "size_band": 0}) == "medium to strong, few of them", "the rumours as words")
	# What the map and the encounter windows say: a word and the kinds of fighters, no numbers.
	var rough := EnemyParty.rough_summary(["raider", "raider", "raider_archer"])
	_check(rough == "Few (%s, %s)" % [GameData.class_plural("raider"), GameData.class_plural("raider_archer")],
		"a warband seen on the map: %s" % rough)
	_check(not _has_digit(EnemyParty.rough_summary(["raider", "raider", "raider", "raider", "raider", "raider_archer"])),
		"no numbers in what the map says")
	_check(EnemyParty.rough_summary(["orc_warrior"]).begins_with("Few"), "a lone fighter is still \"few\"")
	var town := _start(38)
	var offer := town.contract_offer
	var target := Game.world.party_by_id(int(offer["party_id"]))
	_check(offer.has("est_tier") and offer.has("est_size"), "the offer keeps its rumours")
	var board := Game.contract_offer_text(town)
	_check(board.contains(Game.estimate_text(Game.offer_estimate(offer))), "the board gives the rumours: %s" % board)
	_check(not board.contains(target.army_summary()), "the board never lists the warband's fighters")
	_check(not _has_digit(Game.estimate_text(Game.offer_estimate(offer))), "the board's rumours have no numbers")
	_check(not _has_digit(target.rough_army()), "the map's words for the warband have no number")
	_check(board == Game.contract_offer_text(town), "the board reads the same each time")
	Game.accept_contract(town)
	_check(Game.offer_estimate(Game.contract) == Game.offer_estimate(offer), "the contract keeps the board's rumours")
	var view := QuestView.new()
	add_child(view)
	_check(_has_text(view, "By the rumours: " + Game.estimate_text(Game.offer_estimate(offer))), "the window gives the rumours")
	_check(not _has_text(view, target.army_summary()), "the window never lists the warband's fighters")
	view.free()


# ------------------------------------------------------------------ fights

func _test_retreat_and_victory() -> void:
	var town := _start(32)
	var target := Game.world.party_by_id(int(town.contract_offer["party_id"]))
	target.army = [target.army[0], target.army[0], target.army[0]]  # three of them, whatever it rolled
	Game.accept_contract(town)
	_check(int(Game.contract["army_size"]) == 3, "a warband of three")
	_fight_target(GameData.Outcome.RETREAT, [target.army[0]])
	_check(not Game.contract.get("done", false), "a retreat does not fulfil the contract")
	_check(Game.contract_target() == target and target.army.size() == 1, "the warband lost two fighters")
	var view := QuestView.new()
	add_child(view)
	_check(_has_text(view, "Fallen in earlier fights: Few"), "the window gives a word for those the company cut down")
	_check(not _has_text(view, "fighters left") and not _has_text(view, target.army_summary()), "but not how many are left")
	view.free()

	_fight_target(GameData.Outcome.VICTORY)
	_check(Game.contract.get("done", false), "a victory fulfils the contract")
	_check(int(Game.contract.get("done_day", -1)) == Game.day(), "the day it was fulfilled")
	_check(Game.contract_target() == null, "no target once beaten")
	_check(Game.contract_status().begins_with("Contract fulfilled"), "the top bar: collect the pay")
	_check(_last_log(4).contains("Contract fulfilled!"), "the journal says so")

	var gold := Game.gold
	Game.claim_contract(Game.world.towns[1])
	_check(Game.gold == gold and not Game.contract.is_empty(), "only the giver pays")
	var reward := int(Game.contract["reward"])
	Game.claim_contract(town)
	_check(Game.gold == gold + reward and Game.contract.is_empty(), "the giver pays the reward")


## Every fighter of the warband fell, though the company withdrew: the contract is fulfilled.
## And a fulfilled contract waits for its pay past the deadline. A lair battle leaves it alone.
func _test_wiped_in_retreat() -> void:
	var town := _start(35)
	Game.accept_contract(town)
	var party_id := int(Game.contract["party_id"])
	if not Game.world.lairs.is_empty():
		var lair: Lair = Game.world.lairs[0]
		Game.pending_battle = {"party_id": -1, "lair_id": lair.id, "party_name": "the lair", "loot": 0}
		Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
		_check(not Game.contract.get("done", false) and Game.contract_target() != null, "a lair battle does not touch the contract")
	_fight_target(GameData.Outcome.RETREAT, [])
	_check(Game.world.party_by_id(party_id) == null, "the warband is gone")
	_check(Game.contract.get("done", false), "all of it fell in a retreat: fulfilled")
	Game.advance_time(Game.CONTRACT_MAX_DAYS + 2.0, false)
	_check(not Game.contract.is_empty() and Game.contract.get("done", false), "the pay waits past the deadline")


# ------------------------------------------------------------------ deadline and a vanished warband

func _test_deadline() -> void:
	var town := _start(33)
	Game.accept_contract(town)
	var due := int(Game.contract["due_day"])
	Game.advance_time(float(due - Game.day()), false)
	_check(Game.day() == due and not Game.contract.is_empty(), "still on the last day")
	_check(Game.contract_days_left() == 0 and Game.contract_status().contains("last day"), "the top bar: last day")
	Game.advance_time(1.0, false)
	_check(Game.contract.is_empty(), "the day after the last one, the contract is over")
	_check(_last_log(3).contains("Time ran out"), "the journal says time ran out")


func _test_vanished_target() -> void:
	var town := _start(34)
	Game.accept_contract(town)
	Game.world.remove_party(int(Game.contract["party_id"]))
	Game.advance_time(1.0, false)
	_check(Game.contract.is_empty(), "a warband that vanished voids the contract")
	_check(_last_log(3).contains("was not seen again"), "the journal says why")


# ------------------------------------------------------------------ saves

func _test_saves() -> void:
	var town := _start(36)
	Game.accept_contract(town)
	var before := Game.contract.duplicate()
	var data: Dictionary = JSON.parse_string(JSON.stringify(Game.to_save_dict()))
	_check(Game.apply_save_dict(data), "the campaign loads back")
	for key in ["party_id", "reward", "town_id", "accepted_day", "due_day", "army_size", "days", "tier", "est_tier",
			"est_size"]:
		var value = Game.contract.get(key)
		_check(value is int and value == before[key], "the contract's %s comes back as a whole number (%s)" % [key, value])
	_check(Game.contract.get("faction") == before["faction"], "the contract's faction comes back")
	_check(Game.contract_town() != null and Game.contract_town().display_name == town.display_name, "the giver after loading")
	_check(Game.contract_target() != null, "the warband after loading")

	# A contract from an older save: no deadline, giver id, warband size or faction.
	var old: Dictionary = data.duplicate(true)
	old["contract"] = {"party_id": before["party_id"], "party_name": before["party_name"], "reward": 200,
		"tier": 1, "leagues": 4, "town": town.display_name, "done": false}
	_check(Game.apply_save_dict(old), "a save with an older contract loads")
	var c := Game.contract
	_check(int(c.get("town_id", -1)) == town.id, "the older contract finds its giver by name")
	_check(int(c.get("due_day", -1)) == Game.day() + Game.contract_days(4), "the older contract gets a fresh deadline")
	_check(int(c.get("accepted_day", -1)) == Game.day(), "and counts as taken today")
	var target := Game.contract_target()
	_check(target != null and int(c.get("army_size", -1)) == target.army.size(), "and gets the warband's size")
	_check(target != null and c.get("faction") == target.faction, "and its faction")
	_check(c.has("est_tier") and c.has("est_size"), "and rumours about the warband")
	# A contract from the first version 11 saves: rumours as a range of numbers, no size word.
	var first_v11: Dictionary = data.duplicate(true)
	var with_range: Dictionary = first_v11["contract"]
	with_range.erase("est_size")
	with_range["est_low"] = 3
	with_range["est_high"] = 6
	_check(Game.apply_save_dict(first_v11) and Game.contract.has("est_size"), "a contract with a numeric range gets a size word")

	_check(Game.save_game("slot_1"), "saves to a slot")
	_check(int(SaveSystem.info("slot_1").get("version", 0)) == SaveSystem.SAVE_VERSION and SaveSystem.SAVE_VERSION >= 11,
		"contracts with deadlines are save version 11 or later")
	var due := int(Game.contract["due_day"])
	Game.contract = {}
	_check(Game.load_game("slot_1", false) and int(Game.contract.get("due_day", -1)) == due, "the deadline survives a save file")


# ------------------------------------------------------------------ the window

func _test_window() -> void:
	for lang in ["en", "pt_BR"]:
		Loc.set_language(lang, false)
		var town := _start(37)
		var view := QuestView.new()
		add_child(view)
		_check(_has_text(view, tr("The company has no contract. Every village, town, city and castle posts work on its contract board: visit one to take a contract.")),
			"%s: without a contract, the window says where to find one" % lang)
		_check(_has_text(view, town.display_name), "%s: it names the nearest settlement" % lang)
		_check(_map_buttons(view).size() == 1, "%s: and shows it on the map" % lang)
		_check(_fits(view), "%s: the window without a contract fits its width" % lang)
		view.free()

		Game.accept_contract(town)
		view = QuestView.new()
		add_child(view)
		var c := Game.contract
		_check(_has_text(view, str(c["party_name"])), "%s: the target's name" % lang)
		_check(_has_text(view, tr("%d gold") % int(c["reward"])), "%s: the reward" % lang)
		_check(_has_text(view, Game.days_left_text(Game.contract_days_left())), "%s: the days left" % lang)
		_check(_has_text(view, tr("%s of %s") % [town.giver_title(), town.display_name]), "%s: who gave it" % lang)
		_check(_has_text(view, tr("Beat the warband")), "%s: the progress" % lang)
		_check(_fits(view), "%s: the window with a contract fits its width" % lang)
		var buttons := _map_buttons(view)
		_check(buttons.size() == 2, "%s: show the target and the giver on the map" % lang)
		var shown: Array = []
		view.show_on_map.connect(func(pos: Vector2, what: String): shown.append([pos, what]))
		if buttons.size() == 2:
			buttons[0].pressed.emit()
			buttons[1].pressed.emit()
		_check(shown.size() == 2 and shown[0][0] == Game.contract_target().pos and shown[0][1] == c["party_name"],
			"%s: the target's button shows the warband" % lang)
		_check(shown.size() == 2 and shown[1][0] == Game.world.cell_center(town.cell), "%s: the giver's button shows the settlement" % lang)
		var closed: Array = []
		view.closed.connect(func(): closed.append(true))
		var close := _find_button(view, tr("Close  [Esc]"))
		if close != null:
			close.pressed.emit()
		_check(closed.size() == 1, "%s: the close button closes the window" % lang)
		view.free()

		_fight_target(GameData.Outcome.VICTORY)
		view = QuestView.new()
		add_child(view)
		_check(_has_text(view, tr("Beaten on day %d.") % Game.day()), "%s: the beaten warband" % lang)
		_check(_has_text(view, tr("Done")), "%s: no more time limit" % lang)
		_check(_map_buttons(view).size() == 1, "%s: only the giver to show on the map" % lang)
		_check(_fits(view), "%s: the window of a fulfilled contract fits its width" % lang)
		view.free()
	Loc.set_language("en", false)


func _has_text(root: Node, text: String) -> bool:
	for node in root.find_children("*", "", true, false):
		if (node is Label or node is Button) and str(node.text).contains(text):
			return true
	return false


func _has_digit(text: String) -> bool:
	for ch in text:
		if ch >= "0" and ch <= "9":
			return true
	return false


func _find_button(root: Node, text: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		if node.text == text:
			return node
	return null


func _map_buttons(root: Node) -> Array:
	return root.find_children("*", "Button", true, false).filter(func(b): return b.text == tr("Show on map"))


## The content never needs more than the window's width (texts wrap or trim instead of widening it).
func _fits(view: QuestView) -> bool:
	return view.get_combined_minimum_size().x <= QuestView.PANEL_SIZE.x - 20.0


# ------------------------------------------------------------------ showcase for screenshots

func _make_showcase() -> void:
	Loc.set_language("en", false)
	var town := _start(41)
	var target := Game.world.party_by_id(int(town.contract_offer["party_id"]))
	target.army = [target.army[0], target.army[0], target.army[0], target.army[0]]
	Game.accept_contract(town)
	Game.advance_time(1.6, false)
	_fight_target(GameData.Outcome.RETREAT, [target.army[0], target.army[0]])
	Game.save_game("slot_1")
	town = _start(42)
	Game.accept_contract(town)
	Game.advance_time(2.3, false)
	_fight_target(GameData.Outcome.VICTORY)
	Game.save_game("slot_2")
	print("Showcase saved to %s and %s" % [SaveSystem.slot_path("slot_1"), SaveSystem.slot_path("slot_2")])
