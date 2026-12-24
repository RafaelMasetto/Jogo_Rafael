extends Node
## Step 40a: two people playing one company on the same PC. Fighters shared out, handed over and hired; who plays what
## in the save, in older saves and in broken ones; the names asked for on the new campaign's screen and in the Players
## window; the colours and the call of the next player in a real battle; the level ups by player; and nothing of it for
## somebody playing alone. Step 40c: a battle's orders, checked and refused; and recorded battles played again, at another
## speed, in another language and with the mouse wandering, the same turn by turn (tests/battle_bot.gd plays them).
## Step 40d: what comes from another PC, looked at before it is used, and who gets in. Two whole games playing together are tools/net_try.ps1's.
## Step 40e: a friend who looks at the captain's campaign: every button of every window pressed, and nothing changes; never saved.
## Step 40f: what a friend may ask for (Requests), whose it is, and whether it can still be done; every event told to another PC.
## Run: godot --headless --path . res://tests/coop_test.tscn

const BATTLE_SCENE := preload("res://scenes/battle.tscn")
const PAIR := ["Ana", "Bia"]
const Bot := preload("res://tests/battle_bot.gd")

var _checks := 0
var _failures: Array = []
## Step 40c: the kinds of order the recorded battles gave.
var _kinds := {}


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)
	Game.debug_seed = 42
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	_test_names()
	_test_alone()
	_test_shared_out()
	_test_joining()
	_test_changing_players()
	_test_save()
	_test_older_saves()
	_test_level_ups_text()
	_test_setup_screen()
	_test_windows()
	await _test_windows_settle()
	_test_words_from_afar()
	_test_starts_from_afar()
	await _test_at_the_door()
	await _test_only_looking()
	_test_never_saved()
	_test_requests()
	_test_events_told()
	_test_parts_from_afar()
	await _test_battle(PAIR)
	await _test_battle([])
	_test_order_forms()
	await _test_orders_refused()
	for name in Bot.BATTLES:
		await _test_played_again(name)
	await _test_campaign_battle()
	_check(BattleOrder.KINDS.keys().all(func(k): return _kinds.has(k)), "every kind of order was played and played again: %s" % [_kinds.keys()])
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	if _failures.is_empty():
		print("COOP TEST: PASSED (%d checks)" % _checks)
	else:
		for f in _failures:
			print("FAIL: ", f)
		print("COOP TEST: FAILED (%d of %d checks)" % [_failures.size(), _checks])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _whose() -> Array:
	return Game.company.map(func(m): return m.player)


func _recruit() -> Combatant:
	return Combatant.create_recruit("farmer", Game.rng)


func _test_names() -> void:
	_check(Players.clean(null) == [] and Players.clean("Ana") == [] and Players.clean([]) == [], "no names: played alone")
	_check(Players.clean(["Ana"]) == [], "one name is somebody alone")
	_check(Players.clean([" Ana ", "x".repeat(40)]) == ["Ana", "x".repeat(Players.NAME_LENGTH)], "names are trimmed and cut")
	_check(Players.clean(["a", "b", "c", "d", "e"]).size() == Players.COLORS.size(), "no more players than colours")
	_check(Players.MOST <= Players.COLORS.size(), "a colour for each player the game offers")
	Game.players = ["Ana", ""]
	_check(Players.name_of(0) == "Ana" and Players.name_of(1) == "Player 2", "a player without a name gets one")
	Game.players = []


func _test_alone() -> void:
	Game.new_campaign()
	_check(not Players.shared() and Game.players.is_empty(), "a new campaign is played alone")
	_check(_whose() == [0, 0, 0, 0], "and every fighter is the captain's")
	Game.join_company(_recruit())
	_check(Game.company[-1].player == 0, "so is whoever joins")
	Game.give_fighter(Game.company[0], 1)
	_check(Game.company[0].player == 0, "there is nobody to hand them to")


func _test_shared_out() -> void:
	Game.new_campaign()
	var alone: Array = Game.company.map(func(m): return m.display_name)
	Game.new_campaign(null, PAIR)
	_check(Players.shared() and Game.players == PAIR, "a new campaign for two")
	_check(_whose() == [0, 1, 0, 1], "the four are shared out in turn: %s" % [_whose()])
	_check(Game.company.map(func(m): return m.display_name) == alone, "sharing rolls no dice: the same seed gives the same company")
	_check(Players.color(0) != Players.color(1), "each player has a colour")
	Game.give_fighter(Game.company[0], 1)
	_check(Game.company[0].player == 1, "a fighter handed over")
	Game.give_fighter(Game.company[0], 2)
	Game.give_fighter(Game.company[0], -1)
	_check(Game.company[0].player == 1, "but only to somebody who plays")
	# Ready for four, though two are offered.
	Game.new_campaign(null, ["a", "b", "c", "d"])
	_check(_whose() == [0, 1, 2, 3], "four players: one each")
	_check(Players.after(3) == 0 and Players.after(0) == 1, "after the last comes the captain")


func _test_joining() -> void:
	Game.new_campaign(null, PAIR)
	Game.join_company(_recruit())
	_check(Game.company[-1].player == 0, "level, the captain gets the next")
	Game.join_company(_recruit())
	_check(Game.company[-1].player == 1, "then whoever has fewer")
	Game.give_fighter(Game.company[1], 0)
	Game.give_fighter(Game.company[3], 0)
	Game.join_company(_recruit())
	_check(Game.company[-1].player == 1, "handing over counts")
	var town: Town = Game.world.towns[0]
	Game.gold = 100000
	town.recruits = [_recruit()]
	Game.hire(town, 0)
	_check(Game.company[-1].player == 1 and Game.company.size() == 8, "a hire from the tavern too")
	# Whoever goes away for a while comes back to the same player.
	var gone: Combatant = Game.company[-1]
	Game.send_away(gone, 3, "harvest", 60)
	Game.bring_back(gone, 60)
	_check(Game.company.has(gone) and gone.player == 1, "somebody back from the harvest is still theirs")


func _test_changing_players() -> void:
	Game.new_campaign()
	var gone: Combatant = Game.company[3]
	Game.send_away(gone, 3, "harvest", 60)
	Game.set_players(PAIR)
	_check(_whose() == [0, 1, 0] and gone.player == 1, "a campaign already begun is shared out, those away too")
	Game.give_fighter(Game.company[0], 1)
	Game.set_players(["Ana", "Beatriz"])
	_check(Game.company[0].player == 1 and Game.players[1] == "Beatriz", "a new name moves nobody")
	Game.set_players([])
	_check(not Players.shared() and _whose() == [0, 0, 0] and gone.player == 0, "back to one player: everybody is theirs")


func _test_save() -> void:
	Game.new_campaign(null, ["Ana", ""])
	Game.give_fighter(Game.company[0], 1)
	Game.send_away(Game.company[1], 3, "harvest", 60)
	var whose := _whose()
	_check(Game.save_game("slot_1"), "saved")
	Game.new_campaign()
	_check(Game.players.is_empty(), "the next campaign is played alone again")
	_check(Game.load_game("slot_1", false), "loaded")
	_check(Game.players == ["Ana", ""] and _whose() == whose and Game.away[0]["member"].player == 1,
		"the players and whose fighter is whose come back, those away too")


func _test_older_saves() -> void:
	Game.new_campaign(null, PAIR)
	var data := Game.to_save_dict()
	data["meta"] = {"version": 65}
	data.erase("players")
	for m in data["company"]:
		m.erase("player")
	_check(Game.apply_save_dict(data.duplicate(true)) and not Players.shared() and _whose() == [0, 0, 0, 0], "an older save is played alone")
	# A save written by hand: a fighter of a player who is not there is the last one's; one name is nobody.
	data["meta"] = {"version": SaveSystem.SAVE_VERSION}
	data["players"] = PAIR
	data["company"][0]["player"] = 9
	data["company"][1]["player"] = -3
	_check(Game.apply_save_dict(data.duplicate(true)) and _whose() == [1, 0, 0, 0], "every fighter is somebody's: %s" % [_whose()])
	data["players"] = ["Ana"]
	_check(Game.apply_save_dict(data.duplicate(true)) and not Players.shared() and _whose() == [0, 0, 0, 0], "one name left: played alone")


func _test_level_ups_text() -> void:
	Game.new_campaign(null, PAIR)
	var list: Array = Game.company.map(func(m): return [m, m.display_name])
	var names: Array = Game.company.map(func(m): return m.display_name)
	_check(Players.level_ups_text(list) == "▲ Level up, Ana: %s, %s\n▲ Level up, Bia: %s, %s" % [names[0], names[2], names[1], names[3]],
		"the level ups by player: %s" % Players.level_ups_text(list))
	_check(Players.level_ups_text([list[1]]) == "▲ Level up, Bia: %s" % names[1], "no line for whoever has none")
	Game.set_players([])
	_check(Players.level_ups_text(list.slice(0, 2)) == "▲ Level up: %s, %s" % [names[0], names[1]], "alone: one line, as before")


func _test_setup_screen() -> void:
	var menu: MainMenu = load(Game.MENU_SCENE).instantiate()
	add_child(menu)
	menu._show_setup()
	var second: LineEdit = menu.find_child("PlayerName_1", true, false)
	var two: Button = menu.find_child("Players_2", true, false)
	_check(second != null and two != null and not second.is_visible_in_tree(), "the new campaign asks how many players, and starts at one")
	two.pressed.emit()
	_check(second.is_visible_in_tree() and menu._setup_players == ["", ""], "two players: their names are asked for")
	for i in 2:
		var edit: LineEdit = menu.find_child("PlayerName_%d" % i, true, false)
		edit.text = PAIR[i]
		edit.text_changed.emit(PAIR[i])
	_check(menu._setup_players == PAIR, "the names typed reach the campaign: %s" % [menu._setup_players])
	menu.find_child("Players_1", true, false).pressed.emit()
	_check(menu._setup_players == [], "back to one: nobody else")
	two.pressed.emit()
	_check(menu._setup_players == PAIR, "and the names are remembered")
	menu.free()


func _test_windows() -> void:
	Game.new_campaign()
	var map: WorldMap = load(Game.WORLD_SCENE).instantiate()
	add_child(map)
	var hud: WorldHUD = map.hud
	map.open_company()
	_check(hud.find_child("HandOver", true, false) == null and hud.find_child("PlayerStripe", true, false) == null \
		and hud.find_child("PlayerTag", true, false) == null, "alone, the Company screen says nothing of players")
	map.close_company()
	map.open_pause_menu()
	var button: Button = null
	for b in hud.find_children("*", "Button", true, false):
		if b.text == "Players":
			button = b
	_check(button != null and button.tooltip_text != "", "the menu has a Players button")
	button.pressed.emit()
	_check(hud.modal_kind == "players", "which opens the window")
	hud.find_child("Players_2", true, false).pressed.emit()
	_check(Players.shared() and _whose() == [0, 1, 0, 1], "two players: the company is shared out at once")
	var list := hud.find_child("WhoseFighters", true, false)
	_check(list.get_child_count() == 2 and list.get_child(0).text.contains(Game.company[0].display_name) \
		and list.get_child(1).text.contains(Game.company[1].display_name), "the window says whose fighter is whose")
	map._on_escape()
	_check(hud.modal_kind == "pause", "Esc goes back to the menu")
	map.close_pause_menu()
	Game.set_players(PAIR)
	map.open_company()
	var mark: Label = hud.find_child("PlayerTag", true, false)
	_check(mark != null and mark.text.contains("Ana") and mark.get_theme_color("font_color") == Players.color(0) and mark.tooltip_text != "",
		"the sheet says whose fighter it is, in their colour")
	_check(hud.find_children("PlayerStripe", "ColorRect", true, false).size() >= 1, "and so does the list")
	var give: Button = hud.find_child("HandOver", true, false)
	_check(give != null and give.text == "Hand to Bia", "a button hands them over")
	give.pressed.emit()
	_check(Game.company[0].player == 1, "to the other player")
	map.free()


## A map window must come to rest whatever its text (2026-12-24: "Everybody has bears" crashed the game, a line of its story fitting only beside the
## scroll bar: the window grew wider for the bar, needed it no more, grew narrow, and so on without end). The words that did it, then stories
## that begin at another word each time, so their lines break elsewhere, from a few lines to more than the screen holds.
func _test_windows_settle() -> void:
	Game.new_campaign()
	var map: WorldMap = load(Game.WORLD_SCENE).instantiate()
	add_child(map)
	var hud: WorldHUD = map.hud
	var turns := [0]
	var refit := Callable(hud, "_queue_place_modal")
	var count := func() -> void:
		turns[0] += 1
		if turns[0] > 60 and hud._modal_box.minimum_size_changed.is_connected(refit):
			hud._modal_box.minimum_size_changed.disconnect(refit)  # it goes round and round: stop it before it takes the test down with it
	hud._modal_panel.resized.connect(count)
	var words := ("A steward in good boots walks twice round Ansa, at the length of a spear, and then a third time. There are bears. Everybody has bears. "
		+ "It would be gold for this, today, and no questions about where it has been sleeping, and guests at the end of the month. ").repeat(20).split(" ", false)
	var stories: Array = ["A steward in good boots walks twice round Ansa, at the length of a spear, and then a third time.\n\"House Zlatogor has a pit,\" he says, \"and a wall round it, and guests at the end of the month. There are bears. Everybody has bears. It would be 350 gold for this, today, and no questions about where it has been sleeping.\"\nMatthias Crooktooth says nothing, and winds the leash once more round the hand."]
	for start in 40:
		for n in [30, 55, 80, 105, 130, 700]:
			stories.append(" ".join(words.slice(start, start + n)))
	var restless: Array = []
	var widths := {}
	var scrolled := 0
	for story in stories:
		turns[0] = 0
		hud._open_modal(WorldHUD.EVENT_SIZE, "event")
		var picture := Control.new()
		picture.custom_minimum_size = WorldHUD.EVENT_PICTURE
		hud._modal_box.add_child(picture)
		var page := UIStyle.parchment()
		page.add_child(UIStyle.wrapped_label(story, 15, UIStyle.TEXT))
		hud._modal_box.add_child(page)
		for i in 4:
			hud._modal_box.add_child(UIStyle.button("Choice", WorldHUD.EVENT_PICTURE.x))
		await get_tree().process_frame
		await get_tree().process_frame
		if turns[0] > 60:
			restless.append(str(story).length())
			hud._modal_box.minimum_size_changed.connect(refit)
		widths[hud._modal_panel.size.x] = true
		scrolled += int(hud._modal_scroll.get_v_scroll_bar().visible)
	_check(restless.is_empty(), "every window comes to rest (%d of %d never did: stories of %s letters)" % [restless.size(), stories.size(), restless.slice(0, 12)])
	_check(widths.size() == 1, "and is as wide with its scroll bar as without it: %s" % [widths.keys()])
	_check(scrolled > 10 and scrolled < stories.size() - 50, "short stories and long ones: %d of %d scroll" % [scrolled, stories.size()])
	map.free()


## A real battle: the standalone one. Shared, the next player's name comes up when the mouse changes hands, and only then.
func _test_battle(names: Array) -> void:
	Game.debug_players = names
	Game.pending_battle = {}
	Game.debug_seed = 4
	Game.autoplay_rounds = 0
	BattleSettings.auto_end_turn = true
	Engine.time_scale = 8.0
	var b: Battle = BATTLE_SCENE.instantiate()
	add_child(b)
	var hud := b.hud
	var shared := not names.is_empty()
	var last := -1
	var said := ""
	var calls := 0
	var kept := 0
	for turn in 7:
		if not await _player_turn(b):
			break
		var u := b.current
		if not shared:
			_check(not hud._call_panel.visible and not hud._player_tag.visible, "alone: nobody is called")
		elif u.data.player != last:
			said = "%s: %s's turn" % [names[u.data.player], u.data.display_name]
			_check(hud._call_panel.visible and hud._call_label.text == said, "the mouse changes hands: \"%s\" (%s)" % [said, hud._call_label.text])
			_check(hud._call_label.get_theme_color("font_color") == Players.color(u.data.player), "in their colour")
			_check(b.state == Battle.State.PLAYER_INPUT, "and nothing waits for it")
			calls += 1
		else:
			_check(hud._call_label.text == said, "the same player again: nobody is called")
			kept += 1
		last = u.data.player
		if turn == 0:
			await _check_marks(b, shared)
		b._on_end_turn_requested()
	if shared:
		_check(calls >= 2, "the mouse changed hands in the battle (%d times, kept %d)" % [calls, kept])
	# The end window tells the level ups by player.
	if await _player_turn(b):
		var ours := b.units.filter(func(u): return u.is_company())
		b.units = ours
		for u in ours:
			b._xp[u.data] = 500
		b._check_battle_end()
		var after := hud._end_after.text
		_check(after.contains("▲ Level up, Ana: ") and after.contains("▲ Level up, Bia: ") if shared else after.contains("▲ Level up: "),
			"the end window's level ups: %s" % after)
	b.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 1.0
	Game.debug_players = []
	Game.players = []


## The ring, the turn order, the side panel and the full sheet; and the call fades by itself.
func _check_marks(b: Battle, shared: bool) -> void:
	var hud := b.hud
	var u := b.current
	var foe: BattleUnit = b.units.filter(func(o): return o.team == GameData.TEAM_ENEMY)[0]
	var stripes := hud._queue_box.find_children("PlayerStripe", "ColorRect", true, false)
	hud.show_unit(u)
	hud.open_sheet(u)
	var mark := hud._sheet_box.find_child("PlayerTag", true, false)
	if not shared:
		_check(u.company_ring() == BattleUnit.RING_COMPANY and stripes.is_empty() and mark == null, "alone: the company's blue, no marks")
		hud._sheet_overlay.visible = false
		return
	var ring := u.company_ring()
	_check(Color(ring, 1.0) == Players.color(u.data.player), "the ring at their feet in their player's colour")
	_check(stripes.size() >= 1 and stripes[0].color == Players.color(u.data.player), "a stripe in the turn order")
	_check(hud._player_tag.visible and hud._player_tag.text.contains(Players.name_of(u.data.player)), "the side panel says whose they are")
	_check(mark != null, "and the full sheet")
	hud.show_unit(foe)
	hud.open_sheet(foe)
	_check(not hud._player_tag.visible and hud._sheet_box.find_child("PlayerTag", true, false) == null, "an enemy is nobody's")
	hud._sheet_overlay.visible = false
	hud.show_unit(u)
	# A slow frame does not swallow it, and it goes by itself, in real time whatever the battle's speed.
	hud.call_player(u)
	hud._call_tick(30.0)
	_check(hud._call_panel.visible, "one slow frame leaves the call up")
	var began := Time.get_ticks_msec()
	while hud._call_panel.visible and Time.get_ticks_msec() - began < 10000:
		await get_tree().process_frame
	var took := Time.get_ticks_msec() - began
	_check(not hud._call_panel.visible and took > 900, "the call goes away by itself, after about a second (%d ms)" % took)


func _player_turn(b: Battle) -> bool:
	for _i in 6000:
		await get_tree().process_frame
		if b.state == Battle.State.ENDED:
			return false
		if b.state == Battle.State.PLAYER_INPUT:
			return true
	return false


# ------------------------------------------------------------------ orders and recorded battles (step 40c)

## What is no order at all: whatever a file or another PC may bring.
func _test_order_forms() -> void:
	for raw in [null, 7, "end", [], {}, {"do": "win"}, {"do": 3}, {"do": "move", "unit": 1}, {"do": "move", "unit": 1, "cell": [1]},
			{"do": "move", "unit": 1, "cell": [1.5, 2]}, {"do": "move", "unit": 1, "cell": ["a", 2]}, {"do": "strike", "unit": "x", "target": 2},
			{"do": "strike", "unit": 1, "target": INF}, {"do": "strike", "unit": 1, "target": NAN}, {"do": "use", "unit": 1, "id": "no_such_action"},
			{"do": "use", "unit": 1, "id": "shield_wall", "cell": {}}, {"do": "bag", "unit": 1}, {"do": "end"}]:
		_check(BattleOrder.clean(raw).is_empty(), "no order: %s" % [raw])
	_check(BattleOrder.clean({"do": "move", "unit": 2.0, "cell": [3.0, 4.0], "script": "x"}) == {"do": "move", "unit": 2, "cell": [3, 4]},
		"numbers from a file are whole again, and unknown fields are dropped")
	Game.players = PAIR.duplicate()
	var hers := Combatant.new()
	hers.player = 1
	_check(Players.may_order(1, "move", hers) and not Players.may_order(0, "move", hers), "each orders their own fighters")
	_check(Players.may_order(0, "retreat", hers) and not Players.may_order(1, "retreat", hers), "the retreat is the captain's")
	_check(Players.may_order(0, "begin", null) and not Players.may_order(1, "begin", null), "and the word to begin")
	_check(Players.may_order(Players.HERE, "retreat", hers), "on one PC nobody is refused")
	Game.players = []


## Orders that cannot be played change nothing and are not written down.
func _test_orders_refused() -> void:
	Bot.set_up("bandits", 4)
	Engine.time_scale = 20.0
	var b: Battle = Bot.BATTLE_SCENE.instantiate()
	add_child(b)
	_check(await _player_turn(b), "a player's turn comes")
	var u := b.current
	var other: BattleUnit = b.units.filter(func(o): return o.is_company() and o != u)[0]
	var foe: BattleUnit = b.enemies_of(u)[0]
	var before := BattleRecord.parts_of(b)
	var far := Vector2i(Battle.MAP_W - 1, 0)
	for pair in [[{"do": "end", "unit": other.number}, "not their turn"], [{"do": "end", "unit": foe.number}, "no such fighter"],
			[{"do": "end", "unit": 99}, "no such fighter"], [{"do": "end", "unit": -1}, "no such fighter"], [{"do": "begin"}, "not now"],
			[{"do": "place", "unit": u.number, "cell": [3, 3]}, "not now"], [{"do": "move", "unit": u.number, "cell": [far.x, far.y]}, "cannot walk there"],
			[{"do": "move", "unit": u.number, "cell": [-5, 900]}, "cannot walk there"], [{"do": "move", "unit": u.number, "cell": [u.cell.x, u.cell.y]}, "cannot walk there"],
			[{"do": "strike", "unit": u.number, "target": foe.number}, "cannot reach them"], [{"do": "strike", "unit": u.number, "target": other.number}, "cannot reach them"],
			[{"do": "bag", "unit": u.number, "index": 7}, "cannot take that out"], [{"do": "use", "unit": u.number, "id": "gather_the_clans"}, "cannot use that"],
			[{"do": "use", "unit": u.number, "id": GameData.BAG_ACTION}, "cannot use that"], [{"do": "dance"}, "not an order"]]:
		var why := b.order_refusal(BattleOrder.clean(pair[0]))
		_check(why == pair[1] and not b.give_order(pair[0]), "%s: refused as \"%s\" (%s)" % [pair[0], pair[1], why])
	_check(b.order_refusal({"do": "end", "unit": u.number}, 1 - u.data.player) == "not this player's", "nor another player's fighter")
	_check(b.order_refusal({"do": "end", "unit": u.number}, u.data.player) == "", "their own, they may")
	_check(BattleRecord.parts_of(b) == before and b.record.orders.is_empty(), "nothing has changed and nothing is written down")
	_check(b.give_order({"do": "end", "unit": u.number}) and b.record.orders.size() == 1 and b.current != u, "an order that can be played is")
	_check(b.numbered.map(func(o): return o.number) == range(1, b.numbered.size() + 1), "everyone has a number of their own")
	b.queue_free()
	await get_tree().process_frame
	Bot.tidy()


## A battle against each people, and each way one begins: recorded, written as a file would hold it, and played again faster or
## slower, in Portuguese, with the option to end turns by itself the other way round, and every other one with the mouse all over the board.
func _test_played_again(name: String) -> void:
	var place: int = Bot.BATTLES.keys().find(name)
	Bot.set_up(name, 20 + place)
	Engine.time_scale = 40.0 if place % 2 == 0 else 200.0
	BattleSettings.auto_end_turn = place % 2 == 0
	var bout: bool = Bot.BATTLES[name].has("bout")  # step 42f: two fighters only, so more rounds, and fewer orders
	var b: Battle = await Bot.play(self, 7 + place, 9 if bout else 2)
	var record: Dictionary = JSON.parse_string(JSON.stringify(b.record.to_dict(), "", false, true))
	_check(b.state == Battle.State.ENDED and b.stale_fog == 0, "%s: played to its end, the fog never found out of date on a frame (%d)" % [name, b.stale_fog])
	_check(b.record.orders.size() > (4 if bout else 8) and b.record.prints.size() > (4 if bout else 8), "%s: %d orders and %d turns written down" % [name, b.record.orders.size(), b.record.prints.size()])
	if bout:
		_check(BattleRecord.can_start(record["start"].duplicate(true)), "%s: another PC takes it" % name)
		for broken in [["foe", null], ["foe", {"display_name": "X"}], ["animal", "pet"], ["animal", 2]]:
			var start: Dictionary = record["start"].duplicate(true)
			start["battle"]["bout"][broken[0]] = broken[1]
			_check(not BattleRecord.can_start(start), "%s: but not with a broken %s" % [name, broken[0]])
	for o in b.record.orders:
		_kinds[o["do"]] = true
	await _again(name, record, 200.0 if place % 2 == 0 else 40.0, b, place % 2 == 1)
	if name == "bandits":
		await _test_comes_apart(record)
	Bot.tidy()


func _again(name: String, record: Dictionary, speed: float, first: Battle, poke := true) -> void:
	var outcome := first._outcome
	first.queue_free()
	await get_tree().process_frame
	Bot.tidy()
	Loc.set_language("pt_BR", false)
	BattleSettings.auto_end_turn = not BattleSettings.auto_end_turn
	Engine.time_scale = speed
	var c: Battle = await Bot.play_again(self, record, poke)
	_check(c.replay.done and c.replay.fault == "", "%s: played again, the same turn by turn: %s" % [name, c.replay.fault])
	_check(c.state == Battle.State.ENDED and c._outcome == outcome and c.stale_fog == 0, "%s: and the same end" % name)
	_check(not c.give_order({"do": "end", "unit": 1}), "%s: over, it takes no more orders" % name)
	c.queue_free()
	await get_tree().process_frame
	Loc.set_language("en", false)
	BattleSettings.auto_end_turn = true
	Engine.time_scale = 1.0


## A record that does not hold is found out, and the report says where.
func _test_comes_apart(record: Dictionary) -> void:
	var twisted: Dictionary = record.duplicate(true)
	twisted["prints"][5]["parts"]["dice"] = "00000000"
	Bot.tidy()
	Engine.time_scale = 200.0
	var c: Battle = await Bot.play_again(self, twisted)
	_check(c.replay.fault_at == 5 and c.replay.fault.contains("dice"), "a turn with other dice is found: %s" % c.replay.fault)
	c.queue_free()
	await get_tree().process_frame
	twisted = record.duplicate(true)
	twisted["orders"].remove_at(0)
	Bot.tidy()
	c = await Bot.play_again(self, twisted)
	_check(c.replay.done and c.replay.fault != "", "so is an order left out: %s" % c.replay.fault.get_slice("\n", 0))
	c.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 1.0


## A campaign's battle needs what the campaign knows: all of it goes with the record.
func _test_campaign_battle() -> void:
	Bot.set_up_campaign(42)
	Engine.time_scale = 40.0
	var before: Array = Game.company.map(func(m): return m.to_dict())
	var b: Battle = await Bot.play(self, 3, 3)
	var record: Dictionary = JSON.parse_string(JSON.stringify(b.record.to_dict(), "", false, true))
	for o in b.record.orders:
		_kinds[o["do"]] = true
	_check(b.state == Battle.State.ENDED and b.campaign and b.vip_unit_any() != null, "a campaign's battle, somebody to keep alive in it")
	_check(record["start"]["company"].size() == before.size() and int(record["start"]["company"][0]["hp"]) == before[0]["hp"], "written down as it began, not as it ended")
	Game.world = null
	Game.company = []
	Game.found_uniques = []
	Game.stash = []
	Game.time_days = 1.0
	await _again("a campaign's battle", record, 200.0, b)
	var path := "user://coop_test_record.json"
	var kept := BattleRecord.new()
	kept.start = record["start"]
	_check(kept.write(path) and not BattleRecord.read(path).is_empty() and BattleRecord.read(path)["rules"] == BattleRecord.rules_version(), "a record goes to a file and back")
	DirAccess.remove_absolute(path)
	_check(BattleRecord.read(path).is_empty() and BattleRecord.read("res://project.godot").is_empty(), "what is no record is none")
	Bot.tidy()
	Game.company = []


# ------------------------------------------------------------------ another PC (step 40d)

func _test_words_from_afar() -> void:
	_check(Net.parse_address(" 192.168.0.12 ") == ["192.168.0.12", Net.PORT] and Net.parse_address("ana.example:5000") == ["ana.example", 5000], "addresses, with and without a port")
	for bad in ["", "   ", "1.2.3.4:", "1.2.3.4:abc", "1.2.3.4:0", "1.2.3.4:70000", "two words"]:
		_check(Net.parse_address(bad).is_empty(), "no address: \"%s\"" % bad)
	_check(Net.clean_text("[url=unit:1]Ana[/url]\n\t", 40) == "url=unit:1Ana/url" and Net.clean_text(5, 9) == "" and Net.clean_text("x".repeat(99), 14).length() == 14,
		"a text from another PC: one line, no markup, not too long")
	_check(Players.clean(["[b]Ana", "Bia"]) == ["bAna", "Bia"], "the players' names too")


## A battle's start is looked at whole before anything of it is used.
func _test_starts_from_afar() -> void:
	Bot.set_up_campaign(42)
	var good: Dictionary = JSON.parse_string(JSON.stringify(BattleRecord.take(5, true), "", false, true))
	_check(BattleRecord.can_start(good.duplicate(true)), "a true start is taken")
	var spoil := {"no company": func(s): s["company"] = [], "a company of nobodies": func(s): s["company"] = [{}, 5], "a crowd": func(s): s["company"] = range(500),
		"no battle": func(s): s.erase("battle"), "unknown enemies": func(s): s["battle"]["enemies"] = ["dragon_god"], "no enemies": func(s): s["battle"]["enemies"] = [],
		"a VIP who is not there": func(s): s["battle"]["vip"] = 50, "a watch that is not there": func(s): s["watch"] = [77], "an option of another type": func(s): s["options"]["autoplay"] = "yes",
		"allies that are none": func(s): s["battle"]["allies"] = ["x"], "an ally with no sheet": func(s): s["battle"]["allies"] = [{"sheet": {"display_name": 5}}], "a seed that is none": func(s): s["seed"] = "x",
		"a battle of no campaign": func(s): s["campaign"] = false, "an endless text": func(s): s["company"][0]["look_id"] = "x".repeat(5000)}
	for what in spoil:
		var bad: Dictionary = good.duplicate(true)
		spoil[what].call(bad)
		_check(not BattleRecord.can_start(bad), "a start with %s is not" % what)
	for bad in [null, [], "x", {}]:
		_check(not BattleRecord.can_start(bad), "nor %s" % [bad])
	Bot.tidy()


## The captain's door, on this PC alone: nonsense, silence, another version, a friend turned away, let in, gone and back, and no room.
func _test_at_the_door() -> void:
	Game.new_campaign()
	var net: Net = Game.net
	var at := 0
	for i in 20:  # (another run of the tests may be at it too)
		at = randi_range(30000, 60000)
		if net.host(at, true) == "":
			break
	_check(net.is_host(), "the door opens")
	var rude := _caller(at)
	_check(await _met(rude), "somebody connects")
	for bytes in ["{", "[1]", "{\"m\": 3}", "{\"m\": \"let_in\"}", "{\"m\": \"order\", \"o\": {}}"]:
		_say(rude, bytes)
	await _wait(0.4)
	_check(net.asking().is_empty() and net.inside().is_empty() and Game.players.is_empty(), "nonsense gets nobody in")
	_say(rude, JSON.stringify({"m": "hello", "net": Net.VERSION, "rules": "other rules", "name": "Rui"}))
	var told := await _hear(rude, "refused")
	_check(told.get("why") == "version" and str(told.get("version")).contains(BattleRecord.rules_version()), "another version is told both versions: %s" % told)
	var friend := _caller(at)
	await _met(friend)
	var hello := {"m": "hello", "net": Net.VERSION, "rules": BattleRecord.rules_version(), "name": "[i]Bia"}
	_say(friend, JSON.stringify(hello))
	await _wait(0.4)
	_check(net.asking().size() == 1 and Game.players.is_empty(), "a friend asks, and waits")
	net.turn_away(net.asking()[0])
	_check((await _hear(friend, "refused")).get("why") == "no", "turned away, and told")
	friend = _caller(at)
	await _met(friend)
	_say(friend, JSON.stringify(hello))
	await _wait(0.4)
	net.let_in(net.asking()[0])
	var inside := await _hear(friend, "in")
	_check(int(inside.get("seat", -1)) == 1 and Players.shared() and Players.name_of(1) == "iBia" and _whose() == [0, 1, 0, 1], "let in: a seat, and fighters of their own")
	var company := await _hear(friend, "company")
	_check(company.get("members") is Array and company["members"].size() == 4 and BattleRecord.sheet_from_afar(company["members"][0]) != null, "and shown the company")
	var third := _caller(at)
	await _met(third)
	_say(third, JSON.stringify(hello))
	_check((await _hear(third, "refused")).get("why") == "full", "there is room for one")
	friend.close()
	await _until(func(): return net.inside().is_empty())
	_check(net.inside().is_empty() and Players.shared() and _whose() == [0, 1, 0, 1], "gone: the fighters stay theirs")
	var back := _caller(at)
	await _met(back)
	_say(back, JSON.stringify(hello.merged({"pass": inside.get("pass")})))
	_check(int((await _hear(back, "in")).get("seat", -1)) == 1 and net.asking().is_empty(), "back with their pass: straight in")
	net.close()
	_check(net.role == Net.Role.OFF and net.guests.is_empty(), "and the door closes")
	for p in [rude, back, third]:
		p.close()
	Game.players = []


func _caller(at: int) -> ENetMultiplayerPeer:
	var p := ENetMultiplayerPeer.new()
	p.create_client("127.0.0.1", at)
	return p


func _say(p: ENetMultiplayerPeer, text: String) -> void:
	p.set_target_peer(1)
	p.put_packet(text.to_utf8_buffer())
	p.poll()


func _met(p: ENetMultiplayerPeer) -> bool:
	return await _until(func():
		p.poll()
		return p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED)


## The next message of that kind ({}: none came).
func _hear(p: ENetMultiplayerPeer, kind: String) -> Dictionary:
	var found := [{}]
	await _until(func():
		p.poll()
		while found[0].is_empty() and p.get_available_packet_count() > 0:
			var said = JSON.parse_string(p.get_packet().get_string_from_utf8())
			if said is Dictionary and said.get("m") == kind:
				found[0] = said
		return not found[0].is_empty())
	return found[0]


func _until(what: Callable, seconds := 6.0) -> bool:
	var began := Time.get_ticks_msec()
	while not what.call():
		if Time.get_ticks_msec() - began > seconds * 1000.0:
			return false
		await get_tree().process_frame
	return true


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


# ------------------------------------------------------------------ looking on (step 40e)

## Every window a friend can open, and every button in them that can still be pressed: the campaign stays as it was. A new button that
## changes it and is not marked (UIStyle.deed) is found here.
func _test_only_looking() -> void:
	Bot.set_up_campaign(42)
	Game.pending_battle = {}
	Game.gold = 100000
	for id in ["axe", "helmet", "buckler", "greatsword"]:
		Game.stash_add(id, 3)
	Game.gain_goods({"amber": 2})
	Game.company[0].level_ups = maxi(1, Game.company[0].level_ups)
	Game.company[0]._roll_level_up(Game.rng)
	Game.company[1].level_ups = 0
	Game.company[1].skill_points = 3
	Game.company[1].hp = 5
	var town: Town = Game.world.towns[0]
	town.kind = "city"
	Game.world.player_pos = Game.world.cell_center(town.cell)
	Game.visit_town(town)
	if Game.accept_contract(town, 0):
		Game.contracts[0]["done"] = true
		Game.contracts[0]["town_id"] = town.id
	var map: WorldMap = load(Game.WORLD_SCENE).instantiate()
	add_child(map)
	var hud: WorldHUD = map.hud
	town.facilities = ["surgeon", "weaponsmith", "kennel", "church", "bathhouse", "alchemist", "trophy_house", "merchants_hall", "goldsmith", "stables", "training_ground", "fighting_pit"]
	Comforts.remember("Old Tom")  # steps 42c and 42d: something to do in each
	Trophies.refresh(town, Game.day())
	Goods.restock_hall(town, Game.day())
	Pit.refresh(town, Game.rng, Game.day())  # step 42f
	Game.goods = {str(town.orders[0]["id"]): int(town.orders[0]["n"]) + 1, "silver_spoons": 1, "salt": 1, "venom_gland": 1}
	Game.company[0].gain_xp(1000, Game.rng)
	Game.company[0].learn_as_kit(Game.rng)
	town.refresh_shops(Game.rng, Game.day(), 0)  # step 42b
	town.refresh_kennel(Game.rng, Game.day())
	Game.stash.append("axe")
	var windows := {"town": func(): hud.show_town(town), "tavern": func(): hud.show_place(town, "tavern"), "inn": func(): hud.show_place(town, "inn"),
		"smith": func(): hud.show_place(town, "smith"), "surgeon": func(): hud.show_place(town, "surgeon"),  # step 42a
		"weaponsmith": func(): hud.show_place(town, "weaponsmith"), "kennel": func(): hud.show_place(town, "kennel"),  # steps 42b, 43a
		"church": func(): hud.show_place(town, "church"), "bathhouse": func(): hud.show_place(town, "bathhouse"), "alchemist": func(): hud.show_place(town, "alchemist"),
		"trophy_house": func(): hud.show_place(town, "trophy_house"), "merchants_hall": func(): hud.show_place(town, "merchants_hall"), "goldsmith": func(): hud.show_place(town, "goldsmith"),
		"stables": func(): hud.show_place(town, "stables"), "training_ground": func(): hud.show_place(town, "training_ground"), "fighting_pit": func(): hud.show_place(town, "fighting_pit"),
		"market": func(): hud.show_market(town), "company": func(): map.open_company(),
		"wounded": func(): hud.show_company(map.close_company, 1), "skills": func(): hud.show_company(map.close_company, 1, true),
		"journal": func(): map.open_quest(), "relations": func(): map.open_relations(), "watch": func(): map.toggle_watch(), "menu": func(): map.open_pause_menu()}
	# The captain's own windows do have deeds in them: the same search finds them.
	var could := 0
	for name in windows:
		map.modal_open = false
		windows[name].call()
		could += _buttons(hud).size()
	Game.borrowed = true
	Game.net.seat = 1
	var before := JSON.stringify(Game.to_save_dict(false))
	var whole := JSON.stringify(Game.to_save_dict())
	var pressed := 0
	var greyed := 0
	for name in windows:
		map.modal_open = false
		windows[name].call()
		greyed += hud._modal_box.find_children("*", "Button", true, false).filter(func(b): return b.disabled and (b.tooltip_text.begins_with("The captain decides this") or b.tooltip_text.contains("plays this fighter"))).size()
		# The same button over and over (a skill of the tree, a fighter of the list) is pressed three times: they do the same thing.
		var kinds := {}
		var chosen: Array = []
		var there := _buttons(hud)
		for i in there.size():
			var kind := str(there[i].pressed.get_connections().map(func(c): return str(c["callable"].get_method())))
			kinds[kind] = int(kinds.get(kind, 0)) + 1
			if kinds[kind] <= 3:
				chosen.append(i)
		for i in chosen:
			map.modal_open = false
			windows[name].call()
			var all := _buttons(hud)
			if i >= all.size():
				break
			var b: Button = all[i]
			var what := b.text
			if ["Leave", "Quit game"].has(what) and name == "menu":
				continue  # (they leave the captain's campaign: that is theirs to do)
			b.pressed.emit()
			pressed += 1
			for menu in hud._modal_box.find_children("*", "PopupMenu", true, false):
				menu.hide()
			var after := JSON.stringify(Game.to_save_dict(false))
			_check(after == before, "looking on, \"%s\" in the %s window changes nothing" % [what if what != "" else str(b.name), name])
			before = after
		_check(JSON.stringify(Game.to_save_dict()) == whole, "looking on, nothing in the %s window changes the world" % name)
	_check(pressed > 20 and greyed > 12 and could > 30, "looking on: %d buttons pressed, %d greyed out, %d for the captain" % [pressed, greyed, could])
	map.modal_open = false
	hud.close_modal()
	for key in [KEY_SPACE, KEY_R, KEY_L]:
		var press := InputEventKey.new()
		press.keycode = key
		press.pressed = true
		map._unhandled_input(press)
	map._on_left_click(Game.world.cell_center(Game.world.towns[1].cell))
	_check(map.paused and not map.camping and not map.lying and Game.world.player_path.is_empty() and not map.modal_open, "nor do the road's keys and a click on the map")
	map._on_left_click(Game.world.cell_center(town.cell))
	_check(hud.modal_kind == "town", "but the settlement the company is in can be looked at")
	map.free()
	await get_tree().process_frame
	Game.net.seat = -1
	Game.clear_campaign()
	Bot.tidy()


func _buttons(hud: WorldHUD) -> Array:
	return hud._modal_box.find_children("*", "Button", true, false).filter(func(b): return not b.disabled and b.is_visible_in_tree())


## The captain's campaign never goes into a friend's saves: not by itself, not by the menu, not when the window is closed.
func _test_never_saved() -> void:
	Game.new_campaign()
	_check(SaveSystem.exists(SaveSystem.AUTOSAVE), "a campaign of one's own saves itself")
	var path := SaveSystem.slot_path(SaveSystem.AUTOSAVE)
	var own := FileAccess.get_md5(path)
	var theirs := Game.to_save_dict()
	theirs["gold"] = 7
	_check(Game.apply_save_dict(theirs), "the captain's, opened here")
	Game.borrowed = true
	Game.autosave()
	Game._notification(NOTIFICATION_WM_CLOSE_REQUEST)
	Game.visit_town(Game.world.towns[0])
	_check(not Game.can_save() and not Game.save_game("slot_2") and not SaveSystem.exists("slot_2") and FileAccess.get_md5(path) == own, "is never saved")
	_check(Game.load_game(SaveSystem.AUTOSAVE, false) and not Game.borrowed and Game.gold != 7 and Game.can_save(), "one's own, loaded again, is one's own")
	Game.borrowed = true
	Game.new_campaign()
	_check(not Game.borrowed, "and so is a new one")


## What comes about the campaign, whatever it holds: the true parts are taken, and nothing else breaks it.
func _test_parts_from_afar() -> void:
	Game.new_campaign(null, PAIR)
	var link: CampaignLink = Game.net.campaign
	link._told = JSON.parse_string(JSON.stringify(Game.to_save_dict(false)))
	Game.borrowed = true
	var w := Game.world
	var town: Dictionary = w.towns[1].to_dict()
	town["sacked_until"] = 99
	link.hear({"m": "part", "what": "town", "i": 1.0, "d": JSON.parse_string(JSON.stringify(town))})
	_check(Game.world == w and w.towns[1].sacked_until == 99 and w.towns[1].id == 1, "a settlement is replaced where it stands")
	link.hear({"m": "part", "what": "game", "d": {"gold": 12.0, "glory": "x", "unknown": 5.0}})
	_check(Game.gold == 12 and Game.glory == 0 and Game.company.size() == 4 and Players.shared(), "the purse is, and a glory that is none is not")
	var band: EnemyParty = w.parties[0]
	var was := band.pos
	link.hear({"m": "part", "what": "bands", "ids": [float(band.id)], "d": []})
	_check(w.parties == [band], "bands that are gone go")
	link.hear({"m": "tick", "t": 3.5, "p": [w.player_pos.x + 10.0, w.player_pos.y], "on": [false, true, false], "do": "market", "b": [[float(band.id), was.x + 20.0, was.y]], "c": [], "way": [[1.0, 2.0]]})
	link.glide(0.05)
	_check(Game.day() == 3 and link.doing == "market" and w.player_path == [Vector2(1, 2)] and band.pos.x > was.x and band.pos.x < was.x + 20.0, "the hour, the way, and a band walking on")
	var before := JSON.stringify(Game.to_save_dict())
	for odd in [{"m": "part"}, {"m": "part", "what": 5}, {"m": "part", "what": "town", "i": 900.0, "d": {}}, {"m": "part", "what": "town", "i": 0.0, "d": 4}, {"m": "part", "what": "game", "d": []},
			{"m": "part", "what": "game", "d": {"company": [5]}}, {"m": "part", "what": "game", "d": {"company": range(400)}}, {"m": "part", "what": "bands", "ids": 3, "d": []}, {"m": "part", "what": "lairs", "d": "x"},
			{"m": "log"}, {"m": "log", "line": 5}, {"m": "campaign"}, {"m": "campaign", "d": {"world": {}, "company": []}}, {"m": "campaign", "d": {"world": 3}}]:
		link.hear(odd)
		_check(JSON.stringify(Game.to_save_dict()) == before and process_mode != PROCESS_MODE_DISABLED, "nothing comes of %s, and the screen is not left frozen" % [odd])
	link.hear({"m": "tick", "t": "x", "p": 5, "on": 3, "b": [[1], "x", [{}, [], null]], "c": 9, "left": "y"})
	_check(Game.world == w and Game.time_days >= 0.0, "nor does a broken tick break it")
	Game.clear_campaign()


# ------------------------------------------------------------------ hands on (step 40f)

## Each request as a friend's PC sends it, looked at by the captain's.
func _test_requests() -> void:
	Game.new_campaign(null, PAIR)
	Game.gold = 100000
	var town: Town = Game.world.towns[0]
	town.kind = "city"
	Game.world.player_pos = Game.world.cell_center(town.cell)
	Game.visit_town(town)
	Game.stash.clear()
	Game.stash_wear.clear()
	var hers: Combatant = Game.company[1]
	var his: Combatant = Game.company[0]
	var mine := func(v: Dictionary) -> Dictionary: return v.merged({"who": 1.0, "name": hers.display_name})
	for m in [hers, his]:
		m.set_gear("head", "")
		m.bag.clear()
	Game.stash_add("axe")
	Game.stash_add("helmet")
	_check(Requests.carry_out_for(1, "equip", mine.call({"i": 1.0, "id": "helmet"})) and hers.gear("head") == "helmet" and Game.stash == ["axe"], "their own fighter equipped")
	_check(not Requests.carry_out_for(1, "equip", mine.call({"i": 1.0, "id": "helmet"})), "the same again: it is gone")
	_check(Requests.carry_out_for(1, "wear_to_bag", mine.call({"id": "head"})) and hers.bag_ids() == ["helmet"], "to the bag")
	_check(Requests.carry_out_for(1, "bag_swap", mine.call({"i": 0.0, "id": "helmet"})) and hers.gear("head") == "helmet", "and on again")
	_check(Requests.carry_out_for(1, "unequip", mine.call({"id": "head"})) and Game.stash.has("helmet"), "taken off")
	_check(Requests.carry_out_for(1, "stash_to_bag", mine.call({"i": 77.0, "id": "helmet"})) and hers.bag_ids() == ["helmet"], "found where it has moved to")
	_check(Requests.carry_out_for(1, "bag_to_stash", mine.call({"i": 0.0, "id": "helmet"})) and hers.bag.is_empty(), "and back to the stash")
	_check(not Requests.carry_out_for(1, "unequip", mine.call({"id": "right_hand"})) and not Requests.carry_out_for(1, "unequip", mine.call({"id": "tail"})), "a weapon hand is never empty, and a tail holds nothing")
	hers.level_ups = 1
	hers._roll_level_up(Game.rng)
	var pick := str(hers.level_rolls.keys().filter(func(s): return not hers.level_lessons.has(s))[0])
	_check(not Requests.carry_out_for(1, "level_up", mine.call({"fields": ["hp"]})) and not Requests.carry_out_for(1, "level_up", mine.call({"fields": 3})), "no level spent on what is no stat")
	_check(Requests.carry_out_for(1, "level_up", mine.call({"fields": [pick]})) and hers.level_ups == 0, "their level spent")
	hers.skill_points = 1
	hers.level = 20
	var skill := str(hers.skill_pool.filter(func(s): return hers.can_learn_skill(s))[0])
	_check(Requests.carry_out_for(1, "learn", mine.call({"id": skill})) and hers.has_skill(skill) and not Requests.carry_out_for(1, "learn", mine.call({"id": skill})), "a skill learned, once")
	# Another's fighter, for every one of them.
	for kind in Requests.GEAR:
		var before := JSON.stringify(Game.to_save_dict(false))
		_check(not Requests.carry_out_for(1, kind, {"who": 0, "name": his.display_name, "i": 0, "id": "axe", "fields": [pick]}) and JSON.stringify(Game.to_save_dict(false)) == before, "%s: not another's fighter" % kind)
		_check(not Requests.carry_out_for(1, kind, {"who": 1, "name": "Nobody"}), "%s: nor somebody who is gone" % kind)
	_check(Requests.carry_out_for(0, "equip", {"who": 0, "name": his.display_name, "i": 0, "id": "helmet"}), "each their own")
	# Trade: anybody's, but only where the company is.
	var here := {"town": 0.0}
	Game.beasts.clear()
	town.goods = {"amber": 1}
	town.market = ["axe", "spear"]
	var gold := Game.gold
	_check(Requests.carry_out_for(1, "buy_item", here.merged({"i": 0, "id": "spear"})) and town.market == ["axe"] and Game.stash.has("spear") and Game.gold < gold, "bought: the thing asked for, not what stands in its place")
	_check(not Requests.carry_out_for(1, "buy_item", here.merged({"i": 0, "id": "spear"})), "the last one goes to whoever asked first")
	_check(Requests.carry_out_for(1, "sell_item", here.merged({"i": 0, "id": "axe"})), "sold")
	_check(Requests.carry_out_for(1, "buy_good", here.merged({"id": "amber"})) and Requests.carry_out_for(1, "sell_good", here.merged({"id": "amber"})), "goods too")
	var food := str(Supplies.sold_at(town, Game.day())[0])
	_check(Requests.carry_out_for(1, "buy_supply", here.merged({"id": food})) and Requests.carry_out_for(1, "sell_supply", here.merged({"i": 0, "id": str(Game.supplies[0]["kind"])})), "and supplies")
	Game.company[2].set_wear("chest", 1) if Game.company[2].gear("chest") != "" else Game.company[2].set_wear("right_hand", 1)
	if Game.smith_cost(town) > 0:
		_check(Requests.carry_out_for(1, "mend", here) and Game.smith_cost(town) == 0, "and the smith mends for anybody")
	for kind in Requests.TRADE:
		_check(not Requests.carry_out_for(1, kind, {"town": 1, "i": 0, "id": "axe"}), "%s: not where the company is not" % kind)
		_check(not Requests.carry_out_for(1, kind, {"town": -4}) and not Requests.carry_out_for(1, kind, {}), "%s: nor nowhere" % kind)
	for kind in ["hire", "rest", "camp", "accept", "save", "", "give_fighter"]:
		_check(not Requests.carry_out_for(1, kind, here.merged({"i": 0})) and not Requests.may(1, kind), "\"%s\" is the captain's" % kind)
	Game.pending_battle = {"x": 1}
	_check(not Requests.carry_out_for(1, "mend", here) and not Requests.carry_out_for(1, "unequip", mine.call({"id": "legs"})), "and nothing in the middle of a battle")
	Game.pending_battle = {}
	# Whose buttons are whose.
	Game.borrowed = true
	Game.net.seat = 1
	_check(Requests.not_here("equip", hers) == "" and Requests.not_here("equip", his).contains("Ana") and Requests.not_here("buy_item") == "" and Requests.not_here("") != "", "on a friend's screen: their own fighters, the trade, and nothing else")
	Game.borrowed = false
	Game.net.seat = -1
	_check(Requests.not_here("equip", hers) == "" and Requests.not_here("") == "", "beside each other on one PC, everything")
	Game.clear_campaign()


## Every event that can begin, told to another PC and read there: the same page, word for word, with nothing broken on the way.
func _test_events_told() -> void:
	Game.new_campaign(null, PAIR)
	Game.gold = 5000
	var link: CampaignLink = Game.net.campaign
	var told := 0
	for id in Events.EVENTS:
		if not Game.start_event(id, {"town": Game.world.towns[0], "faction": "bandits", "loot": 80, "fallen": ["Olaf"]}):
			continue
		var ev := Game.event_now
		var page := [Events.title(ev), Events.page_text(ev), Events.choice_texts(ev), ev["choices"].map(func(c): return Events.choice_tip(c, ev)), Events.picture(ev)]
		link._hear_event(JSON.parse_string(JSON.stringify(CampaignLink._plain_event(ev), "", false, true)))
		var there := Game.event_now
		_check(not there.is_empty() and there != ev, "%s arrives" % id)
		if not there.is_empty():
			var same := [Events.title(there), Events.page_text(there), Events.choice_texts(there), there["choices"].map(func(c): return Events.choice_tip(c, there)), Events.picture(there)]
			_check(same == page, "%s reads the same there: %s" % [id, same if same != page else ""])
			told += 1
		Game.event_now = {}
	_check(told > 30, "most of the events can be told (%d)" % told)
	for odd in [null, 5, {}, {"id": "no_such"}, {"id": "town_fair"}, {"id": "town_fair", "text": "x", "name": "y", "choices": 3}, {"id": "town_fair", "text": "x", "name": "y", "choices": [4]},
			{"id": "town_fair", "text": "x", "name": "y", "choices": [{"text": "a", "_label": "b"}]}]:
		link._hear_event(odd)
		_check(Game.event_now.is_empty() and link._event.is_empty(), "no event: %s" % [odd])
	Game.clear_campaign()
