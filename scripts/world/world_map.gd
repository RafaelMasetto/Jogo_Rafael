class_name WorldMap
extends Node2D
## World map: the company travels, time passes, warbands prowl and towns offer services.
##
## Time only runs while the company is moving or camped.
## A game day takes SECONDS_PER_DAY seconds.

const SECONDS_PER_DAY := 20.0
const PLAYER_SPEED := 18.0       # open-field tiles per day
## The interface around the map, in canvas pixels: the right panel's width, the top bar's height and the
## bottom bar's height. The map shows in what is left (see ui_right() and ui_bottom()).
const SIDE_PANEL_WIDTH := 328.0
const UI_TOP := 60.0
const BOTTOM_BAR_HEIGHT := 70.0
const CAMERA_PAN_SPEED := 700.0

var world: WorldState
var hud: WorldHUD
var camera: Camera2D
var day_tint: CanvasModulate
## Step 31a: the snow cover the terrain was last drawn with.
var _drawn_snow := -1.0
var terrain_layer: Node2D
var domain_layer: Node2D
var town_layer: Node2D
var lair_layer: Node2D
## Step 32c: the attachments, rebuilt when one burns, is taken or works again (what _place_signature was drawn from).
var place_layer: Node2D
var _place_signature := ""
## Step 32b: the carts' tokens, by TradeCart.id, and their ring.
var cart_tokens := {}
const CART_RING := Color(0.85, 0.72, 0.42)
## Ids of the lairs drawn on lair_layer (redrawn when a lair is destroyed or a new one appears).
var _lair_signature := ""
## Shows the noble houses' lands (key B). Kept between visits to the map.
static var show_domains := true
## Camera zoom steps (mouse wheel): the whole of a large map fits at the smallest.
const ZOOM_STEPS := [0.5, 1.0, 2.0]
var marker_layer: Node2D
var token_layer: Node2D
var player_token: MapToken
var party_tokens := {}

var paused := true
var camping := false
## Step 36e: the company lies in wait where it stands: time passes, and a band that comes near may walk into its ambush.
var lying := false
var modal_open := false
## The settlement whose window opens when the event shown is over (an event on entering it).
var _event_town: Town = null
var _resume_after_event := false
var follow_camera := true
var target_town: Town = null
var target_party: EnemyParty = null
var target_lair: Lair = null
var _repath_left := 0.0
var _dragging := false
## "Show on map": where the rings pulse, and for how many more (real) seconds.
const PING_SECONDS := 4.0
var _ping_pos := Vector2.ZERO
var _ping_left := 0.0


func _ready() -> void:
	if Game.world == null:
		if Game.net.is_guest():  # step 40e: never a campaign of their own begun by accident, over their own autosave
			process_mode = Node.PROCESS_MODE_DISABLED
			Game.net.go_to(Net.WAITING_SCENE)
			return
		Game.new_campaign()
	world = Game.world

	day_tint = CanvasModulate.new()
	add_child(day_tint)

	terrain_layer = Node2D.new()
	terrain_layer.draw.connect(_draw_terrain)
	add_child(terrain_layer)

	domain_layer = Node2D.new()
	domain_layer.draw.connect(_draw_domains)
	domain_layer.visible = show_domains
	add_child(domain_layer)

	place_layer = Node2D.new()
	add_child(place_layer)
	_build_places()
	town_layer = Node2D.new()
	add_child(town_layer)
	_build_towns()

	lair_layer = Node2D.new()
	add_child(lair_layer)
	_build_lairs()

	marker_layer = Node2D.new()
	marker_layer.draw.connect(_draw_markers)
	add_child(marker_layer)

	token_layer = Node2D.new()
	token_layer.y_sort_enabled = true
	add_child(token_layer)
	player_token = MapToken.new()
	token_layer.add_child(player_token)
	refresh_player_token()

	camera = Camera2D.new()
	# Margins the size of the interface bars, so the map does not hide behind them.
	camera.limit_left = 0
	camera.limit_top = -int(UI_TOP)
	camera.limit_right = world.width * WorldState.TILE + int(SIDE_PANEL_WIDTH)
	camera.limit_bottom = world.height * WorldState.TILE + int(BOTTOM_BAR_HEIGHT)
	add_child(camera)
	camera.make_current()
	# A bigger window or a smaller interface shows more map: keep the zoom and the camera in bounds.
	get_viewport().size_changed.connect(func(): _set_zoom(camera.zoom.x))
	if Game.debug_map_zoom > 0.0:  # --map-zoom=Z
		_set_zoom(Game.debug_map_zoom)
	camera.position = world.player_pos + _view_offset()
	if Game.debug_map_focus.x >= 0:  # --map-focus=X,Y
		follow_camera = false
		camera.position = world.cell_center(Game.debug_map_focus)
	_clamp_camera()

	hud = WorldHUD.new()
	hud.map = self
	add_child(hud)
	Game.net.said.connect(hud.net_said)  # step 40d
	if Game.borrowed and Game.net.note != "":  # step 40e: why the last battle ended without them
		hud.flash_hint(Game.net.note, 10.0)
		Game.net.note = ""

	if Game.debug_trouble:  # --trouble
		_stage_trouble()
	if Game.debug_cart_attack:  # --cart-attack
		_stage_cart_attack()
	_sync_tokens()
	_update_day_tint()

	if Game.debug_event != "":  # --event=ID
		Game.start_event(Game.debug_event, {"town": world.towns[0] if not world.towns.is_empty() else null})
		Game.debug_event = ""
	if Game.game_over and not Game.borrowed:
		_show_game_over()
	elif not Game.event_now.is_empty():
		_open_event()  # an event after a battle, or --event
		if Game.debug_event_choice > 0:  # --event-choice=N
			hud._event_choose(Game.debug_event_choice - 1)
			Game.debug_event_choice = 0
	elif Game.back_in_town >= 0 and Game.back_in_town < world.towns.size():  # step 42f: out of the ring, and still there
		var there: Town = world.towns[Game.back_in_town]
		Game.back_in_town = -1
		paused = true
		modal_open = true
		hud.show_place(there, "fighting_pit")
	elif Game.open_town and not world.towns.is_empty():
		Game.open_town = false
		var town: Town = world.towns[0]
		for t in world.towns:  # --open-town=KIND
			if t.kind == Game.open_town_kind:
				town = t
				break
		_open_town(town)
		if Game.open_place != "":  # --open-place=ID (step 42a)
			if Game.open_place == "kennel" and town.kennel.is_empty():
				town.refresh_kennel(Game.rng, Game.day())  # step 43a: it was built a moment ago
			if Facilities.TRADES.has(Game.open_place) and town.wares_of(Game.open_place).is_empty():
				town.refresh_shop(Game.open_place, Game.rng, Game.day(), 0)  # step 42b
			if Game.open_place in ["trophy_house", "merchants_hall", "goldsmith"]:  # step 42d: with something to sell, for the pictures
				Trophies.refresh(town, Game.day())
				Goods.restock_hall(town, Game.day())
				if Game.goods.is_empty() and not town.orders.is_empty():
					Game.goods = {str(town.orders[0]["id"]): int(town.orders[0]["n"]), "wolf_pelts": 2, "silver_spoons": 1, "salt": 2}
			if Game.open_place == "training_ground" and Game.company[0].level == 1:
				Game.company[0].gain_xp(1000, Game.rng)
				Game.company[0].learn_as_kit(Game.rng)
			if Game.open_place == "fighting_pit":  # step 42f
				if not town.facilities.has("fighting_pit"):
					town.facilities.append("fighting_pit")
				Pit.refresh(town, Game.rng, Game.day())
			hud.show_place(town, Game.open_place)
			if Game.debug_bout >= 0 and Game.debug_bout < town.bouts.size():  # --bout=N
				var able := Pit.ours().filter(func(m): return Pit.block_reason(town, town.bouts[Game.debug_bout], m) == "")
				if not able.is_empty() and Pit.start(town, Game.debug_bout, able[0], Pit.Bet.LOW):
					get_tree().change_scene_to_file.call_deferred(Game.BATTLE_SCENE)
				Game.debug_bout = -1
		if Game.open_menu == "market":
			Game.open_menu = ""
			hud.show_market(town)
		elif Game.open_menu == "contract_offer":  # step 28a: the opening talk about the board's first offer
			Game.open_menu = ""
			hud.show_contract_offer(town, 0)
		elif Game.open_menu == "contract_sign" or Game.open_menu == "contract_signed":  # step 28b: the signing
			var signed := Game.open_menu == "contract_signed"
			Game.open_menu = ""
			if not town.contract_offers.is_empty():  # step 30f-3: every term granted, the fullest page
				var d := Deal.of(town.contract_offers[0], Givers.of(town), Game.town_reputation(town))
				d["terms"] = ["advance", "more_days", "supplies"]
			hud.show_contract_signing(town, 0)
			var pad: SignaturePad = hud.find_child("SignaturePad", true, false)
			if pad != null:
				pad.write(SignaturePad.sample())
				if signed:
					hud.contract_key(0)
		elif Game.open_menu == "contract_table":  # step 28c: the table, after a round about the danger and an advance
			Game.open_menu = ""
			var line := tr("They are many and deadly, and my men are hungry. A third of the pay up front.")
			if Game.ai.in_use():  # with --negotiator-ai: the model reads and answers (take the screenshot late)
				hud.show_contract_table(town, 0)
				hud.show_contract_table(town, 0, await Game.negotiate_with_ai(town, 0, line), line)
			else:
				hud.show_contract_table(town, 0, Game.negotiate(town, 0, line), line)
		elif Game.open_menu == "contract_paid":  # step 28a: the closing talk, the board's first offer taken and done
			Game.open_menu = ""
			if Game.contracts_to_claim(town).is_empty() and not town.contract_offers.is_empty() and Game.accept_contract(town, 0):
				Game.contracts[-1]["done"] = true
			hud.show_contract_paid(town)
	elif Game.open_menu.begins_with("encounter") or Game.open_menu.begins_with("muster") or Game.open_menu.begins_with("laid") or Game.open_menu.begins_with("lair") or Game.open_menu == "game_over":
		_open_test_window(Game.open_menu)
		Game.open_menu = ""
	elif Game.open_menu == "company_centaur":  # step 45a, for the screenshots: a centaur first in the company, dressed, and more in the stash
		Game.open_menu = ""
		var horse := Combatant.create_recruit("steppe_runner", Game.rng, "centaur")
		horse.set_gear("barding", "mail_trapper")
		horse.set_gear("hooves", "spiked_shoes")
		Game.company.push_front(horse)
		Game.stash.append_array(["plate_barding", "saddlebags", "light_shoes", "war_shoes", "leather_leggings"])
		open_company()
	elif Game.open_menu in ["company", "skills", "pet", "pet_skills"]:  # (pet, step 43a: the page of the first member's animal, with --pets)
		var tree := Game.open_menu == "skills"
		var animal := Game.open_menu.begins_with("pet")
		var its_tree := Game.open_menu == "pet_skills"  # step 43c
		Game.open_menu = ""
		open_company(tree)
		if animal:
			var sheet := hud.find_child("PetSheet", true, false) as Button
			if sheet != null:
				sheet.pressed.emit()
			var grown := hud.find_child("PetTree", true, false) as Button
			if its_tree and grown != null:
				grown.pressed.emit()
	elif Game.open_menu == "quest":
		Game.open_menu = ""
		open_quest()
	elif Game.open_menu == "lying":  # step 36e, for the screenshots: lying in wait in the nearest forest
		Game.open_menu = ""
		var here := world.world_to_cell(world.player_pos)
		var best := here
		for x in world.width:
			for y in world.height:
				var c := Vector2i(x, y)
				if world.terrain_at(c) == WorldState.Terrain.FOREST and (best == here or (c - here).length() < (best - here).length()):
					best = c
		world.player_pos = world.cell_center(best)
		toggle_ambush()
		paused = true
	elif Game.open_menu == "watch":  # step 36d
		Game.open_menu = ""
		toggle_watch()
	elif Game.open_menu == "help":  # step 39c
		Game.open_menu = ""
		toggle_help()
	elif Game.open_menu == "relations":
		Game.open_menu = ""
		open_relations()
	elif Game.open_menu != "":
		open_pause_menu()
		if Game.open_menu == "save":
			hud.show_save_slots("save", hud.show_pause_menu)
		elif Game.open_menu == "load":
			hud.show_save_slots("load", hud.show_pause_menu)
		elif Game.open_menu == "options":
			hud.show_options()
		elif Game.open_menu == "players":  # step 40a
			hud.show_players()
		Game.open_menu = ""


func _process(delta: float) -> void:
	_pan_camera_with_keys(delta)
	_ping_left = maxf(0.0, _ping_left - delta / maxf(Engine.time_scale, 0.01))
	for mark in _marks:
		mark[2] -= delta / maxf(Engine.time_scale, 0.01)
	_marks = _marks.filter(func(mark): return mark[2] > 0.0)
	if Game.borrowed:
		Game.net.campaign.glide(delta)  # step 40e: time and the road are the captain's
	elif not modal_open and not Game.game_over:
		if Game.auto_travel:
			_auto_travel_step()
		var moving := not world.player_path.is_empty()
		if not paused and (moving or camping or lying) and not hud.tip_holds_time() and Game.net.campaign.held() == "":
			_advance(delta / SECONDS_PER_DAY)
	_sync_tokens()
	_build_lairs()
	_build_places()  # step 32c
	if follow_camera:
		camera.position = camera.position.lerp(world.player_pos + _view_offset(), minf(1.0, delta * 6.0))
		_clamp_camera()
	_update_hover()
	_update_day_tint()
	if not is_equal_approx(_drawn_snow, world.snow_cover):  # step 31a: the snow came on (or melted) a day
		_drawn_snow = world.snow_cover
		terrain_layer.queue_redraw()
	hud.update_status()
	marker_layer.queue_redraw()


## Advances "dd" days: time, company and warbands.
func _advance(dd: float) -> void:
	Game.advance_time(dd, camping)
	if Game.game_over:
		_show_game_over()
		return

	if target_party != null:
		if world.party_by_id(target_party.id) == null:
			target_party = null
		else:
			_repath_left -= dd
			if _repath_left <= 0.0:
				_path_to_party(target_party)

	var before := world.player_pos
	world.player_pos = world.travel(world.player_pos, world.player_path, PLAYER_SPEED * Game.travel_pace() * dd)
	player_token.face(world.player_pos.x - before.x)

	var can_detect := Game.encounter_grace <= 0.0
	for p in world.parties:
		var party: EnemyParty = p
		# Step 36e: a company lying in wait is not noticed, but by who was after it already or has seen through it.
		var notices := can_detect and (not lying or party.mode == EnemyParty.Mode.CHASE or party.wary_until > Game.time_days)
		party.update(dd, world, world.player_pos, notices, Game.rng, Game.detect_factor(), Game.time_days)
	var cart_news := Game.tell_cart_news()  # step 32b
	if cart_news != "":
		hud.flash_hint(cart_news, 5.0)

	if lying and _check_laid():
		return
	if _check_encounter():
		return
	# An event on the road or at camp (step 15b).
	if not lying and Game.roll_travel_event(dd, camping):
		_open_event()
		return
	# A raid that reaches its settlement with nobody there to stop it sacks it (Game.check_raids).
	Game.check_raids()
	if world.player_path.is_empty() and not camping and not lying:
		paused = true
		var at_lair := target_lair != null and world.lair_by_id(target_lair.id) != null
		if at_lair and world.player_pos.distance_to(world.cell_center(target_lair.cell)) < 20.0:
			_begin_lair_encounter(target_lair)
			return
		if target_town != null and world.player_pos.distance_to(world.cell_center(target_town.cell)) < 4.0:
			_open_town(target_town)


## Step 36e: a band within Ambush.REACH tiles of the company lying in wait, not on its guard nor busy: it walks in (a window asks whether to
## spring it), or sees through it.
func _check_laid() -> bool:
	for p in world.parties:
		var party: EnemyParty = p
		if party.wary_until > Game.time_days or party.at_place or Game.cart_under(party) != null \
				or party.pos.distance_to(world.player_pos) > Ambush.REACH * WorldState.TILE:
			continue
		party.wary_until = roundf((Game.time_days + Ambush.WARY_DAYS) * 100.0) / 100.0
		var rolled := Game.roll_laid(party)
		if rolled["in"]:
			_laid_now(party, rolled["odds"])
			return true
		var said := tr("%s stopped, looked at the trees for a while, and saw through the ambush.") % party.display_name if Game.where_now()["ground"] == "forest" \
			else tr("%s stopped, looked at the slopes for a while, and saw through the ambush.") % party.display_name
		Game.add_log(said)
		hud.flash_hint(said, 5.0)
	return false


func _laid_now(party: EnemyParty, odds: Dictionary) -> void:
	paused = true
	camping = false
	modal_open = true
	target_party = null
	target_town = null
	world.player_path = []
	hud.show_laid(party, odds)


func confirm_laid(party: EnemyParty) -> void:
	lying = false
	Game.start_battle(party, false, "", true)


## The band goes by, none the wiser; the company stays where it lies.
func let_pass(party: EnemyParty) -> void:
	modal_open = false
	hud.close_modal()
	Game.add_log(tr("%s went by, a few steps away, and never knew.") % party.display_name)
	paused = false


func _check_encounter() -> bool:
	for p in world.parties:
		var party: EnemyParty = p
		if party.pos.distance_to(world.player_pos) >= 18.0:
			continue
		# The truce (after a battle, a retreat or leaving a town) protects from being
		# caught, but does not stop the company from attacking a warband on purpose.
		if Game.encounter_grace > 0.0 and party != target_party:
			continue
		_begin_encounter(party)
		return true
	return false


## Step 36c: what the band that just caught the company had laid for it (Game.roll_ambush).
var _ambush := {}
var _night := {}  # step 36d: Game.roll_camp
var _show_ambush := ""  # (--open-menu=encounter:FACTION:STATE, for the screenshots)


func _begin_encounter(party: EnemyParty) -> void:
	var initiated := target_party == party
	# Step 36c: on the march; step 36d: in camp, by night the watch, by day nothing.
	_night = Game.roll_camp(party) if camping and not initiated and NightWatch.is_night(Game.hour()) else {}
	_ambush = {} if initiated or camping or lying else Game.roll_ambush(party)
	if ["up", "asleep"].has(_show_ambush):
		_ambush = {}
		_night = {"state": _show_ambush, "odds": NightWatch.odds({"ground": "forest"}, party.faction, Game.watchers(), Game.company.size())}
	elif _show_ambush != "":
		_ambush = {"state": _show_ambush, "odds": Ambush.odds({"ground": "forest", "road": true, "night": false}, party.faction, maxi(1, party.tier), Game.company)}
	paused = true
	camping = false
	lying = false
	modal_open = true
	target_party = null
	target_town = null
	world.player_path = []
	hud.show_encounter(party, initiated, _ambush, _night)


# ------------------------------------------------------------------ actions (called by the interface)

func confirm_fight(party: EnemyParty) -> void:
	Game.start_battle(party, _ambush.get("state", "") == "caught", str(_night.get("state", "")))


func confirm_lair_attack(lair: Lair) -> void:
	Game.start_lair_battle(lair)


## Walks away from a lair without attacking.
func leave_lair() -> void:
	modal_open = false
	hud.close_modal()


## --trouble (screenshots, step 32c): a band in the start settlement's first attachment, the second burnt, the news of it, and a
## contract to bring what it lacks taken.
func _stage_trouble() -> void:
	Game.debug_trouble = false
	var town: Town = world.towns[0]
	var dice := RandomNumberGenerator.new()
	dice.seed = 1
	var band := EnemyParty.create(world.next_party_id, 1, dice)
	world.next_party_id += 1
	band.pos = world.cell_center(town.attachments[0]["cell"])
	world.parties.push_front(band)
	Trade.send_to_place(world, band, town.id, 0, "hold")
	Trade.begin_at_place(world, band, Game.day())
	if town.attachments.size() > 1:
		town.attachments[1]["burnt_until"] = Game.day() + Trade.BURNT_DAYS
	world.cart_news.clear()
	for a in town.attachments.slice(0, 2):
		town.stores[Attachments.ware_of(str(a["id"]))] = 0.5
	Game._refresh_contract_offers(town)
	for i in town.contract_offers.size():
		if ContractTypes.is_bring(town.contract_offers[i]):
			Game.accept_contract(town, i)
			break


## --cart-attack (screenshots, step 32b): the first settlement's cart a few tiles from the company with bandits upon it, and
## another passing by.
func _stage_cart_attack() -> void:
	Game.debug_cart_attack = false
	var dice := RandomNumberGenerator.new()
	dice.seed = 1
	for i in mini(2, world.carts.size()):
		var c: TradeCart = world.carts[i]
		var dest: Town = world.towns[(c.home + 1) % world.towns.size()]
		c.dest = dest.id
		c.contract = -1
		c.turned = false
		c.load = {"grain": 14.0, "cloth": 13.0, "iron": 13.0}
		c.path = world.find_path(world.player_pos, dest.cell)
		c.pos = c.path[mini(3 + 3 * i, c.path.size() - 1)]
		if i == 0:
			var band := EnemyParty.create(world.next_party_id, 1, dice)
			world.next_party_id += 1
			band.pos = c.pos + Vector2(26, 4)
			band.prey = c.id
			world.parties.push_front(band)  # the one --open-menu=encounter opens
			Trade.attack(world, c, band)


## --open-menu=encounter[:FACTION], lair[:KIND] or game_over (for screenshots): the nearest warband's or lair's
## window, or one of that faction or kind made up for the picture (not put on the map); the end window.
func _open_test_window(which: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var wanted := which.get_slice(":", 1) if which.contains(":") else ""
	_show_ambush = which.get_slice(":", 2) if which.get_slice_count(":") > 2 else ""  # step 36c: encounter:orcs:caught (or :seen)
	if which == "game_over":
		modal_open = true
		hud.show_game_over()
	elif which.begins_with("encounter") or which.begins_with("laid") or which.begins_with("muster"):
		var party: EnemyParty = null
		for p in world.parties:
			if wanted == "" or p.faction == wanted:
				party = p
				break
		if party == null:
			party = EnemyParty.create(-1, 1, rng, wanted if wanted != "" else "bandits")
		if which.begins_with("laid"):  # step 36e: laid:orcs
			_laid_now(party, Ambush.laid_odds({"ground": "forest"}, party.faction, Game.company))
		else:
			_begin_encounter(party)
			if which.begins_with("muster"):  # step 44d: muster:orcs
				(hud.find_child("ChooseWho", true, false) as Button).pressed.emit()
	else:
		var lair: Lair = null
		for l in world.lairs:
			if wanted == "" or l.kind == wanted:
				lair = l
				break
		if lair == null:
			lair = Lair.create(-1, wanted if Lair.KINDS.has(wanted) else "bandit_camp", world.player_pos, rng)
		_begin_lair_encounter(lair)


func _begin_lair_encounter(lair: Lair) -> void:
	paused = true
	camping = false
	lying = false
	modal_open = true
	target_lair = null
	world.player_path = []
	hud.show_lair_encounter(lair, world.bands_of(lair))


func toggle_pause() -> void:
	if hud.got_tip():  # step 39a: Space closes a tip first
		return
	if modal_open or Game.game_over:
		return
	if world.player_path.is_empty() and not camping and not lying:
		return
	if Game.borrowed:
		Game.net.campaign.ask_pause()  # step 40f: anybody may stop the company, or let it go on
		return
	if not paused and Game.net.campaign.held() != "":
		Game.net.campaign.let_go = true  # the captain does not wait for a friend's window
		return
	paused = not paused


## Step 40f: a friend stops the company, or lets it go on. False: it is not on its way, or the captain is busy with something.
func friend_pauses() -> bool:
	if modal_open or Game.game_over or (world.player_path.is_empty() and not camping and not lying):
		return false
	paused = not paused
	return true


func toggle_camp() -> void:
	if modal_open or Game.game_over or _only_looking():
		return
	hud.tip_moved_on()
	camping = not camping
	lying = false
	world.player_path = []
	target_town = null
	target_party = null
	paused = not camping
	if camping:
		Game.add_log(tr("The company makes camp to tend to the wounded."))


## Step 36e: lies in wait where the company stands, or gets up.
func toggle_ambush() -> void:
	if modal_open or Game.game_over or _only_looking():
		return
	if lying:
		lying = false
		paused = true
		return
	var why := Game.ambush_block_reason()
	if why != "":
		hud.flash_hint(why, 4.0)
		return
	hud.tip_moved_on()
	camping = false
	lying = true
	world.player_path = []
	target_town = null
	target_party = null
	paused = false
	Game.add_log(tr("The company leaves the way, goes to ground and waits."))


func leave_town() -> void:
	modal_open = false
	hud.close_modal()
	if Game.borrowed:
		return
	Game.encounter_grace = maxf(Game.encounter_grace, 0.1)


func hire(town: Town, index: int) -> void:
	Game.hire(town, index)
	refresh_player_token()
	hud.show_place(town, "tavern")


func rest_in_town(town: Town) -> void:
	Game.rest()
	Facilities.remember(town)  # step 42e: whatever opened or shut in the night
	hud.show_place(town, "inn")
	if Game.game_over:
		_show_game_over()


## Step 20e: the surgeon treats an injury (halves its days, or heals it now).
func treat_in_town(town: Town, m: Combatant, index: int, now: bool) -> void:
	Game.treat_injury(town, m, index, now)
	hud.show_place(town, "surgeon")


## Step 20a-1: the smith mends the company's armor.
func mend_in_town(town: Town) -> void:
	Requests.ask("mend", {"town": town.id})  # step 40f: a friend may too
	hud.show_place(town, "smith")


func sell_treasure(town: Town, contract_id: int) -> void:
	Game.sell_treasure(town, contract_id)
	hud.show_town(town)


func start_new_campaign() -> void:
	Game.new_campaign(null, Game.players)  # step 40a: played by the same people
	get_tree().reload_current_scene()


# ------------------------------------------------------------------ pause menu and saves

func open_pause_menu() -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_pause_menu()


func close_pause_menu() -> void:
	modal_open = false
	hud.close_modal()


func save_to_slot(slot: String) -> void:
	var ok := Game.save_game(slot)
	var label := SaveSystem.slot_label(slot).to_lower()
	hud.refresh_save_slots((tr("Game saved to %s.") if ok else tr("Could not save to %s.")) % label)


func load_from_slot(slot: String) -> void:
	# If it works, Game reloads the map with the saved campaign.
	if not Game.load_game(slot):
		hud.refresh_save_slots(tr("Could not load %s.") % SaveSystem.slot_label(slot).to_lower())


func go_to_main_menu() -> void:
	Game.leave_to_menu()


func quit_game() -> void:
	Game.quit_game()


## Esc: opens/closes the menu, backs out of the current screen or leaves the town.
func _on_escape() -> void:
	match hud.modal_kind:
		"":
			open_pause_menu()
		"pause":
			close_pause_menu()
		"slots", "company", "market", "options", "quest", "relations", "watch", "help", "players", "place", "muster":
			hud.modal_back()
		"town":
			leave_town()
		"event" when Game.borrowed:  # step 40f: the captain still has it open
			Game.net.campaign.shut_event()
			modal_open = false
			hud.close_modal()
		"laid":
			hud.modal_back()
		"lair":
			leave_lair()


# ------------------------------------------------------------------ company

## "open_tree": start on the skill tree (for --open-menu=skills).
func open_company(open_tree := false) -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_company(close_company, 0, open_tree)


func close_company() -> void:
	modal_open = false
	hud.close_modal()
	refresh_player_token()


# ------------------------------------------------------------------ contract

## The contract window (the top bar's contract button, or J).
func open_quest() -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_quest(close_quest)


func close_quest() -> void:
	modal_open = false
	hud.close_modal()


## Step 36d: the night watch's window (T, or the button beside Camp).
func toggle_watch() -> void:
	if hud.modal_kind == "watch":
		close_watch()
		return
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_watch(close_watch)


func close_watch() -> void:
	modal_open = false
	hud.close_modal()
	hud.update_status()


func toggle_quest() -> void:
	if hud.modal_kind == "quest":
		close_quest()
	else:
		open_quest()


## The Relations window (the top bar's button, or H): the standing with every house and settlement.
func open_relations() -> void:
	if modal_open or Game.game_over:
		return
	modal_open = true
	hud.show_relations(close_relations)


func close_relations() -> void:
	modal_open = false
	hud.close_modal()


func toggle_relations() -> void:
	if hud.modal_kind == "relations":
		close_relations()
	else:
		open_relations()


## Step 39c: the Help window (F1).
func toggle_help() -> void:
	if hud.modal_kind == "help":
		hud.modal_back()
	elif not modal_open and not Game.game_over:
		modal_open = true
		hud.show_help(close_help)


func close_help() -> void:
	modal_open = false
	hud.close_modal()


## "Show on map" in the contract window: closes it, moves the camera to that map point and marks it
## with a few pulsing rings. C (or a click to travel) brings the camera back to the company.
func show_on_map(pos: Vector2, what: String) -> void:
	close_quest()
	follow_camera = false
	camera.position = pos + _view_offset()
	_clamp_camera()
	_ping_pos = pos
	_ping_left = PING_SECONDS
	hud.flash_hint(tr("%s is marked on the map.  C: back to the company  ·  J: the contracts") % what, PING_SECONDS)


func _open_town(town: Town) -> void:
	paused = true
	camping = false
	lying = false
	modal_open = true
	target_town = null
	world.player_path = []
	Game.visit_town(town)
	# An event on entering (step 15b): the settlement's window opens after it.
	if Game.roll_place_event("town", {"town": town}):
		_open_event(town)
		return
	hud.show_town(town)


## Shows the event in play (Game.event_now). "town": the settlement whose window opens once it is over.
func _open_event(town: Town = null) -> void:
	_resume_after_event = not paused  # a journey carries on once the event is over
	paused = true
	modal_open = true
	_event_town = town
	hud.show_event()


## The event window's last page was closed: a fight starts, the settlement's window opens, or the map comes back
## (with the place the event told of marked on it).
func event_finished(result: Dictionary) -> void:
	if not result.get("fight", {}).is_empty():
		Game.start_event_battle(result["fight"])
		return
	Game.end_event()
	var town := _event_town
	_event_town = null
	if town != null and not result.get("skip_town", false):
		hud.show_town(town)
		return
	modal_open = false
	hud.close_modal()
	paused = not _resume_after_event
	var reveal: Dictionary = result.get("reveal", {})
	if not reveal.is_empty():
		show_on_map(reveal["pos"], str(reveal["what"]))


func _show_game_over() -> void:
	paused = true
	modal_open = true
	hud.show_game_over()


# ------------------------------------------------------------------ tips (step 39a)

## A warband this near (tiles) is worth a word: a little farther than it sees the company from (EnemyParty.DETECT_RANGE).
const WARBAND_TIP_RANGE := 7.0
## The food's tip comes at this many days left, before the journal's warning (Supplies.LOW_DAYS).
const LOW_FOOD_TIP := 3


## The tip due over the map ("map") or beside a window (Tips.where), the pressing ones first ("" = none).
func due_tip(place: String) -> String:
	if Game.borrowed:
		return ""  # step 40e: they tell the captain what to do
	if Tips.only != "":  # --tips=ID: whether or not its moment is here
		return Tips.only if Tips.where(Tips.only) == place and Tips.wants(Tips.only) else ""
	for id in Tips.at(place):
		if Tips.wants(id) and _tip_due(id) and not Tips.too_soon(id):
			return id
	return ""


func _tip_due(id: String) -> bool:
	match id:
		"town", "contract", "event":  # their window is moment enough
			return true
		"warband":
			return target_party != null or world.parties.any(func(p): return p.pos.distance_to(world.player_pos) <= WARBAND_TIP_RANGE * WorldState.TILE)
		"signed":
			return Game.contracts.any(func(c): return not c.get("done", false))
		"won":
			return Game.battles_won > 0
		"map":  # an older campaign, loaded, is past it
			return Game.battles_won == 0 and Game.contracts.is_empty()
		"level":
			return Game.pending_level_ups() > 0
		"hurt":
			return Game.company.any(func(m): return not m.injuries.is_empty() or m.hp * 3 < m.max_hp * 2)
		"fallen":
			return Tips.happened.has("fallen")
		"food":
			return Game.food_days() <= LOW_FOOD_TIP
		"gold":
			return Game.gold <= 2 * Game.total_wages()
		"unhappy":
			return Game.company.any(func(m): return Mood.level(m.mood) >= Mood.UNHAPPY)
		"goods":
			return hud.tip_town != null and not hud.tip_town.goods.is_empty()
		"season":  # past the first spring
			return Game.day() > Seasons.LENGTH
		"standing":
			return (Game.house_rep.values() + Game.town_rep.values()).any(func(v): return int(v) != 0)
	return false


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		# With a window open (a settlement, the company...) the wheel and the drag belong to it, never to the map:
		# a wheel that scrolled the window to its end used to fall through here and zoom the map too.
		if modal_open and event.pressed and event.button_index != MOUSE_BUTTON_LEFT:
			return
		if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_left_click(get_global_mouse_position())
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_step_zoom(1)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_step_zoom(-1)
	elif event is InputEventMouseMotion and _dragging and not modal_open:
		camera.position -= event.relative / camera.zoom.x
		follow_camera = false
		_clamp_camera()
	elif event is InputEventKey and event.pressed and not event.echo:
		# An event's window: 1, 2... pick its numbered choices.
		if hud.modal_kind == "event" and event.keycode >= KEY_1 and event.keycode <= KEY_9:
			hud.event_key(event.keycode - KEY_1)
			return
		# Step 28a: a contract giver's talk: 1, 2... pick its choices, Esc its last one (Decline, Continue, Take the pay).
		if hud.modal_kind == "contract" and event.keycode >= KEY_1 and event.keycode <= KEY_9:
			hud.contract_key(event.keycode - KEY_1)
			return
		if hud.modal_kind == "contract" and event.keycode == KEY_ESCAPE:
			hud.contract_key(-1)
			return
		if event.keycode == KEY_SPACE:
			toggle_pause()
		elif event.keycode == KEY_R:
			toggle_camp()
		elif event.keycode == KEY_C:
			follow_camera = true
		elif event.keycode == KEY_B:
			show_domains = not show_domains
			domain_layer.visible = show_domains
			hud.flash_hint(tr("Noble houses' lands: shown.") if show_domains else tr("Noble houses' lands: hidden."))
		elif event.keycode == KEY_ESCAPE:
			_on_escape()
		elif event.keycode == KEY_I:
			if hud.modal_kind == "company":
				hud.modal_back()
			else:
				open_company()
		elif event.keycode == KEY_J:
			toggle_quest()
		elif event.keycode == KEY_L:
			toggle_ambush()  # step 36e
		elif event.keycode == KEY_T:
			toggle_watch()  # step 36d
		elif event.keycode == KEY_H:
			toggle_relations()
		elif event.keycode == KEY_F1:
			toggle_help()  # step 39c
		elif event.keycode == KEY_M and not modal_open:
			Game.net.point_at(get_global_mouse_position())  # step 40f


## Step 40e: the settlement the company is in, or null.
func town_here() -> Town:
	for t in world.towns:
		if world.player_pos.distance_to(world.cell_center(t.cell)) < 4.0:
			return t
	return null


## Step 40e: which window the captain has open, for the friend who looks on ("": none).
func doing() -> String:
	if Game.game_over:
		return "over"
	if hud == null or hud.modal_kind == "":
		return ""
	if hud.modal_kind == "place":
		return "town"  # step 42a
	return hud.modal_kind if ["town", "market", "contract", "event", "encounter", "laid", "lair", "muster", "company"].has(hud.modal_kind) else "menu"


## Step 40e: on a friend's PC the road is not theirs to choose: says so. False for the captain.
func _only_looking() -> bool:
	if Game.borrowed:
		hud.flash_hint(tr("The captain leads the way. You can look around the settlement the company is in, and open every window to look."), 4.0)
	return Game.borrowed


var _look_queued := false


## Step 40e: something of the captain's campaign has changed: the token, and the window open, a moment later (much may change at once).
func look_again() -> void:
	if _look_queued:
		return
	_look_queued = true
	await get_tree().create_timer(0.3, true, false, true).timeout
	_look_queued = false
	refresh_player_token()
	if modal_open:
		hud.look_again()


func _on_left_click(pos: Vector2) -> void:
	if modal_open or (Game.game_over and not Game.borrowed):
		return
	if Game.borrowed:
		var there := _town_at(pos)
		if there != null and there == town_here():
			modal_open = true
			hud.show_town(there)
		else:
			_only_looking()
		return
	camping = false
	lying = false
	target_lair = null
	var party := _party_at(pos)
	var lair := _lair_at(pos) if party == null else null
	if party != null:
		target_party = party
		target_town = null
		_path_to_party(party)
	elif lair != null:
		target_party = null
		target_town = null
		if world.player_pos.distance_to(world.cell_center(lair.cell)) < 20.0:
			_begin_lair_encounter(lair)
			return
		target_lair = lair
		world.player_path = world.find_path(world.player_pos, lair.cell)
	else:
		var town := _town_at(pos)
		var cell := town.cell if town != null else world.world_to_cell(pos)
		if not world.is_walkable(cell):
			hud.flash_hint(tr("You can't go through there."))
			return
		target_party = null
		target_town = town
		world.player_path = world.find_path(world.player_pos, cell)
		if town != null and world.player_pos.distance_to(world.cell_center(cell)) < 4.0:
			_open_town(town)
			return
	paused = world.player_path.is_empty()
	follow_camera = true
	if not paused:
		hud.tip_moved_on()


func _path_to_party(party: EnemyParty) -> void:
	world.player_path = world.find_path(world.player_pos, world.world_to_cell(party.pos))
	world.player_path.append(party.pos)
	_repath_left = 0.03


func _party_at(pos: Vector2) -> EnemyParty:
	for p in world.parties:
		var party: EnemyParty = p
		if pos.distance_to(party.pos + Vector2(0, -10)) < 22.0:
			return party
	return null


## Step 32b: the merchant's cart under the mouse, or null.
func _cart_at(pos: Vector2) -> TradeCart:
	for c in world.carts:
		if c.on_road() and pos.distance_to(c.pos + Vector2(0, -8)) < 20.0:
			return c
	return null


func _lair_at(pos: Vector2) -> Lair:
	for l in world.lairs:
		var lair: Lair = l
		if pos.distance_to(world.cell_center(lair.cell)) < 22.0:
			return lair
	return null


func _town_at(pos: Vector2) -> Town:
	for t in world.towns:
		var town: Town = t
		if pos.distance_to(world.cell_center(town.cell)) < 28.0:
			return town
	return null


func _mouse_over_ui() -> bool:
	var mp := hud.mouse_screen_position()
	return mp.x >= ui_right() or mp.y <= UI_TOP or mp.y >= ui_bottom() or hud.over_tip(mp)


func _update_hover() -> void:
	if modal_open or _mouse_over_ui():
		hud.set_tooltip("")
		return
	var pos := get_global_mouse_position()
	if Game.screenshot_mouse.x >= 0.0:  # --mouse=X,Y (screenshots)
		pos = get_canvas_transform().affine_inverse() * Game.screenshot_mouse
	var party := _party_at(pos)
	if party != null:
		var lines: Array = ["%s  (%s, %s)" % [party.display_name, party.faction_name(), party.strength_name().to_lower()], tr("Numbers: %s") % party.rough_army()]
		lines.append(BandSize.tip(party.size, party.own, party.numbered))  # step 44a
		lines.append(strength_line(party.tier))  # step 21c
		if band_line(party.faction, party.tier) != "":
			lines.append(band_line(party.faction, party.tier))  # step 33g
		var against := Game.open_contract_against(party.id)
		if not against.is_empty():
			lines.append(contract_line(against))
		var robbed := Game.cart_under(party)  # step 32b
		if robbed != null:
			lines.append(tr("They are robbing %s's cart: its guards fight beside you if you come in time.") % robbed.merchant)
		elif party.at_place:  # step 32c
			var place := Trade.place_of(world, party)
			lines.append("%s. %s" % [Attachments.place_name(str(place["id"])), Trade.place_state_text(world, place, Game.day())])
		elif not party.booty.is_empty():
			lines.append(tr("They carry what they robbed off a cart: %s.") % Trade.load_text(party.booty))
		if Game.ambush_block_reason() == "" and not party.at_place and robbed == null:  # step 36e
			lines.append(tr("On its guard against an ambush for now.") if party.wary_until > Game.time_days \
				else tr("%d%% to walk into an ambush of the company here, if it comes within %d tiles.") % [int(Ambush.laid_odds(Game.where_now(), party.faction, Game.company)["chance"]), int(Ambush.REACH)])
		var lurk := Ambush.line(Game.ambush_odds(party))  # step 36c
		if lurk != "":
			lines.append(lurk)
		if not Game.borrowed:
			lines.append(tr("Click to attack"))
		hud.set_tooltip("\n".join(lines))
		return
	var lair := _lair_at(pos)
	if lair != null:
		hud.set_tooltip(lair_tooltip(lair))
		return
	var town := _town_at(pos)
	if town != null:
		hud.set_tooltip(settlement_tooltip(town))
		return
	var cart := _cart_at(pos)  # step 32b
	if cart != null:
		hud.set_tooltip(Trade.cart_tip(world, cart))
		return
	var cell := world.world_to_cell(pos)
	if not world.in_bounds(cell):
		hud.set_tooltip("")
		return
	for t in world.towns:  # step 32a
		for a in t.attachments:
			if a["cell"] == cell:
				var trouble := Trade.place_state_text(world, a, Game.day())  # step 32c
				hud.set_tooltip(Attachments.tip(str(a["id"]), t) + ("\n" + trouble if trouble != "" else ""))
				return
	var text := world.terrain_description(cell)
	if world.is_walkable(cell) or world.fords.has(cell) or world.bridges.has(cell):  # step 21c: the number behind "slow"
		text += "\n" + tr("Travel: %s the time of open ground") % ("×" + Loc.decimal(world.travel_cost(cell)))
		var note := world.season_note(cell)  # step 31c
		if note != "":
			text += "\n" + note
	var owner_id := world.domain_at(cell)
	if owner_id >= 0 and world.house_by_id(owner_id) != null:
		text += "\n" + tr("Lands of %s") % world.house_by_id(owner_id).display_name
	hud.set_tooltip(text)


## "Orc warcamp  (Very strong) / Garrison: ... / 1 of its warbands is out / Click to attack"
func lair_tooltip(lair: Lair) -> String:
	var lines: Array = ["%s  (%s)" % [lair.kind_name(), lair.strength_name()], tr("Garrison: %s") % lair.rough_garrison()]
	lines.append(BandSize.tip(lair.size, 0, lair.numbered, true))  # step 44a
	lines.append(tr("A lair sends warbands out until it is destroyed; destroying it wins Glory, its hoard and the standing of the settlements near it."))  # step 21c
	if GameData.faction(lair.faction()).has("bands"):  # step 33g: its own step's warband, more of them
		var step := GameData.garrison_step(lair.faction(), lair.tier)
		lines.append(tr("It holds the %s it sends out, more of them, now and then a fighter of a stronger or weaker band.") % GameData.band_name(lair.faction(), step).to_lower())
		lines.append(band_line(lair.faction(), step))
	var out := world.bands_of(lair)
	if out > 0:
		lines.append(tr("%d of its warbands roam nearby") % out if out > 1 else tr("One of its warbands roams nearby"))
	var against := Game.open_contract_at(lair.id)
	if not against.is_empty():
		lines.append(contract_line(against))
	if not Game.borrowed:
		lines.append(tr("Click to attack (destroying it wins its hoard)"))
	return "\n".join(lines)


## Step 21c: what a warband's strength means: "Strength 2 of 4: the stronger, the more fighters and the higher their levels."
static func strength_line(tier: int) -> String:
	return Loc.t("Strength %d of %d: the stronger, the more fighters, the higher their levels and the better their gear.") % [tier + 1, EnemyParty.TIER_NAMES.size()]


## Step 33g: what kind of warband a people's band is: "Raiders: warband 3 of 6 of the bandits; they carry Quality gear, and
## have no leader." ("" for beasts.)
static func band_line(faction_id: String, tier: int) -> String:
	if not GameData.faction(faction_id).has("bands"):
		return ""
	var grade := GameData.grade_name(str(GameData.GRADES[GameData.warband_grade(tier)]))
	var text := Loc.t("%s: warband %d of %d of the %s, each its own kind of band; they carry %s gear.") \
		% [GameData.band_name(faction_id, tier), tier + 1, EnemyParty.TIER_NAMES.size(), GameData.faction_name(faction_id).to_lower(), grade]
	if GameData.warband_grade(tier, true) > GameData.warband_grade(tier) and GameData.roll_army(faction_id, tier, RandomNumberGenerator.new()).any(func(k): return bool(GameData.KITS[k].get("leader", false))):
		text += " " + Loc.t("Their leader carries a grade better.")
	elif tier >= Game.UNIQUE_MIN_TIER:
		text += " " + Loc.t("Their leader may carry a named piece, one of a kind.")
	elif tier < 3:
		text += " " + Loc.t("They have no leader: only the stronger warbands do.")
	return text


## A tooltip line on a contract's target: "◆ Bounty from Ashford: Gorbag Bloodaxe".
static func contract_line(c: Dictionary) -> String:
	return Loc.t("◆ %s from %s: %s") % [ContractTypes.type_name(ContractTypes.type_of(c)), str(c.get("town", "")), Game.contract_deed(c)]


## "Stonebury (Town) · the Heartlands / House Varn / People: humans and dwarves / Click to visit..."
func settlement_tooltip(town: Town) -> String:
	var lines: Array = ["%s  (%s, %s)" % [town.display_name, town.kind_name(), WorldState.region_name(town.region)]]
	var house := world.house_by_id(town.house_id)
	if house != null:
		var seat := " — " + tr("seat of the house") if world.towns[house.seat] == town else ""
		lines.append("%s%s" % [house.display_name, seat])
	else:
		lines.append(tr("Free settlement (no noble house)"))
	lines.append(tr("Your standing: %s") % Reputation.text(Game.town_reputation(town)) + "  ·  " + tr("contract pay ×%.2f, prices ÷%.2f") % [Game.price_factor(town), Game.price_factor(town)])  # step 21c
	if not town.attachments.is_empty():  # step 32a
		lines.append(tr("Makes: %s") % ", ".join(town.attachments.map(func(a): return "%s (%s)" % [Attachments.place_name(str(a["id"])),
			Trade.ware_name(Attachments.ware_of(str(a["id"]))).to_lower()])))
	if town.seen_day >= 0 and Trade.seen_text(town.seen) != "":
		lines.append(tr("When you were last here, day %d: %s") % [town.seen_day, Trade.seen_text(town.seen)])
	lines.append(Facilities.map_line(town))  # step 42a
	if Trophies.map_line(town) != "":
		lines.append(Trophies.map_line(town))  # step 42d
	for c in Game.contracts:
		if ContractTypes.is_escort(c) and Game.escort_dest(c) == town:
			lines.append(contract_line(c))
	if town.is_sacked(Game.day()):
		lines.append(tr("Sacked by raiders: nobody to hire or trade with until day %d") % town.sacked_until)
	var raid := Game.defense_of(town)
	if not raid.is_empty():
		lines.append(tr("A raid is coming on day %d") % int(raid.get("due_day", Game.day())))
	if Reputation.level(Game.town_reputation(town)) >= Reputation.LIKED:
		lines.append(tr("Its militia fight beside the company within a league of its walls") if town.kind != "castle" \
			else tr("Its men-at-arms fight beside the company within a league of its walls"))
	if Game.borrowed and town.kind != "castle":
		lines.append(tr("People: %s") % town.people_text().to_lower())
	if Game.borrowed:
		if town == town_here():
			lines.append(tr("Click to look around: the company is here"))
	elif town.kind == "castle":
		lines.append(tr("Click to visit: quartermaster and contracts"))
	else:
		lines.append(tr("People: %s") % town.people_text().to_lower())
		lines.append(tr("Click to visit: hire, rest, trade and contracts"))
	return "\n".join(lines)


# ------------------------------------------------------------------ drawing

## Ready-made ground (see WorldArt), over the code tiles: one tile on each cell corner, whose four
## corners are the four cells around that point. Where no art can draw a corner, the code tiles show.
func _draw_ready_ground() -> void:
	var t := WorldState.TILE
	var half := t / 2.0
	for vy in world.height + 1:
		for vx in world.width + 1:
			var grounds: Array = []
			for cell in [Vector2i(vx - 1, vy - 1), Vector2i(vx, vy - 1), Vector2i(vx - 1, vy), Vector2i(vx, vy)]:
				var c := Vector2i(clampi(cell.x, 0, world.width - 1), clampi(cell.y, 0, world.height - 1))
				grounds.append(WorldArt.ground_kind(world.terrain_at(c), world.climate_now(c)))  # step 31a: winter's snow
			var tile := WorldArt.ground_tile(grounds)
			if not tile.is_empty():
				terrain_layer.draw_texture_rect_region(tile["texture"], Rect2(vx * t - half, vy * t - half, t, t), tile["region"])


## Ready-made pictures (see WorldArt) over the ground, for the cells of these terrains, top rows
## first so the lower ones overlap them. River cells stay clear, so rivers and bridges show, and so
## do the cells of settlements and lairs, so their icons stand in a clearing.
func _draw_overlays(terrains: Array, clear: Dictionary) -> void:
	var t := WorldState.TILE
	for y in world.height:
		for x in world.width:
			var c := Vector2i(x, y)
			if world.river.has(c) or clear.has(c) or not terrains.has(world.terrain_at(c)):
				continue
			var h := absi(hash(c))
			var picture := WorldArt.overlay(world.terrain_at(c), world.climate_now(c), h)
			if picture != null:
				var size := picture.get_size()
				# A few pixels off the grid, so forests and ranges do not stand in neat rows.
				var nudge := Vector2((h / 16) % 7 - 3, (h / 128) % 5 - 2)
				terrain_layer.draw_texture(picture, Vector2(x * t + (t - size.x) / 2.0, (y + 1) * t - size.y) + nudge)


func _draw_terrain() -> void:
	var t := WorldState.TILE
	for y in world.height:
		for x in world.width:
			var c := Vector2i(x, y)
			var variant := (x * 7 + y * 13) % 4
			terrain_layer.draw_texture_rect(PixelArt.world_tile(world.terrain_at(c), variant, world.climate_now(c)), Rect2(x * t, y * t, t, t), false)
	_draw_ready_ground()
	# Settlements and lairs stand in clearings (no trees or rocks on their own cell); a lair also on
	# a patch of dark trampled earth, so it shows among the trees around it.
	var clear := {}
	for town in world.towns:
		clear[town.cell] = true
		for a in town.attachments:  # step 32a
			clear[a["cell"]] = true
	for lair in world.lairs:
		clear[lair.cell] = true
		terrain_layer.draw_set_transform(world.cell_center(lair.cell) + Vector2(0, 6), 0.0, Vector2(1.0, 0.5))
		terrain_layer.draw_circle(Vector2.ZERO, 22.0, Color(0.13, 0.1, 0.08, 0.55))
		terrain_layer.draw_circle(Vector2.ZERO, 15.0, Color(0.13, 0.1, 0.08, 0.35))
	terrain_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Hills and mountains under the roads (a road crosses a hill)...
	_draw_overlays([WorldState.Terrain.HILLS, WorldState.Terrain.MOUNTAIN], clear)
	# Rivers (frozen in the north). Rivers, tracks and roads are drawn as smooth curves (see
	# _smooth_line), with soft edges.
	for line in world.river_lines:
		var frozen := world.frozen(world.world_to_cell(line[0]))  # step 31c: the North's rivers freeze in winter
		var curve := _smooth_line(line)
		terrain_layer.draw_polyline(curve, Color("1f2a33") if not frozen else Color("6a7f88"), 12.0, true)
		terrain_layer.draw_polyline(curve, Color("3a4d59") if not frozen else Color("b9c0c4"), 8.0, true)
	# Village tracks under the roads; every edge first, then every surface, so crossings merge.
	# A stretch shared by two roads (or a track along a road) is drawn once.
	var drawn := {}
	var roads: Array = []
	for line in world.road_lines:
		for stretch in _new_stretches(line, drawn):
			roads.append(_smooth_line(stretch))
	var tracks: Array = []
	for line in world.track_lines:
		for stretch in _new_stretches(line, drawn):
			tracks.append(_smooth_line(stretch))
	for curve in tracks:
		terrain_layer.draw_polyline(curve, Color("2f261f"), 6.0, true)
	for curve in tracks:
		terrain_layer.draw_polyline(curve, Color("5c4a37"), 3.0, true)
	for curve in roads:
		terrain_layer.draw_polyline(curve, Color("2f261f"), 10.0, true)
	for curve in roads:
		terrain_layer.draw_polyline(curve, Color("765f45"), 6.0, true)
	# Bridges: a plank deck with rails, laid along the road that crosses the river; fords: stepping
	# stones across it.
	_draw_bridges()
	for c in world.fords:
		_draw_ford(c)
	# ...and forests over them: a road through the woods vanishes under the trees, where ambushes wait.
	_draw_overlays([WorldState.Terrain.FOREST], clear)


## The stretches of a path whose cells are not in "drawn" yet, each keeping the drawn cell at its
## ends so it still joins the road it branches from. Then marks all of the path's cells as drawn.
func _new_stretches(line: PackedVector2Array, drawn: Dictionary) -> Array:
	var out: Array = []
	var current := PackedVector2Array()
	var last_drawn := Vector2.ZERO
	var has_last := false
	for p in line:
		if drawn.has(world.world_to_cell(p)):
			if not current.is_empty():
				current.append(p)
				out.append(current)
				current = PackedVector2Array()
			last_drawn = p
			has_last = true
		else:
			if current.is_empty() and has_last:
				current.append(last_drawn)
			current.append(p)
	if current.size() >= 2:
		out.append(current)
	for p in line:
		drawn[world.world_to_cell(p)] = true
	return out


## A path through cell centres (roads, tracks, rivers), drawn as a smooth curve. The path finder
## moves in straight and diagonal steps, which makes staircases: averaging each point with its
## neighbours eases them into straight diagonals, then cutting every corner twice rounds the bends
## (Chaikin's method). The ends stay put, so roads still reach the settlements.
static func _smooth_line(points: PackedVector2Array) -> PackedVector2Array:
	var line := points
	if line.size() < 3:
		return line
	for k in 3:
		var eased := PackedVector2Array([line[0]])
		for i in range(1, line.size() - 1):
			eased.append((line[i - 1] + line[i] * 2.0 + line[i + 1]) / 4.0)
		eased.append(line[line.size() - 1])
		line = eased
	for k in 2:
		var cut := PackedVector2Array([line[0]])
		for i in line.size() - 1:
			cut.append(line[i].lerp(line[i + 1], 0.25))
			cut.append(line[i].lerp(line[i + 1], 0.75))
		cut.append(line[line.size() - 1])
		line = cut
	return line


## The bridges: one per place where a road or track crosses the river, laid from the bank cell
## before it to the bank cell after it (a road that runs a few cells along the river is still one
## crossing). The Pixel Engine picture (2026-12-13, planks running left to right) is drawn whole,
## one span per 48 px, all in a line, so a long crossing shows its piers between the spans.
func _draw_bridges() -> void:
	var done := {}
	for line in world.road_lines + world.track_lines:
		var i := 0
		while i < line.size():
			if not world.bridges.has(world.world_to_cell(line[i])):
				i += 1
				continue
			var j := i
			while j + 1 < line.size() and world.bridges.has(world.world_to_cell(line[j + 1])):
				j += 1
			# A track that wades the same crossing as a road (they share a cell) is drawn once.
			var seen := false
			for k in range(i, j + 1):
				seen = seen or done.has(world.world_to_cell(line[k]))
			for k in range(i, j + 1):
				done[world.world_to_cell(line[k])] = true
			if not seen:
				_draw_bridge(line[maxi(i - 1, 0)], line[mini(j + 1, line.size() - 1)])
			i = j + 1
	# A bridge cell on no line (none today): a short span over it, across the cell.
	for c in world.bridges:
		if not done.has(c):
			var center := world.cell_center(c)
			_draw_bridge(center - Vector2(16, 0), center + Vector2(16, 0))


## A bridge from bank point "from" to bank point "to".
func _draw_bridge(from: Vector2, to: Vector2) -> void:
	var dir := _upright((to - from).normalized() if from != to else Vector2.RIGHT)
	var center := (from + to) / 2.0
	var picture := WorldArt.icon("bridge")
	terrain_layer.draw_set_transform(center, dir.angle(), Vector2.ONE)
	if picture == null:
		terrain_layer.draw_rect(Rect2(-14, -7, 28, 14), Color("45372b"))
		for k in 6:  # planks
			terrain_layer.draw_rect(Rect2(-12 + k * 4, -5, 3, 10), Color("765f45"))
		terrain_layer.draw_rect(Rect2(-14, -8, 28, 2), Color("2f261f"))  # rails
		terrain_layer.draw_rect(Rect2(-14, 6, 28, 2), Color("2f261f"))
	else:
		var size := picture.get_size()
		# Bank to bank, less a little on each bank; at least one span.
		var length := maxf(from.distance_to(to) - 16.0, size.x)
		var spans := ceili(length / size.x)
		var step := (length - size.x) / maxf(spans - 1, 1)
		for k in spans:
			var x := -length / 2.0 + k * step
			terrain_layer.draw_texture(picture, Vector2(roundf(x), -size.y / 2.0))
	terrain_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The angle of the stones in ford.png: they run from its lower left to its upper right.
const FORD_STONES_ANGLE := -0.59


## A ford: stepping stones across the river, square to its flow (the Pixel Engine picture,
## 2026-12-13).
func _draw_ford(c: Vector2i) -> void:
	var center := world.cell_center(c)
	var picture := WorldArt.icon("ford")
	if picture == null:
		for k in 4:
			var off := Vector2(-9 + k * 6, -3 + (k % 2) * 6)
			terrain_layer.draw_rect(Rect2(center + off - Vector2(2, 2), Vector2(5, 4)), Color("8f8d86"))
		return
	var across := _upright(_river_flow(c).orthogonal())
	terrain_layer.draw_set_transform(center, across.angle() - FORD_STONES_ANGLE, Vector2.ONE)
	terrain_layer.draw_texture(picture, -picture.get_size() / 2.0)
	terrain_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Which way the river runs through a cell: between the two river cells around it farthest apart.
## Right when it has fewer than two river neighbours.
func _river_flow(c: Vector2i) -> Vector2:
	var around: Array = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := c + Vector2i(dx, dy)
			if n != c and world.river.has(n):
				around.append(Vector2(n))
	var flow := Vector2.RIGHT
	var best := -1.0
	for a in around:
		for b in around:
			if a.distance_to(b) > best:
				best = a.distance_to(b)
				flow = (b - a).normalized()
	return flow


## The same line, pointing right or down, so the pictures (lit from the top) are never drawn upside down.
static func _upright(dir: Vector2) -> Vector2:
	if dir.x < -0.001 or (absf(dir.x) <= 0.001 and dir.y < 0.0):
		return -dir
	return dir


## The noble houses' lands: a faint wash of the house colour and a border line in it.
func _draw_domains() -> void:
	var t := WorldState.TILE
	for y in world.height:
		for x in world.width:
			var owner_id := world.domain_at(Vector2i(x, y))
			if owner_id < 0:
				continue
			var house := world.house_by_id(owner_id)
			if house == null:
				continue
			var rect := Rect2(x * t, y * t, t, t)
			domain_layer.draw_rect(rect, Color(house.color, 0.13))
			var edge := Color(house.color.lightened(0.15), 0.75)
			if world.domain_at(Vector2i(x - 1, y)) != owner_id:
				domain_layer.draw_line(rect.position, rect.position + Vector2(0, t), edge, 2.0)
			if world.domain_at(Vector2i(x + 1, y)) != owner_id:
				domain_layer.draw_line(rect.position + Vector2(t, 0), rect.end, edge, 2.0)
			if world.domain_at(Vector2i(x, y - 1)) != owner_id:
				domain_layer.draw_line(rect.position, rect.position + Vector2(t, 0), edge, 2.0)
			if world.domain_at(Vector2i(x, y + 1)) != owner_id:
				domain_layer.draw_line(rect.position + Vector2(0, t), rect.end, edge, 2.0)


func _draw_markers() -> void:
	_draw_ping()
	# A lair under contract: its contract's marker over it (warbands carry theirs, see MapToken).
	for c in Game.contracts:
		var lair := Game.contract_lair(c)
		if lair != null:
			ContractTypes.draw_marker(marker_layer, ContractTypes.type_of(c), world.cell_center(lair.cell) + Vector2(0, -38), 7.0)
		# An escort's destination: its marker over the settlement.
		var dest := Game.escort_dest(c) if ContractTypes.is_escort(c) or ContractTypes.is_bring(c) else null
		if dest != null:
			ContractTypes.draw_marker(marker_layer, ContractTypes.type_of(c), world.cell_center(dest.cell) + Vector2(0, -44), 7.0)
	if world.player_path.is_empty():
		return
	var prev := world.player_pos
	var dot := Color(1.0, 0.95, 0.8, 0.9)
	for p in world.player_path:
		var point: Vector2 = p
		var steps := int(prev.distance_to(point) / 10.0)
		for i in steps:
			var q := prev.lerp(point, float(i + 1) / float(steps + 1))
			marker_layer.draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), dot)
		prev = point
	var dest: Vector2 = world.player_path.back()
	marker_layer.draw_line(dest + Vector2(-6, -6), dest + Vector2(6, 6), Color(0.95, 0.76, 0.3), 3.0)
	marker_layer.draw_line(dest + Vector2(-6, 6), dest + Vector2(6, -6), Color(0.95, 0.76, 0.3), 3.0)


## "Show on map": rings pulsing out from the marked point, fading over the last second; the same
## size on screen at any zoom.
## Step 40f: the places the players point at: [where, whose, seconds left].
var _marks: Array = []


func show_mark(at: Vector2, player: int) -> void:
	_marks.append([at, player, PING_SECONDS])
	hud.net_said(tr("%s points at a place on the map.") % Players.name_of(player))


func _draw_marks() -> void:
	for mark in _marks:
		_draw_rings(mark[0], mark[2], Players.color(mark[1]))


func _draw_ping() -> void:
	_draw_marks()
	if _ping_left > 0.0:
		_draw_rings(_ping_pos, _ping_left, Color(0.95, 0.76, 0.3))


func _draw_rings(at: Vector2, left: float, color: Color) -> void:
	var z := camera.zoom.x
	var t := PING_SECONDS - left
	for k in 2:
		var phase := fposmod(t * 1.1 + k * 0.5, 1.0)
		var alpha := (1.0 - phase) * minf(1.0, left)
		marker_layer.draw_arc(at, (12.0 + 36.0 * phase) / z, 0.0, TAU, 48, Color(color, alpha), 3.0 / z, true)


## A settlement's map picture: its ready-made icon (WorldArt) in its region's look, any banner on it
## in the owning house's colours (a settlement no house holds flies a plain grey one), or else the
## code-drawn one.
static func settlement_picture(w: WorldState, town: Town) -> Texture2D:
	var ready := settlement_icon(w, town)
	if ready != null:
		return ready
	var house := w.house_by_id(town.house_id)
	if house != null:
		return PixelArt.settlement_texture(town.kind, house.color, house.charge_color)
	return PixelArt.settlement_texture(town.kind)


## The ready-made icon alone (null where there is no art for it).
static func settlement_icon(w: WorldState, town: Town) -> Texture2D:
	var house := w.house_by_id(town.house_id)
	if house != null:
		return WorldArt.settlement_icon(town.kind, town.region, house.color, house.charge_color)
	return WorldArt.settlement_icon(town.kind, town.region, Color("55565a"), Color("aba79c"))


## Step 32a: what stands around the settlements; step 32c: charred with smoke over it when burnt, smoke while it burns, a red
## flag when a band holds it.
func _build_places() -> void:
	var signature := ""
	for t in world.towns:
		for a in t.attachments:
			signature += Trade.place_state(world, a, Game.day()).left(5) + "|"
	if signature == _place_signature:
		return
	_place_signature = signature
	for child in place_layer.get_children():
		child.queue_free()
	for t in world.towns:
		for a in t.attachments:
			var at := world.cell_center(a["cell"]) + Vector2(0, -2)
			var ware := Attachments.ware_of(str(a["id"]))
			var painted := WorldArt.icon("attachment_" + ware)
			var spot := Sprite2D.new()
			spot.texture = painted if painted != null else PixelArt.attachment_texture(ware)
			spot.scale = Vector2.ONE if painted != null else Vector2(2, 2)
			spot.position = at
			place_layer.add_child(spot)
			var state := Trade.place_state(world, a, Game.day())
			if state == "":
				continue
			if state == "burnt":
				spot.modulate = Color(0.36, 0.31, 0.3)
			var sign := Sprite2D.new()
			sign.texture = PixelArt.trouble_texture("flag" if state == "held" else "smoke")
			sign.scale = Vector2(2, 2)
			sign.position = at + (Vector2(0, -52) if state == "held" else Vector2(2, -18))  # the flag over the heads of the band
			place_layer.add_child(sign)


func _build_towns() -> void:
	for t in world.towns:
		var town: Town = t
		var center := world.cell_center(town.cell)
		var house := world.house_by_id(town.house_id)
		var s := Sprite2D.new()
		# Ready-made icon (WorldArt) at one pixel per pixel, or the code-drawn one scaled up.
		var ready := settlement_icon(world, town)
		s.texture = settlement_picture(world, town)
		if ready == null:
			s.scale = Vector2(2, 2) if town.kind == "village" else Vector2(3, 3)
		s.position = center + Vector2(0, -4)
		town_layer.add_child(s)
		var l := Label.new()
		l.text = town.display_name
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # text smoothed, as in the interface (UIStyle.smooth_text)
		var font_size: int = {"city": 16, "town": 14, "castle": 14, "village": 12}.get(town.kind, 14)
		l.add_theme_font_size_override("font_size", font_size)
		l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82) if town.kind != "village" else Color(0.92, 0.88, 0.76))
		l.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.03))
		l.add_theme_constant_override("outline_size", 5)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(180, 20)
		var below := 10.0 if town.kind == "village" else 18.0
		if town.kind == "city":
			below = 26.0
		elif town.kind == "castle":
			below = 30.0
		if ready != null:
			below = ready.get_height() / 2.0 - 2.0
		l.position = center + Vector2(-90, below)
		town_layer.add_child(l)
		# The owning house's banner beside the name.
		if house != null:
			var b := Sprite2D.new()
			b.texture = PixelArt.banner_texture(house.sigil, house.color, house.charge_color)
			b.scale = Vector2(2, 2)
			var name_w := l.get_theme_font("font").get_string_size(town.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			b.position = center + Vector2(-name_w / 2.0 - 14.0, below + 10.0)
			town_layer.add_child(b)


## Draws every lair (only when the list changed: one was destroyed or a new one appeared).
func _build_lairs() -> void:
	var signature := "lairs:" + ",".join(world.lairs.map(func(l): return str(l.id)))
	if signature == _lair_signature:
		return
	_lair_signature = signature
	# The ground under a lair is cleared and trampled (see _draw_terrain).
	terrain_layer.queue_redraw()
	for child in lair_layer.get_children():
		child.queue_free()
	for l in world.lairs:
		var lair: Lair = l
		var s := Sprite2D.new()
		var ready := WorldArt.icon(lair.kind)
		s.texture = ready if ready != null else PixelArt.lair_texture(lair.kind)
		s.scale = Vector2.ONE if ready != null else Vector2(2, 2)
		s.position = world.cell_center(lair.cell) + Vector2(0, -4)
		lair_layer.add_child(s)


func refresh_player_token() -> void:
	if Game.company.is_empty():
		return
	# The company's map token picture (WorldArt), or else its leader's battle figure.
	var ready := WorldArt.token("company")
	if ready != null:
		player_token.setup(ready, Color(0.4, 0.65, 1.0), true)
	else:
		player_token.setup(PixelArt.unit_texture(Game.company[0], GameData.TEAM_PLAYER), Color(0.4, 0.65, 1.0))
	player_token.badge = str(Game.company.size())
	player_token.queue_redraw()


func _sync_tokens() -> void:
	player_token.position = world.player_pos
	var alive := {}
	for p in world.parties:
		var party: EnemyParty = p
		alive[party.id] = true
		var token: MapToken = party_tokens.get(party.id)
		if token == null:
			token = MapToken.new()
			token_layer.add_child(token)
			# The faction's map token picture (WorldArt), or else the leader's battle figure.
			var ready := WorldArt.token(party.faction)
			if ready != null:
				token.setup(ready, Color(1.0, 0.4, 0.32), true)
			else:
				token.setup(PixelArt.unit_texture(party.leader, GameData.TEAM_ENEMY), Color(1.0, 0.4, 0.32))
			token.position = party.pos
			party_tokens[party.id] = token
		token.face(party.pos.x - token.position.x)
		token.position = party.pos
		var against := Game.open_contract_against(party.id)
		var marker := ContractTypes.type_of(against) if not against.is_empty() else ""
		var there := party.headcount()
		var badge := GameData.size_word(there)  # never the exact number
		var badge_color := BandSize.color(there, Game.strength_in_numbers())  # step 44a
		if token.marker != marker or token.badge != badge or token.badge_color != badge_color:
			token.marker = marker
			token.badge_color = badge_color
			token.badge = badge
			token.queue_redraw()
	_sync_carts()
	for id in party_tokens.keys():
		if not alive.has(id):
			party_tokens[id].queue_free()
			party_tokens.erase(id)


## Step 32b: a token for each merchant's cart on the road (TradeCart), red and named while a warband is on it.
func _sync_carts() -> void:
	for c in world.carts:
		var token: MapToken = cart_tokens.get(c.id)
		if not c.on_road():
			if token != null:
				token.queue_free()
				cart_tokens.erase(c.id)
			continue
		if token == null:
			token = MapToken.new()
			token_layer.add_child(token)
			var ready := WorldArt.token("cart")
			token.setup(ready if ready != null else PixelArt.cart_texture(), CART_RING, true)
			token.badge_above = true
			token.position = c.pos
			cart_tokens[c.id] = token
		token.face(c.pos.x - token.position.x)
		token.position = c.pos
		var badge := tr("Under attack!") if c.attacker >= 0 else ""
		if token.badge != badge:
			token.badge = badge
			token.ring_color = Color(1.0, 0.4, 0.32) if c.attacker >= 0 else CART_RING
			token.queue_redraw()


func _update_day_tint() -> void:
	var h := fposmod(Game.time_days, 1.0) * 24.0
	var night := Color(0.5, 0.55, 0.78)
	var day := Color(1, 1, 1)
	var dusk := Color(0.97, 0.8, 0.66)
	var c := day
	if h < 5.0 or h >= 21.0:
		c = night
	elif h < 7.0:
		c = night.lerp(day, (h - 5.0) / 2.0)
	elif h >= 19.5:
		c = dusk.lerp(night, (h - 19.5) / 1.5)
	elif h >= 18.0:
		c = day.lerp(dusk, (h - 18.0) / 1.5)
	day_tint.color = c * Seasons.tint(Game.day())  # step 31a: the season's colour


# ------------------------------------------------------------------ camera

## Where the right panel starts (canvas x).
static func ui_right() -> float:
	return UIStyle.screen_size().x - SIDE_PANEL_WIDTH


## Where the bottom bar starts (canvas y).
static func ui_bottom() -> float:
	return UIStyle.screen_size().y - BOTTOM_BAR_HEIGHT


## Shifts the camera so the company sits at the center of the visible area (without the panel).
func _view_offset() -> Vector2:
	return Vector2(SIDE_PANEL_WIDTH / 2.0, 0.0) / camera.zoom.x if camera != null else Vector2.ZERO


func _set_zoom(z: float) -> void:
	# Never zoom out past the point where the map no longer fills the view.
	var view := Vector2(ui_right(), UIStyle.screen_size().y)
	var map_px := Vector2(world.width, world.height) * WorldState.TILE
	var min_zoom := maxf(view.x / map_px.x, view.y / map_px.y)
	z = maxf(z, min_zoom)
	camera.zoom = Vector2(z, z)
	_clamp_camera()


func _step_zoom(direction: int) -> void:
	var i := 0
	for k in ZOOM_STEPS.size():
		if absf(ZOOM_STEPS[k] - camera.zoom.x) < absf(ZOOM_STEPS[i] - camera.zoom.x):
			i = k
	_set_zoom(ZOOM_STEPS[clampi(i + direction, 0, ZOOM_STEPS.size() - 1)])


func _pan_camera_with_keys(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if dir != Vector2.ZERO:
		# divides by time_scale so the camera does not speed up along with --speed
		camera.position += dir.normalized() * CAMERA_PAN_SPEED * delta / maxf(Engine.time_scale, 0.01) / camera.zoom.x
		follow_camera = false
		_clamp_camera()


func _clamp_camera() -> void:
	var half := UIStyle.screen_size() / 2.0 / camera.zoom.x
	camera.position.x = clampf(camera.position.x, camera.limit_left + half.x, camera.limit_right - half.x)
	camera.position.y = clampf(camera.position.y, camera.limit_top + half.y, camera.limit_bottom - half.y)


# ------------------------------------------------------------------ debugging

## --auto-travel: hunts the nearest warband on its own (to test the full loop).
func _auto_travel_step() -> void:
	if target_party != null and world.party_by_id(target_party.id) != null:
		return
	var best: EnemyParty = null
	var best_dist := INF
	for p in world.parties:
		var party: EnemyParty = p
		var d := party.pos.distance_to(world.player_pos)
		if d < best_dist:
			best_dist = d
			best = party
	if best != null:
		target_party = best
		_path_to_party(best)
		paused = false
