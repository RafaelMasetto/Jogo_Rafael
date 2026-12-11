class_name AwayList
## The members away for a while (Game.away, step 15c), listed under the Company screen's roster: who, why, and
## when they are expected back. They are not in the company, so their rows are not buttons; each has a tooltip.

## Why someone is away -> a short line for the list (Events "leave" effects: the reason word).
const REASONS := {
	"held": "Held by the watch",
	"harvest": "Home for the harvest",
	"married": "Gone to be married",
	"training": "Training with a swordmaster",
	"hunt": "Riding with the Wild Hunt",
}
## Reasons whose return the company cannot guess (the Hunt keeps no calendar).
const NO_DATE := ["hunt"]


## The list's heading and rows, or null when nobody is away.
static func build() -> Control:
	if Game.away.is_empty():
		return null
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var head := UIStyle.label(Loc.t("Away (%d)") % Game.away.size(), 14, UIStyle.MUTED)
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	head.tooltip_text = Loc.t("Members away for a while: they keep their gear, level and skills, and are not paid. They rejoin on their day if the company has room (at most %d).") % Game.MAX_COMPANY
	box.add_child(head)
	for a in Game.away:
		box.add_child(_row(a))
	return box


## When someone away is expected back, as the list says it.
static func when_text(a: Dictionary) -> String:
	if NO_DATE.has(str(a.get("why", ""))):
		return Loc.t("nobody knows when")
	if bool(a.get("due", false)):
		return Loc.t("due back any day")
	var left := int(a["back"]) - Game.day()
	if left <= 0:
		return Loc.t("waiting for room") if Game.company.size() >= Game.MAX_COMPANY else Loc.t("due back any day")
	if left == 1:
		return Loc.t("back tomorrow")
	return Loc.t("back in %d days") % left


## The reason as the list says it (the word itself for one with no line yet).
static func reason_text(why: String) -> String:
	return Loc.t(REASONS[why]) if REASONS.has(why) else why


## The tooltip of a row: why, since when, when back, and what happens then.
static func tooltip(a: Dictionary) -> String:
	var m: Combatant = a["member"]
	var lines := ["%s: %s" % [m.display_name, reason_text(str(a.get("why", "")))]]
	var gone := Game.day() - int(a.get("left", Game.day()))
	if gone <= 0:
		lines.append(Loc.t("Left today."))
	elif gone == 1:
		lines.append(Loc.t("Away since yesterday."))
	else:
		lines.append(Loc.t("Away for %d days.") % gone)
	if NO_DATE.has(str(a.get("why", ""))):
		lines.append(Loc.t("Nobody can say when, or whether, they come back."))
	elif bool(a.get("due", false)):
		lines.append(Loc.t("Their day has come: they turn up at a camp soon."))
	else:
		lines.append(Loc.t("Expected back on day %d.") % int(a["back"]))
	lines.append(Loc.t("Not paid while away; they come back with their gear, level and skills."))
	return "\n".join(lines)


static func _row(a: Dictionary) -> Control:
	var m: Combatant = a["member"]
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.16, 0.13, 0.10), Color(0.3, 0.25, 0.19), 1))
	panel.custom_minimum_size = Vector2(0, 58)
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.tooltip_text = tooltip(a)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	var pic := TextureRect.new()
	pic.texture = PixelArt.unit_texture(m, GameData.TEAM_PLAYER)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.custom_minimum_size = Vector2(28, 36)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.modulate = Color(1, 1, 1, 0.5)  # faded: not with the company
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", 0)
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_line := UIStyle.trimmed_label(m.display_name, 14, UIStyle.MUTED)
	name_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(name_line)
	# Why, then when: each on its own line, so neither is cut off in the narrow list.
	for text in [reason_text(str(a.get("why", ""))), when_text(a)]:
		var sub := UIStyle.trimmed_label(text, 13, UIStyle.MUTED)
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(sub)
	row.add_child(lines)
	panel.add_child(row)
	return panel
