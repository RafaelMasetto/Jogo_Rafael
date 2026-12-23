class_name WatchView
extends VBoxContainer
## The night watch's window (step 36d; T, or the button beside Camp): who of the company watches the camp at night, the freshest by
## themselves or whom the captain picks, and how likely they are to see a band coming. Lives inside the world map window (see
## WorldHUD.show_watch).

signal closed

const PANEL_SIZE := Vector2(720, 0)
## The bands the chance is told for: one that is neither better nor worse at it, and the others by what they change.
const BANDS := ["bandits", "goblins", "orcs"]


func _init() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.title(tr("The night watch"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.tooltip_text = tr("A band that reaches the camp between 21:00 and 5:00 is seen by the watch, or finds the company asleep. Whoever watches heals nothing that night, and until the next evening begins battles with a tenth of their fatigue spent. An inn needs no watch.")
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(title)
	var watch := Game.watchers()
	var need := NightWatch.quarter(Game.company.size())
	var intro := UIStyle.wrapped_label((tr("The company chooses: the freshest keep watch, %d of %d.") if Game.watch_auto else tr("You chose who keeps watch. One in four is enough: %d of %d.")) \
		% [need, Game.company.size()], 14, UIStyle.MUTED)
	intro.name = "WatchIntro"
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(intro)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	add_child(grid)
	var ground := str(Game.where_now()["ground"])
	for m in Game.company:
		grid.add_child(_row(m, watch.has(m), ground))
	# The chance here, by band.
	var o := NightWatch.odds(Game.where_now(), BANDS[0], watch, Game.company.size())
	var parts: Array = []
	for f in BANDS:
		parts.append(tr("%s %d%%") % [GameData.faction_name(f), int(NightWatch.odds(Game.where_now(), f, watch, Game.company.size())["chance"])])
	var chance := UIStyle.wrapped_label(tr("The chance to see a band coming, camped here: %s.") % ", ".join(parts), 15, UIStyle.GOLD if not watch.is_empty() else UIStyle.BAD)
	chance.name = "WatchChance"
	chance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chance.tooltip_text = NightWatch.tip(o)
	chance.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(chance)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var auto := UIStyle.button(tr("The freshest, every night"), 260)
	auto.name = "WatchAuto"
	auto.disabled = Game.watch_auto
	auto.tooltip_text = tr("Leaves it to the company again: each night whoever watched longest ago, then the healthiest, never the injured if it can be helped.")
	auto.pressed.connect(func():
		Game.leave_watch_to_company()
		_rebuild())
	UIStyle.deed(auto)
	row.add_child(auto)
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.pressed.connect(func(): closed.emit())
	row.add_child(close)


## A fighter's button: pressed, they watch.
func _row(m: Combatant, on: bool, ground: String) -> Button:
	var eyes := Ambush.eyes([m], ground)
	var mark := "★ " if not eyes.is_empty() else ""
	var b := UIStyle.button("%s%s  ·  %s" % [mark, m.display_name, tr("on watch") if on else tr("sleeps")], 345)
	b.toggle_mode = true
	b.set_pressed_no_signal(on)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	var lines: Array = ["%s, %s" % [m.display_name, m.background_name()], tr("Health: %d / %d") % [m.hp, m.max_hp]]
	if not m.injuries.is_empty():
		lines.append(tr("Injured: a night on watch heals nothing."))
	if not eyes.is_empty():
		lines.append(tr("Good eyes (%s): +%d%% to see a band coming.") % [eyes[0][1], NightWatch.EYE])
	if m.tired_until > Game.time_days:
		lines.append(tr("Kept watch last night: begins battles with a tenth of their fatigue spent until 21:00."))
	lines.append(tr("Click: they sleep tonight.") if on else tr("Click: they keep watch."))
	b.tooltip_text = "\n".join(lines)
	b.pressed.connect(func():
		Game.set_on_watch(m, not on)
		_rebuild())
	UIStyle.deed(b)
	return b
