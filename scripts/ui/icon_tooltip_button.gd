extends Button
## A button whose tooltip shows a painted icon beside its text (skills on the tree, battle abilities; see
## SkillIcons.give_tooltip_icon).

var tip_icon: Texture2D
var tip_tier := 0


func _make_custom_tooltip(for_text: String) -> Object:
	if tip_icon == null or for_text == "":
		return null
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var icon := SkillIcons.icon_rect(tip_icon, SkillIcons.SIZE, tip_tier)
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	var text := Label.new()
	text.theme_type_variation = "TooltipLabel"
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIStyle.set_tooltip_text(text, for_text)
	row.add_child(text)
	return row
