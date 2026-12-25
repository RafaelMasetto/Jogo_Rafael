class_name QuestView
extends VBoxContainer
## The contracts journal: the company's contracts (up to Game.MAX_CONTRACTS) listed on the left, and
## the chosen one on the right: what the company was hired to do, the warband it hunts and where it
## is, who gave the contract and where they are, the reward, the days left and the progress.
## Without contracts it points to the nearest settlement, where work is found.
## Lives inside the world map window (see WorldHUD.show_quest); opens from the top bar's contract
## button or with J.

signal closed
## "Show on map": the map camera goes to this map point and marks it; "what" names it in the hint.
signal show_on_map(pos: Vector2, what: String)

const PANEL_SIZE := Vector2(1040, 0)
## Without contracts there is no list: the narrower window of a single card.
const EMPTY_PANEL_SIZE := Vector2(780, 0)
const LIST_WIDTH := 230
## A step of the progress list: done, the one to do now, or one for later.
enum Step { DONE, NOW, LATER }

const CARD_BG := Color(0.1, 0.078, 0.06)
const CARD_BORDER := Color(0.35, 0.27, 0.19)
const LATER_COLOR := Color(0.43, 0.38, 0.31)

## The contract shown (its id), kept while the game runs; -1 or a gone one: the most urgent.
static var selected_id := -1


## The window size for the company's contracts (see WorldHUD.show_quest).
static func panel_size() -> Vector2:
	return EMPTY_PANEL_SIZE if Game.contracts.is_empty() else PANEL_SIZE


func _init() -> void:
	add_theme_constant_override("separation", 10)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


## The contract shown on the right.
func selected() -> Dictionary:
	var c := Game.contract_by_id(selected_id)
	return c if not c.is_empty() else Game.urgent_contract()


func select(id: int) -> void:
	selected_id = id
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.title(tr("Contracts"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	if Kalinov.marked():  # step 46d: no contract, nobody signs it, but a day all the same
		var word := UIStyle.wrapped_label(Kalinov.journal(), 14, UIStyle.GOLD)
		word.name = "Kalinov"
		word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		word.mouse_filter = Control.MOUSE_FILTER_PASS
		word.tooltip_text = tr("Three nights at the bridge, six heads, nine and twelve. A night on which nobody holds it, or on which the company is beaten or leaves, burns the village, and the same heads come again; after %d lost nights there is nothing left to defend.") % BattleBridge.NIGHTS_TO_LOSE
		add_child(word)
	if Game.contracts.is_empty():
		_build_no_contract()
	else:
		var body := HBoxContainer.new()
		body.add_theme_constant_override("separation", 12)
		add_child(body)
		body.add_child(_contract_list())
		var details := VBoxContainer.new()
		details.add_theme_constant_override("separation", 10)
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(details)
		_build_contract(details, selected())
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


# ------------------------------------------------------------------ the list

## The company's contracts, one card each (click to show it); the shown one has a gold border.
func _contract_list() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.custom_minimum_size.x = LIST_WIDTH
	col.add_child(UIStyle.label(tr("%d of %d contracts") % [Game.contracts.size(), Game.MAX_CONTRACTS], 13, UIStyle.MUTED))
	var shown := int(selected().get("id", -1))
	for c in Game.contracts:
		col.add_child(_list_entry(c, int(c.get("id", -1)) == shown))
	return col


func _list_entry(c: Dictionary, is_shown: bool) -> Control:
	var card := PanelContainer.new()
	var box := UIStyle.box(CARD_BG.lightened(0.06) if is_shown else CARD_BG, UIStyle.GOLD if is_shown else CARD_BORDER, 2)
	box.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", box)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = tr("Show this contract")
	var id := int(c.get("id", -1))
	card.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			select(id))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(col)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(name_row)
	name_row.add_child(ContractTypes.marker_icon(ContractTypes.type_of(c), 16.0, not is_shown))
	var name_label := UIStyle.trimmed_label(Game.contract_deed(c) if ContractTypes.is_bring(c) else str(c.get("party_name", "")), 15, UIStyle.TEXT if is_shown else UIStyle.MUTED)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(name_label)
	var state := ""
	var color := UIStyle.MUTED
	if c.get("done", false):
		state = Game.contract_done_text(c)
		color = UIStyle.GOOD
	else:
		var left := Game.contract_days_left(c)
		state = "%s  ·  %s" % [Game.days_left_text(left), tr("%d gold") % int(c.get("reward", 0))]
		color = UIStyle.BAD if left <= 1 else (UIStyle.GOLD if left <= 2 else UIStyle.MUTED)
	var state_label := UIStyle.trimmed_label(state, 13, color)
	state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(state_label)
	return card


# ------------------------------------------------------------------ a contract

func _build_contract(into: VBoxContainer, c: Dictionary) -> void:
	var done: bool = c.get("done", false)
	var giver := Game.contract_town(c)
	var town_name := str(c.get("town", ""))
	var type := ContractTypes.type_of(c)
	var task_row := HBoxContainer.new()
	task_row.add_theme_constant_override("separation", 10)
	into.add_child(task_row)
	task_row.add_child(ContractTypes.marker_icon(type, 22.0))
	var task_label := UIStyle.wrapped_label(_task_text(c, town_name), 15, UIStyle.TEXT)
	task_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task_row.add_child(task_label)

	# The terms: the kind of work, reward, time left and when it was taken.
	var terms := HBoxContainer.new()
	terms.add_theme_constant_override("separation", 10)
	into.add_child(terms)
	terms.add_child(_term(tr("Kind"), ContractTypes.type_name(type), ContractTypes.color(type), "", ContractTypes.type_desc(type)))
	var reward_tip := tr("Paid when the work is done and the company comes back to the settlement that gave it (an escort: on arrival). Set when it was offered, by the danger, the distance, your standing there and your Glory.")
	var advance := int(c.get("advance", 0))
	if advance > 0:  # step 28c: a third was paid at signing
		reward_tip += "\n" + tr("Negotiated: %d gold of it was paid at signing; %d gold is left to collect.") % [advance, Game.pay_due(c)]
	if c.get("in_kind") is Dictionary and not c["in_kind"].is_empty():  # step 30f-3
		reward_tip += "\n" + tr("On top of the gold, the village pays in kind: %s.") % Supplies.haul_text(c["in_kind"])
	if c.get("supplies") is Dictionary and not c["supplies"].is_empty():
		reward_tip += "\n" + tr("Supplies at signing: %s.") % Supplies.haul_text(c["supplies"])
	terms.add_child(_term(tr("Reward"), tr("%d gold") % int(c.get("reward", 0)), UIStyle.GOLD,
		tr("%d paid at signing") % advance if advance > 0 else "", reward_tip))
	var days_left := Game.contract_days_left(c)
	if done:
		terms.add_child(_term(tr("Time left"), tr("Done"), UIStyle.GOOD, tr("the pay waits for you")))
	else:
		var urgent := UIStyle.BAD if days_left <= 1 else (UIStyle.GOLD if days_left <= 2 else UIStyle.TEXT)
		terms.add_child(_term(tr("Time left"), Game.days_left_text(days_left), urgent,
			tr("until the end of day %d") % int(c.get("due_day", Game.day())),
			tr("If time runs out the contract fails: your standing falls by %d with the settlement and %d with its house.") % [-Reputation.CONTRACT_FAILED, -Reputation.CONTRACT_FAILED_HOUSE]))
	terms.add_child(_term(tr("Taken"), tr("Day %d") % int(c.get("accepted_day", Game.day())), UIStyle.TEXT,
		tr("today") if int(c.get("accepted_day", -1)) == Game.day() else ""))

	# The warband and the settlement that pays, side by side.
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 10)
	into.add_child(cards)
	if ContractTypes.is_escort(c):
		# An escort: the client the company walks with, and where they are going.
		cards.add_child(_client_card(c))
		cards.add_child(_giver_card(Game.escort_dest(c), str(c.get("party_name", "")), tr("Destination"), false))
	elif ContractTypes.is_bring(c):  # step 32c
		cards.add_child(_goods_card(c))
		cards.add_child(_giver_card(giver, town_name, tr("Given by"), true, c.get("signature", [])))
	else:
		cards.add_child(_target_card(c))
		cards.add_child(_giver_card(giver, town_name, tr("Given by"), true, c.get("signature", [])))

	into.add_child(_progress(c, giver))


## What the company was hired to do, or what is left to do once the deed is done.
func _task_text(c: Dictionary, town_name: String) -> String:
	var name := str(c.get("party_name", ""))
	var deed := Game.contract_deed(c)
	if c.get("done", false):
		match ContractTypes.type_of(c):
			"hunt":
				return tr("The beasts are dead. Return to %s to collect the pay.") % town_name
			"bounty":
				return tr("%s is dead. Return to %s to collect the bounty.") % [deed, town_name]
			"lair":
				return tr("The %s is destroyed. Return to %s to collect the pay.") % [name.to_lower(), town_name]
			"clear":  # step 32c
				return tr("%s is free, and works again. Return to %s to collect the pay.") % [deed, town_name]
			"bring":
				return tr("The goods are handed over in %s: collect the pay there.") % town_name
			"stolen":
				return tr("The company carries %s. Bring it to %s to collect the pay, or sell it elsewhere for more; %s would never forget it.") % [
					deed, town_name, town_name]
			"rescue":
				return tr("The captives walk with the company, slowing it a little. Bring them home to %s to collect the pay.") % town_name
		return tr("The warband is beaten. Return to %s to collect the pay.") % town_name
	match ContractTypes.type_of(c):
		"clear":  # step 32c
			return tr("Drive %s out of %s, marked on the map, then return to %s for the pay. While they sit there it makes nothing.") % [name, deed, town_name]
		"bring":
			return tr("Bring %s to %s and hand them over in its window. Any supplies made of it will do; buy them where there is plenty, or find them on the way.") % [deed, town_name]
		"caravan":
			var caravan := tr("Guard the caravan of %s on the road to %s, marked on the map. In every fight on the way %s must live; the pay comes on arrival.") % [
				str(c.get("client_name", "")), name, str(c.get("client_name", ""))]
			if int(c.get("cart", -1)) >= 0 and Game.world != null and int(c["cart"]) < Game.world.carts.size():  # step 32b
				caravan += " " + tr("It carries %s for the market there.") % Trade.load_text(Game.world.carts[int(c["cart"])].load)
			return caravan
		"defense":
			return tr("Defend %s: %s, marked on the map, will fall on it on day %d. Beat them on the road, or wait at the walls, where the militia fights beside the company; then collect the pay there.") % [
				town_name, name, int(c.get("due_day", Game.day()))]
		"cargo":
			return tr("Carry %s safely to %s, marked on the map. Its wagon stands among the company in every fight: if it is broken open, or the company retreats, the cargo is lost. Thieves hear of it from farther away. The pay comes on arrival.") % [
				str(c.get("client_name", "")), name]
		"escort":
			return tr("Bring %s safely to %s, marked on the map. If they fall in a fight, the contract is lost; the pay comes on arrival.") % [
				Game.escort_client_text(c), name]
		"hunt":
			return tr("Hunt down %s, marked on the map, then return to %s for the pay.") % [name.to_lower(), town_name]
		"bounty":
			return tr("Kill %s, who leads %s, then return to %s for the bounty. The rest of the band does not matter.") % [
				deed, name, town_name]
		"lair":
			return tr("Destroy the %s marked on the map, then return to %s for the pay.") % [name.to_lower(), town_name]
		"stolen":
			return tr("Beat %s and take back %s, then carry it to %s for the pay.") % [name, deed, town_name]
		"rescue":
			return tr("Free the people held by %s and bring them home to %s for the pay. They will slow the company a little.") % [
				Game.target_phrase(c), town_name]
	return tr("Destroy the warband marked on the map, then return to %s for the pay.") % town_name


## A small box: a caption, a big value and an optional note under it.
func _term(caption: String, value: String, color: Color, note: String, tip := "") -> Control:
	var card := _card()
	if tip != "":  # step 21c: what the term means, on the whole box
		card.tooltip_text = tip
		card.mouse_filter = Control.MOUSE_FILTER_PASS
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	card.add_child(col)
	col.add_child(UIStyle.trimmed_label(caption, 13, UIStyle.MUTED))
	col.add_child(UIStyle.trimmed_label(value, 20, color))
	if note != "":
		col.add_child(UIStyle.trimmed_label(note, 12, UIStyle.MUTED))
	if tip != "":
		for l in col.get_children():
			l.tooltip_text = tip
	return card


## The target (a warband or a lair): its picture, name, what the rumours say, what the contract is
## after there (the chief, the treasure, the captives), where it is and a "Show on map" button.
func _target_card(c: Dictionary) -> Control:
	var card := _card()
	var col := _card_column(card, tr("Target"))
	var type := ContractTypes.type_of(c)
	var pos := Game.contract_target_pos(c)
	var gone := pos == Vector2.INF
	var faction := str(c.get("faction", "bandits"))
	# A lair's picture, or the faction's map token, not the chief's figure: the company only knows
	# what the rumours say.
	var lair_kind := str(c.get("lair_kind", ""))
	var picture: Texture2D = SettlementArt.lair_picture(Game.world, lair_kind, Game.contract_lair(c)) if lair_kind != "" else WorldArt.token(faction)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	if picture != null:
		var frame := UIStyle.portrait(picture, Vector2(56, 56) if lair_kind != "" else Vector2(44, 56))
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		if gone:
			frame.modulate = Color(0.55, 0.5, 0.45)  # beaten: faded
		row.add_child(frame)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	info.add_child(UIStyle.wrapped_label(str(c.get("party_name", "")), 17, UIStyle.TEXT))
	info.add_child(UIStyle.wrapped_label(GameData.faction_name(faction), 13, UIStyle.MUTED))
	match type:
		"bounty":
			info.add_child(UIStyle.wrapped_label(tr("Wanted: %s, its chief") % str(c.get("chief", "")), 13, ContractTypes.color(type)))
		"stolen":
			info.add_child(UIStyle.wrapped_label(tr("Carries off: %s") % Game.contract_deed(c), 13, ContractTypes.color(type)))
		"rescue":
			info.add_child(UIStyle.wrapped_label(tr("Holds captives: %s") % GameData.size_word(int(c.get("captives", 3))).to_lower(), 13,
				ContractTypes.color(type)))
	if gone:
		var when := int(c.get("done_day", -1))
		var beaten := ""
		if type == "lair":
			beaten = tr("Destroyed on day %d.") % when if when > 0 else tr("Destroyed.")
		else:
			beaten = tr("Beaten on day %d.") % when if when > 0 else tr("Beaten.")
		info.add_child(UIStyle.wrapped_label(beaten, 14, UIStyle.GOOD))
		_fill(col)
		return card
	# Never the exact strength or how many: only rumours, in words (Game.rough_estimate).
	info.add_child(UIStyle.wrapped_label(tr("By the rumours: %s") % Game.estimate_text(Game.offer_estimate(c)), 13, UIStyle.MUTED))
	col.add_child(UIStyle.wrapped_label(tr("Distance: %s") % Game.direction_text(Game.world.player_pos, pos), 13, UIStyle.TEXT))
	var near := Game.nearest_town(pos)
	if near != null:
		col.add_child(UIStyle.wrapped_label(tr("Near: %s (%s)") % [near.display_name, near.kind_name().to_lower()], 13, UIStyle.TEXT))
	_fill(col)
	col.add_child(_map_button(pos, str(c.get("party_name", ""))))
	return card


## Step 32c: what a settlement asked for: the ware, how much of it the company carries, and which supplies are made of it.
func _goods_card(c: Dictionary) -> Control:
	var card := _card()
	var col := _card_column(card, tr("Goods"))
	var ware := str(c.get("ware", ""))
	var kinds: Array = Supplies.KINDS.keys().filter(func(id): return Supplies.ware_of(id) == ware)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	row.add_child(Supplies.icon(str(Trade.BOOTY.get(ware, "grain")), 44))
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	info.add_child(UIStyle.wrapped_label(Game._capitalized(Game.contract_deed(c)), 17, UIStyle.TEXT))
	if not c.get("done", false):
		var have := Game.ware_units(ware)
		info.add_child(UIStyle.wrapped_label(tr("The company carries %d of %d.") % [have, int(c.get("units", 0))], 14,
			UIStyle.GOOD if have >= int(c.get("units", 0)) else UIStyle.MUTED))
	info.add_child(UIStyle.wrapped_label(tr("Any of these: %s.") % ", ".join(kinds.map(func(id): return Supplies.kind_name(id).to_lower())), 13, UIStyle.MUTED))
	_fill(col)
	return card


## An escort's client: their figure, name and trade, their health and guards, and what the rumours say
## about the road (who watches it, never how many).
func _client_card(c: Dictionary) -> Control:
	var card := _card()
	var client := Game.escort_client(c)
	var cargo := ContractTypes.type_of(c) == "cargo"
	var col := _card_column(card, tr("Cargo") if cargo else tr("Client"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	if client != null:
		var frame := UIStyle.portrait(PixelArt.unit_texture(client, GameData.TEAM_PLAYER), Vector2(44, 56))
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(frame)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	info.add_child(UIStyle.wrapped_label(Game._capitalized(str(c.get("client_name", ""))), 17, UIStyle.TEXT))
	if client != null:
		info.add_child(UIStyle.wrapped_label(client.full_title(), 13, UIStyle.MUTED))
		info.add_child(UIStyle.wrapped_label(tr("Health: %d / %d") % [client.hp, client.max_hp], 13, GameData.hp_color(float(client.hp) / client.max_hp)))
	var must := tr("Lost if the wagon is broken open, or if the company retreats") if cargo else tr("Must survive every fight on the way")
	info.add_child(UIStyle.wrapped_label(must, 13, ContractTypes.color(ContractTypes.type_of(c))))
	col.add_child(UIStyle.wrapped_label(tr("The road is watched: %s (%s)") % [
		GameData.faction_name(str(c.get("faction", "bandits"))).to_lower(), Game.estimate_text(Game.offer_estimate(c))], 13, UIStyle.MUTED))
	_fill(col)
	return card


## A settlement: its picture, who rules it, how far it is and a "Show on map" button. Titled by who
## gives contracts there ("The elders of ...") when it gave the company's, else by its own name.
## "fallback_name" names it when it no longer exists on the map (it cannot be shown then).
## Step 28b: "signature", the captain's signature on the contract (SignaturePad), shown small under the giver.
func _giver_card(town: Town, fallback_name: String, heading: String, is_giver := true, signature = []) -> Control:
	var card := _card()
	var col := _card_column(card, heading)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	if town != null:
		var frame := UIStyle.portrait(WorldMap.settlement_picture(Game.world, town), Vector2(56, 56))
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(frame)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	if town == null:
		info.add_child(UIStyle.wrapped_label(fallback_name, 17, UIStyle.TEXT))
		_fill(col)
		return card
	var title := tr("%s of %s") % [town.giver_title(), town.display_name] if is_giver else town.display_name
	info.add_child(UIStyle.wrapped_label(title, 17, UIStyle.TEXT))
	info.add_child(UIStyle.wrapped_label("%s %s" % [town.kind_name(), WorldState.region_of(town.region)], 13, UIStyle.MUTED))
	var house := Game.world.house_by_id(town.house_id)
	info.add_child(UIStyle.wrapped_label(house.display_name if house != null else tr("free settlement"), 13, UIStyle.MUTED))
	var town_pos := Game.world.cell_center(town.cell)
	col.add_child(UIStyle.wrapped_label(tr("Distance: %s") % Game.direction_text(Game.world.player_pos, town_pos), 13, UIStyle.TEXT))
	if signature is Array and not signature.is_empty():
		var signed := HBoxContainer.new()
		signed.name = "SignedRow"
		signed.add_theme_constant_override("separation", 6)
		signed.tooltip_text = tr("Your signature on the contract, sealed by %s.") % town.giver_title()
		signed.mouse_filter = Control.MOUSE_FILTER_PASS
		var caption := UIStyle.label(tr("Signed:"), 13, UIStyle.MUTED)
		caption.tooltip_text = signed.tooltip_text
		caption.mouse_filter = Control.MOUSE_FILTER_PASS
		signed.add_child(caption)
		var ink := SignaturePad.view(signature, Vector2(126, 30), UIStyle.TEXT)  # light, to read on the journal's dark wood
		ink.tooltip_text = signed.tooltip_text
		signed.add_child(ink)
		col.add_child(signed)
	_fill(col)
	col.add_child(_map_button(town_pos, town.display_name))
	return card


## The steps: taken, the deed (beat the warband, kill the chief, destroy the lair...; with a word for how
## many of its fighters the company has already cut down: it never learns how many are left), the pay.
func _progress(c: Dictionary, giver: Town) -> Control:
	var done: bool = c.get("done", false)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.header(tr("Progress"), 17))
	var town_name := giver.display_name if giver != null else str(c.get("town", ""))
	col.add_child(_step(Step.DONE, tr("Contract taken in %s on day %d") % [town_name, int(c.get("accepted_day", Game.day()))], null))
	var fight_detail: Control = null
	var party := Game.contract_target(c)
	var lair := Game.contract_lair(c)
	# Step 44a: only once it has been fought is a band counted; before, its number goes with the company's.
	var left := party.army.size() if party != null and party.numbered else lair.garrison.size() if lair != null and lair.numbered else 0
	var band_size := int(c.get("army_size", 0))
	if left > 0 and band_size > 0:
		var fallen := band_size - left
		if fallen > 0:
			fight_detail = UIStyle.wrapped_label(tr("Fallen in earlier fights: %s") % GameData.size_word(fallen), 13, UIStyle.MUTED)
	var reward := Game.pay_due(c)  # step 28c: less any third paid at signing
	var deed := Game.contract_deed(c)
	var name := str(c.get("party_name", ""))
	var fight := tr("Beat the warband")
	var finish := tr("Collect %d gold in %s") % [reward, town_name]
	match ContractTypes.type_of(c):
		"clear":  # step 32c
			fight = tr("Drive %s out of %s") % [name, deed]
		"bring":
			fight = tr("Hand over %s in %s") % [deed, town_name]
		"hunt":
			fight = tr("Hunt down %s") % name.to_lower()
		"bounty":
			fight = tr("Kill %s") % deed
		"lair":
			fight = tr("Destroy the %s") % name.to_lower()
		"stolen":
			fight = tr("Take back %s from %s") % [deed, name]
			finish = tr("Carry it to %s and collect %d gold") % [town_name, reward]
		"rescue":
			fight = tr("Free the people held by %s") % Game.target_phrase(c)
			finish = tr("Bring them home to %s and collect %d gold") % [town_name, reward]
		"defense":
			fight = tr("Beat %s before they reach %s on day %d") % [name, town_name, int(c.get("due_day", Game.day()))]
		"cargo":
			fight = tr("Reach %s with %s") % [name, str(c.get("client_name", ""))]
			finish = tr("Collect %d gold on arrival") % reward
		"caravan", "escort":
			fight = tr("Reach %s with %s alive") % [name, str(c.get("client_name", ""))]
			var guards: Array = c.get("guards", [])
			fight_detail = UIStyle.wrapped_label(tr("Guards still with them: %d of %d") % [guards.size(), int(c.get("guard_count", guards.size()))], 13, UIStyle.MUTED)
			finish = tr("Collect %d gold on arrival") % reward
	col.add_child(_step(Step.DONE if done else Step.NOW, fight, fight_detail))
	col.add_child(_step(Step.NOW if done else Step.LATER, finish, null))
	return col


## One line of the progress list: a diamond (filled once done), the text and an optional detail.
func _step(state: int, text: String, detail: Control) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var color: Color = UIStyle.GOLD if state != Step.LATER else LATER_COLOR
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(16, 20)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(func():
		var m := mark.size / 2.0
		var pts := PackedVector2Array([m + Vector2(0, -7), m + Vector2(7, 0), m + Vector2(0, 7), m + Vector2(-7, 0)])
		if state == Step.DONE:
			mark.draw_colored_polygon(pts, color)
		pts.append(pts[0])
		mark.draw_polyline(pts, color, 2.0, true))
	row.add_child(mark)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var text_color: Color = UIStyle.TEXT if state == Step.NOW else (UIStyle.MUTED if state == Step.DONE else LATER_COLOR)
	lines.add_child(UIStyle.wrapped_label(text, 15, text_color))
	if detail != null:
		lines.add_child(detail)
	row.add_child(lines)
	return row


# ------------------------------------------------------------------ no contract

func _build_no_contract() -> void:
	var text := UIStyle.wrapped_label(tr("The company has no contract. Every village, town, city and castle posts work on its contract board: visit one to take a contract."), 15, UIStyle.TEXT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(text)
	var near := Game.nearest_town(Game.world.player_pos)
	if near != null:
		var card := _giver_card(near, near.display_name, tr("Nearest settlement"), false)
		add_child(card)


# ------------------------------------------------------------------ pieces

func _card() -> PanelContainer:
	var card := PanelContainer.new()
	var box := UIStyle.box(CARD_BG, CARD_BORDER, 2)
	box.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", box)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return card


func _card_column(card: PanelContainer, heading: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	card.add_child(col)
	col.add_child(UIStyle.header(heading, 15))
	return col


## Pushes what comes after it to the bottom of the card (so cards side by side line up).
func _fill(col: VBoxContainer) -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)


func _map_button(pos: Vector2, what: String) -> Button:
	var b := UIStyle.small_button(tr("Show on map"), 170)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.tooltip_text = tr("Closes this window and moves the map there (C: back to the company).")
	b.pressed.connect(func(): show_on_map.emit(pos, what))
	return b
