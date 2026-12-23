extends Node
## Step 40d: one of two games on this PC playing together through the real windows. Not a suite: tools/net_try.ps1 starts both, the
## captain's and the friend's, for each case, and reads what they print. Only this PC can reach the port.
## Options after --: --side=captain|friend, --case=NAME, --port=N, --shots=FOLDER (pictures, when not headless).
##
## The cases: "whole" (two battles from start to end), "laid" (the company's own ambush: both place their fighters), "leaves" (the friend's
## game closes in the middle and comes back), "apart" (the friend's battle is tampered with), "captain" (the captain leaves in the
## middle), "taken" (the friend gives no orders: the captain plays on without them), "liar" (a friend's game that sends orders it may not, and nonsense), "version" (another version of the game), "no" (turned away).

const Bot := preload("res://tests/battle_bot.gd")
const LIMIT := 60.0

var side := ""
var case := ""
var port := 0
var shots := ""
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


func _end() -> void:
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
	await get_tree().create_timer(2.5, true, false, true).timeout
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
	print("NET %s captain: battle %s" % [case, _sum(b)])
	await _shot("end")
	b._on_restart_requested()


# ------------------------------------------------------------------ the friend

func _friend() -> void:
	if case == "version":
		BattleRecord._version = "another"
	Loc.set_language("pt_BR", false)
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
	_check(await _until(func(): return _scene(WaitingScreen)), "let in, to the waiting screen")
	_check(await _until(func(): return Game.net.sheets.size() == 4), "which shows the captain's company")
	await _shot("waiting")
	await _friends_battle(1)
	if case == "captain":
		_check(await _until(func(): return _scene(WaitingScreen)), "the captain left: back to the waiting screen")
		_check(Game.net.note.contains("comanda"), "and told so: %s" % Game.net.note)
		await _shot("captain_left")
		return
	_check(await _until(func(): return _scene(WaitingScreen)), "back to the waiting screen")
	_check(Game.pending_battle.is_empty() and Game.company.is_empty() and Game.world == null, "with nothing of the battle left behind")
	if case == "apart" or case == "taken":
		_check(Game.net.note != "" and Game.net.status == "in", "told why, and still in: %s" % Game.net.note)
	if case in ["whole", "leaves", "apart", "taken"]:
		await _friends_battle(2)
		await _until(func(): return _scene(WaitingScreen))
	_check(await _until(func(): return Game.net.role == Net.Role.OFF), "the captain closed: told so")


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
		if b.state == Battle.State.PLACING and not b.link.waiting and given < 4 or b.my_turn():
			if given == 0:
				await _shot("my_turn")
			var o := Bot.next_order(b, rng)
			if o["do"] != "begin":
				_check_mine(b, o)
				given += 1
				if case == "liar":  # right before a true order: it must not hold it up
					Game.net.send(1, {"m": "order", "b": b.link.number, "after": b.link.played, "o": {"do": "begin"}})
				b._order(o)
	if case == "captain":
		return
	_check(given > 0, "gave %d orders" % given)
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
	await _until(func(): return _scene(WaitingScreen))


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
