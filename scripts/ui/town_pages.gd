class_name TownPages
extends RefCounted
## Step 42a (docs/facilities.md, *The window*): a settlement's window. Its front page (front): the picture, the standing, what stands around it, a tile
## for each place one can go to, the news and the contract board; and the page of each place (page): the tavern, the inn, the smith, the surgeon...
## The market has its own (MarketView). Built into the world map's window by WorldHUD.show_town and show_place.

## The tiles: how many in a row, and their size.
const COLUMNS := 3
const TILE := Vector2(234, 62)
const ICON := 40
## Painted icons, one a place; until one is painted, a supply's stands in (STAND_INS), or none.
const ICON_DIR := "res://assets/ui/facility_icons/"
const STAND_INS := {"tavern": "food", "smith": "tools", "surgeon": "medicine", "market": "load"}

var hud: WorldHUD
var town: Town
var box: VBoxContainer


func _init(for_hud: WorldHUD, for_town: Town) -> void:
	hud = for_hud
	town = for_town
	box = for_hud._modal_box


# ------------------------------------------------------------------ the front page

func front() -> void:
	hud._add_picture(PlacePictures.settlement(town), WorldHUD.TOWN_PICTURE)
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
	box.add_child(title_row)
	var where := "%s %s" % [town.kind_name(), WorldState.region_of(town.region)]
	if house != null:
		where += "   ·   %s" % house.display_name
		if Game.world.towns[house.seat] == town:
			where += " " + tr("(seat)")
	else:
		where += "   ·   " + tr("free settlement")
	var where_label := UIStyle.wrapped_label(where, 15, UIStyle.TEXT)
	where_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where_label.tooltip_text = WorldHUD.kind_tip(town)  # step 21c
	where_label.mouse_filter = Control.MOUSE_FILTER_PASS
	# Step 42a: where it is, and its wealth.
	var where_row := HFlowContainer.new()
	where_row.alignment = FlowContainer.ALIGNMENT_CENTER
	where_row.add_theme_constant_override("h_separation", 10)
	where_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	where_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	where_row.add_child(where_label)
	var wealth := UIStyle.label("·   " + Fortunes.wealth_text(town), 15, UIStyle.GOLD if town.wealth >= Facilities.Wealth.WELL_OFF else UIStyle.TEXT)
	wealth.name = "Wealth"
	wealth.tooltip_text = Fortunes.wealth_tip(town, Game.day())  # step 42e
	wealth.mouse_filter = Control.MOUSE_FILTER_PASS
	where_row.add_child(wealth)
	box.add_child(where_row)
	var sub := UIStyle.wrapped_label(tr("People: %s   ·   Gold: %d   ·   Company: %d   ·   Wages: %d/day   ·   Food: %d days") % [
		town.people_text().to_lower(), Game.gold, Game.company.size(), Game.total_wages(), Game.food_days()], 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.tooltip_text = tr("People: who live here; the recruits in the tavern are mostly of them.") + "\n" + tr("Company: as many as you can pay and feed. Warbands grow with it.") \
		+ "\n" + CompanyScreen.wages_tip()  # step 21c
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(sub)
	box.add_child(hud._standing_row(town))
	if not town.attachments.is_empty():
		box.add_child(hud.attachments_row(town))  # step 32a
	for a in town.attachments:  # step 32c
		var trouble := Trade.place_state_text(Game.world, a, Game.day())
		if trouble != "":
			var line := UIStyle.wrapped_label("%s. %s" % [Attachments.place_name(str(a["id"])), trouble], 14, UIStyle.BAD)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(line)
	if Taming.gate_text(town) != "":  # step 43e
		var gate := UIStyle.wrapped_label(Taming.gate_text(town), 14, UIStyle.MUTED)
		gate.name = "GateLine"
		gate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gate.tooltip_text = Taming.gate_tip()
		gate.mouse_filter = Control.MOUSE_FILTER_PASS
		box.add_child(gate)
	if town.is_sacked(Game.day()):
		var sacked := UIStyle.wrapped_label(tr("Raiders sacked %s: nobody to hire and nothing to buy until day %d.") % [town.display_name, town.sacked_until], 14, UIStyle.BAD)
		sacked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(sacked)
	var raid := Game.defense_of(town)
	if not raid.is_empty():
		var coming := UIStyle.wrapped_label(tr("A raid is coming: %s will fall on %s on day %d.") % [str(raid.get("party_name", "")), town.display_name, int(raid.get("due_day", Game.day()))], 14, ContractTypes.color("defense"))
		coming.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(coming)

	box.add_child(HSeparator.new())
	if not town.has_tavern():
		box.add_child(UIStyle.label(tr("Barracks — the garrison serves the house, not the highest bidder."), 15, UIStyle.MUTED))
	var tiles := GridContainer.new()
	tiles.name = "Places"
	tiles.columns = COLUMNS
	tiles.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tiles.add_theme_constant_override("h_separation", 8)
	tiles.add_theme_constant_override("v_separation", 8)
	for id in places():
		tiles.add_child(_tile(id))
	for x in town.works:  # step 42e: what is being built, and what has shut
		tiles.add_child(_shut_tile(str(x["id"])))
	for id in town.shut:
		if Facilities.is_open(id):
			tiles.add_child(_shut_tile(id))
	box.add_child(tiles)
	for said in Game.road_talk(town):  # step 32c: the news of the road
		var talk := UIStyle.wrapped_label("“%s”" % said, 14, UIStyle.MUTED)
		talk.name = "RoadTalk"
		talk.tooltip_text = tr("News of the road: what is said here about other settlements. It travels about a day for every %d tiles.") % int(Trade.NEWS_SPEED)
		talk.mouse_filter = Control.MOUSE_FILTER_PASS
		box.add_child(talk)

	# Contracts: the pay waiting here, then every offer on the board, each with its own Accept.
	box.add_child(HSeparator.new())
	var board_title := HBoxContainer.new()
	board_title.add_child(UIStyle.header(tr("Contract board"), 17))
	var held := UIStyle.label(tr("Your contracts: %d of %d") % [Game.contracts.size(), Game.MAX_CONTRACTS], 13, UIStyle.MUTED)
	held.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	held.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	held.tooltip_text = tr("The company can hold at most %d contracts at once; the journal (J) lists them.") % Game.MAX_CONTRACTS  # step 21c
	held.mouse_filter = Control.MOUSE_FILTER_PASS
	board_title.add_child(held)
	box.add_child(board_title)
	var to_claim := Game.contracts_to_claim(town)
	if not to_claim.is_empty():
		var claim_row := HBoxContainer.new()
		claim_row.add_theme_constant_override("separation", 10)
		var deeds := ", ".join(to_claim.map(func(c): return Game.contract_deed(c)))
		var pay: int = to_claim.reduce(func(total, c): return total + Game.pay_due(c), 0)  # step 28c: less any advance
		claim_row.add_child(UIStyle.wrapped_label(tr("%s thanks you for this: %s.") % [town.giver_title(), deeds]))
		var claim := UIStyle.button(tr("Collect %d gold") % pay, 220)
		claim.tooltip_text = tr("Meet %s, who pays for each contract done.") % town.giver_title()
		claim.pressed.connect(hud.show_contract_paid.bind(town))  # step 28a: the closing talk
		UIStyle.deed(claim)
		claim_row.add_child(claim)
		box.add_child(claim_row)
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
			hud.show_town(town))
		UIStyle.deed(give)
		bring_row.add_child(give)
		box.add_child(bring_row)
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
		sell.pressed.connect(hud.map.sell_treasure.bind(town, int(c.get("id", -1))))
		UIStyle.deed(sell)
		sell_row.add_child(sell)
		box.add_child(sell_row)
	if not Reputation.offers_work(Game.town_reputation(town)):
		box.add_child(UIStyle.wrapped_label(tr("%s will not deal with the company: its standing here is too low.") % town.giver_title(), 14, UIStyle.BAD))
	elif Glory.max_target_tier(Game.glory, town.kind) < 0:
		box.add_child(UIStyle.wrapped_label(tr("%s deals only with companies of renown: the company needs more Glory (%s).") % [town.giver_title(), Loc.t(Glory.TIERS[Glory.IN_THE_HALLS][1])], 14, UIStyle.MUTED))
	elif town.contract_offers.is_empty():
		box.add_child(UIStyle.wrapped_label(tr("No contracts right now."), 14, UIStyle.MUTED))
	for i in town.contract_offers.size():
		box.add_child(hud._offer_row(town, i))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	var company := UIStyle.button(tr("Company"), 160)
	company.pressed.connect(func(): hud.show_company(hud.show_town.bind(town)))
	buttons.add_child(company)
	var leave := UIStyle.button(tr("Leave  [Esc]"), 180)
	leave.pressed.connect(hud.map.leave_town)
	buttons.add_child(leave)
	box.add_child(buttons)


## Every place one can go to here, in the tiles' order: the basics of its kind, then what was drawn for it.
func places() -> Array:
	return ((["tavern", "inn"] if town.has_tavern() else ["inn"]) + ["market"] + Facilities.here(town))


static func place_name(id: String, of: Town) -> String:
	match id:
		"tavern":
			return Loc.t("Tavern")
		"inn":
			return Loc.t("Inn")
		"market":
			return Loc.t("Quartermaster") if of.kind == "castle" else Loc.t("Market")
	return Facilities.name_of(id, of)


## What is worth knowing before going in, in a few words.
func status(id: String) -> String:
	var shut := town.is_sacked(Game.day())
	match id:
		"tavern":
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Nobody looking for work") if town.recruits.is_empty() else tr("%d looking for work") % town.recruits.size()
		"inn":
			return tr("Nobody is wounded") if Game.wounded_count() == 0 else tr("%d wounded: %d gold") % [Game.wounded_count(), Game.rest_cost()]
		"market":
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("%d items") % town.market.size()
		"weaponsmith", "armourer", "leatherworker", "bowyer", "alchemist", "goldsmith":  # steps 42b, 42c, 42d
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("%d items") % town.wares_of(id).size()
		"smith":
			return tr("Nothing to mend") if Game.smith_cost(town) <= 0 else tr("Gear to mend: %d gold") % Game.smith_cost(town)
		"kennel":  # step 43a
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("No animal for sale") if town.kennel.is_empty() else tr("%d for sale") % town.kennel.size()
		"church":  # step 42c
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Names to read: %d") % Game.unmourned.size() if not Game.unmourned.is_empty() \
				else tr("Blessed until day %d") % Comforts.blessed_until() if Comforts.all_blessed() else tr("Blessings and alms")
		"trophy_house":  # step 42d
			var ready := Trophies.open(town, Game.day()).filter(func(o): return Trophies.can_fill(o)).size()
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Orders you can fill: %d") % ready if ready > 0 else tr("Orders: %d") % Trophies.open(town, Game.day()).size()
		"merchants_hall":
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("%d kinds of goods") % town.hall.size()
		"stables":
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("%d for sale") % Supplies.BEASTS.keys().filter(func(b): return not Game.beasts.has(b)).size()
		"training_ground":
			var lag := Game.company.filter(func(m): return Training.block_reason(m) == "").size()
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Could train here: %d") % lag if lag > 0 else tr("Nobody lags behind")
		"fighting_pit":  # step 42f
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Bouts to fight: %d") % Pit.bouts_open(town).size() if not Pit.bouts_open(town).is_empty() \
				else tr("New bouts on day %d") % (town.pit_day + Pit.DAYS)
		"bathhouse":
			return tr("Sacked: until day %d") % town.sacked_until if shut else tr("Everybody is clean") if Comforts.bath_wait() > 0 else tr("An evening: %d gold") % Comforts.bath_price(town)
		"surgeon":
			var hurt: int = Game.company.reduce(func(sum, m): return sum + m.injuries.size(), 0)
			return tr("Nobody is injured") if hurt == 0 else tr("Not for hire") if Game.surgeon_refusal(town) != "" else tr("Injuries: %d") % hurt
	return ""


## What a place is for, for its tile's tooltip.
func place_tip(id: String) -> String:
	match id:
		"tavern":
			return tr("Tavern: people to hire, and the way to what other settlements have.")
		"inn":
			return tr("Inn: a night's rest makes the wounded whole and lifts the mood.")
		"market":
			return tr("Quartermaster: the castle's gear and supplies, bought and sold.") if town.kind == "castle" else tr("Market: supplies, goods and gear, bought and sold.")
	return Facilities.tip(id)


## Step 42e: the grey tile of a place that is not open now: being built, or shuttered.
func _shut_tile(id: String) -> Button:
	var b := _tile(id)
	b.name = "Shut_" + id
	b.disabled = true
	b.tooltip_text = Fortunes.door_tip(town, id)
	(b.find_child("Status", true, false) as Label).text = Fortunes.status(town, id)
	for c in b.get_children():
		if c is Control:
			c.modulate = Color(1, 1, 1, 0.45)
	return b


## A place's tile: its icon, its name and its few words; a click goes in.
func _tile(id: String) -> Button:
	var b := Button.new()
	b.name = "Place_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = TILE
	b.tooltip_text = place_tip(id)
	b.pressed.connect(func(): hud.show_place(town, id))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_right = -8
	row.add_theme_constant_override("separation", 10)
	b.add_child(row)
	var pic := icon("quartermaster" if id == "market" and town.kind == "castle" else id)
	if pic != null:
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pic)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 0)
	var name_line := UIStyle.trimmed_label(place_name(id, town), 16, UIStyle.TEXT)
	var status_line := UIStyle.trimmed_label(status(id), 13, UIStyle.MUTED)
	status_line.name = "Status"
	for l in [name_line, status_line]:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE  # the click and the tooltip are the button's
		lines.add_child(l)
	row.add_child(lines)
	return b


static func icon(id: String) -> Control:
	var path := ICON_DIR + id + ".png"
	if ResourceLoader.exists(path):
		var rect := TextureRect.new()
		rect.texture = load(path)
		rect.custom_minimum_size = Vector2(ICON, ICON)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # the click is the tile's
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return rect
	return Supplies.icon(STAND_INS[id], ICON) if STAND_INS.has(id) else null


# ------------------------------------------------------------------ the places

func page(id: String) -> void:
	# Its own picture, once painted ("place_smith"); the tavern's; or the settlement's.
	var picture: String = PlacePictures.regional("tavern", town) if id == "tavern" else "place_" + id if id != "church" else "place_church_" + PlacePictures.REGIONS[clampi(town.region, 0, PlacePictures.REGIONS.size() - 1)]
	hud._add_picture(picture if PlacePictures.path(picture) != "" else PlacePictures.settlement(town), WorldHUD.TOWN_PICTURE)
	var title := UIStyle.title(place_name(id, town), 28)
	title.name = "PlaceTitle"
	title.tooltip_text = place_tip(id)
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(title)
	var where := UIStyle.label("%s   ·   %s" % [town.display_name, tr("Gold: %d") % Game.gold], 14, UIStyle.MUTED)
	where.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where.tooltip_text = Glossary.tip("gold")
	where.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(where)
	match id:
		"tavern":
			_tavern()
		"inn":
			_inn()
		"smith":
			_smith()
		"surgeon":
			_surgeon()
		"kennel":
			_kennel()
		"church":  # step 42c
			_church()
		"bathhouse":
			_bathhouse()
		"trophy_house":  # step 42d
			_trophy_house()
		"merchants_hall":
			_merchants_hall()
		"stables":
			_stables()
		"training_ground":
			_training_ground()
		"fighting_pit":  # step 42f
			_fighting_pit()
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var back := UIStyle.button(tr("Back  [Esc]"), 200)
	back.name = "BackToTown"
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): hud.show_town(town))
	box.add_child(back)


func _tavern() -> void:
	box.add_child(UIStyle.header(tr("Mercenaries looking for work"), 17))
	if town.is_sacked(Game.day()):
		box.add_child(UIStyle.wrapped_label(tr("Raiders sacked %s: nobody to hire and nothing to buy until day %d.") % [town.display_name, town.sacked_until], 14, UIStyle.BAD))
	if town.recruits.is_empty() and town.has_tavern():
		box.add_child(UIStyle.label(tr("Nobody is looking for work. Come back in a few days."), 14, UIStyle.MUTED))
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
		for p in r.animals():  # step 43d: a houndsman's dog comes with them
			var dog := UIStyle.wrapped_label(tr("With %s, a %s") % [p.display_name, Pets.kind_name(p.kit_id).to_lower()], 13, UIStyle.GOLD)
			dog.tooltip_text = Pets.tip(p)
			dog.mouse_filter = Control.MOUSE_FILTER_PASS
			info.add_child(dog)
		if not r.scars.is_empty():  # step 20d: a scarred veteran, for less
			info.add_child(BattleHUD.scars_label(r))
		row.add_child(info)
		var price := UIStyle.label(tr("%d gold\n%d/day") % [Game.hire_cost(town, r), r.wage], 13, UIStyle.GOLD)
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.tooltip_text = tr("To hire: %d gold, their asking price of %d divided by your standing here (×%.2f). Then %d gold a day in wages.") % [
			Game.hire_cost(town, r), r.hire_price, Game.price_factor(town), r.wage] + "\n" + CompanyScreen.wage_tip(r) + _followers_line(r)  # step 21c
		price.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(price)
		var b := UIStyle.button(tr("Hire"), 120)
		b.disabled = Game.gold < Game.hire_cost(town, r)
		b.pressed.connect(hud.map.hire.bind(town, i))
		UIStyle.deed(b)
		row.add_child(b)
		box.add_child(row)
	_ask_the_way()


## In the tavern: a button for each kind of place one can ask the way to, and what is answered. The company remembers it, on the map too.
func _ask_the_way() -> void:
	box.add_child(HSeparator.new())
	var head := UIStyle.header(tr("Ask the way"), 17)
	head.tooltip_text = tr("Where the nearest one is, of those this settlement does not have. It costs nothing, and the map's tooltip of that settlement will say it from then on.")
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	var row := HFlowContainer.new()
	row.name = "AskTheWay"
	row.add_theme_constant_override("h_separation", 8)
	box.add_child(row)
	var answer := UIStyle.wrapped_label(tr("“Looking for something we haven't got?”"), 14, UIStyle.MUTED)
	answer.name = "TheWay"
	for id in Facilities.kinds_open():
		if Facilities.has(town, id):
			continue
		var b := UIStyle.small_button(Facilities.name_of(id), 0)
		b.name = "Ask_" + id
		b.tooltip_text = Facilities.tip(id)
		b.pressed.connect(func():
			answer.text = "%s: “%s”" % [Facilities.name_of(id), Facilities.ask_the_way(Game.world, town, id)]
			answer.add_theme_color_override("font_color", UIStyle.TEXT))
		UIStyle.deed(b)
		row.add_child(b)
	if row.get_child_count() == 0:
		answer.text = tr("“Whatever you need, we have it here.”")
	box.add_child(answer)


func _inn() -> void:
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
	rest_btn.pressed.connect(hud.map.rest_in_town.bind(town))
	UIStyle.deed(rest_btn)
	inn.add_child(rest_btn)
	box.add_child(inn)


func _smith() -> void:
	var smith := HBoxContainer.new()
	smith.add_theme_constant_override("separation", 10)
	var mend := Game.smith_cost(town)
	var smith_text := UIStyle.wrapped_label(tr("Smith: mends every worn piece of armor, weapon and shield at once, worn or in the stash.") if mend > 0 else tr("Smith: none of the company's gear is worn."))
	smith_text.tooltip_text = tr("Gear worn in battle (armor, weapons and shields) mends a little each day on the road and more in camp, spending tools; the smith mends it all now, for half of each piece's price for all of its points. A shield worn out breaks, and cannot be mended.")
	smith_text.mouse_filter = Control.MOUSE_FILTER_PASS
	smith.add_child(smith_text)
	var mend_btn := UIStyle.button(tr("Mend (%d gold)") % mend, 220)
	mend_btn.disabled = mend <= 0 or Game.gold < mend
	mend_btn.pressed.connect(hud.map.mend_in_town.bind(town))
	UIStyle.deed(mend_btn, "mend")
	smith.add_child(mend_btn)
	box.add_child(smith)


## Step 43a: the kennel: the animals for sale; the company's own, to tend all at once, and the resting ones to sell.
func _kennel() -> void:
	box.add_child(UIStyle.header(tr("For sale"), 17))
	if town.is_sacked(Game.day()):
		box.add_child(UIStyle.wrapped_label(tr("Raiders sacked %s: nobody to hire and nothing to buy until day %d.") % [town.display_name, town.sacked_until], 14, UIStyle.BAD))
	elif town.kennel.is_empty():
		box.add_child(UIStyle.label(tr("No animal for sale now. Come back in a few days."), 14, UIStyle.MUTED))
	else:
		for i in town.kennel.size():
			var p: Combatant = town.kennel[i]
			var price := Game.pet_price(town, p)
			var buy := UIStyle.button(tr("Buy  %d") % price, 150)
			buy.name = "BuyPet_%d" % i
			buy.disabled = Game.gold < price
			buy.tooltip_text = tr("%d gold. It goes with the wagon until somebody leads it (the Company screen), and eats %d food a night.") % [price, Pets.eats(p)]
			buy.pressed.connect(_do.bind("buy_pet", {"i": i, "id": p.display_name}))
			UIStyle.deed(buy, "buy_pet")
			box.add_child(_animal_row(p, Pets.leash_text(p.kit_id), buy))
	if not Game.has_kit(Taming.POLE) and not town.is_sacked(Game.day()):  # step 43d
		_offer("catch_pole", Gifts.kit_name(Taming.POLE), Loc.t(str(Gifts.KIT[Taming.POLE]["does"])), Gifts.kit_tip(Taming.POLE) + "\n" + Taming.who_text(),
			tr("Buy  %d") % Game.kit_price(town, Taming.POLE), Game.kit_price(town, Taming.POLE), "", _do.bind("buy_kit", {"id": Taming.POLE}), Supplies.icon(Taming.POLE, 40), "buy_kit")
	box.add_child(HSeparator.new())
	box.add_child(UIStyle.header(tr("The company's animals"), 17))
	_wild_beasts()
	var ours := Game.all_pets()
	if ours.is_empty() and Game.cage.is_empty() and Game.young.is_empty():
		box.add_child(UIStyle.wrapped_label(tr("None. Whoever leads one carries no quiver: it takes the usable-item slot."), 14, UIStyle.MUTED))
		return
	if ours.is_empty():
		return
	var cost := Game.mend_pets_cost(town)
	var tend := HBoxContainer.new()
	tend.add_theme_constant_override("separation", 10)
	var said := UIStyle.wrapped_label(tr("None of them is hurt.") if cost <= 0 else tr("The kennel can tend all that are hurt, at once."))
	said.tooltip_text = tr("%.0f gold for each Health missing, by your standing here. By themselves they mend a little each day, as your people do.") % Pets.MEND_PRICE
	said.mouse_filter = Control.MOUSE_FILTER_PASS
	tend.add_child(said)
	var mend := UIStyle.button(tr("Tend (%d gold)") % cost, 200)
	mend.name = "TendPets"
	mend.disabled = cost <= 0 or Game.gold < cost
	mend.pressed.connect(_do.bind("mend_pets", {}))
	UIStyle.deed(mend, "mend_pets")
	tend.add_child(mend)
	box.add_child(tend)
	for m in Game.company:
		for p in m.animals():
			box.add_child(_animal_row(p, tr("Led by %s.") % m.display_name, null))
			box.add_child(_pet_gear_row(p))
	for i in Game.pets.size():
		var p: Combatant = Game.pets[i]
		var sell := UIStyle.button(tr("Sell  %d") % Game.pet_sell_price(town, p), 150)
		sell.name = "SellPet_%d" % i
		sell.pressed.connect(_do.bind("sell_pet", {"i": i, "id": p.display_name}))
		UIStyle.deed(sell, "sell_pet")
		box.add_child(_animal_row(p, tr("Resting with the wagon."), sell))
		box.add_child(_pet_gear_row(p))


## Step 43d: the caged beast and the young, which the kennel buys as they are.
func _wild_beasts() -> void:
	var sells: Array = []
	if not Game.cage.is_empty():
		sells.append([Game.cage["beast"], Pets.wild_name(Game.cage["beast"].kit_id), Taming.caged_text(), Taming.caged_tip(), Taming.caged_price(town)])
	for i in Game.young.size():
		var y: Dictionary = Game.young[i]
		sells.append([y["beast"], "%s  —  %s" % [y["beast"].display_name, tr("young %s") % Pets.wild_name(y["beast"].kit_id).to_lower()], Taming.young_text(y), Taming.young_tip(y["beast"].kit_id), Taming.young_price(town, i)])
	for s in sells:
		var b := UIStyle.button(tr("Sell  %d") % int(s[4]), 150)
		b.name = "SellWild_%d" % sells.find(s)
		b.disabled = town.is_sacked(Game.day())
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(_do.bind("sell_wild", {"id": s[0].display_name}))
		UIStyle.deed(b, "sell_wild")
		box.add_child(CompanyScreen._wild_row("Wild_%d" % sells.find(s), s[0], s[1], s[2], s[3], b))


## Step 43b: the collars and coats the kennel has for this animal, a button each; what it wears is ticked.
func _pet_gear_row(p: Combatant) -> Control:
	var row := HFlowContainer.new()
	row.name = "PetGear"
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 4)
	for id in Pets.GEAR:
		if not Pets.gear_fits(id, p):
			continue
		var worn: bool = p.trappings.values().has(id)
		var cost := Game.pet_gear_price(town, p, id)
		var b := UIStyle.small_button("✓ %s" % Pets.gear_name(id) if worn else "%s  %d" % [Pets.gear_name(id), cost], 0, 13)
		b.name = "Dress_" + str(id)
		b.disabled = worn or Game.gold < cost or town.is_sacked(Game.day())
		var old := str(p.trappings.get(Pets.GEAR[id]["slot"], ""))
		b.tooltip_text = Pets.gear_text(id) + ("\n" + tr("%s wears it.") % p.display_name if worn else "\n" + (tr("%d gold for %s: one collar and one coat at a time.") % [cost, p.display_name]) \
			+ (" " + tr("Half the worth of the %s it wears is taken off.") % Pets.gear_name(old).to_lower() if old != "" else ""))
		b.pressed.connect(_do.bind("dress_pet", {"id": p.display_name, "gear": id}))
		UIStyle.deed(b, "dress_pet")
		row.add_child(b)
	return row


func _do(kind: String, values: Dictionary, place := "kennel") -> void:
	Requests.ask(kind, values.merged({"town": town.id}))
	hud.show_place(town, place)


func _animal_row(p: Combatant, words: String, button: Button) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(UIStyle.portrait(PixelArt.unit_texture(p, GameData.TEAM_PLAYER), Vector2(52, 42)))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	for line in [["%s  —  %s" % [p.display_name, Pets.kind_name(p.kit_id)], 15, UIStyle.TEXT], [Pets.numbers(p), 13, UIStyle.MUTED], [words, 13, UIStyle.MUTED]]:
		var l := UIStyle.wrapped_label(line[0], line[1], line[2])
		l.tooltip_text = Pets.tip(p)
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(l)
	row.add_child(info)
	if button != null:
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(button)
	return row


## Step 42c: something offered for gold: its name, what it does (and its tooltip), and the button, off with its reason when it cannot be bought now.
## Step 42d: "pic": what it looks like; "kind": the request it is (Requests), when a friend may ask for it too.
func _offer(id: String, title: String, words: String, tip: String, button: String, cost: int, why_not: String, done: Callable, pic: Control = null, kind := "") -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	if pic != null:
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pic)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	text.add_child(UIStyle.wrapped_label(title, 16, UIStyle.GOLD))
	text.add_child(UIStyle.wrapped_label(words, 14, UIStyle.TEXT))
	for l in text.get_children():
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(text)
	var b := UIStyle.button(button, 200)
	b.name = "Offer_" + id
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = why_not != "" or Game.gold < cost
	b.tooltip_text = why_not if why_not != "" else tr("Not enough gold.") if Game.gold < cost else tip
	b.pressed.connect(done)
	UIStyle.deed(b, kind)
	row.add_child(b)
	box.add_child(row)


func _sacked_line() -> bool:
	if town.is_sacked(Game.day()):
		box.add_child(UIStyle.wrapped_label(tr("Raiders sacked %s: closed until day %d.") % [town.display_name, town.sacked_until], 14, UIStyle.BAD))
		return true
	return false


## Step 42c: the church, whatever the region calls it: the blessing, the mass, the alms.
func _church() -> void:
	if _sacked_line():
		return
	var said := UIStyle.wrapped_label(church_words(town.region), 14, UIStyle.MUTED)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(said)
	box.add_child(HSeparator.new())
	var again := func(did: bool) -> void:
		if did:
			hud.show_place(town, "church")
	var cost := Comforts.blessing_price(town)
	_offer("blessing", tr("A blessing"), tr("+%d Resolve for everybody in their next battle, +%d if it is against the undead.") % [Comforts.BLESSING, Comforts.BLESSING_UNDEAD],
		tr("%d gold a head, by your standing here, for whoever has none. It holds for one battle, or %d days without any; whoever guards the camp keeps theirs.") % [Comforts.BLESSING_PRICE, Comforts.BLESSING_DAYS],
		tr("Be blessed (%d gold)") % cost, cost, tr("The company is blessed already, until day %d.") % Comforts.blessed_until() if Comforts.all_blessed() else "",
		func(): again.call(Comforts.bless(town)))
	var names := Comforts.names()
	cost = Comforts.mass_price(town)
	_offer("mass", tr("A mass for the fallen"), tr("The names are read aloud: %s. Everybody's mood +%d.") % [", ".join(names), Comforts.mass_mood()] if not names.is_empty() else tr("Nobody of the company waits to be mourned."),
		tr("%d gold, and %d for each name. The mood rises %d for each, %d at most: what their death took. A name is forgotten after %d days.") % [Comforts.MASS_PRICE, Comforts.NAME_PRICE, Comforts.MASS_MOOD, Comforts.MASS_MOST, Comforts.REMEMBER_DAYS],
		tr("Say the mass (%d gold)") % cost if not names.is_empty() else tr("Say the mass"), cost, tr("Nobody of the company waits to be mourned.") if names.is_empty() else "",
		func(): again.call(Comforts.say_mass(town)))
	var wait := Comforts.alms_wait(town)
	_offer("alms", tr("Alms"), tr("Bread and firewood for whoever has none: your standing here +%d.") % Comforts.alms_standing(town),
		tr("The poorer the settlement, the longer it is remembered: +%d in a poor one, +%d in a rich one. Once in %d days.") % [Comforts.ALMS_STANDING[0], Comforts.ALMS_STANDING[3], Comforts.ALMS_DAYS],
		tr("Give (%d gold)") % Comforts.ALMS, Comforts.ALMS, tr("You have given here lately: again in %d days.") % wait if wait > 0 else "",
		func(): again.call(Comforts.give_alms(town)))


## What one finds on going in, by region (PlacePictures.REGIONS' order).
static func church_words(region: int) -> String:
	match clampi(region, 0, 5):
		0:
			return Loc.t("Candles, cold stone, and a priest with ink on his thumbs who asks for everybody's name and writes each one down.")
		1:
			return Loc.t("A hall of black staves that smells of tar. The keeper throws a handful of juniper on the fire and looks at how the smoke goes.")
		2:
			return Loc.t("Nine leaning stones in the wet grass, and an old woman who knows which of them listens today.")
		3:
			return Loc.t("A heap of white pebbles, a pole, and a thousand ribbons snapping in the wind. Whoever keeps it whistles instead of praying.")
		4:
			return Loc.t("White columns, a brass bowl, doves. The priestess washes each hand held out to her, and has seen worse than yours.")
	return Loc.t("A low door, then four hundred little lamps in the dark. One is always lit for whoever is still on the road.")


## Step 42d: goods in a row: "Salt (2), weight 12 each".
static func _goods_text(id: String, n: int) -> String:
	return Goods.good_name(id) + (" (%d)" % n if n > 1 else "")


## Step 42d: the trophy house: its orders, then what the company carries of its trade.
func _trophy_house() -> void:
	if _sacked_line():
		return
	var head := UIStyle.header(tr("Orders"), 17)
	head.tooltip_text = tr("So many of one thing, all at once, by a day: twice their worth. Nobody holds you to it: an order nobody fills is forgotten. New ones come every %d days, and the map's tooltip of this settlement lists them.") % Trophies.ORDER_DAYS
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	var orders := Trophies.open(town, Game.day())
	if orders.is_empty():
		box.add_child(UIStyle.label(tr("None now. Come back in some days."), 14, UIStyle.MUTED))
	for o in orders:
		var id := str(o["id"])
		var have := int(Game.goods.get(id, 0))
		_offer("order_" + id, Trophies.order_text(o), tr("Until day %d. The company carries %d.") % [int(o["by"]), have], Goods.tip(id),
			tr("Hand over  %d") % Trophies.pay(o), 0, tr("Not enough yet: %d more.") % (int(o["n"]) - have) if have < int(o["n"]) else "",
			_do.bind("fill_order", {"id": id, "i": town.orders.find(o)}, "trophy_house"), Goods.icon(id), "fill_order")
	box.add_child(HSeparator.new())
	_sell_goods("trophy_house", tr("What the company has of their trade"), tr("Nothing: they buy what wolves, boars, spiders and ants leave."))


## Steps 42d: what the company carries that this shop buys, each with Sell.
func _sell_goods(shop: String, title: String, none: String) -> void:
	box.add_child(UIStyle.header(title, 17))
	var any := false
	for id in Game.goods:
		if not Goods.shop_buys(shop, str(id)):
			continue
		any = true
		var price := Goods.sell_price(town, id, Game.day(), Game.price_factor(town), shop)
		_offer("sell_" + str(id), _goods_text(id, int(Game.goods[id])), tr("Weight %s each.") % Supplies.weight_text(float(Goods.info(id)["weight"])), Goods.tip(id) + "\n" + Goods.price_tip(town, id, false, Game.day(), Game.price_factor(town), shop),
			tr("Sell  %d") % price, 0, "", _do.bind("sell_good", {"id": str(id), "shop": shop}, shop), Goods.icon(id), "sell_good")
	if not any:
		box.add_child(UIStyle.wrapped_label(none, 14, UIStyle.MUTED))


## Step 42d: the merchants' hall: the goods for sale, the company's, and what they fetch where its carts go.
func _merchants_hall() -> void:
	if _sacked_line():
		return
	var f := Game.price_factor(town)
	var day := Game.day()
	box.add_child(UIStyle.header(tr("For sale"), 17))
	for id in town.hall:
		var price := Goods.buy_price(town, id, day, f)
		_offer("buy_" + str(id), _goods_text(id, int(town.hall[id])), tr("Weight %s each.") % Supplies.weight_text(float(Goods.info(id)["weight"])), Goods.tip(id) + "\n" + Goods.price_tip(town, id, true, day, f, "merchants_hall"),
			tr("Buy  %d") % price, price, "", _do.bind("buy_good", {"id": str(id), "shop": "merchants_hall"}, "merchants_hall"), Goods.icon(id), "buy_good")
	box.add_child(HSeparator.new())
	_sell_goods("merchants_hall", tr("The company's goods"), tr("The company carries no trade goods."))
	box.add_child(HSeparator.new())
	var head := UIStyle.header(tr("What the carters say"), 17)
	head.tooltip_text = tr("The settlements this one's carts go to: what they are short of and have plenty of, and which of these goods would sell there for more than they cost here, as prices are today.")
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	var known := Goods.hall_knows(Game.world, town)
	if known.is_empty():
		box.add_child(UIStyle.label(tr("No cart goes anywhere from here."), 14, UIStyle.MUTED))
	for t in known:
		var said := UIStyle.wrapped_label(hall_line(town, t), 14, UIStyle.TEXT)
		said.name = "Carters_%d" % t.id
		said.tooltip_text = head.tooltip_text
		said.mouse_filter = Control.MOUSE_FILTER_PASS
		box.add_child(said)


## "Ashford, to the north (1.5 days by cart). Short of grain, iron. Plenty of hides. Would sell there: wine 72 (60 here), salt 50 (40 here)."
static func hall_line(from: Town, t: Town) -> String:
	var parts: Array = [Loc.t("%s, %s (%s day(s) by cart).") % [t.display_name, Game.direction_text(Game.world.cell_center(from.cell), Game.world.cell_center(t.cell)), Loc.decimal(snappedf(Trade.cart_days(Game.world, from, t), 0.1))]]
	var by_level := func(levels: Array) -> String: return ", ".join(Trade.WARES.filter(func(w): return levels.has(Trade.level(t, w))).map(func(w): return Trade.ware_name(w).to_lower()))
	var short: String = by_level.call([Trade.Level.NONE, Trade.Level.SHORT])
	var plenty: String = by_level.call([Trade.Level.PLENTY])
	if short != "":
		parts.append(Loc.t("Short of %s.") % short)
	if plenty != "":
		parts.append(Loc.t("Plenty of %s.") % plenty)
	var tips := Goods.hall_tips(from, t, Game.day()).slice(0, 3)
	parts.append(Loc.t("Would sell there: %s.") % ", ".join(tips.map(func(x): return Loc.t("%s %d (%d here)") % [Goods.good_name(x[0]).to_lower(), x[1], x[2]])) if not tips.is_empty() else Loc.t("Nothing from here is worth the trip."))
	return " ".join(parts)


## Step 42d: the stables: every kind of beast of burden, bought and sold.
func _stables() -> void:
	if _sacked_line():
		return
	var carries := UIStyle.wrapped_label(tr("The company carries %s of %d.") % [Supplies.weight_text(Game.carried_weight()), Game.carry_limit()], 14, UIStyle.BAD if Game.overloaded() else UIStyle.MUTED)
	carries.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	carries.tooltip_text = WorldHUD.load_tip()
	carries.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(carries)
	for id in Supplies.BEASTS:
		var b: Dictionary = Supplies.BEASTS[id]
		var words := tr("Carries %d, eats %d food a night.") % [int(b["carry"]), int(b["eats"])] + (" " + tr("The march is %d%% slower.") % roundi((1.0 - float(b["pace"])) * 100.0) if b.has("pace") else "")
		if Game.beasts.has(id):
			var gives := Game.beast_sell_price(town, id)
			_offer("beast_" + str(id), Supplies.beast_name(id) + "  ·  " + tr("yours"), words, Supplies.beast_tip(id), tr("Sell  %d") % gives, 0, "", _do.bind("sell_beast", {"id": id}, "stables"), Supplies.icon(id), "sell_beast")
		else:
			var cost := Game.beast_price(town, id)
			_offer("beast_" + str(id), Supplies.beast_name(id), words, Supplies.beast_tip(id) + "\n" + tr("One of each kind at most."), tr("Buy  %d") % cost, cost, "", _do.bind("buy_beast", {"id": id}, "stables"), Supplies.icon(id), "buy_beast")


## Step 42d: the training ground: who may stay to learn, and who may begin anew.
func _training_ground() -> void:
	if _sacked_line():
		return
	var head := UIStyle.header(tr("Stay and train"), 17)
	head.tooltip_text = tr("They stay behind, unpaid, and rejoin the company by themselves wherever it is, a level higher: %d XP taught a day. For those who lag: up to level %d, two below the company's best.") % [Training.XP_A_DAY, maxi(1, Training.cap())]
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	var said := UIStyle.wrapped_label(tr("Up to level %d now, two below the company's best.") % Training.cap() if Training.cap() > 1 else tr("Nobody yet: they train up to two levels below the company's best, and it is too low."), 14, UIStyle.MUTED)
	said.name = "TrainingCap"
	box.add_child(said)
	for m in Game.company:
		if m.level >= Training.cap():
			continue
		var who: Combatant = m
		_offer("train_%d" % Game.company.find(m), "%s  —  %s" % [m.display_name, m.full_title()], tr("Level %d to %d, in %d days.") % [m.level, m.level + 1, Training.days_for(m)], head.tooltip_text,
			tr("Train (%d gold)") % Training.price(town, m), Training.price(town, m), Training.block_reason(m), func():
				if Training.send(town, who):
					hud.show_place(town, "training_ground"), UIStyle.portrait(PixelArt.unit_texture(m, GameData.TEAM_PLAYER), Vector2(32, 40)))
	box.add_child(HSeparator.new())
	head = UIStyle.header(tr("Begin anew"), 17)
	head.tooltip_text = tr("Every skill they learned is forgotten and its point given back, to be spent again on the same skill tree. Their level and their numbers stay. %d gold, and %d for each skill.") % [Training.ANEW_PRICE, Training.ANEW_SKILL_PRICE]
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	var knows := Game.company.filter(func(m): return not m.skills.is_empty())
	if knows.is_empty():
		box.add_child(UIStyle.label(tr("Nobody has a skill to forget."), 14, UIStyle.MUTED))
	for m in knows:
		var who: Combatant = m
		_offer("anew_%d" % Game.company.find(m), m.display_name, tr("Forgets: %s.") % m.skill_names(), head.tooltip_text, tr("Forget (%d gold)") % Training.anew_price(town, m), Training.anew_price(town, m), "", func():
			if Training.learn_anew(town, who):
				hud.show_place(town, "training_ground"), UIStyle.portrait(PixelArt.unit_texture(m, GameData.TEAM_PLAYER), Vector2(32, 40)))


## Step 42f: the fighting pit: who goes in, for how much, and against whom.
func _fighting_pit() -> void:
	if _sacked_line():
		return
	if Pit.last_word != "":
		var said := UIStyle.wrapped_label(Pit.last_word, 14, UIStyle.GOLD)
		said.name = "LastBout"
		box.add_child(said)
		Pit.last_word = ""
	var rules := UIStyle.wrapped_label(tr("One against one, with blunted edges: whoever falls, loses their nerve or gives up has lost. Nobody dies of it, nobody is injured."), 14, UIStyle.TEXT)
	rules.tooltip_text = tr("The Health lost and the wear of the gear are real, and whoever falls gets up with 1 Health. A win gives XP as a battle does, lifts the fighter's mood by %d and adds a little Glory; a loss costs %d of their mood. Each may fight once a day, with at least half of their Health. New opponents every %d days.") % [Pit.MOOD_WON, -Pit.MOOD_LOST, Pit.DAYS]
	rules.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(rules)
	if not Pit.ours().has(Pit.picked):
		Pit.picked = Game.company.reduce(func(best, m): return m if best == null or m.level > best.level else best, null)
	var who := HFlowContainer.new()
	who.name = "Fighters"
	who.alignment = FlowContainer.ALIGNMENT_CENTER
	who.add_theme_constant_override("h_separation", 4)
	who.add_theme_constant_override("v_separation", 4)
	for m in Pit.ours():
		var c: Combatant = m
		var b := UIStyle.button("", 50)
		b.name = "Pick_%d" % Pit.ours().find(c)
		b.custom_minimum_size = Vector2(50, 50)
		b.toggle_mode = true
		b.set_pressed_no_signal(c == Pit.picked)
		b.tooltip_text = tr("%s, level %d: %d of %d Health.") % [c.display_name, c.level, c.hp, c.max_hp]
		var pic := UIStyle.portrait(PixelArt.unit_texture(c, GameData.TEAM_PLAYER), Vector2(36, 40))
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.position = Vector2(7, 5)
		b.add_child(pic)
		b.pressed.connect(func():
			Pit.picked = c
			hud.show_place(town, "fighting_pit"))
		who.add_child(b)
	box.add_child(who)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 8)
	var goes := UIStyle.label(tr("%s goes in. The wager:") % Pit.picked.display_name if Pit.picked != null else "", 15, UIStyle.TEXT)
	goes.name = "GoesIn"
	line.add_child(goes)
	for how in Pit.STAKES[0].size():
		var n: int = how
		var b := UIStyle.button(tr("%d gold") % Pit.stake(town, n), 90)
		b.name = "Stake_%d" % n
		b.toggle_mode = true
		b.set_pressed_no_signal(Pit.bet == n)
		b.tooltip_text = tr("What the company puts down. The richer the settlement, the more its pit takes.")
		b.pressed.connect(func():
			Pit.bet = n as Pit.Bet
			hud.show_place(town, "fighting_pit"))
		line.add_child(b)
	box.add_child(line)
	for animal in [false, true]:
		var head := UIStyle.header(tr("Beast against beast") if animal else tr("One against one"), 17)
		head.tooltip_text = tr("One of the animals the company's people lead goes in alone; its handler gives the orders from the rail. No monsters.") if animal \
			else tr("One of the company goes in alone: no animal, no friend beside them.")
		head.mouse_filter = Control.MOUSE_FILTER_PASS
		box.add_child(head)
		for i in town.bouts.size():
			if town.bouts[i]["animal"] == animal:
				_bout_row(i)
	box.add_child(UIStyle.label(tr("New opponents on day %d.") % (town.pit_day + Pit.DAYS), 13, UIStyle.MUTED))


func _bout_row(i: int) -> void:
	var b: Dictionary = town.bouts[i]
	var foe: Combatant = b["foe"]
	var title := "%s  —  %s" % [foe.display_name, tr("%s, level %d") % [Pets.kind_name(foe.kit_id) if b["animal"] else foe.full_title(), foe.level]]
	var tip := Pets.tip(foe) if b["animal"] else tr("%d Health, %d armor. Hits with a skill of %d, guards with %d. Carries: %s. Knows: %s.") % [foe.max_hp, foe.total_armor(), foe.melee_skill, foe.defense(false),
		GameData.item_name(foe.gear("right_hand")), foe.skill_names() if not foe.skills.is_empty() else "—"]
	var gold := Pit.stake(town, Pit.bet)
	var why := Pit.block_reason(town, b, Pit.picked)
	var words := ""
	var button := tr("Fight")
	if b["done"] != "":
		words = tr("The company won this bout.") if b["done"] == "won" else tr("The company lost this bout.")
	elif Pit.picked != null and Pets.is_pet(Pit.picked) == b["animal"]:
		words = tr("The house calls %s %s: %d gold wins %d.") % [Pit.picked.display_name, Pit.opinion(Pit.picked, foe), gold, Pit.prize(Pit.picked, foe, gold)]
		tip += "\n\n" + tr("The house's odds come from both fighters' numbers as they are now, Health and gear too; it believes in %s at about %d%%, and keeps a tenth of a fair wager.") % [Pit.picked.display_name, roundi(Pit.chance(Pit.picked, foe) * 100.0)]
	else:
		words = tr("Pick an animal to hear the odds.") if b["animal"] else tr("Pick one of the company's people to hear the odds.")
	_offer("bout_%d" % i, title, words, tip, button, gold, why, func():
		if Pit.start(town, i, Pit.picked, Pit.bet):
			hud.get_tree().change_scene_to_file.call_deferred(Game.BATTLE_SCENE), UIStyle.portrait(PixelArt.unit_texture(foe, GameData.TEAM_ENEMY), Vector2(44, 44)))


## Step 42c: an evening in hot water.
func _bathhouse() -> void:
	if _sacked_line():
		return
	var cost := Comforts.bath_price(town)
	var wait := Comforts.bath_wait()
	_offer("bath", tr("An evening of hot water"), tr("Everybody's mood +%d, and nobody is short of sleep any more. It takes %d hours.") % [Comforts.BATH_MOOD, int(Comforts.BATH_HOURS)],
		tr("%d gold a head, by your standing here. Wounds and injuries heal for those hours as in a night at the inn. Once in %d days: after that, people begin to miss it.") % [Comforts.BATH_PRICE, Comforts.BATH_DAYS],
		tr("Bathe (%d gold)") % cost, cost, tr("The company has bathed lately: again in %d days.") % wait if wait > 0 else "",
		func():
			if Comforts.bathe(town):
				if Game.game_over:
					hud.map._show_game_over()
				else:
					hud.show_place(town, "bathhouse"))


## The surgeon: each passing injury of the company with its two treatments, halve the days left (once) or heal it now; a castle's only for a
## company the house likes.
func _surgeon() -> void:
	var refusal := Game.surgeon_refusal(town)
	var hurt: Array = []  # [member, index]
	for m in Game.company:
		for i in m.injuries.size():
			hurt.append([m, i])
	var head := UIStyle.wrapped_label(tr("Surgeon: shortens injuries for gold. Scars for good are beyond any surgeon.") if not hurt.is_empty() else tr("Surgeon: nobody is injured."))
	head.tooltip_text = tr("A passing injury heals a day at a time (faster in camp), spending medicine on the road; without it, only at an inn. The surgeon can halve what is left of it, once, for %d gold a day saved, or heal it at once for %d gold a day left; prices follow your standing here. A treated fighter's mood rises a little.") % [Game.SURGEON_DAY_PRICE, roundi(Game.SURGEON_DAY_PRICE * Game.SURGEON_NOW_FACTOR)]
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(head)
	if refusal != "" and not hurt.is_empty():
		box.add_child(UIStyle.wrapped_label(refusal, 13, UIStyle.BAD))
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
		halve_btn.pressed.connect(hud.map.treat_in_town.bind(town, m, i, false))
		UIStyle.deed(halve_btn)
		row.add_child(halve_btn)
		var now := Game.surgeon_cost(town, m, i, true)
		var now_btn := UIStyle.button(tr("Heal now (%d)") % now, 150)
		now_btn.disabled = now <= 0 or Game.gold < now
		now_btn.tooltip_text = tr("Heals it at once, its penalty gone: %d gold.") % now
		now_btn.pressed.connect(hud.map.treat_in_town.bind(town, m, i, true))
		UIStyle.deed(now_btn)
		row.add_child(now_btn)
		box.add_child(row)


## Step 44c: past ten, somebody new costs more than their wage.
func _followers_line(r: Combatant) -> String:
	var more := Game.joining_cost(r.wage)
	if more <= r.wage:
		return ""
	return "\n" + tr("With them, the company pays %d gold a day more: their wage, and %d for more camp followers.") % [more, more - r.wage]
