extends Node
## Step 40d: one of two games on this PC playing together through the real windows. Not a suite: tools/net_try.ps1 starts both, the
## captain's and the friend's, for each case, and reads what they print. Only this PC can reach the port.
## Options after --: --side=captain|friend, --case=NAME, --port=N, --share=FOLDER (where the two compare notes), --shots=FOLDER (pictures, when
## not headless).
##
## The cases: "map" (the captain travels, buys, hires and camps while the friend looks on: step 40e), "hands" (the friend equips, levels up,
## trades, stops the company, answers an event and points at things, and tries what is not theirs to do: step 40f), "whole" (two battles from start to end), "laid" (the company's own ambush: both place their fighters), "leaves" (the friend's
## game closes in the middle and comes back), "apart" (the friend's battle is tampered with), "captain" (the captain leaves in the
## middle), "taken" (the friend gives no orders: the captain plays on without them), "liar" (a friend's game that sends orders it may not, and nonsense), "version" (another version of the game), "no" (turned away).

const Bot := preload("res://tests/battle_bot.gd")
const LIMIT := 60.0

var side := ""
var case := ""
var port := 0
var shots := ""
var share := ""
var rng := RandomNumberGenerator.new()
var _ok := true


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--side="):
			side = arg.get_slice("=", 1)
		elif arg.begins_with("--case="):
			case = arg.get_slice("=", 1)
		elif arg.begins_with("--port="):
			port = int(arg.get_slice("=", 1))
		elif arg.begins_with("--share="):
			share = arg.get_slice("=", 1)
		elif arg.begins_with("--shots="):
			shots = arg.get_slice("=", 1)
	SaveSystem.save_dir = "user://saves_net_%s" % side
	Loc.set_language("en" if side == "captain" else "pt_BR", false)
	Tips.on = false
	rng.seed = 3 if side == "captain" else 8
	if get_parent() is Window and get_tree().current_scene == self:
		_step_out.call_deferred()  # stays when the scenes change


func _step_out() -> void:
	get_tree().current_scene = null
	get_tree().create_timer(LIMIT, true, false, true).timeout.connect(func():
		_check(false, "it took too long")
		_end())
	if side == "captain":
		await _captain()
	else:
		await _friend()
	_end()


var _own_save := ""
## What the friend was told when a battle ended without them.
var _why := ""


func _end() -> void:
	if side == "friend":
		Game.autosave()
		_check(_own_save != "" and FileAccess.get_md5(SaveSystem.slot_path(SaveSystem.AUTOSAVE)) == _own_save, "the friend's own save is untouched")
	print("NET %s %s: %s" % [case, side, "OK" if _ok else "FAILED"])
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_ok = false
	print("NET %s %s: %s %s" % [case, side, "ok  " if condition else "FAIL", what])


func _until(what: Callable, seconds := 40.0) -> bool:
	var began := Time.get_ticks_msec()
	while not what.call():
		if Time.get_ticks_msec() - began > seconds * 1000.0:
			return false
		await get_tree().process_frame
	return true


func _scene(type) -> bool:
	return is_instance_of(get_tree().current_scene, type) and get_tree().current_scene.is_node_ready()


func _shot(name: String) -> void:
	if shots == "" or DisplayServer.get_name() == "headless":
		return
	await get_tree().create_timer(0.3, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join("%s_%s.png" % [name, side]))


# ------------------------------------------------------------------ the captain

func _captain() -> void:
	Bot.set_up_campaign(42)
	var fight := Game.pending_battle
	Game.pending_battle = {}
	for m in Game.company:  # hardy enough to live through three rounds of a bot's orders, whatever the dice: what is tried is what comes after
		m.max_hp += 400
		m.hp = m.max_hp
	Game.set_players([])  # played alone until the friend comes
	Net.my_name = "Ana"
	if case == "laid":
		fight.merge({"laid": true, "terrain": "forest", "faction": "bandits", "tier": 1, "enemies": ["raider", "raider", "raider_archer"], "allies": []}, true)
		fight.erase("vip")
	get_tree().change_scene_to_file(Game.WORLD_SCENE)
	await _until(func(): return _scene(WorldMap))
	var map: WorldMap = get_tree().current_scene
	map.open_pause_menu()
	map.hud.show_players()
	await _shot("closed")
	_check(Game.net.host(port, true) == "", "the campaign is open to a friend")
	if case == "version":
		_check(await _until(func(): return Game.net.guests.values().any(func(g): return g["stage"] == "out")), "another version is turned out")
		await get_tree().create_timer(3.0, true, false, true).timeout
		_check(Game.net.guests.is_empty() and Game.players.is_empty(), "and nothing has changed here")
		return
	_check(await _until(func(): return not Game.net.asking().is_empty()), "somebody asks to come in")
	_check(Game.players.is_empty() and Game.net.inside().is_empty(), "nobody comes in unasked")
	await _shot("asked")
	if case == "no":
		map.hud.find_child("TurnAway", true, false).pressed.emit()
		await get_tree().create_timer(3.0, true, false, true).timeout
		_check(Game.net.guests.is_empty() and Game.players.is_empty(), "turned away, and gone")
		return
	map.hud.find_child("LetIn", true, false).pressed.emit()
	_check(Players.shared() and Players.name_of(1) == "Bia" and Game.company.map(func(m): return m.player) == [0, 1, 0, 1], "let in: the company is shared out")
	await _shot("here")
	_check(await _until(func(): return not Game.net.campaign.viewers.is_empty()), "the friend sees the campaign")
	if case == "map":
		await _captains_road(map)
	elif case == "hands":
		await _captain_lets_them(map)
	await get_tree().create_timer(1.5, true, false, true).timeout
	var rounds := 3 if case != "laid" else 2
	await _captains_battle(fight.duplicate(), rounds)
	if case == "captain":
		return
	_check(await _until(func(): return _scene(WorldMap)), "back on the map")
	_check(Game.world != null and not Game.company.is_empty() and Game.pending_battle.is_empty(), "the campaign goes on")
	if case in ["whole", "leaves", "apart", "taken"]:
		await get_tree().create_timer(2.5, true, false, true).timeout
		_check(Game.net.inside().size() == 1, "the friend is there for the next one")
		fight["battle_seed"] = 77
		fight["allies"] = []
		fight.erase("vip")
		for m in Game.company:
			m.hp = m.max_hp
		Game.join_company(Combatant.create_recruit("farmer", rng))
		Game.company[-1].player = 1  # (the first battle may have left the friend with nobody)
		await _captains_battle(fight, 1, true)
		await _until(func(): return _scene(WorldMap))
	await get_tree().create_timer(2.0, true, false, true).timeout  # the friend sees the end
	Game.net.close()


## The captain stands in a settlement and lets the friend have their hands on things; each is looked at here, where it is done.
func _captain_lets_them(map: WorldMap) -> void:
	map.close_pause_menu()
	var w := Game.world
	var town: Town = w.towns[0]
	Game.days_since_event = -1000.0
	Game.encounter_grace = 1000.0
	Game.gold = 5000
	town.kind = "city"
	w.player_pos = w.cell_center(town.cell)
	Game.visit_town(town)
	for m in Game.company:
		m.set_gear("head", "")
		m.level_ups = 1
		m._roll_level_up(Game.rng)
	Game.stash.clear()
	Game.stash_wear.clear()
	Game.stash_add("helmet")
	Game.stash_add("helmet")
	var theirs: Combatant = Game.company[1]
	var own: Combatant = Game.company[0]
	var before := JSON.stringify(own.to_dict())
	map.open_company()  # with the captain's own window open meanwhile
	var give: Button = map.hud.find_child("HandOver", true, false)
	(map.hud._modal_box.get_child(0) as CompanyScreen)._select(1)
	_check(map.hud._modal_box.find_children("*", "Button", true, false).filter(func(b): return b.disabled and b.tooltip_text.contains("plays this fighter")).size() > 2 and give != null,
		"the friend's fighters are the friend's to equip while they are here")
	await _shot("theirs")
	_check(await _until(func(): return theirs.gear("head") == "helmet"), "the friend equips their own")
	_check(await _until(func(): return theirs.level_ups == 0), "and raises their level")
	_check(await _until(func(): return Game.log_lines.any(func(l): return l.contains("Bought") and l.contains("(Bia)"))), "and buys, and the journal says who")
	map.close_company()
	_check(await _until(func(): return FileAccess.file_exists(share.path_join("map.lied"))), "the friend has tried the rest")
	_check(JSON.stringify(own.to_dict()) == before and Game.company.size() == 4 and Game.stash.count("helmet") == 1 and not map.camping, "nothing that is the captain's was done")
	# On the way: a friend's window holds the time; the captain goes on; the friend stops the company.
	_check(await _until(func(): return Game.net.campaign.held() == "Bia"), "the friend has a window open")
	w.player_path = w.find_path(w.player_pos, w.towns[1].cell)
	map.paused = false
	var hour := Game.time_days
	await get_tree().create_timer(1.0, true, false, true).timeout
	_check(is_equal_approx(Game.time_days, hour) and map.hud._state_label.text.contains("Bia"), "and time stands still: %s" % map.hud._state_label.text)
	await _shot("held")
	map.toggle_pause()
	await get_tree().create_timer(1.0, true, false, true).timeout
	_check(Game.time_days > hour and not map.paused, "until the captain goes on without waiting")
	FileAccess.open(share.path_join("map.moving"), FileAccess.WRITE).close()
	_check(await _until(func(): return map.paused), "the friend stops the company")
	# An event.
	Game.event_days.erase("town_fair")
	_check(Game.start_event("town_fair", {"town": town}), "something happens")
	map._open_event()
	_check(await _until(func(): return Game.net.campaign.wishes.get(1, -1) == 1), "the friend says what they would do")
	await get_tree().process_frame
	_check(map.hud.find_child("Wish_1", true, false) != null, "and it shows beside the choice")
	await _shot("wish")
	map.hud._event_choose(0)
	map.event_finished({})
	map.paused = true
	_check(await _until(func(): return not map._marks.is_empty()), "the friend points at a place of the map")
	Game.net.point_at(w.cell_center(w.towns[1].cell))
	await _captain_writes_down()


## The captain's days on the road: everything a friend can see changes at least once.
func _captains_road(map: WorldMap) -> void:
	map.close_pause_menu()
	var w := Game.world
	Game.days_since_event = -1000.0  # no event, and nobody in the way: they have their own windows
	Game.encounter_grace = 1000.0
	Game.gold = 5000
	print("NET map captain: the campaign is %d KB" % (Game.net.sent_bytes / 1024))
	var before := Game.net.sent_bytes
	var began := Time.get_ticks_msec()
	var towns := w.towns.slice(1)
	towns.sort_custom(func(a, b): return w.cell_center(a.cell).distance_to(w.player_pos) < w.cell_center(b.cell).distance_to(w.player_pos))
	var to: Town = towns[0]
	map.target_town = to
	w.player_path = w.find_path(w.player_pos, to.cell)
	map.paused = false
	Game.stash_add("axe")
	Game.stash_add("helmet")
	Game.equip_from_stash(Game.company[0], Game.stash.find("helmet"))
	Game.add_log("The captain writes a line.")
	await get_tree().create_timer(5.0, true, false, true).timeout  # (at the game's own pace: the friend watches them walk)
	Engine.time_scale = 5.0
	await _shot("road")
	_check(await _until(func(): return map.hud.modal_kind == "town", 60.0), "the company arrives")
	Engine.time_scale = 1.0
	await get_tree().create_timer(1.5, true, false, true).timeout
	if not to.recruits.is_empty():
		map.hire(to, 0)
	map.hud.show_market(to)
	Game.buy_supply(to, "grain")
	if not to.market.is_empty():
		Game.buy_item(to, 0)
	await get_tree().create_timer(2.0, true, false, true).timeout
	map.hud.show_town(to)
	map.leave_town()
	map.toggle_camp()
	Engine.time_scale = 8.0
	await get_tree().create_timer(3.0, true, false, true).timeout
	map.toggle_camp()
	Engine.time_scale = 1.0
	map.paused = true
	var seconds := (Time.get_ticks_msec() - began) / 1000.0
	print("NET map captain: %.1f KB a second on the road" % ((Game.net.sent_bytes - before) / 1024.0 / seconds))
	await _captain_writes_down()


## The campaign as it is, for the friend to compare.
func _captain_writes_down() -> void:
	await get_tree().create_timer(2.5, true, false, true).timeout
	var f := FileAccess.open(share.path_join("map.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(Game.to_save_dict(), "", false, true))
	f.close()
	_check(await _until(func(): return FileAccess.file_exists(share.path_join("map.seen")), 25.0), "the friend has compared the two")


func _captains_battle(fight: Dictionary, rounds: int, again := false) -> void:
	Game.pending_battle = fight
	Engine.time_scale = 12.0
	get_tree().change_scene_to_file(Game.BATTLE_SCENE)
	await _until(func(): return _scene(Battle))
	var b: Battle = get_tree().current_scene
	b.watch_fog = true
	_check(b.link != null and b.link.hosting and b.link.peers.size() == 1, "the battle is shared")
	var theirs := 0
	var pictured := false
	while b.state != Battle.State.ENDED:
		await get_tree().process_frame
		if b.state == Battle.State.PLAYER_INPUT and b.round_number > rounds:
			b._on_retreat_requested()  # in anybody's turn
		elif case == "captain" and b.round_number == 2 and not again:
			Game.net.close()
			await get_tree().process_frame
			_check(b.my_turn() or b.state == Battle.State.BUSY, "closed: every fighter is the captain's again")
			return
		elif b.my_turn() or b.state == Battle.State.PLACING:
			if b.state == Battle.State.PLACING and b.record.orders.size() > 5:
				b._on_end_turn_requested()
			else:
				_bots_order(b)
		elif b.state == Battle.State.PLAYER_INPUT:
			theirs += 1
			if case == "taken" and not again:
				b.hud.find_child("PlayOnAlone", true, false).pressed.emit()
				await get_tree().process_frame
				await get_tree().process_frame
				_check(b.hud.is_ask_open() and b.hud._ask_overlay.get_child(0).size.y < 400.0, "playing on without the friend is asked first, in a window that fits (%d high)" % int(b.hud._ask_overlay.get_child(0).size.y))
				await _shot("play_on")
				b.hud._ask_yes.pressed.emit()
				_check(b.link.peers.is_empty() and b.my_turn(), "and then their fighters are the captain's")
			if not pictured and not again:
				pictured = true
				await _shot("their_turn")
	var said := b.hud._log.get_parsed_text()
	_check(b.stale_fog == 0, "the fog was never out of date")
	if again or case in ["whole", "laid", "liar"]:
		_check(b.link.peers.size() == 1 and int(b.link._looked.values()[0]) > 3, "their fingerprints came and agree (%d looked at)" % int(b.link._looked.get(b.link.peers.keys()[0], 0)))
		_check(theirs > 0, "their turns were waited for")
	elif case == "leaves":
		_check(b.link.peers.is_empty() and said.contains("has left"), "the friend left: the captain played on")
	elif case == "apart":
		_check(b.link.peers.is_empty() and said.contains("no longer agree"), "the two came apart: the captain played on")
		_check(FileAccess.file_exists(BattleLink.APART_PATH), "and the battle is kept to look at")
	if case == "hands":
		_check(said.contains("Bia points at"), "the friend points at tiles in battle")
	print("NET %s captain: battle %s" % [case, _sum(b)])
	await _shot("end")
	b._on_restart_requested()


# ------------------------------------------------------------------ the friend

func _friend() -> void:
	if case == "version":
		BattleRecord._version = "another"
	Loc.set_language("pt_BR", false)
	# A campaign of the friend's own, saved: whatever happens, it must still be there afterwards, the same to the byte.
	Game.debug_seed = 5
	Game.new_campaign()
	_own_save = FileAccess.get_md5(SaveSystem.slot_path(SaveSystem.AUTOSAVE))
	Game.clear_campaign()
	await get_tree().create_timer(1.0, true, false, true).timeout
	get_tree().change_scene_to_file(Game.MENU_SCENE)
	await _until(func(): return _scene(MainMenu))
	_check(await _join(), "found the captain")
	var menu: MainMenu = get_tree().current_scene
	await _shot("asking")
	if case == "version" or case == "no":
		_check(await _until(func(): return Game.net.role == Net.Role.OFF and Game.net.note != ""), "told no")
		_check(Game.net.note.contains("versão") if case == "version" else Game.net.note.contains("não"), "and why: %s" % Game.net.note)
		_check(menu.find_child("JoinStatus", true, false).text == Game.net.note, "on the screen")
		await _shot("refused")
		return
	_check(await _until(func(): return _scene(WorldMap)), "let in, to the captain's map")
	_check(Game.borrowed and not Game.can_save() and Game.company.size() == 4 and Game.world.towns.size() > 5, "which is the captain's campaign, not to be saved here")
	if case == "map":
		await _friend_looks_on()
	elif case == "hands":
		await _friend_does()
	elif case == "taken":
		OS.delay_msec(8000)  # a PC that hangs for a while: the battle, and being left out of it, arrive in one go
	await _friends_battle(1)
	if case == "captain":
		_check(await _until(func(): return _scene(WaitingScreen)), "the captain left: back to the waiting screen")
		_check(Game.net.note.contains("comanda"), "and told so: %s" % Game.net.note)
		await _shot("captain_left")
		return
	if case == "apart" or case == "taken":
		_check(_why != "" and Game.net.status == "in", "told why, and still in: %s" % _why)
	_check(await _until(func(): return _scene(WorldMap)), "back on the captain's map")
	_check(Game.borrowed and not Game.can_save() and Game.pending_battle.is_empty(), "which is still not to be saved here")
	if case in ["whole", "leaves", "apart", "taken"]:
		await _friends_battle(2)
		await _until(func(): return _scene(WorldMap))
	_check(await _until(func(): return Game.net.role == Net.Role.OFF), "the captain closed: told so")
	_check(await _until(func(): return _scene(WaitingScreen)) and Game.world == null and not Game.borrowed, "and nothing of the campaign is left here")


func _friend_does() -> void:
	var map: WorldMap = get_tree().current_scene
	_check(await _until(func(): return Game.stash.count("helmet") == 2 and Game.company[1].level_ups == 1 and map.town_here() != null), "stands in a settlement, with things to do")
	map.open_company()
	var screen: CompanyScreen = map.hud._modal_box.get_child(0)
	_check(_press(screen, "Confirmar") == false and _press(screen, "Equipar") == false, "the captain's fighter is not theirs to equip")
	screen._select(1)
	await _shot("mine")
	_check(_press(screen, "Equipar"), "their own is")
	_check(await _until(func(): return Game.company[1].gear("head") == "helmet"), "and wears it, once the captain's PC has done it")
	await get_tree().create_timer(0.5, true, false, true).timeout
	screen = map.hud._modal_box.get_child(0)
	_check(screen.selected == 1, "the window is still on the same fighter")
	for stat in GameData.LEVEL_UP_STATS:
		if not Game.company[1].level_lessons.has(stat[0]):
			screen._toggle_pick(true, stat[0])
			break
	_check(_press(screen, "Confirmar"), "picks a stat for their level")
	_check(await _until(func(): return Game.company[1].level_ups == 0), "and it rises")
	map.close_company()
	map._on_left_click(Game.world.cell_center(map.town_here().cell))
	map.hud.show_market(map.town_here())
	var gold := Game.gold
	var on_sale := map.hud.find_children("BuySupply_*", "Button", true, false).filter(func(b): return not b.disabled)
	_check(not on_sale.is_empty(), "the market sells to them")
	if not on_sale.is_empty():
		on_sale[0].pressed.emit()
	_check(await _until(func(): return Game.gold < gold), "and the company's purse pays")
	# What is not theirs, asked for as a tampered game would.
	var link: CampaignLink = Game.net.campaign
	var who := {"who": 0, "name": Game.company[0].display_name}
	for forged in [["equip", who.merged({"i": 0, "id": "helmet"})], ["unequip", who.merged({"id": "legs"})], ["level_up", who.merged({"fields": ["melee_skill"]})], ["learn", who.merged({"id": "sturdy"})],
			["hire", {"town": 0, "i": 0}], ["rest", {}], ["camp", {}], ["", {}], ["buy_item", {"town": 1, "i": 0, "id": "axe"}], ["buy_supply", {"town": 0, "id": "no_such"}], ["sell_supply", {"town": 0, "i": -4}],
			["equip", {"who": 1, "name": Game.company[1].display_name, "i": 99, "id": "crown"}], ["mend", {"town": "x"}]]:
		link.request(forged[0], forged[1])
	Game.net.send(1, {"m": "ask", "k": 5, "v": "x"})
	Game.net.send(1, {"m": "would", "i": 7})
	Game.net.send(1, {"m": "mark", "at": "x"})
	await get_tree().create_timer(1.0, true, false, true).timeout
	FileAccess.open(share.path_join("map.lied"), FileAccess.WRITE).close()
	_check(await _until(func(): return FileAccess.file_exists(share.path_join("map.moving"))), "the market's window stays open meanwhile")
	map.hud.close_modal()
	map.modal_open = false
	await get_tree().create_timer(0.6, true, false, true).timeout
	map.toggle_pause()
	_check(await _until(func(): return map.paused), "Space stops the company")
	_check(await _until(func(): return map.hud.modal_kind == "event"), "the captain's event opens here too")
	var texts := map.hud._modal_box.find_children("Choice_*", "Button", true, false).map(func(b): return b.text)
	_check(texts.size() > 1 and texts == Array(Events.choice_texts(Game.event_now)).map(func(t): return "%d.  %s" % [Events.choice_texts(Game.event_now).find(t) + 1, t]), "in the friend's own language: %s" % [texts])
	map.hud.event_key(1)
	_check(await _until(func(): return map.hud.find_child("Wish_1", true, false) != null), "with what they would do marked")
	await _shot("event")
	_check(await _until(func(): return map.hud.modal_kind == ""), "and closes when the captain has chosen")
	Game.net.point_at(Game.world.cell_center(Game.world.towns[0].cell))
	_check(map._marks.size() == 1 and await _until(func(): return map._marks.any(func(m): return m[1] == 0)), "both point at places, and see each other's")
	await _shot("marks")
	await _friend_compares()


## Presses the first button with this text that can be pressed.
func _press(root: Node, text: String) -> bool:
	for b in root.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and not b.disabled:
			b.pressed.emit()
			return true
	return false


func _friend_looks_on() -> void:
	var map: WorldMap = get_tree().current_scene
	var w := Game.world
	_check(await _until(func(): return not w.player_path.is_empty()), "sees the captain set out")
	var from := w.player_pos
	var steps: Array = []
	for i in 40:
		var was := w.player_pos
		await get_tree().process_frame
		steps.append(w.player_pos.distance_to(was))
	_check(steps.max() < CampaignLink.LEAP and steps.filter(func(s): return s > 0.0).size() > 20, "the company walks, it does not jump (%.1f at most in a frame)" % steps.max())
	map.toggle_camp()
	map.toggle_ambush()
	map._on_left_click(w.cell_center(w.towns[0].cell))
	_check(not map.modal_open and map.hud._hint.text.contains("comanda"), "the road is not the friend's to choose: %s" % map.hud._hint.text)
	map.open_company()
	await _shot("company")
	map.close_company()
	await _shot("road")
	_check(await _until(func(): return map.town_here() != null and Game.net.campaign.doing != "", 60.0) and w.player_pos.distance_to(from) > 20.0, "sees the company arrive")
	map._on_left_click(w.cell_center(map.town_here().cell))
	_check(map.hud.modal_kind == "town", "and looks around the settlement")
	await _shot("town")
	map.hud.show_market(map.town_here())
	await _shot("market")
	_check(await _until(func(): return Game.net.campaign.doing == "market"), "the captain is in the market: %s" % map.hud._default_hint())
	map.hud.close_modal()
	map.modal_open = false
	_check(await _until(func(): return map.camping), "sees the camp")
	await _friend_compares()
	_check(Game.log_lines.any(func(l): return l.contains("The captain writes a line.")) and map.hud._log.get_parsed_text().contains("The captain writes a line."), "the journal too")


func _friend_compares() -> void:
	_check(await _until(func(): return FileAccess.file_exists(share.path_join("map.json")), 40.0), "the captain has written down the campaign")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var theirs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(share.path_join("map.json")))
	var mine: Dictionary = JSON.parse_string(JSON.stringify(Game.to_save_dict(), "", false, true))
	var apart: Array = []
	_differ(theirs, mine, "", apart)
	_check(apart.is_empty(), "the campaign seen is the captain's, all of it (%d differences: %s)" % [apart.size(), "; ".join(apart.slice(0, 12))])
	FileAccess.open(share.path_join("map.seen"), FileAccess.WRITE).close()


## Where two campaigns differ, but for what is not sent (CampaignLink) and fractions of a step.
func _differ(a, b, path: String, out: Array) -> void:
	var key := path.get_slice(".", path.get_slice_count(".") - 1)
	if (CampaignLink.NOT_SENT.has(key) and key != "world") or (path.contains("parties") or path.contains("carts")) and CampaignLink.ON_THE_MOVE.has(key) \
			or ["heal_buffer", "days_left", "next_party_id", "next_spawn_day", "next_lair_id", "next_lair_day", "meta"].has(key):
		return
	if (a is float or a is int) and (b is float or b is int):
		if absf(a - b) > (0.6 if path.contains("player_pos") or path.contains("player_path") else 0.0001):
			out.append("%s: %s here %s" % [path, a, b])
	elif typeof(a) != typeof(b):
		out.append("%s: another type" % path)
	elif a is Dictionary:
		for k in a:
			_differ(a[k], b.get(k), "%s.%s" % [path, k], out)
	elif a is Array:
		if a.size() != b.size():
			out.append("%s: %d here %d" % [path, a.size(), b.size()])
			return
		for i in a.size():
			_differ(a[i], b[i], "%s[%d]" % [path, i], out)
	elif a != b:
		out.append("%s: %s here %s" % [path, str(a).left(60), str(b).left(60)])


func _join() -> bool:
	var menu: MainMenu = get_tree().current_scene
	menu._show_join()
	menu.find_child("JoinName", true, false).text = "Bia"
	menu.find_child("JoinAddress", true, false).text = "127.0.0.1:%d" % port
	menu.find_child("JoinButton", true, false).pressed.emit()
	return await _until(func(): return Game.net.status == "asking" or Game.net.status == "in" or (Game.net.role == Net.Role.OFF and Game.net.note != ""))


func _friends_battle(which: int) -> void:
	_check(await _until(func(): return _scene(Battle)), "battle %d opens by itself" % which)
	if not _scene(Battle):
		return
	Engine.time_scale = 30.0 if which == 1 else 8.0
	var b: Battle = get_tree().current_scene
	b.watch_fog = true
	_check(b.link != null and not b.link.hosting and Game.players == ["Ana", "Bia"] or case == "liar", "shared, each with their own")
	var given := 0
	var lies := 0
	while is_instance_valid(b) and b.state != Battle.State.ENDED and get_tree().current_scene == b:
		await get_tree().process_frame
		if not is_instance_valid(b) or b.link == null or b.link.battle == null:
			_why = Game.net.note  # (noted now: with the captain back on the map already, the waiting screen may last one frame)
			return
		if case == "taken" and which == 1:
			continue  # gone for a coffee
		if case == "leaves" and which == 1 and given >= 3:
			await _leave_and_return()
			return
		if case == "apart" and which == 1 and given == 3:
			b.rng.randi()
			given += 1
		if case == "liar" and lies < 40:
			lies += 1
			_lie(b, lies)
		if case == "map" and given == 1 and b.my_turn():
			b._on_own_chosen("all")  # step 44d: from here on the AI plays this friend's fighters, through this PC's orders
			given += 1
		if b.on_their_own(b.current):
			continue
		if b.state == Battle.State.PLACING and not b.link.waiting and given < 4 or b.my_turn():
			if given == 0:
				await _shot("my_turn")
			var o := Bot.next_order(b, rng)
			if o["do"] != "begin":
				_check_mine(b, o)
				given += 1
				if case == "hands":
					Game.net.point_at(Vector2(b.current.cell))
				if case == "liar":  # right before a true order: it must not hold it up
					Game.net.send(1, {"m": "order", "b": b.link.number, "after": b.link.played, "o": {"do": "begin"}})
				b._order(o)
	if case == "captain":
		return
	_check(given > 0, "gave %d orders" % given)
	if case == "map":
		var left: Array = b.record.orders.filter(func(o): return o["do"] == "auto" and b.unit_numbered(o["unit"]).data.player == 1)
		_check(left.size() >= 2 and given == 2, "their fighters were left to the AI, an order a turn (%d)" % left.size())
	_check(b.stale_fog == 0, "the fog was never out of date")
	print("NET %s friend: battle %s" % [case, _sum(b)])
	await _shot("friend_end")
	b._on_restart_requested()


func _check_mine(b: Battle, o: Dictionary) -> void:
	var u := b.unit_numbered(int(o["unit"]))
	if u.data.player != 1 and b.state != Battle.State.PLACING:
		_check(false, "asked for an order for a fighter of the captain's")


func _bots_order(b: Battle) -> void:
	var o := Bot.next_order(b, rng)
	if o["do"] != "begin":
		b._order(o)


## The friend's game stops in the middle of a battle, and is back before it ends: let in at once, to wait for the next.
func _leave_and_return() -> void:
	Game.net._peer.close()
	_check(await _until(func(): return Game.net.role == Net.Role.OFF), "the connection is lost")
	await _until(func(): return _scene(WaitingScreen))
	await get_tree().create_timer(0.5, true, false, true).timeout
	get_tree().change_scene_to_file(Game.MENU_SCENE)
	await _until(func(): return _scene(MainMenu))
	await _join()
	_check(await _until(func(): return Game.net.status == "in", 10.0), "back, and let in without asking again")
	_check(await _until(func(): return _scene(WaitingScreen)) and await _until(func(): return Game.net.fighting), "waits: the captain is still fighting")
	await _shot("waiting")


## What a game that has been tampered with might send.
func _lie(b: Battle, n: int) -> void:
	var captains := b.units.filter(func(u): return u.is_company() and u.data.player == 0)
	var one: int = captains[0].number if not captains.is_empty() else 1
	var lies := [{"do": "end", "unit": one}, {"do": "retreat", "unit": one}, {"do": "retreat", "unit": b.current.number if b.current != null else 2},
		{"do": "move", "unit": one, "cell": [3, 3]}, {"do": "begin"}, {"do": "use", "unit": one, "id": "war_cry"}, null, [], "end", {"do": 5}]
	Game.net.send(1, {"m": "order", "b": b.link.number, "after": b.link.played if n % 2 == 0 else 100000, "o": lies[n % lies.size()]})
	Game.net.send(1, {"m": ["hello", "let_in", "battle", "print", "apart2"][n % 5], "b": b.link.number, "p": {"parts": "x"}, "start": {}})
	if n == 20:
		Game.net._peer.set_target_peer(1)
		Game.net._peer.put_packet("not json at all {{{".to_utf8_buffer())
		Game.net._peer.put_packet(PackedByteArray([255, 0, 254, 7]))


func _sum(b: Battle) -> String:
	return "%s %d orders %d turns" % [JSON.stringify(b.record.prints).md5_text().left(12), b.record.orders.size(), b.record.prints.size()]
