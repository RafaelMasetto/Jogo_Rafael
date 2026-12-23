class_name WorldHUD
extends CanvasLayer
## World map interface: top bar, company, journal, hints and windows
## (town, combat, game over, pause menu and saves).

## Text about allies (the green of their ring in battle).
const ALLY_TEXT := Color(0.62, 0.84, 0.54)

var map: WorldMap
## Which window is open: "", "town", "encounter", "game_over", "pause", "options", "slots",
## "company", "market", "quest" (the contracts) or "relations".
var modal_kind := ""

var _root: Control
var _gold_label: Label
## Step 30a: the supplies' counters (food in days, tools, medicine), by type: an icon and a number each.
var _supply_labels := {}
var _time_label: Label
var _state_label: Label
var _contract_button: Button
var _relations_button: Button
var _roster_title: Label
var _roster_box: VBoxContainer
var _wages_label: Label
var _log: RichTextLabel
var _hint: Label
var _btn_pause: Button
var _btn_camp: Button
var _btn_watch: Button  # step 36d
var _btn_ambush: Button  # step 36e
var _btn_company: Button
var _tooltip: PanelContainer
var _tooltip_label: Label
var _modal: ColorRect
var _modal_panel: PanelContainer
var _modal_box: VBoxContainer
var _modal_scroll: ScrollContainer
var _modal_size := Vector2.ZERO
var _modal_place_queued := false
var _roster_signature := ""
var _hint_timer := 0.0
var _slots_mode := ""
var _back := Callable()
## Step 39a: the tip shown (Tips), and what the open window is to the tips (Tips.where; "" = none stands beside it).
var _tip: TipView
var _window_tip := ""
## The settlement whose window was opened last (its goods have a tip: step 39c).
var tip_town: Town = null
## A tip read a moment ago: the next one over the map waits this long (real seconds), so it is seen to be another.
const TIP_PAUSE := 1.5
var _tip_pause := 0.0


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.make_theme()
	UIStyle.smooth_text(_root)
	add_child(_root)
	_build_top_bar()
	_build_side_panel()
	_build_bottom_bar()
	_tooltip = UIStyle.tooltip_panel()
	_tooltip_label = UIStyle.label("", 14)
	_tooltip.add_child(_tooltip_label)
	_root.add_child(_tooltip)
	_build_modal()
	_tip = TipView.new()  # over the windows' shade
	_root.add_child(_tip)
	_tip.closed.connect(func(): _tip_pause = TIP_PAUSE)
	# A window resized, or the interface size changed: keep an open window centered and inside.
	_root.resized.connect(_on_root_resized)
	for line in Game.log_lines:
		_log.append_text(UIStyle.ink_bbcode(line) + "\n")
	Game.log_added.connect(_on_log_added)
	refresh_roster()


func _process(delta: float) -> void:
	if _show_named_tip():  # step 21f: --show-tip holds the tooltip by its control
		pass
	elif _tooltip.visible:
		_place_tooltip()
	if _hint_timer > 0.0:
		_hint_timer -= delta / maxf(Engine.time_scale, 0.01)
		if _hint_timer <= 0.0:
			_hint.text = _default_hint()
	if _toast_left > 0.0:
		_toast_left -= delta / maxf(Engine.time_scale, 0.01)
		_toast.visible = _toast_left > 0.0
	refresh_roster()
	_update_tip(delta / maxf(Engine.time_scale, 0.01))


func mouse_screen_position() -> Vector2:
	if Game.screenshot_mouse.x >= 0.0:  # --mouse=X,Y (screenshots)
		return Game.screenshot_mouse
	return _root.get_local_mouse_position()


# ------------------------------------------------------------------ tips (step 39a)

## Opens the tip that is due, over the map or beside the window open, and takes it away when the player goes elsewhere.
func _update_tip(real_delta: float) -> void:
	_tip_pause = maxf(0.0, _tip_pause - real_delta)
	var here := _window_tip if map.modal_open else "map"
	if _tip.id != "" and Tips.where(_tip.id) != here:
		_tip.moved_on()
	if _tip.id == "":
		var due := map.due_tip(here) if _tip_pause <= 0.0 or here != "map" else ""
		if due != "":
			_tip.open(due)
	if _tip.id == "":
		return
	_tip.up_for += real_delta
	var screen := UIStyle.screen_size()
	if here == "map":
		_tip.place(Vector2(12.0, screen.y - WorldMap.BOTTOM_BAR_HEIGHT - 8.0), TipView.WIDTH)
	else:
		_tip.place(Vector2(UIStyle.MODAL_MARGIN, screen.y - 16.0), _modal_panel.position.x - UIStyle.MODAL_MARGIN - 14.0)


## A tip over the map: time waits for it (WorldMap._process).
func tip_holds_time() -> bool:
	return _tip.id != "" and not map.modal_open


## Space: closes the tip shown; false when there is none.
func got_tip() -> bool:
	if _tip.id == "":
		return false
	_tip.got_it()
	return true


## An order on the map (a journey, camp) while a tip is up: it has been read, unless it came just now.
func tip_moved_on() -> void:
	if tip_holds_time() and _tip.up_for >= TipView.READ_AFTER:
		_tip.got_it()


func over_tip(point: Vector2) -> bool:
	return _tip.visible and _tip.get_rect().has_point(point)


# ------------------------------------------------------------------ top bar and side panel

func update_status() -> void:
	_gold_label.text = tr("Gold: %d") % Game.gold
	# Step 31a: the season beside the day; the time of day's name went to the tooltip to make room.
	_time_label.text = tr("Day %d · %s, %02d:00") % [Game.day(), Seasons.season_name(Game.day()), Game.hour()]
	var moving := not Game.world.player_path.is_empty()
	var state := tr("Idle")
	if map.lying:  # step 36e
		state = tr("Lying in wait (paused)") if map.paused else tr("Lying in wait")
	elif map.camping:
		state = tr("Camped (paused)") if map.paused else tr("Camped, healing")
	elif moving:
		state = tr("Paused") if map.paused else tr("Traveling, overloaded") if Game.overloaded() else tr("Traveling")  # step 30e
	var waited_for: String = Game.net.campaign.held()  # step 40f: a friend has a window open, and time stands still
	if waited_for != "" and not map.paused:
		state = tr("Waiting for %s") % waited_for
	_state_label.text = state
	# Step 21c: the top bar explains itself.
	_gold_label.tooltip_text = Glossary.tip("gold") + "\n" + tr("Wages: %d gold per day") % Game.total_wages()
	var supply_tip := supplies_tip()
	for type in _supply_labels:
		var l: Label = _supply_labels[type]
		l.text = supply_count_text(type)
		l.tooltip_text = load_tip() if type == "load" else supply_tip
		if type != "load":
			l.get_parent().tooltip_text = supply_tip
		var red := Game.food_days() < Supplies.LOW_DAYS if type == "food" else Game.overloaded() if type == "load" else false
		l.add_theme_color_override("font_color", UIStyle.BAD if red else UIStyle.TEXT)
	_time_label.tooltip_text = tr("Day %d, %02d:00 (%s).") % [Game.day(), Game.hour(), Game.period_name()] + "\n" + tr("Time passes only while the company travels or camps: wounds heal and gear mends with it, wages fall due and contracts run out.") + "\n\n" + Seasons.tip(Game.day()) + "\n\n" + WorldState.stage_tip(Game.time_days, Game.glory)  # step 23a; 31a the season
	if map.lying:
		_state_label.tooltip_text = tr("The company lies hidden and waits for a band to come by. L, or a click on the map, ends it.")
	elif map.camping:
		_state_label.tooltip_text = tr("In camp: time passes, the wounded heal and the gear mends faster than on the road. R breaks camp.") + "\n" + land_tip()
	elif moving:
		_state_label.tooltip_text = tr("On the march: time passes. Space pauses; click elsewhere on the map to change the way.")
	else:
		_state_label.tooltip_text = tr("Standing still: time stands still too. Click the map to travel, or R to camp.")
	if waited_for != "" and not map.paused:
		_state_label.tooltip_text = tr("%s has a window open: time stands still until it is closed. Space goes on without waiting.") % waited_for
	_update_contract_button()
	_update_relations_button()
	_btn_pause.text = tr("Go on  [Space]") if waited_for != "" and not map.paused else tr("Resume  [Space]") if map.paused else tr("Pause  [Space]")
	_btn_pause.disabled = not moving and not map.camping and not map.lying
	var why := Game.ambush_block_reason()  # step 36e
	_btn_ambush.visible = map.lying or (_btn_pause.disabled and why == "")
	_btn_pause.visible = map.lying or not _btn_ambush.visible
	_btn_watch.visible = not map.lying  # (room for the hints; R still makes camp)
	_btn_camp.visible = not map.lying
	if Game.borrowed:  # step 40e: the road is the captain's
		_btn_ambush.visible = false
		_btn_pause.visible = true  # (step 40f: stopping is anybody's)
		_btn_camp.visible = false
		if _hint_timer <= 0.0 and _hint.text != _default_hint():
			_hint.text = _default_hint()
	_btn_ambush.text = tr("Get up  [L]") if map.lying else tr("Ambush  [L]")
	_btn_ambush.tooltip_text = tr("Lies in wait here: time passes, and a band that comes within %d tiles, or was chasing the company, may walk into the ambush. Then you place your fighters, hidden on both sides of it. Whoever knows how to hide helps (a thief, a trapper, the Woods-wise, the Hill-bred), heavy armor does not; bands with sharp eyes or noses are harder to catch.") % int(Ambush.REACH) \
		+ "\n" + tr("Bandits here: %d%%, goblins %d%%, orcs %d%%.") % ["bandits", "goblins", "orcs"].map(func(f): return int(Ambush.laid_odds(Game.where_now(), f, Game.company)["chance"]))
	_btn_camp.text = tr("Break camp  [R]") if map.camping else tr("Camp  [R]")
	_btn_camp.tooltip_text = tr("Time passes without traveling and the wounded heal faster.") + "\n" + land_tip()
	var up := Game.watchers()
	_btn_watch.tooltip_text = (tr("On watch tonight, in camp: %s.") % ", ".join(up.map(func(m): return m.display_name)) if not up.is_empty() else tr("Nobody keeps watch in camp at night.")) \
		+ "\n" + tr("Click to choose who watches  [T]")


## The top bar's Glory and relations button: the company's tier ("★ Nameless"); the tooltip has its Glory
## and the next tier.
func _update_relations_button() -> void:
	var text := "★ %s  [H]" % Glory.tier_name(Game.glory)
	var next := Glory.next_threshold(Game.glory)
	var glory_line := tr("Glory: %d") % Game.glory
	if next > 0:
		glory_line += "  ·  " + tr("%s at %d") % [Loc.t(Glory.TIERS[Glory.tier(Game.glory) + 1][1]), next]
	var tip := "%s\n%s\n%s" % [glory_line, Glossary.tip("glory"), tr("Glory and relations: how the houses and settlements see the company  [H]")]
	if _relations_button.text != text or _relations_button.tooltip_text != tip:
		_relations_button.text = text
		_relations_button.tooltip_text = tip


## The top bar's contract button: the contracts' state and its key, red when time runs short on one.
func _update_contract_button() -> void:
	var status := Game.contract_status()
	if not Game.contracts.is_empty():
		status = "◆ " + status
	var text := status + "  [J]"
	if _contract_button.text == text:
		return
	_contract_button.text = text
	# The bar may cut a long status short: the tooltip has all of it.
	_contract_button.tooltip_text = "%s\n%s" % [status, tr("Open the contracts journal  [J]")]
	var color := UIStyle.GOLD
	var urgent := Game.urgent_contract()
	if urgent.is_empty():
		color = UIStyle.MUTED
	elif not urgent.get("done", false) and Game.contract_days_left(urgent) <= 1:
		color = UIStyle.BAD
	_contract_button.add_theme_color_override("font_color", color)
	_contract_button.add_theme_color_override("font_hover_color", color.lightened(0.2))


func refresh_roster() -> void:
	# Only redraws when something visible changed (health, level, gear...).
	var sig := ""
	for m in Game.company:
		sig += "%s:%d/%d:%d:%d:%d:%s:%d;" % [m.display_name, m.hp, m.max_hp, m.level, m.level_ups, m.skill_points,
			str(m.equipment), m.injuries.size()]
	if sig == _roster_signature:
		return
	_roster_signature = sig
	UIStyle.clear_children(_roster_box)
	_roster_title.text = tr("Company  (%d)") % Game.company.size()
	var pending := Game.pending_level_ups()
	_btn_company.text = tr("View company  [I]") if pending == 0 else tr("▲ Level up (%d)  [I]") % pending
	_btn_company.add_theme_color_override("font_color", UIStyle.GOLD if pending > 0 else Color(0.95, 0.89, 0.75))
	for m in Game.company:
		var merc: Combatant = m
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(UIStyle.portrait(PixelArt.unit_texture(merc, GameData.TEAM_PLAYER), Vector2(24, 30)))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		var merc_pending := merc.level_ups > 0 or merc.skill_points > 0
		var mark := "  ▲" if merc_pending else ""
		# Trimmed, not plain: a long name or a list of injuries must not widen the side panel.
		info.add_child(UIStyle.trimmed_label(merc.display_name + mark, 13, UIStyle.GOLD if merc_pending else UIStyle.TEXT))
		if merc.injuries.is_empty():
			info.add_child(UIStyle.trimmed_label(tr("%s · lv %d · %d/day") % [merc.full_title(), merc.level, merc.wage], 12, UIStyle.MUTED))
		else:
			var injury_label := UIStyle.trimmed_label(tr("%s · lv %d · %s") % [merc.full_title(), merc.level, merc.injury_names()], 12, UIStyle.BAD)
			injury_label.tooltip_text = "\n".join(merc.injuries.map(func(inj): return merc.injury_text(inj)))
			info.add_child(injury_label)
		row.add_child(info)
		var hp := VBoxContainer.new()
		hp.add_theme_constant_override("separation", 0)
		hp.alignment = BoxContainer.ALIGNMENT_CENTER
		hp.add_child(UIStyle.hp_bar(merc.hp, merc.max_hp, Vector2(70, 8)))
		var hp_text := UIStyle.label("%d/%d" % [merc.hp, merc.max_hp], 12, UIStyle.MUTED)
		hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hp.add_child(hp_text)
		row.add_child(hp)
		var member_tip := _member_tip(merc)  # step 21c: on the row and every line in it
		row.tooltip_text = member_tip
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		for l in row.find_children("*", "Label", true, false):
			l.tooltip_text = member_tip
			l.mouse_filter = Control.MOUSE_FILTER_PASS
		_roster_box.add_child(row)
	_wages_label.text = tr("Wages: %d gold per day") % Game.total_wages()
	if map != null:
		map.refresh_player_token()


## Step 44b: the roster is as high as it needs, to ROSTER_MOST of the window.
const ROSTER_MOST := 0.42
var _roster_scroll: ScrollContainer


func _fit_roster() -> void:
	_roster_scroll.custom_minimum_size.y = minf(_roster_box.get_combined_minimum_size().y, floorf(UIStyle.screen_size().y * ROSTER_MOST))


## Step 21c: a company member on the side panel: who, level and wage, Health, injuries and mood; the Company screen for more.
static func _member_tip(m: Combatant) -> String:
	var lines: Array = ["%s, %s" % [m.display_name, m.full_title()],
		Loc.t("Level %d · %d gold a day") % [m.level, m.wage],
		Loc.t("Health %d of %d: it comes back a little each day, faster in camp or at an inn.") % [m.hp, m.max_hp]]
	for inj in m.injuries:
		lines.append(m.injury_text(inj))
	if not m.scars.is_empty():
		lines.append(BattleHUD.scars_line(m))
	lines.append(Mood.tooltip(m.mood).get_slice("\n", 0))
	lines.append(Loc.t("I: the Company screen, for every stat and the gear."))
	return "\n".join(lines)


## Step 21c: what a kind of settlement offers.
static func kind_tip(town: Town) -> String:
	match town.kind:
		"village":
			return Loc.t("A village: a tavern, an inn, a small market (never accessories) and a contract board.")
		"castle":
			return Loc.t("A castle: a noble house's. A quartermaster, a contract board for companies of renown, and a surgeon for a company the house likes; no tavern.")
	return Loc.t("A town or a city: a tavern, an inn, a market, a smith, a surgeon and a contract board.")


func set_tooltip(text: String) -> void:
	if _show_named_tip():
		return
	UIStyle.set_tooltip_text(_tooltip_label, text)
	_tooltip.visible = text != ""
	if _tooltip.visible:
		_tooltip.reset_size()
		_place_tooltip()


## Step 21f: --show-tip=NAME (window shots): the tooltip of the visible control of that name, in the HUD's own panel
## under it, as if hovered (Godot draws a real tooltip only for a real mouse). Returns true while it shows.
func _show_named_tip() -> bool:
	if Game.debug_show_tip == "":
		return false
	var c := find_child(Game.debug_show_tip, true, false) as Control
	if c == null or not c.is_visible_in_tree() or c.tooltip_text == "":
		return false
	UIStyle.set_tooltip_text(_tooltip_label, c.tooltip_text)
	_tooltip.visible = true
	_tooltip.reset_size()
	var rect := c.get_global_rect()
	var screen := UIStyle.screen_size()
	var pos := Vector2(rect.position.x + 12.0, rect.end.y + 6.0)
	pos.x = clampf(pos.x, 6.0, screen.x - _tooltip.size.x - 6.0)
	if pos.y + _tooltip.size.y > screen.y - 6.0:
		pos.y = maxf(6.0, rect.position.y - _tooltip.size.y - 6.0)
	_tooltip.global_position = pos
	_tooltip.move_to_front()
	return true


## Step 40d: a friend asks to join, came or left.
func net_said(text: String) -> void:
	flash_hint(text, 8.0)
	if _modal.visible:
		toast(text)


## Step 40f: a word over the window that is open, for a few seconds.
func toast(text: String) -> void:
	if _toast == null:
		_toast = UIStyle.tooltip_panel()
		_toast.name = "Toast"
		_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := UIStyle.label("", 16, UIStyle.GOLD)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_toast.add_child(l)
		_toast.resized.connect(func(): _toast.position = Vector2((UIStyle.screen_size().x - _toast.size.x) / 2.0, 10.0))
		_root.add_child(_toast)
	(_toast.get_child(0) as Label).text = text
	_toast.visible = true
	_toast.reset_size()
	_toast.move_to_front()
	_toast_left = 4.0


var _toast: PanelContainer
var _toast_left := 0.0


func flash_hint(text: String, seconds := 2.0) -> void:
	_hint.text = text
	_hint_timer = seconds


func _on_log_added(line: String) -> void:
	_log.append_text(UIStyle.ink_bbcode(line) + "\n")


# ------------------------------------------------------------------ windows

func close_modal() -> void:
	_modal.visible = false
	modal_kind = ""


## The painted pictures of the places (step 14b, PlacePictures): the settlement window's, the tavern's band
## in it, and the encounter, lair and game-over windows' (as wide as EVENT_PICTURE, in windows as wide).
const TOWN_PICTURE := Vector2(720, 200)
const TAVERN_PICTURE := Vector2(720, 100)
const PLACE_PICTURE := Vector2(620, 190)
const PLACE_WIDTH := 660.0
## The market's (or a castle quartermaster's) band, across the top of its wide window.
const MARKET_PICTURE := Vector2(960, 120)


## Puts a place's painted picture in the window, if it is painted yet.
func _add_picture(picture: String, size: Vector2) -> void:
	var pic := PlacePictures.strip(picture, size)
	if pic != null:
		_modal_box.add_child(pic)


## Step 32a: what stands around a settlement: "Around it: Deep forge (iron) · Goat ledges (meat)"; hover for each.
static func attachments_row(town: Town) -> Control:
	var row := HFlowContainer.new()
	row.name = "AttachmentsRow"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 18)
	var head := UIStyle.label(Loc.t("Around it:"), 14, UIStyle.MUTED)
	head.tooltip_text = Glossary.tip("wares")
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(head)
	for a in town.attachments:
		var id := str(a["id"])
		var trouble := Trade.place_state_text(Game.world, a, Game.day()) if Game.world != null else ""  # step 32c
		var l := UIStyle.label("%s (%s)" % [Attachments.place_name(id), Trade.ware_name(Attachments.ware_of(id)).to_lower()], 14,
			UIStyle.TEXT if trouble == "" else UIStyle.BAD)
		l.tooltip_text = Attachments.tip(id) + ("\n" + trouble if trouble != "" else "")
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(l)
	return row


func show_town(town: Town) -> void:
	if Game.borrowed:
		town = Game.world.towns[town.id]  # step 40e: as it is now, not as it was when the window opened
	_open_modal(Vector2(760, 620), "town")
	_window_tip = "town"
	tip_town = town
	_add_picture(PlacePictures.settlement(town), TOWN_PICTURE)
	var title_row := HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 10)
	var house := Game.world.house_by_id(town.house_id)
	if house != null:
		var banner := TextureRect.new()
		banner.texture = PixelArt.banner_texture(house.sigil, house.color, house.charge_color)
		banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		banner.custom_minimum_size = Vector2(22, 28)
		banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		title_row.add_child(banner)
	title_row.add_child(UIStyle.title(town.display_name, 28))
	_modal_box.add_child(title_row)
	var where := "%s %s" % [town.kind_name(), WorldState.region_of(town.region)]
	if house != null:
		where += "   ·   %s" % house.display_name
		if Game.world.towns[house.seat] == town:
			where += " " + tr("(seat)")
	else:
		where += "   ·   " + tr("free settlement")
	var where_label := UIStyle.wrapped_label(where, 15, UIStyle.TEXT)
	where_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where_label.tooltip_text = kind_tip(town)  # step 21c
	where_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(where_label)
	var sub := UIStyle.wrapped_label(tr("People: %s   ·   Gold: %d   ·   Company: %d   ·   Wages: %d/day   ·   Food: %d days") % [
		town.people_text().to_lower(), Game.gold, Game.company.size(), Game.total_wages(), Game.food_days()], 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.tooltip_text = tr("People: who live here; the recruits in the tavern are mostly of them.") + "\n" + tr("Company: as many as you can pay and feed. Warbands grow with it.") \
		+ "\n" + Glossary.tip("wages")  # step 21c
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(sub)
	_modal_box.add_child(_standing_row(town))
	if not town.attachments.is_empty():
		_modal_box.add_child(attachments_row(town))  # step 32a
	for a in town.attachments:  # step 32c
		var trouble := Trade.place_state_text(Game.world, a, Game.day())
		if trouble != "":
			var line := UIStyle.wrapped_label("%s. %s" % [Attachments.place_name(str(a["id"])), trouble], 14, UIStyle.BAD)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_modal_box.add_child(line)
	if town.is_sacked(Game.day()):
		var sacked := UIStyle.wrapped_label(tr("Raiders sacked %s: nobody to hire and nothing to buy until day %d.") % [town.display_name, town.sacked_until], 14, UIStyle.BAD)
		sacked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_modal_box.add_child(sacked)
	var raid := Game.defense_of(town)
	if not raid.is_empty():
		var coming := UIStyle.wrapped_label(tr("A raid is coming: %s will fall on %s on day %d.") % [str(raid.get("party_name", "")), town.display_name, int(raid.get("due_day", Game.day()))], 14, ContractTypes.color("defense"))
		coming.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_modal_box.add_child(coming)

	# Tavern (castles have none: their soldiers serve the house)
	_modal_box.add_child(HSeparator.new())
	if not town.has_tavern():
		_modal_box.add_child(UIStyle.label(tr("Barracks — the garrison serves the house, not the highest bidder."), 15, UIStyle.MUTED))
	else:
		_modal_box.add_child(UIStyle.header(tr("Tavern — mercenaries looking for work"), 17))
		_add_picture("tavern", TAVERN_PICTURE)
	for said in Game.road_talk(town):  # step 32c: the news of the road
		var talk := UIStyle.wrapped_label("“%s”" % said, 14, UIStyle.MUTED)
		talk.name = "RoadTalk"
		talk.tooltip_text = tr("News of the road: what is said here about other settlements. It travels about a day for every %d tiles.") % int(Trade.NEWS_SPEED)
		talk.mouse_filter = Control.MOUSE_FILTER_PASS
		_modal_box.add_child(talk)
	if town.recruits.is_empty() and town.has_tavern():
		_modal_box.add_child(UIStyle.label(tr("Nobody is looking for work. Come back in a few days."), 14, UIStyle.MUTED))
	for i in town.recruits.size():
		var r: Combatant = town.recruits[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(UIStyle.portrait(PixelArt.unit_texture(r, GameData.TEAM_PLAYER), Vector2(32, 40)))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		var arms: String = tr("%s and shield") % tr(r.weapon()["name"]) if r.has_shield() else tr(r.weapon()["name"])
		# Wrapped, not one line: a long name, class or weapon must not widen the window.
		var who := UIStyle.wrapped_label("%s  —  %s (%s)" % [r.display_name, r.full_title(), arms], 15, UIStyle.TEXT)
		who.tooltip_text = r.background_desc()  # the background in a few words, on hover
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(who)
		# Each stat with its Prowess flames: the gifts are part of the price.
		var s := func(value: int, stat: String) -> String: return "%d%s" % [value, r.flames_text(stat)]
		var stats_line := UIStyle.wrapped_label(tr("Health %s · Attack %s · Defense %s · Aim %s · Initiative %s · Armor %d · Resolve %s · Endurance %s") % [
			s.call(r.max_hp, "max_hp"), s.call(r.melee_skill, "melee_skill"), s.call(r.melee_defense, "melee_defense"),
			s.call(r.ranged_skill, "ranged_skill"), s.call(r.current_initiative(), "initiative"), r.total_armor(),
			s.call(r.current_resolve(), "resolve"), s.call(r.endurance, "endurance")], 13, UIStyle.MUTED)
		stats_line.tooltip_text = tr("Their stats now; the flames mark Prowess.") + "\n" + Glossary.tip("prowess") + "\n" + CompanyScreen.endurance_tip(r)  # step 19a; step 21c
		stats_line.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(stats_line)
		info.add_child(UIStyle.trait_row(r, 13))  # hover a trait to read it
		if not r.scars.is_empty():  # step 20d: a scarred veteran, for less
			info.add_child(BattleHUD.scars_label(r))
		row.add_child(info)
		var price := UIStyle.label(tr("%d gold\n%d/day") % [Game.hire_cost(town, r), r.wage], 13, UIStyle.GOLD)
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.tooltip_text = tr("To hire: %d gold, their asking price of %d divided by your standing here (×%.2f). Then %d gold a day in wages.") % [
			Game.hire_cost(town, r), r.hire_price, Game.price_factor(town), r.wage] + "\n" + CompanyScreen.wage_tip(r)  # step 21c
		price.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(price)
		var b := UIStyle.button(tr("Hire"), 120)
		b.disabled = Game.gold < Game.hire_cost(town, r)
		b.pressed.connect(map.hire.bind(town, i))
		UIStyle.deed(b)
		row.add_child(b)
		_modal_box.add_child(row)

	# Inn
	_modal_box.add_child(HSeparator.new())
	var inn := HBoxContainer.new()
	inn.add_theme_constant_override("separation", 10)
	var cost := Game.rest_cost()
	var inn_text := tr("Inn: a night's rest heals all the wounded.") if cost > 0 else tr("Inn: nobody is wounded.")
	var inn_label := UIStyle.wrapped_label(inn_text)
	inn_label.tooltip_text = tr("A night at the inn: %d gold for each of the wounded (%d now), and everyone is whole again by morning (7:00). Injuries heal by days (a night here counts double), or at a surgeon.") % [Game.REST_COST_PER_WOUNDED, Game.wounded_count()]  # step 21c
	inn_label.mouse_filter = Control.MOUSE_FILTER_PASS
	inn.add_child(inn_label)
	var rest_btn := UIStyle.button(tr("Rest (%d gold)") % cost, 220)
	rest_btn.disabled = cost <= 0 or Game.gold < cost
	rest_btn.pressed.connect(map.rest_in_town.bind(town))
	UIStyle.deed(rest_btn)
	inn.add_child(rest_btn)
	_modal_box.add_child(inn)
	# Step 20a-1: a smith, in towns and cities, mends every worn piece at once.
	if Game.has_smith(town):
		var smith := HBoxContainer.new()
		smith.add_theme_constant_override("separation", 10)
		var mend := Game.smith_cost(town)
		var smith_text := UIStyle.wrapped_label(tr("Smith: mends every worn piece of armor, weapon and shield at once, worn or in the stash.") if mend > 0 else tr("Smith: none of the company's gear is worn."))
		smith_text.tooltip_text = tr("Gear worn in battle (armor, weapons and shields) mends a little each day on the road and more in camp, spending tools; the smith mends it all now, for half of each piece's price for all of its points. A shield worn out breaks, and cannot be mended.")
		smith_text.mouse_filter = Control.MOUSE_FILTER_PASS
		smith.add_child(smith_text)
		var mend_btn := UIStyle.button(tr("Mend (%d gold)") % mend, 220)
		mend_btn.disabled = mend <= 0 or Game.gold < mend
		mend_btn.pressed.connect(map.mend_in_town.bind(town))
		UIStyle.deed(mend_btn, "mend")
		smith.add_child(mend_btn)
		_modal_box.add_child(smith)
	if Game.has_surgeon(town):  # step 20e
		_add_surgeon(town)

	# Contracts: the pay waiting here, then every offer on the board, each with its own Accept.
	_modal_box.add_child(HSeparator.new())
	var board_title := HBoxContainer.new()
	board_title.add_child(UIStyle.header(tr("Contract board"), 17))
	var held := UIStyle.label(tr("Your contracts: %d of %d") % [Game.contracts.size(), Game.MAX_CONTRACTS], 13, UIStyle.MUTED)
	held.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	held.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	held.tooltip_text = tr("The company can hold at most %d contracts at once; the journal (J) lists them.") % Game.MAX_CONTRACTS  # step 21c
	held.mouse_filter = Control.MOUSE_FILTER_PASS
	board_title.add_child(held)
	_modal_box.add_child(board_title)
	var to_claim := Game.contracts_to_claim(town)
	if not to_claim.is_empty():
		var claim_row := HBoxContainer.new()
		claim_row.add_theme_constant_override("separation", 10)
		var deeds := ", ".join(to_claim.map(func(c): return Game.contract_deed(c)))
		var pay: int = to_claim.reduce(func(total, c): return total + Game.pay_due(c), 0)  # step 28c: less any advance
		claim_row.add_child(UIStyle.wrapped_label(tr("%s thanks you for this: %s.") % [town.giver_title(), deeds]))
		var claim := UIStyle.button(tr("Collect %d gold") % pay, 220)
		claim.tooltip_text = tr("Meet %s, who pays for each contract done.") % town.giver_title()
		claim.pressed.connect(show_contract_paid.bind(town))  # step 28a: the closing talk
		UIStyle.deed(claim)
		claim_row.add_child(claim)
		_modal_box.add_child(claim_row)
	# Step 32c: goods this settlement asked for, handed over here.
	for c in Game.contracts:
		if not ContractTypes.is_bring(c) or c.get("done", false) or Game.contract_town(c) != town:
			continue
		var have := Game.ware_units(str(c["ware"]))
		var bring_row := HBoxContainer.new()
		bring_row.add_theme_constant_override("separation", 10)
		bring_row.add_child(ContractTypes.marker_icon("bring"))
		bring_row.add_child(UIStyle.wrapped_label(tr("They wait for %s. The company carries %d.") % [Game.contract_deed(c), have], 14, UIStyle.TEXT))
		var give := UIStyle.button(tr("Hand over"), 220)
		give.name = "HandOver_" + str(c["ware"])
		give.disabled = have < int(c["units"])
		give.tooltip_text = tr("Gives %s from the company's supplies, what spoils soonest first; then collect the pay.") % Game.contract_deed(c) if have >= int(c["units"]) \
			else tr("Not enough yet: %d more.") % (int(c["units"]) - have)
		var id := int(c.get("id", -1))
		give.pressed.connect(func():
			Game.hand_over(town, id)
			show_town(town))
		UIStyle.deed(give)
		bring_row.add_child(give)
		_modal_box.add_child(bring_row)
	# Stolen treasures owed to another settlement: a buyer here pays more, and the owner never forgets.
	for c in Game.treasures_to_sell(town):
		var sell_row := HBoxContainer.new()
		sell_row.add_theme_constant_override("separation", 10)
		sell_row.add_child(ContractTypes.marker_icon("stolen"))
		var price := int(c.get("sale", 0))
		sell_row.add_child(UIStyle.wrapped_label(tr("A buyer here would pay %d gold for %s, which the company owes to %s.") % [
			price, Game.contract_deed(c), str(c.get("town", ""))], 14, UIStyle.MUTED))
		var sell := UIStyle.button(tr("Sell (%d gold)") % price, 220)
		sell.tooltip_text = tr("%s would never forget it: your standing there would drop hard.") % str(c.get("town", ""))
		sell.pressed.connect(map.sell_treasure.bind(town, int(c.get("id", -1))))
		UIStyle.deed(sell)
		sell_row.add_child(sell)
		_modal_box.add_child(sell_row)
	if not Reputation.offers_work(Game.town_reputation(town)):
		_modal_box.add_child(UIStyle.wrapped_label(tr("%s will not deal with the company: its standing here is too low.") % town.giver_title(), 14, UIStyle.BAD))
	elif Glory.max_target_tier(Game.glory, town.kind) < 0:
		_modal_box.add_child(UIStyle.wrapped_label(tr("%s deals only with companies of renown: the company needs more Glory (%s).") % [town.giver_title(), Loc.t(Glory.TIERS[Glory.IN_THE_HALLS][1])], 14, UIStyle.MUTED))
	elif town.contract_offers.is_empty():
		_modal_box.add_child(UIStyle.wrapped_label(tr("No contracts right now."), 14, UIStyle.MUTED))
	for i in town.contract_offers.size():
		_modal_box.add_child(_offer_row(town, i))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_box.add_child(spacer)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	var market := UIStyle.button((tr("Quartermaster (%d items)") if town.kind == "castle" else tr("Market (%d items)")) % town.market.size(), 220)
	market.pressed.connect(show_market.bind(town))
	buttons.add_child(market)
	var company := UIStyle.button(tr("Company"), 160)
	company.pressed.connect(func(): show_company(show_town.bind(town)))
	buttons.add_child(company)
	var leave := UIStyle.button(tr("Leave  [Esc]"), 180)
	leave.pressed.connect(map.leave_town)
	buttons.add_child(leave)
	_modal_box.add_child(buttons)


## "Your standing here: Liked (+14)  ·  with House Zlatogor: Neutral (+3)", each in its level's colour;
## the tooltip says what the standing does to prices and pay.
func _standing_row(town: Town) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	var rep := Game.town_reputation(town)
	row.add_child(UIStyle.label(tr("Your standing here:"), 14, UIStyle.MUTED))
	row.add_child(UIStyle.label(Reputation.text(rep), 14, Reputation.color(rep)))
	var house := Game.world.house_by_id(town.house_id)
	if house != null:
		var house_value := Game.house_reputation(house.id)
		row.add_child(UIStyle.label("  ·  " + tr("with %s:") % house.display_name, 14, UIStyle.MUTED))
		row.add_child(UIStyle.label(Reputation.text(house_value), 14, Reputation.color(house_value)))
	row.name = "StandingRow"  # step 21f: --show-tip
	row.tooltip_text = tr("Contract pay ×%.2f, recruits and goods ×%.2f, what you sell ×%.2f.  H: relations") % [
		Game.price_factor(town), 1.0 / Game.price_factor(town), Game.price_factor(town)] + "\n" + Reputation.levels_tip()  # step 21c
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	return row


## Step 20e: the surgeon (towns, cities and castles): each passing injury of the company with its two treatments, halve
## the days left (once) or heal it now; a castle's surgeon only for a company the house likes.
func _add_surgeon(town: Town) -> void:
	var refusal := Game.surgeon_refusal(town)
	var hurt: Array = []  # [member, index]
	for m in Game.company:
		for i in m.injuries.size():
			hurt.append([m, i])
	var head := UIStyle.wrapped_label(tr("Surgeon: shortens injuries for gold. Scars for good are beyond any surgeon.") if not hurt.is_empty() else tr("Surgeon: nobody is injured."))
	head.tooltip_text = tr("A passing injury heals a day at a time (faster in camp), spending medicine on the road; without it, only at an inn. The surgeon can halve what is left of it, once, for %d gold a day saved, or heal it at once for %d gold a day left; prices follow your standing here. A treated fighter's mood rises a little.") % [Game.SURGEON_DAY_PRICE, roundi(Game.SURGEON_DAY_PRICE * Game.SURGEON_NOW_FACTOR)]
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(head)
	if refusal != "" and not hurt.is_empty():
		_modal_box.add_child(UIStyle.wrapped_label(refusal, 13, UIStyle.BAD))
		return
	for pair in hurt:
		var m: Combatant = pair[0]
		var i: int = pair[1]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var what := UIStyle.wrapped_label("%s — %s" % [m.display_name, m.injury_text(m.injuries[i])], 13, UIStyle.TEXT)
		what.tooltip_text = Glossary.tip("injury")  # step 21f
		what.mouse_filter = Control.MOUSE_FILTER_PASS
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(what)
		var halve := Game.surgeon_cost(town, m, i, false)
		var halve_btn := UIStyle.button(tr("Halve (%d)") % halve if halve > 0 else tr("Halved"), 130)
		halve_btn.disabled = halve <= 0 or Game.gold < halve
		halve_btn.tooltip_text = tr("Halves the days left, once: %d gold.") % halve if halve > 0 else tr("Already halved: only healing it at once is left.")
		halve_btn.pressed.connect(map.treat_in_town.bind(town, m, i, false))
		UIStyle.deed(halve_btn)
		row.add_child(halve_btn)
		var now := Game.surgeon_cost(town, m, i, true)
		var now_btn := UIStyle.button(tr("Heal now (%d)") % now, 150)
		now_btn.disabled = now <= 0 or Game.gold < now
		now_btn.tooltip_text = tr("Heals it at once, its penalty gone: %d gold.") % now
		now_btn.pressed.connect(map.treat_in_town.bind(town, m, i, true))
		UIStyle.deed(now_btn)
		row.add_child(now_btn)
		_modal_box.add_child(row)


## One offer on a contract board: who to deal with and the pay, then the rumours and where it was
## last seen (the whole offer in the tooltip), and Accept (greyed out, with the reason, if it can't).
func _offer_row(town: Town, index: int) -> Control:
	var offer: Dictionary = Deal.applied(town.contract_offers[index])  # step 28c: as the table left it
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.tooltip_text = Game.contract_offer_text(town, offer)
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	if offer.has("leagues"):
		var type := ContractTypes.type_of(offer)
		row.add_child(ContractTypes.marker_icon(type))
		var days := int(offer.get("days", Game.contract_days(int(offer["leagues"]))))
		var what := str(offer.get("chief", offer["party_name"])) if type == "bounty" else str(offer["party_name"])
		if ContractTypes.is_escort(offer) or ["clear", "bring"].has(type):
			what = Game.contract_deed(offer)
		text.add_child(UIStyle.trimmed_label("%s: %s  ·  %s  ·  %s" % [ContractTypes.type_name(type), what,
			tr("%d gold") % int(offer["reward"]), tr("%d days") % days], 15, UIStyle.TEXT))
		text.add_child(UIStyle.trimmed_label(Game.offer_where_text(offer), 13, UIStyle.MUTED))
	else:
		text.add_child(UIStyle.wrapped_label(Game.contract_offer_text(town, offer)))
	row.add_child(text)
	# Step 28a: the giver is met first (the opening talk), where the contract is accepted or declined.
	var accept := UIStyle.button(tr("Talk"), 140)
	var refusal := Game.accept_refusal(offer)
	accept.disabled = refusal != ""
	accept.tooltip_text = refusal if refusal != "" else tr("Meet %s about this contract: hear it out, then accept it as offered or decline it.") % town.giver_title()
	accept.pressed.connect(show_contract_offer.bind(town, index))
	UIStyle.deed(accept)
	row.add_child(accept)
	return row


# ------------------------------------------------------------------ the contract giver's talks (step 28a)

## The giver's portrait in the talks (a painted one, else a drawn bust).
const GIVER_PORTRAIT := Vector2(150, 150)
## The talk's choices for the number keys and Esc (Esc plays the last one).
var _contract_choices: Array = []
## Step 28d: which table is shown (an AI answer that comes back after the window changed is dropped).
var _table_token := 0


## The opening talk (Givers): the giver's greeting and what they ask, then Accept as offered or Decline.
func show_contract_offer(town: Town, index: int) -> void:
	if index < 0 or index >= town.contract_offers.size():
		show_town(town)
		return
	var offer: Dictionary = town.contract_offers[index]
	var g := Givers.of(town)
	var type := ContractTypes.type_of(offer)
	var days := int(offer.get("days", Game.contract_days(int(offer.get("leagues", 3)))))
	_open_modal(EVENT_SIZE, "contract")
	_window_tip = "contract"
	_contract_head(town, g, type)
	_contract_page(Givers.opening_text(g, town, offer, days), [])
	var refusal := Game.accept_refusal(offer)
	# Step 28c: after a talk at the table, Accept takes the terms agreed there.
	var agreed := Deal.applied(offer)
	var agreed_days := int(agreed.get("days", days))
	var accept_text := tr("Accept the terms agreed (%d gold, %d days)") if Deal.touched(offer) else tr("Accept as offered (%d gold, %d days)")
	var accept := _talk_button(1, accept_text % [int(agreed.get("reward", 0)), agreed_days], func(): show_contract_signing(town, index))
	accept.disabled = refusal != ""
	accept.tooltip_text = refusal if refusal != "" else Game.contract_offer_text(town, agreed)
	var d: Dictionary = offer.get("deal", {})
	var haggle := _talk_button(2, tr("Negotiate"), func(): show_contract_table(town, index))
	haggle.disabled = refusal != "" or d.get("over", false)
	haggle.tooltip_text = refusal if refusal != "" else (tr("The talk at the table is over: %s will not haggle any more over this one.") % Givers.title(g)
		if d.get("over", false) else tr("Sit down at the table and make your case, in your own words: the danger, the company's name, a third of the pay up front, more days... %s puts money on the table or takes it back by what you say, and is %s.") % [
			Givers.title(g), Givers.personality_name(g).to_lower()])
	var decline := _talk_button(3, tr("Decline  [Esc]"), func(): show_town(town))
	decline.tooltip_text = tr("Leave the offer on the board: it stays there until it expires.")
	_contract_choices = [accept, haggle, decline]


# ------------------------------------------------------------------ the negotiation table (step 28c)

## The table: the money bags the giver has put down and what they mean, the giver's last words, a line to type the
## captain's case, and Accept these terms or Walk away. "result" and "line": the round just played (Deal.play), or {}.
func show_contract_table(town: Town, index: int, result: Dictionary = {}, line := "") -> void:
	_table_token += 1
	if index < 0 or index >= town.contract_offers.size() or Game.accept_refusal(town.contract_offers[index]) != "":
		show_town(town)
		return
	var offer: Dictionary = town.contract_offers[index]
	var g := Givers.of(town)
	var d := Deal.of(offer, g, Game.town_reputation(town))
	var with_ai := Game.ai != null and Game.ai.in_use()
	if with_ai:
		Game.ai.warm_up()  # step 28d: the model loads while the captain thinks of what to say
	_open_modal(EVENT_SIZE, "contract")
	_contract_head(town, g, ContractTypes.type_of(offer))
	# The table: the bags, the gold, the round, the giver's patience and the terms granted.
	var table := PanelContainer.new()
	table.name = "Table"
	table.add_theme_stylebox_override("panel", _table_style())
	_modal_box.add_child(table)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	table.add_child(row)
	var change_now := int(result.get("change", 0))
	var bags_before := Deal.bags(d.merged({"offer": int(d["offer"]) - change_now}, true))
	var bags := _money_bags(Deal.bags(d), maxi(0, Deal.bags(d) - bags_before) if change_now > 0 else 0)
	bags.tooltip_text = tr("The money %s has put on the table: %d gold. Convincing arguments add bags; threats and insults take them back.") % [
		Givers.title(g), int(d["offer"])]
	row.add_child(bags)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var gold := UIStyle.label(tr("On the table: %d gold") % int(d["offer"]), 20, UIStyle.GOLD)
	gold.tooltip_text = tr("The pay now. The first offer was %d gold; how far %s would go, nobody tells you.") % [int(d["base"]), Givers.title(g)]
	gold.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(gold)
	var change := int(result.get("change", 0))
	if change != 0:
		info.add_child(UIStyle.label(tr("%+d gold this round") % change, 14, UIStyle.GOOD if change > 0 else UIStyle.BAD))
	var rounds := UIStyle.label(tr("Round %d of %d") % [mini(int(d["round"]) + (0 if d.get("over", false) else 1), int(d["rounds"])), int(d["rounds"])], 14, UIStyle.TEXT)
	rounds.tooltip_text = tr("Each line you say is a round; after the last, the terms stand as they are. Saying the same argument again counts for less.")
	rounds.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(rounds)
	var patience := UIStyle.label(tr("Patience: %s") % Deal.patience_word(d), 14, UIStyle.MUTED)
	patience.tooltip_text = tr("How much more %s will put up with. Threats, insults and nonsense wear it down; at its end the talk is over, and what is on the table stays there.") % Givers.title(g)
	patience.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(patience)
	for term in Deal.terms_lines(d):
		var granted := UIStyle.label("✓ " + term, 14, UIStyle.GOOD)
		granted.tooltip_text = tr("Granted at the table: it goes into the contract you sign.")
		granted.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(granted)
	if with_ai:
		var mark := UIStyle.label(tr("The AI listens") if Game.ai.state == "ready" else tr("The AI is waking up..."), 13, UIStyle.MUTED)
		mark.name = "AIMark"
		mark.tooltip_text = tr("The negotiator's AI (Options) reads what you say and speaks for %s. The game still decides the gold and the terms, by the same rules; if the AI is slow or fails, the written lines answer.") % Givers.title(g)
		mark.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(mark)
	# The giver's words (the AI's when it spoke), and what the captain said.
	var words := Givers.fill(Loc.t(Deal.OPENS), g, town, offer, 0) if result.is_empty() else str(result.get("reply_text", Deal.reply_text(result, d, g)))
	if line != "":
		words = tr("You: \"%s\"") % line.strip_edges() + "\n\n" + words
	if d.get("over", false):
		words += "\n\n" + tr("The talk is over: accept these terms, or walk away.")
	_contract_page(words, [])
	var page: Control = _modal_box.get_child(_modal_box.get_child_count() - 1)
	if not d.get("over", false):
		var say_row := HBoxContainer.new()
		say_row.add_theme_constant_override("separation", 8)
		var said := LineEdit.new()
		said.name = "CaseLine"
		said.max_length = 200
		said.placeholder_text = tr("Make your case: the danger, your company's name, a third up front, more days...")
		said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		said.custom_minimum_size.y = 34
		say_row.add_child(said)
		var say := UIStyle.button(tr("Say it  [Enter]"), 160)
		say.tooltip_text = tr("Say it to %s: in English or Portuguese, in your own words.") % Givers.title(g)
		say_row.add_child(say)
		_modal_box.add_child(say_row)
		var speak := func(_t = ""):
			var text := said.text.strip_edges()
			if text == "":
				return
			if not with_ai:
				show_contract_table(town, index, Game.negotiate(town, index, text), text)
				return
			# Step 28d: the model takes a few seconds: the table waits, its buttons still, the giver thinking.
			said.editable = false
			say.disabled = true
			for b in _contract_choices:
				(b as Button).disabled = true
			var thinking := UIStyle.label(tr("%s weighs your words...") % Givers.title(g), 14, UIStyle.GOLD)
			thinking.name = "Thinking"
			_modal_box.add_child(thinking)
			_modal_box.move_child(thinking, page.get_index() + 1)
			var token := _table_token
			var r: Dictionary = await Game.negotiate_with_ai(town, index, text)
			if token != _table_token or modal_kind != "contract":
				return  # the window changed meanwhile
			show_contract_table(town, index, r, text)
		say.pressed.connect(speak)
		said.text_submitted.connect(speak)
		said.grab_focus.call_deferred()
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	_modal_box.add_child(buttons)
	var agreed := Deal.applied(offer)
	var accept := UIStyle.button(tr("Accept these terms (%d gold)") % int(agreed.get("reward", 0)), 300)
	accept.tooltip_text = Game.contract_offer_text(town, agreed) + ("\n" + "\n".join(Deal.terms_lines(d)) if not d["terms"].is_empty() else "")
	accept.pressed.connect(func(): show_contract_signing(town, index))
	buttons.add_child(accept)
	var walk := UIStyle.button(tr("Walk away  [Esc]"), 220)
	walk.tooltip_text = tr("Back to the settlement. The offer stays on the board as the table left it; the talk does not start over.")
	walk.pressed.connect(func(): show_town(town))
	buttons.add_child(walk)
	_contract_choices = [accept, walk]


## The table's look: the giver's painted counting table (step 28e), or a plain wooden board until its picture is in.
func _table_style() -> StyleBox:
	if UIFrame.has_picture("negotiation/table"):
		return UIFrame.make(UIFrame.Kind.TABLE)
	var wood := StyleBoxFlat.new()
	wood.bg_color = Color(0.2, 0.13, 0.08)
	wood.border_color = Color(0.36, 0.24, 0.13)
	wood.set_border_width_all(2)
	wood.set_corner_radius_all(4)
	wood.set_content_margin_all(10)
	return wood


## Which of the three painted purses each bag on the table is (so a row of them never looks stamped out).
const BAG_LOOKS := [0, 1, 2, 1, 0, 2, 2, 0, 1, 0, 2, 1]


## A money bag's painted picture (step 28e, tools/cut_negotiation.gd): look 0 to 2, the giver's old purses; "fresh",
## the same just put down, coins spilling. Null until the pictures are in.
static func bag_texture(look: int, fresh: bool) -> Texture2D:
	var path := "res://assets/ui/negotiation/bag_%d.png" % (look % 3 + (4 if fresh else 1))
	return load(path) if ResourceLoader.exists(path) else null


## The money bags on the table: purses of coin in two rows, the front one filled first, and the "fresh" last ones
## those put down this round (just set down, coins spilling). Drawn in code (tan sacks) until the pictures are in.
func _money_bags(count: int, fresh: int) -> Control:
	var bags := Control.new()
	bags.name = "MoneyBags"
	bags.custom_minimum_size = Vector2(230, 84)
	bags.mouse_filter = Control.MOUSE_FILTER_PASS
	# Loaded here, not in the drawing: a picture first loaded while drawing comes out a white block.
	var looks: Array = []
	for i in 6:
		looks.append(bag_texture(i % 3, i >= 3))
	var painted: bool = looks[0] != null
	bags.draw.connect(func():
		var n := mini(count, 12)
		var per_row := 6
		# The back row first, so the front one stands before it.
		var order: Array = range(n)
		order.sort_custom(func(a, b): return a / per_row > b / per_row or (a / per_row == b / per_row and a < b))
		for i in order:
			var col: int = i % per_row
			var r: int = i / per_row
			var is_fresh: bool = i >= n - fresh
			if painted:
				var t: Texture2D = looks[BAG_LOOKS[i] + (3 if is_fresh else 0)]
				var top := Vector2(4 + col * 34 + (17 if r == 1 else 0), bags.size.y - 46 - r * 24)
				bags.draw_texture(t, top)
				continue
			var c := Vector2(22 + col * 36 + (18 if r == 1 else 0), 54 - r * 30)
			var cloth := Color(0.62, 0.48, 0.3) if not is_fresh else Color(0.82, 0.66, 0.4)
			bags.draw_circle(c, 15.0, cloth)
			bags.draw_rect(Rect2(c + Vector2(-6, -20), Vector2(12, 7)), cloth.darkened(0.15))
			bags.draw_line(c + Vector2(-8, -13), c + Vector2(8, -13), Color(0.3, 0.2, 0.1), 2.0)
			bags.draw_arc(c, 15.0, 0.0, TAU, 20, Color(0.3, 0.2, 0.1), 1.2, true)
			bags.draw_circle(c + Vector2(4, 4), 3.0, Color(0.9, 0.75, 0.3)))
	return bags

## Step 28b: the signing. The contract's terms on a parchment and a line at its foot: the captain signs with the mouse
## (SignaturePad), Sign takes the contract with the signature, and the giver presses a wax seal beside it.
func show_contract_signing(town: Town, index: int) -> void:
	if index < 0 or index >= town.contract_offers.size() or Game.accept_refusal(town.contract_offers[index]) != "":
		show_town(town)
		return
	var offer: Dictionary = town.contract_offers[index]
	var g := Givers.of(town)
	_open_modal(EVENT_SIZE, "contract")
	_contract_head(town, g, ContractTypes.type_of(offer))
	var page := _signing_page(town, offer)
	var pad := SignaturePad.new()
	pad.name = "SignaturePad"
	pad.tooltip_text = tr("Sign on the line: hold the left mouse button and write. A dot or a dash is not a signature.")
	page["pad_row"].add_child(pad)
	page["pad_row"].add_child(_seal_spot(town, g, false))
	var hint := UIStyle.label(tr("Sign on the line with the mouse."), 13, Color(0.35, 0.25, 0.15))
	page["col"].add_child(hint)
	UIStyle.ink(page["page"])
	var sign := _talk_button(1, tr("Sign the contract"), func(): _sign_contract(town, index, pad))
	sign.disabled = true
	sign.tooltip_text = tr("Takes the contract with your signature, kept on it in the journal. %s presses the seal of %s beside it.") % [
		Givers.title(g), town.display_name]
	var clear := _talk_button(2, tr("Clear the signature"), func(): pad.clear())
	clear.tooltip_text = tr("Wipes the line clean, to sign again.")
	var back := _talk_button(3, tr("Back  [Esc]"), func(): show_contract_offer(town, index))
	back.tooltip_text = tr("Back to the talk: nothing is signed yet.")
	var wax: Control = page["pad_row"].get_child(1).get_node("Wax")
	pad.changed.connect(func():
		sign.disabled = not pad.is_signed()
		# Step 28e: once signed, the wax is poured beside the signature, waiting for the seal.
		wax.set_meta("poured", pad.is_signed())
		wax.queue_redraw()
		hint.text = tr("Signed: the seal waits for you.") if pad.is_signed() else tr("Sign on the line with the mouse."))
	_contract_choices = [sign, clear, back]


## Sign: the contract is taken with the signature on it; then the signed parchment, sealed, and the giver's answer.
func _sign_contract(town: Town, index: int, pad: SignaturePad) -> void:
	if not pad.is_signed() or index < 0 or index >= town.contract_offers.size():
		return
	var offer: Dictionary = Deal.applied(town.contract_offers[index])  # step 28c: the terms agreed at the table
	var signature := pad.to_save()
	if not Game.accept_contract(town, index, signature):
		show_town(town)
		return
	var g := Givers.of(town)
	_open_modal(EVENT_SIZE, "contract")
	_contract_head(town, g, ContractTypes.type_of(offer))
	var page := _signing_page(town, offer)
	var signed := SignaturePad.view(signature, SignaturePad.SIZE)
	signed.name = "Signature"
	page["pad_row"].add_child(signed)
	var seal := _seal_spot(town, g, true)
	page["pad_row"].add_child(seal)
	page["col"].add_child(UIStyle.wrapped_label(Givers.accept_text(g, town, offer), 15, UIStyle.TEXT))
	page["col"].add_child(UIStyle.term_text("•  " + tr("Contract accepted (%s): %s, %d gold.") % [
		ContractTypes.type_name(ContractTypes.type_of(offer)).to_lower(), Game.contract_deed(offer), int(offer.get("reward", 0))], 14, UIStyle.GOLD))
	if int(offer.get("advance", 0)) > 0:
		page["col"].add_child(UIStyle.term_text("•  " + tr("A third of the pay at signing: %d gold.") % int(offer["advance"]), 14, UIStyle.GOLD))
	if offer.get("supplies") is Dictionary and not offer["supplies"].is_empty():  # step 30f-3
		page["col"].add_child(UIStyle.term_text("•  " + tr("Supplies at signing: %s.") % Supplies.haul_text(offer["supplies"]), 14, UIStyle.GOLD))
	UIStyle.ink(page["page"])
	# The seal comes down onto the wax.
	var wax: Control = seal.get_node("Wax")
	wax.pivot_offset = wax.custom_minimum_size / 2.0
	wax.scale = Vector2(1.6, 1.6)
	wax.modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(wax, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(wax, "modulate:a", 1.0, 0.2)
	var go := _talk_button(0, tr("Continue"), func(): show_town(town))
	_contract_choices = [go]


## The parchment of the signing: the terms, then a row for the signature and the seal. Returns its parts: "page" (to ink
## once filled), "col" (the column of words) and "pad_row".
func _signing_page(town: Town, offer: Dictionary) -> Dictionary:
	# Step 28e: the contract's own vellum, once painted; the ledger page until then.
	var page := UIStyle.parchment()
	if UIFrame.has_picture("negotiation/contract"):
		page.add_theme_stylebox_override("panel", UIFrame.make(UIFrame.Kind.CONTRACT))
	page.name = "ContractParchment"
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	page.add_child(col)
	_modal_box.add_child(page)
	var head := UIStyle.label(tr("Contract"), 18, Color(0.3, 0.2, 0.1))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	# Step 28c: the terms as the table left them (an offer's deal), or as they were (the signed page passes them in).
	var terms := Deal.applied(offer) if offer.has("deal") else offer
	var text := Game.contract_offer_text(town, terms)
	if offer.get("deal") is Dictionary:
		for line in Deal.terms_lines(offer["deal"]):
			text += " " + line + "."
	col.add_child(UIStyle.wrapped_label(text, 14, UIStyle.TEXT))
	var pad_row := HBoxContainer.new()
	pad_row.add_theme_constant_override("separation", 16)
	pad_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(pad_row)
	return {"page": page, "col": col, "pad_row": pad_row}


## Where the giver's wax seal goes, beside the signature: an empty ring until it is pressed, then the seal ("Wax"), with
## the mark of the giver's office on it (Givers.draw_seal).
func _seal_spot(town: Town, g: Dictionary, pressed: bool) -> Control:
	var spot := CenterContainer.new()
	spot.custom_minimum_size = Vector2(96, SignaturePad.SIZE.y)
	var wax := Control.new()
	wax.name = "Wax"
	wax.custom_minimum_size = Vector2(76, 76)
	wax.mouse_filter = Control.MOUSE_FILTER_PASS
	wax.tooltip_text = tr("The seal of %s, pressed by %s: the contract is binding.") % [town.display_name, Givers.title(g)] if pressed \
		else tr("%s presses a wax seal here once you have signed.") % Givers.title(g)
	var role := str(g.get("role", "reeve"))
	# Loaded here, not in the drawing (a picture first loaded while drawing comes out a white block).
	Givers.seal_texture(role)
	Givers.seal_texture("drop")
	wax.draw.connect(func():
		var c := wax.size / 2.0
		if pressed:
			Givers.draw_seal(wax, c, 34.0, role)
		elif wax.get_meta("poured", false) and Givers.seal_texture("drop") != null:
			Givers.draw_seal(wax, c, 34.0, "drop")
		else:
			wax.draw_arc(c, 30.0, 0.0, TAU, 40, Color(0.45, 0.33, 0.2, 0.5), 1.5, true))
	spot.add_child(wax)
	return spot


## The closing talk: the giver's reaction and the pay on the table, one contract at a time, then the settlement.
func show_contract_paid(town: Town) -> void:
	var due := Game.contracts_to_claim(town)
	if due.is_empty():
		show_town(town)
		return
	var c: Dictionary = due[0]
	var g := Givers.of(town)
	var pay := Game.pay_due(c)  # step 28c: less any third paid at signing
	_open_modal(EVENT_SIZE, "contract")
	_contract_head(town, g, ContractTypes.type_of(c))
	_contract_page(Givers.closing_text(g, town, c), [])
	var take := _talk_button(0, tr("Take the pay (%d gold)") % pay, func():
		Game.claim_contract(town, int(c.get("id", -1)))
		show_contract_paid(town))
	take.tooltip_text = tr("The pay, and the company's standing and Glory for a contract done; everyone's mood rises a little as it is shared out.")
	_contract_choices = [take]


## Key 1, 2...: a choice of the talk shown; Esc: its last one (Decline, Continue or Take the pay).
func contract_key(index: int) -> void:
	if index < 0:
		index = _contract_choices.size() - 1
	if index < _contract_choices.size():
		var b: Button = _contract_choices[index]
		if not b.disabled:
			b.pressed.emit()


## The talk's head: the giver's portrait beside their name, the settlement and personality, and the kind of contract.
func _contract_head(town: Town, g: Dictionary, type: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var tip := Givers.tip(g, town)
	var portrait := _giver_portrait(g)
	portrait.tooltip_text = tip
	row.add_child(portrait)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	var who_name := UIStyle.title(Givers.title(g), 26)
	who_name.tooltip_text = tip
	who_name.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(who_name)
	var who := UIStyle.label("%s  ·  %s" % [town.display_name, Givers.personality_name(g)], 15, UIStyle.MUTED)
	who.tooltip_text = tip
	who.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(who)
	var kind := HBoxContainer.new()
	kind.add_theme_constant_override("separation", 6)
	kind.add_child(ContractTypes.marker_icon(type))
	var kind_name := UIStyle.label(ContractTypes.type_name(type), 15, UIStyle.GOLD)
	kind_name.tooltip_text = ContractTypes.type_desc(type)
	kind_name.mouse_filter = Control.MOUSE_FILTER_PASS
	kind.add_child(kind_name)
	col.add_child(kind)
	row.add_child(col)
	_modal_box.add_child(row)


## The talk's words on a page of parchment, and below them what changed (gold lines), as on an event's result page.
func _contract_page(text: String, lines: Array) -> void:
	var page := UIStyle.parchment()
	var page_col := VBoxContainer.new()
	page_col.add_theme_constant_override("separation", 8)
	page.add_child(page_col)
	_modal_box.add_child(page)
	page_col.add_child(UIStyle.wrapped_label(text, 15, UIStyle.TEXT))
	for line in lines:
		page_col.add_child(UIStyle.term_text("•  " + str(line), 14, UIStyle.GOLD))
	UIStyle.ink(page)


## A choice of the talk: "1.  Accept..." (number 0: no number, a single button, centred).
func _talk_button(number: int, text: String, on_press: Callable) -> Button:
	var b := UIStyle.button("%d.  %s" % [number, text] if number > 0 else text, EVENT_PICTURE.x if number > 0 else 260)
	if number > 0:
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y = 36
	else:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(on_press)
	_modal_box.add_child(b)
	return b


## The giver's painted portrait, or a bust drawn in its place until it is painted (Givers.PORTRAIT_DIR).
func _giver_portrait(g: Dictionary) -> Control:
	var path := Givers.portrait_path(g)
	if path != "":
		var pic := TextureRect.new()
		pic.name = "GiverPortrait"
		pic.texture = load(path)
		pic.custom_minimum_size = GIVER_PORTRAIT
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		pic.clip_contents = true
		pic.mouse_filter = Control.MOUSE_FILTER_PASS
		return pic
	var bust := Control.new()
	bust.name = "GiverBust"
	bust.custom_minimum_size = GIVER_PORTRAIT
	bust.mouse_filter = Control.MOUSE_FILTER_PASS
	bust.draw.connect(func():
		var s := bust.size
		bust.draw_rect(Rect2(Vector2.ZERO, s), Color(0.12, 0.09, 0.07))
		var ink := Color(0.55, 0.44, 0.3)
		var c := Vector2(s.x / 2.0, s.y * 0.4)
		bust.draw_circle(c, s.x * 0.17, ink)
		var shoulders := PackedVector2Array([Vector2(s.x * 0.16, s.y), Vector2(s.x * 0.22, s.y * 0.72),
			Vector2(s.x * 0.4, s.y * 0.6), Vector2(s.x * 0.6, s.y * 0.6), Vector2(s.x * 0.78, s.y * 0.72), Vector2(s.x * 0.84, s.y)])
		bust.draw_colored_polygon(shoulders, ink)
		bust.draw_rect(Rect2(Vector2.ZERO, s), Color(0.62, 0.48, 0.28), false, 2.0))
	return bust


## "ambush": Game.roll_ambush's, for a band that caught the company (step 36c).
## "night": Game.roll_camp's, for one that reached the camp at night (step 36d).
func show_encounter(party: EnemyParty, initiated: bool, ambush := {}, night := {}) -> void:
	var state := str(ambush.get("state", ""))
	_open_modal(Vector2(PLACE_WIDTH, 330), "encounter")
	_add_picture(PlacePictures.encounter(party), PLACE_PICTURE)
	var title := UIStyle.label(tr("Combat!") if initiated else tr("Ambush!") if state == "caught" else tr("Seen in time!") if state == "seen" \
		else tr("Caught asleep!") if night.get("state") == "asleep" else tr("To arms!") if night.get("state") == "up" else tr("Attacked!"), 32,
		UIStyle.GOLD if state == "seen" or night.get("state") == "up" else UIStyle.BAD)
	title.name = "EncounterTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var intro := tr("The company caught up with %s.") if initiated else tr("%s fell upon the company!")
	var body := UIStyle.wrapped_label(tr("%s\n\nStrength: %s — %s\nYour company: %d fighters (the wounded fight with the health they have).") % [
		intro % party.display_name, party.strength_name(), party.rough_army(), Game.company.size()], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if state != "":  # step 36c
		var told := UIStyle.wrapped_label(Ambush.text(state, ambush["odds"]), 15, UIStyle.BAD if state == "caught" else UIStyle.GOLD)
		told.name = "AmbushLine"
		told.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var tip := Ambush.tip(ambush["odds"])
		if state == "caught":
			tip = tr("The company starts in a column in the middle, the enemy hidden on both sides. Whoever fails a test of Initiative acts last in the first round and has no defense until then. Beaten, an ambush is worth a third more Glory.") + "\n\n" + tip
		told.tooltip_text = tip
		title.tooltip_text = tip
		for l in [told, title]:
			l.mouse_filter = Control.MOUSE_FILTER_PASS
		_modal_box.add_child(told)
	if not night.is_empty():  # step 36d
		var caught: bool = night["state"] == "asleep"
		var told := UIStyle.wrapped_label(NightWatch.text(str(night["state"]), Game.watchers(), party.faction), 15, UIStyle.BAD if caught else UIStyle.GOLD)
		told.name = "NightLine"
		told.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var tip := NightWatch.tip(night["odds"])
		if caught:
			tip = tr("The watch is on its feet; everybody else wakes at the first blow, has no defense until on their feet and acts from the second round, or at once if somebody beside them shakes them awake. Body armor of the medium and heavy kinds counts for half: it is buckled on in the dark.") + "\n\n" + tip
		told.tooltip_text = tip
		title.tooltip_text = tip
		for l in [told, title]:
			l.mouse_filter = Control.MOUSE_FILTER_PASS
		_modal_box.add_child(told)
	_modal_box.add_child(body)
	_add_militia_line(party)
	var fight := UIStyle.button(tr("Fight!"), 200)
	fight.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fight.pressed.connect(map.confirm_fight.bind(party))
	_modal_box.add_child(fight)
	if Game.auto_travel:
		get_tree().create_timer(0.5).timeout.connect(map.confirm_fight.bind(party))


## Step 36e: a band walks into the company's ambush: spring it, or let it go by. "odds": Ambush.laid_odds.
func show_laid(party: EnemyParty, odds: Dictionary) -> void:
	_open_modal(Vector2(PLACE_WIDTH, 330), "laid")
	_back = map.let_pass.bind(party)
	_add_picture(PlacePictures.encounter(party), PLACE_PICTURE)
	var title := UIStyle.label(tr("They walk right into it"), 32, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var told := UIStyle.wrapped_label(tr("%s comes along the way in a column, talking, weapons on their shoulders. Nobody in the company breathes.") % party.display_name, 15, UIStyle.GOLD)
	told.name = "LaidLine"
	var tip := tr("The battle starts with the band in a column in the middle and the company hidden on both sides. You place each fighter first. Those of the band who fail a test of Initiative act last in the first round and have no defense until then.") + "\n\n" + Ambush.laid_tip(odds)
	for l in [title, told]:
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
	told.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(told)
	var body := UIStyle.wrapped_label(tr("Strength: %s — %s\nYour company: %d fighters (the wounded fight with the health they have).") % [
		party.strength_name(), party.rough_army(), Game.company.size()], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(body)
	_add_militia_line(party)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var spring := UIStyle.button(tr("Spring the ambush!"), 220)
	spring.pressed.connect(map.confirm_laid.bind(party))
	row.add_child(spring)
	var pass_by := UIStyle.button(tr("Let them pass  [Esc]"), 220)
	pass_by.pressed.connect(map.let_pass.bind(party))
	row.add_child(pass_by)
	_modal_box.add_child(row)


## The encounter windows' lines about allies: an escort's client (who must live) and their guards, and
## "The militia of Ashford will fight beside the company." when a settlement nearby that likes the
## company would send them (Game.militia_town).
func _add_militia_line(party: EnemyParty = null) -> void:
	if party != null and party.at_place:  # step 32c
		var place := Trade.place_of(Game.world, party)
		var by: String = Game.world.towns[party.place_town].display_name
		var name := Attachments.place_name(str(place["id"]))
		var fire := UIStyle.wrapped_label((tr("They are setting fire to %s, by %s: beat them and it is saved.") if party.place_deed == "burn" \
			else tr("They sit in %s, by %s, and nobody can work: beat them and it is free.")) % [name, by], 15, ALLY_TEXT)
		fire.name = "PlaceLine"
		fire.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_modal_box.add_child(fire)
	var cart := Game.cart_under(party)  # step 32b
	if cart != null:
		var saving := UIStyle.wrapped_label(tr("They are robbing %s's cart, of %s. The merchant and %d guards fight beside the company; beat the robbers and the merchant pays.") % [
			cart.merchant, Game.world.towns[cart.home].display_name, cart.guards(Game.world)], 15, ALLY_TEXT)
		saving.name = "CartLine"
		saving.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		saving.tooltip_text = tr("A cart saved pays %d gold, %d more for each strength of the band above Weak, and raises your standing by %d with its own settlement and %d with the one it trades with. If you withdraw, they take what it carries.") % [
			Trade.RESCUE_GOLD, Trade.RESCUE_GOLD_PER_TIER, Trade.RESCUE_STANDING, Trade.RESCUE_STANDING_OTHER]
		saving.mouse_filter = Control.MOUSE_FILTER_PASS
		_modal_box.add_child(saving)
	var escort := Game.escort_contract()
	var client := Game.escort_client(escort)
	if client != null:
		var text := tr("%s and their guards fight beside the company. Keep %s alive: if they fall, the contract is lost.") % [
			client.display_name, client.display_name]
		if client.is_object():
			text = tr("The wagon with %s stands among the company. If the enemies break into it, or the company retreats, the cargo is lost.") % str(escort.get("client_name", ""))
		var vip := UIStyle.wrapped_label(text, 15, Color(0.94, 0.82, 0.44))
		vip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_modal_box.add_child(vip)
	var town := Game.militia_town(Game.world.player_pos)
	if town == null:
		return
	var line := UIStyle.wrapped_label(Allies.will_join_text(Allies.militia_kind(town.kind), town.display_name), 15, ALLY_TEXT)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.tooltip_text = tr("A settlement where the company is Liked or better sends its people to fights within a league of its walls. The AI leads them.")
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(line)


## Standing before a lair: attack its garrison or leave it be.
func show_lair_encounter(lair: Lair, bands_out: int) -> void:
	_open_modal(Vector2(PLACE_WIDTH, 360), "lair")
	_add_picture(PlacePictures.lair(lair), PLACE_PICTURE)
	var title := UIStyle.label(lair.kind_name(), 32, UIStyle.BAD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Step 29: what the lair is, and its hoard (the gold-ant hill's is three times a lair's).
	title.tooltip_text = tr("A lair of the %s: its garrison guards it, and it sends warbands out until it is destroyed. Its hoard: %d gold on top of what the garrison carries (%d a strength, times %d for this kind of lair).") % [
		GameData.faction_name(lair.faction()).to_lower(), Game.LAIR_HOARD * lair.tier * int(Lair.KINDS.get(lair.kind, {}).get("hoard", 1)),
		Game.LAIR_HOARD, int(Lair.KINDS.get(lair.kind, {}).get("hoard", 1))]
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(title)
	var out_text := ""
	if bands_out == 1:
		out_text = "\n" + tr("One of its warbands is out roaming: it is not here now.")
	elif bands_out > 1:
		out_text = "\n" + tr("%d of its warbands are out roaming: they are not here now.") % bands_out
	var body := UIStyle.wrapped_label(tr("The company stands before the %s.\n\nGarrison: %s — %s%s\nYour company: %d fighters (the wounded fight with the health they have).\n\nDestroying it wins its hoard, and it will send out no more warbands.") % [
		lair.kind_name().to_lower(), lair.strength_name(), lair.rough_garrison(), out_text, Game.company.size()], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(body)
	if NightWatch.SLEEPY_LAIRS.has(lair.faction()):  # step 36d
		var sees := Game.lair_sees(lair)
		var dark := UIStyle.wrapped_label(tr("It is night: %d%% to find the garrison asleep.") % (100 - sees) if sees < 100 else tr("The garrison is on its guard since the last attack.") if NightWatch.is_night(Game.hour()) \
			else tr("By day the garrison is awake. At night it may be asleep."), 15, UIStyle.GOLD if sees < 100 else UIStyle.MUTED)
		dark.name = "LairNight"
		dark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dark.tooltip_text = tr("Between 21:00 and 5:00 one in four of a garrison of people keeps watch: bandits see the company come %d times in 100, goblins %d, orcs %d. Asleep, they wake at the first blow and act from the second round, with half of their heavier body armor. After an attack they are on their guard for %d days. Beasts and the undead are always awake.") % [
			NightWatch.lair_sees("bandits", 23, false), NightWatch.lair_sees("goblins", 23, false), NightWatch.lair_sees("orcs", 23, false), int(NightWatch.ALERT_DAYS)]
		dark.mouse_filter = Control.MOUSE_FILTER_PASS
		_modal_box.add_child(dark)
	_add_militia_line()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var attack := UIStyle.button(tr("Attack!"), 200)
	attack.pressed.connect(map.confirm_lair_attack.bind(lair))
	row.add_child(attack)
	var leave := UIStyle.button(tr("Leave it  [Esc]"), 200)
	leave.pressed.connect(map.leave_lair)
	row.add_child(leave)
	_modal_box.add_child(row)


## An event's window (step 15b, see Events): its picture, title and text, and its choices (Game.event_now). The
## outcomes are hidden: a choice shows only what the company does.
const EVENT_SIZE := Vector2(660, 380)
## The picture's box: the same as the places' (PLACE_PICTURE), a strip a little wider than 3:1.
const EVENT_PICTURE := Vector2(620, 190)
## An event whose painted picture (15f, PlacePictures.EVENT_DIR) is not in yet shows this one, cropped.
const EVENT_PLACEHOLDER := "res://assets/illustrations/menu_background.png"
## True while the event window shows choices (the number keys pick them), false on a result page.
var _event_on_choices := false


func show_event() -> void:
	var ev: Dictionary = Game.event_now
	if ev.is_empty():
		return
	_open_modal(EVENT_SIZE, "event")
	_window_tip = "event"
	_event_on_choices = true
	_event_head(ev)
	var body := UIStyle.wrapped_label(Events.page_text(ev), 15, UIStyle.TEXT)
	var page := UIStyle.parchment()  # step 24a: the story on a page of parchment
	page.add_child(body)
	_modal_box.add_child(page)
	UIStyle.ink(page)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	var texts := Events.choice_texts(ev)
	for i in texts.size():
		var b := UIStyle.button("%d.  %s" % [i + 1, texts[i]], EVENT_PICTURE.x)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y = 36
		b.pressed.connect(_event_choose.bind(i))
		b.tooltip_text = Events.choice_tip(ev["choices"][i], ev)  # step 21e: who, the cost, the odds, what it risks
		b.name = "Choice_%d" % i
		list.add_child(b)
	_modal_box.add_child(list)
	if Game.borrowed:  # step 40f
		var ask := UIStyle.wrapped_label(tr("%s chooses. Click what you would do, and it shows on their screen. Esc closes this.") % Players.name_of(0), 14, UIStyle.TEXT)
		ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_modal_box.add_child(ask)
	show_wishes()


## Step 40f: beside each choice of the event, the players who would take it, in their colours.
func show_wishes() -> void:
	if modal_kind != "event":
		return
	for b in _modal_box.find_children("Choice_*", "Button", true, false):
		for old in b.find_children("Wish_*", "Label", false, false):
			old.free()
		for player in Game.net.campaign.wishes:
			if str(b.name) != "Choice_%d" % int(Game.net.campaign.wishes[player]):
				continue
			var l := UIStyle.label("● " + Players.name_of(player), 14, Players.color(player))
			l.name = "Wish_%d" % player
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(l)
			l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 12)


## Key 1, 2...: a choice of the page shown (on a result page, nothing).
func event_key(index: int) -> void:
	if _event_on_choices and not Game.event_now.is_empty() and index < Game.event_now["choices"].size():
		_event_choose(index)


func _event_choose(index: int) -> void:
	if Game.borrowed:
		Game.net.campaign.wish(index)  # step 40f: what they would do
		return
	_event_on_choices = false
	var result := Game.event_choose(index)
	if result.get("next", false) and result.get("lines", []).is_empty():
		show_event()  # a second page: its text is what just happened, then its choices
		return
	show_event_result(result)


## What happened, and a plain list of exactly what changed; then Continue (or the second page's choices).
func show_event_result(result: Dictionary) -> void:
	var ev: Dictionary = Game.event_now
	_open_modal(EVENT_SIZE, "event")
	if not ev.is_empty():
		_event_head(ev)
	# Step 24a: the story and what changed on a page of parchment.
	var page := UIStyle.parchment()
	var page_col := VBoxContainer.new()
	page.add_child(page_col)
	_modal_box.add_child(page)
	page_col.add_child(UIStyle.wrapped_label(str(result.get("text", "")), 15, UIStyle.TEXT))
	var lines: Array = result.get("lines", [])
	if not lines.is_empty():
		var changes := VBoxContainer.new()
		changes.add_theme_constant_override("separation", 2)
		for line in lines:
			changes.add_child(UIStyle.term_text("•  " + str(line), 14, UIStyle.GOLD))  # step 21a: its terms hoverable
		page_col.add_child(changes)
		page_col.add_theme_constant_override("separation", 8)
	UIStyle.ink(page)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var go := UIStyle.button(tr("To arms!") if not result.get("fight", {}).is_empty() else tr("Continue"), 220)
	go.pressed.connect(func():
		if result.get("next", false):
			show_event()
		else:
			map.event_finished(result))
	row.add_child(go)
	_modal_box.add_child(row)


func _event_head(ev: Dictionary) -> void:
	# The scene's own painted picture, else the event's (15f), else the stand-in.
	var painted := PlacePictures.strip(Events.picture(ev), EVENT_PICTURE, PlacePictures.EVENT_DIR)
	if painted != null:
		_modal_box.add_child(painted)
	else:
		_event_placeholder()
	var title := UIStyle.title(Events.title(ev), 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)


func _event_placeholder() -> void:
	var pic := TextureRect.new()
	pic.texture = load(EVENT_PLACEHOLDER) if ResourceLoader.exists(EVENT_PLACEHOLDER) else null
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # as before the interface's text was smoothed
	pic.custom_minimum_size = EVENT_PICTURE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.clip_contents = true
	_modal_box.add_child(pic)


func show_game_over() -> void:
	_open_modal(Vector2(PLACE_WIDTH, 330), "game_over")
	_add_picture("game_over", PLACE_PICTURE)
	var title := UIStyle.title(tr("The end of the company"), 32, UIStyle.BAD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var body := UIStyle.wrapped_label(tr("The company broke up on day %d, after %d victory(ies).\nOther mercenaries will tell this story in the taverns.") % [
		Game.day(), Game.battles_won], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var again := UIStyle.button(tr("New campaign"), 180)
	again.pressed.connect(map.start_new_campaign)
	row.add_child(again)
	var load_btn := UIStyle.button(tr("Load"), 160)
	load_btn.disabled = SaveSystem.latest_slot() == ""
	load_btn.pressed.connect(func(): show_save_slots("load", show_game_over))
	row.add_child(load_btn)
	var menu := UIStyle.button(tr("Main menu"), 180)
	menu.pressed.connect(map.go_to_main_menu)
	row.add_child(menu)
	_modal_box.add_child(row)
	if Game.auto_travel:
		get_tree().create_timer(1.0).timeout.connect(map.start_new_campaign)


## Esc menu: back, save, load, options, main menu and quit.
func show_pause_menu() -> void:
	_open_modal(Vector2(400, 470), "pause")
	var title := UIStyle.title(tr("Game paused"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(title)
	var sub := UIStyle.label(tr("Day %d, %02d:00  ·  %d gold") % [Game.day(), Game.hour(), Game.gold], 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.tooltip_text = Glossary.tip("gold") + "\n" + Glossary.tip("wages")  # (step 44b: it spoke of the people and the company, which are not on it)
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	_modal_box.add_child(sub)
	var entries := [
		[tr("Back to game  [Esc]"), map.close_pause_menu],
		[tr("Save game"), func(): show_save_slots("save", show_pause_menu)],
		[tr("Load game"), func(): show_save_slots("load", show_pause_menu)],
		[tr("Options"), show_options],
		[tr("Players"), show_players],  # step 40a
		[tr("Help  [F1]"), show_help.bind(show_pause_menu)],  # step 39c
		[tr("Main menu"), map.go_to_main_menu],
		[tr("Quit game"), map.quit_game],
	]
	if Game.borrowed:  # step 40e: the campaign is the captain's to save, load and share
		entries = entries.filter(func(e): return not [tr("Save game"), tr("Load game"), tr("Players"), tr("Main menu")].has(e[0]))
		entries.insert(3, [tr("Leave"), map.go_to_main_menu])
	for entry in entries:
		var b := UIStyle.button(entry[0], 300)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(entry[1])
		if entry[0] == tr("Players"):
			b.tooltip_text = tr("Share this company with somebody beside you, or play it alone again: how many play, their names, and whose fighter is whose.")
		_modal_box.add_child(b)
	var note := UIStyle.wrapped_label(tr("The game also saves by itself every new day, when entering a town, before and after battles and when quitting.") if not Game.borrowed \
		else tr("This campaign is the captain's: it is saved on their PC, and your own saves stay as they are."), 13)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_box.add_child(note)


## Options (the language and how the game fills the screen), from the pause menu.
func show_options() -> void:
	_open_modal(Vector2(OptionsView.WIDTH, 0), "options")
	_back = show_pause_menu
	var view := OptionsView.new()
	view.language_chosen.connect(_on_language_chosen)
	view.closed.connect(show_pause_menu)
	_modal_box.add_child(view)


## Step 40a: who plays this campaign (PlayersView), from the pause menu.
func show_players() -> void:
	_open_modal(PlayersView.PANEL_SIZE, "players")
	_back = show_pause_menu
	var view := PlayersView.new()
	view.closed.connect(show_pause_menu)
	_modal_box.add_child(view)


## Switches the language and rebuilds the map screen in it (the campaign itself lives in Game).
## Texts already written (the journal, the names) stay in the language they were written in.
func _on_language_chosen(code: String) -> void:
	Loc.set_language(code)
	get_tree().change_scene_to_file.call_deferred(Game.WORLD_SCENE)


## Step 40e: shows the window that is open again, as the captain's campaign is now, where it was scrolled to.
func look_again() -> void:
	var at := _modal_scroll.scroll_vertical
	match modal_kind:
		"town":
			show_town(tip_town)
		"market":
			show_market(tip_town)
		"company":
			(_modal_box.get_child(0) as CompanyScreen).look_again()
		"quest":
			show_quest(_back)
		"relations":
			show_relations(_back)
		"watch":
			show_watch(_back)
	_modal_scroll.set_deferred("scroll_vertical", at)


## Step 40e: what the captain is doing, for the friend who looks on.
func _captain_does() -> String:
	var who := Players.name_of(0)
	var town := map.town_here()
	var where := town.display_name if town != null else ""
	match Game.net.campaign.doing:
		"town":
			return tr("%s is in %s: click it to look around.") % [who, where]
		"market":
			return tr("%s is in the market of %s: click it to look around.") % [who, where]
		"contract":
			return tr("%s is talking about a contract in %s.") % [who, where]
		"event":
			return tr("Something has happened: %s is deciding what to do.") % who
		"encounter", "laid":
			return tr("%s has come upon a warband, and is deciding what to do.") % who
		"lair":
			return tr("%s stands before a lair, and is deciding what to do.") % who
		"company":
			return tr("%s is looking after the company.") % who
		"menu":
			return tr("%s is in a menu.") % who
		"over":
			return tr("The company is no more. The captain may begin another.")
	return tr("%s leads the way. Space stops the company, or lets it go on.") % who


func _default_hint() -> String:
	if Game.borrowed:
		return _captain_does() + "\n" + tr("I: company · J: contracts · H: relations · T: watch · B: house lands · M: point at a place · wheel: zoom · C: center · Esc: menu")
	var friends: Array = Game.net.inside() if Game.net.is_host() else []
	return (tr("M: point at a place for your friend") + " · " if not friends.is_empty() else "") + tr("Click the map to travel, a warband to attack or a settlement to enter.\nCamera: WASD or right mouse · wheel: zoom · C: center · B: house lands · J: contracts · H: relations · F1: help · Esc: menu")


## Save list inside the window. "back" is called by the Back button (or Esc).
func show_save_slots(mode: String, back: Callable, status := "") -> void:
	_open_modal(SaveSlotsList.panel_size(mode), "slots")
	_slots_mode = mode
	_back = back
	var list := SaveSlotsList.new(mode, status)
	list.slot_chosen.connect(map.save_to_slot if mode == "save" else map.load_from_slot)
	list.closed.connect(back)
	_modal_box.add_child(list)


## Redraws the save list (after saving, or with an error message).
func refresh_save_slots(status: String) -> void:
	show_save_slots(_slots_mode, _back, status)


## Goes back from the current window to the previous one (Back button or Esc).
func modal_back() -> void:
	if _back.is_valid():
		_back.call()


## Company screen. "back" closes the screen (back to the map or the town); "open_tree" starts on the
## skill tree.
func show_company(back: Callable, start_index := 0, open_tree := false) -> void:
	_open_modal(CompanyScreen.PANEL_SIZE, "company")
	_back = back
	var screen := CompanyScreen.new(start_index, open_tree)
	screen.closed.connect(back)
	_modal_box.add_child(screen)


## The contract window (the top bar's contract button, or J). "back" closes it.
func show_quest(back: Callable) -> void:
	_open_modal(QuestView.panel_size(), "quest")
	_back = back
	var view := QuestView.new()
	view.closed.connect(back)
	view.show_on_map.connect(map.show_on_map)
	_modal_box.add_child(view)


## The night watch's window (step 36d; the button beside Camp, or T). "back" closes it.
func show_watch(back: Callable) -> void:
	_open_modal(WatchView.PANEL_SIZE, "watch")
	_back = back
	var view := WatchView.new()
	view.closed.connect(back)
	_modal_box.add_child(view)


## The Relations window (the top bar's button, or H). "back" closes it.
func show_relations(back: Callable) -> void:
	_open_modal(RelationsView.PANEL_SIZE, "relations")
	_back = back
	var view := RelationsView.new()
	view.closed.connect(back)
	_modal_box.add_child(view)


## Step 39c: the Help window (F1, or the pause menu): every tip to read again. "back" closes it.
func show_help(back: Callable) -> void:
	_open_modal(HelpView.PANEL_SIZE, "help")
	_back = back
	var view := HelpView.new()
	view.closed.connect(back)
	_modal_box.add_child(view)


func show_market(town: Town) -> void:
	if Game.borrowed:
		town = Game.world.towns[town.id]
	_open_modal(MarketView.PANEL_SIZE, "market")
	_back = show_town.bind(town)
	_add_picture(PlacePictures.market(town), MARKET_PICTURE)
	var view := MarketView.new(town)
	view.closed.connect(show_town.bind(town))
	view.company_requested.connect(func(): show_company(show_market.bind(town)))
	_modal_box.add_child(view)


# ------------------------------------------------------------------ building

func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	_root.add_child(bar)
	# Across the top, as wide as the screen.
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 56
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	row.add_child(UIStyle.display(UIStyle.label("Lâminas de Aluguel", 22, UIStyle.GOLD)))
	row.add_child(VSeparator.new())
	_gold_label = UIStyle.label("", 16, Color(0.95, 0.8, 0.4))
	row.add_child(_gold_label)
	row.add_child(VSeparator.new())
	var supplies := HBoxContainer.new()
	supplies.name = "SuppliesBar"
	supplies.add_theme_constant_override("separation", 4)
	supplies.mouse_filter = Control.MOUSE_FILTER_PASS
	for type in Supplies.TYPES:
		var icon := Supplies.icon(type, 22)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		supplies.add_child(icon)
		var l := UIStyle.label("", 15)
		l.name = "Supply_" + type
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		supplies.add_child(l)
		_supply_labels[type] = l
		var gap := Control.new()
		gap.custom_minimum_size.x = 6
		supplies.add_child(gap)
	# Step 30e: the load, red over the limit.
	var load_icon := Supplies.icon("load", 22)
	load_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	supplies.add_child(load_icon)
	var load := UIStyle.label("", 15)
	load.name = "Supply_load"
	load.mouse_filter = Control.MOUSE_FILTER_PASS
	supplies.add_child(load)
	_supply_labels["load"] = load
	row.add_child(supplies)
	row.add_child(VSeparator.new())
	_time_label = UIStyle.label("", 16)
	_time_label.name = "DayLabel"  # step 23a: --show-tip
	row.add_child(_time_label)
	row.add_child(VSeparator.new())
	_state_label = UIStyle.label("", 15, UIStyle.MUTED)
	_state_label.custom_minimum_size = Vector2(150, 0)
	row.add_child(_state_label)
	row.add_child(VSeparator.new())
	# The contract's state, as a button that opens the contract window (also J).
	_contract_button = UIStyle.small_button("", 10, 14)
	_contract_button.custom_minimum_size.y = 34
	_contract_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contract_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_contract_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_contract_button.pressed.connect(func(): map.toggle_quest())
	row.add_child(_contract_button)
	# The company's standing with the houses and settlements (also H).
	_relations_button = UIStyle.small_button("", 10, 14)
	_relations_button.custom_minimum_size.y = 34
	_relations_button.pressed.connect(func(): map.toggle_relations())
	row.add_child(_relations_button)


## Step 30a: a counter of the top bar, beside its icon: the food in days ("10 d"), the tools and the medicine in units.
static func supply_count_text(type: String) -> String:
	if type == "load":
		return "%s/%d" % [Supplies.weight_text(Game.carried_weight()), Game.carry_limit()]
	return Loc.t("%d d") % Game.food_days() if type == "food" else str(Game.supply_total(type))


## Step 30f-1: what a night in camp here brings from the land, and why (the camp's tooltips).
static func land_tip() -> String:
	var y := Game.land_yield()
	var lines: Array = []
	var winter := Seasons.season(Game.day()) == Seasons.Season.WINTER
	var snow := Game.world != null and Game.world.snowed(Game.world.world_to_cell(Game.world.player_pos))
	if winter or snow:  # step 31b
		lines.append(Loc.t("Nothing from the land here: no foraging or hunting in winter, nor where the snow lies."))
		return "\n".join(lines)
	if int(y["game"]) > 0:
		lines.append(Loc.t("Here a night in camp brings %d fresh meat: %s hunt.") % [int(y["game"]), ", ".join(Game.hunters().map(func(m): return m.display_name))])
	else:
		lines.append(Loc.t("No hunting here: it needs a Hunter or a Trapper in the company, and a forest or the hills out of the desert."))
	if int(y["forage"]) > 0:
		lines.append(Loc.t("The company forages %d to %d roots and berries a night here.") % [int(y["forage_least"]), int(y["forage"])])
	else:
		lines.append(Loc.t("Nothing to forage here: only grass and forest of a temperate land give it."))
	lines.append(Seasons.land_line(Game.day()))
	return "\n".join(lines)


## Step 30e: the load's tooltip: what is carried against the limit, where the limit comes from, and the pace.
static func load_tip() -> String:
	var lines: Array = [Loc.t("Load: supplies and goods weigh %s; the company can carry %d.") % [Supplies.weight_text(Game.carried_weight()), Game.carry_limit()]]
	lines.append(Loc.t("%d for each of the %d members (gear does not count: everyone carries their own).") % [Supplies.CARRY_PER_MEMBER, Game.company.size()])
	for id in Game.beasts:
		lines.append(Loc.t("%s: +%d, eats %d food a night.") % [Supplies.beast_name(id), int(Supplies.BEASTS[id]["carry"]), int(Supplies.BEASTS[id]["eats"])])
	if Game.beasts.is_empty():
		lines.append(Loc.t("A pack mule (villages and towns) carries %d more, a cart (towns and cities) %d.") % [
			int(Supplies.BEASTS["mule"]["carry"]), int(Supplies.BEASTS["cart"]["carry"])])
	if Game.overloaded():
		lines.append(Loc.t("Overloaded: the march is %d%% slower (as much slower as the load is over, at most half pace). Sell or use up supplies, or buy a beast.") % roundi((1.0 - Game.load_pace()) * 100.0))
	else:
		lines.append(Loc.t("Over the limit the march slows: 10% over, 10% slower, at most to half pace."))
	return "\n".join(lines)


## What the counters are: each supply's units and what it means, and where they come from (step 21's rule).
static func supplies_tip() -> String:
	var lines: Array = [Loc.t("Food: %d units, %d days for %d people (a unit feeds one for a day).") % [Game.supply_total("food"),
		Game.food_days(), Game.mouths()]]
	lines.append(Loc.t("Tools: %d units. Worn gear mends each day on the road and in camp, a unit for every %d points (twice as many with a Blacksmith); without tools only a smith mends it.") % [Game.supply_total("tools"), Game.tool_points()])
	lines.append(Loc.t("Medicine: %d units. Healing on the road and in camp spends a unit for every %d Health and for every %d days of an injury (twice as far with a Herbalist); without medicine wounds heal at half speed and injuries heal only at an inn or with a surgeon.") % [
		Game.supply_total("medicine"), Game.medicine_health(), Game.medicine_injury_days()])
	lines.append(Loc.t("Markets sell them; what the company carries is listed with the stash on the Company screen."))
	# Step 30b: the meals.
	lines.append(Loc.t("Each midnight everyone eats a unit, the food that spoils soonest first, a different kind each where it can."))
	if Game.beast_mouths() > 0:
		lines.append(Loc.t("The beasts eat %d units a night after them, counted in the days (they graze when there is none).") % Game.beast_mouths())
	var kinds := Game.food_kinds_lately()
	if kinds > 0:
		lines.append(Loc.t("Kinds of food in the last %d nights: %d, mood %+d each night (one kind lowers it, three or more raise it).") % [
			Supplies.VARIETY_DAYS, kinds, Supplies.variety_mood(kinds)])
	var hungry := Game.company.filter(func(m): return m.hungry_days > 0)
	if not hungry.is_empty():
		lines.append(Loc.t("Hungry: %s. Without food the mood falls, wounds do not heal, and after days they tire, waste away, desert or die.") % UIStyle.some_names(
			hungry.map(func(m): return "%s (%d)" % [m.display_name, m.hungry_days])))
	if Game.food_days() < Supplies.LOW_DAYS:
		lines.append(Loc.t("The food is running out."))
	return "\n".join(lines)


func _build_side_panel() -> void:
	var panel := PanelContainer.new()
	_root.add_child(panel)
	# Down the right edge, from under the top bar to the bottom.
	panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -WorldMap.SIDE_PANEL_WIDTH
	panel.offset_right = -4
	panel.offset_top = WorldMap.UI_TOP
	panel.offset_bottom = -4
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	_roster_title = UIStyle.header(tr("Company"), 16)
	col.add_child(_roster_title)
	# Step 44b: a company of any size: the list scrolls past ROSTER_MOST high, and the journal keeps its place.
	_roster_scroll = ScrollContainer.new()
	_roster_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_roster_scroll)
	_roster_box = VBoxContainer.new()
	_roster_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_roster_box.add_theme_constant_override("separation", 4)
	_roster_box.minimum_size_changed.connect(_fit_roster)
	_roster_scroll.add_child(_roster_box)
	_wages_label = UIStyle.label("", 13, UIStyle.MUTED)
	_wages_label.tooltip_text = Glossary.tip("wages")  # step 21a
	_wages_label.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(_wages_label)
	_btn_company = UIStyle.button(tr("View company  [I]"), 0)
	_btn_company.custom_minimum_size.y = 34
	_btn_company.tooltip_text = tr("Gear, stash and leveling up.")
	_btn_company.pressed.connect(func(): map.open_company())
	col.add_child(_btn_company)
	col.add_child(HSeparator.new())
	col.add_child(UIStyle.header(tr("Journal"), 15))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 13)
	# Step 24a: the journal on a page of parchment, its lines in ink (UIStyle.ink_bbcode).
	var page := UIStyle.parchment()
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_log)
	col.add_child(page)
	UIStyle.ink(page)


func _build_bottom_bar() -> void:
	var bar := PanelContainer.new()
	# Step 24c: the oak frame, half as thick (a strip): the bar is too low for the windows' border.
	bar.add_theme_stylebox_override("panel", UIFrame.make(UIFrame.Kind.STRIP))
	_root.add_child(bar)
	# Along the bottom edge, from the left edge to the right panel.
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 4
	bar.offset_right = -WorldMap.SIDE_PANEL_WIDTH - 4
	bar.offset_top = -WorldMap.BOTTOM_BAR_HEIGHT + 2
	bar.offset_bottom = -4
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	bar.add_child(row)
	# Wraps (the controls line runs long in some languages); the bar has room for three lines.
	_hint = UIStyle.wrapped_label(_default_hint(), 12, UIStyle.MUTED)
	row.add_child(_hint)
	_btn_pause = UIStyle.button(tr("Pause  [Space]"), 150)
	_btn_pause.custom_minimum_size.y = 36
	_btn_pause.pressed.connect(func(): map.toggle_pause())
	row.add_child(_btn_pause)
	_btn_ambush = UIStyle.button(tr("Ambush  [L]"), 150)  # step 36e: in Pause's place while the company stands still
	_btn_ambush.custom_minimum_size.y = 36
	_btn_ambush.visible = false
	_btn_ambush.pressed.connect(func(): map.toggle_ambush())
	row.add_child(_btn_ambush)
	_btn_watch = UIStyle.button(tr("Watch  [T]"), 100)  # step 36d
	_btn_watch.custom_minimum_size.y = 36
	_btn_watch.pressed.connect(func(): map.toggle_watch())
	row.add_child(_btn_watch)
	_btn_camp = UIStyle.button(tr("Camp  [R]"), 140)
	_btn_camp.custom_minimum_size.y = 36
	_btn_camp.tooltip_text = tr("Time passes without traveling and the wounded heal faster.")
	_btn_camp.pressed.connect(func(): map.toggle_camp())
	row.add_child(_btn_camp)


func _build_modal() -> void:
	_modal = ColorRect.new()
	_modal.color = Color(0, 0, 0, 0.6)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.visible = false
	_root.add_child(_modal)
	_modal_panel = PanelContainer.new()
	_modal.add_child(_modal_panel)
	# Content taller than the screen scrolls inside the window instead of running off it.
	_modal_scroll = ScrollContainer.new()
	_modal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_modal_panel.add_child(_modal_scroll)
	_modal_box = VBoxContainer.new()
	_modal_box.add_theme_constant_override("separation", 10)
	_modal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_box.minimum_size_changed.connect(_queue_place_modal)
	_modal_scroll.add_child(_modal_box)


## Opens the window at this size; it grows to fit its content (up to the screen) and stays
## centered (see _place_modal).
func _open_modal(panel_size: Vector2, kind: String) -> void:
	modal_kind = kind
	_window_tip = ""  # the window says so after this, if it has one
	UIStyle.clear_children(_modal_box)
	_modal_size = panel_size
	_modal_scroll.scroll_vertical = 0
	_modal.visible = true
	set_tooltip("")
	_place_modal()
	_queue_place_modal()  # again once the content is in


func _on_root_resized() -> void:
	if _modal.visible:
		_queue_place_modal()


func _queue_place_modal() -> void:
	if not _modal_place_queued:
		_modal_place_queued = true
		_place_modal.call_deferred()


## Sizes the window: at least its asked-for size, as big as its content needs, never bigger
## than the screen (then its content scrolls); centered.
func _place_modal() -> void:
	_modal_place_queued = false
	var margin := Vector2(UIStyle.MODAL_MARGIN, UIStyle.MODAL_MARGIN)
	var screen := UIStyle.screen_size()
	var most := screen - margin * 2.0
	var frame := _modal_panel.get_theme_stylebox("panel").get_minimum_size()
	var content := _modal_box.get_combined_minimum_size() + frame
	# Too tall: the content scrolls, and the window is widened by the bar and its gap, so the bar never lies over
	# the content (the settlement's Accept buttons sat under it).
	if content.y > most.y:
		content.x += _modal_scroll.get_v_scroll_bar().get_combined_minimum_size().x + UIStyle.SCROLL_BAR_GAP
	var want := _modal_size.max(content).min(most)
	_modal_panel.size = want
	# A content too wide to shrink keeps the panel wider than asked: keep its left edge on screen.
	_modal_panel.position = ((screen - _modal_panel.size) / 2.0).max(margin)


func _place_tooltip() -> void:
	var pos := mouse_screen_position() + Vector2(22, 18)
	var sz := _tooltip.size
	var screen := UIStyle.screen_size()
	pos.x = minf(pos.x, screen.x - sz.x - 6.0)
	pos.y = minf(pos.y, screen.y - sz.y - 6.0)
	_tooltip.position = pos
