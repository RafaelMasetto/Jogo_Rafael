class_name SaveSlotsList
extends VBoxContainer
## List of save slots, used in the main menu, the pause menu and the game over screen.
##   mode "load": also shows the autosave; "Load" button.
##   mode "save": manual slots only; "Save here" or "Overwrite" button.

signal slot_chosen(slot: String)
signal closed


## Size of the window that fits the list ("load" mode has one extra slot).
static func panel_size(mode: String) -> Vector2:
	return Vector2(660, 500 if mode == "load" else 420)


func _init(mode: String, status := "") -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var title := UIStyle.label(tr("Load game") if mode == "load" else tr("Save game"), 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var note := UIStyle.label(status, 14, UIStyle.GOLD)
	if status == "":
		note.text = tr("The autosave updates on its own.") if mode == "load" else tr("Choose where to save the campaign.")
		note.add_theme_color_override("font_color", UIStyle.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(note)

	var slots: Array = SaveSystem.all_slots() if mode == "load" else SaveSystem.MANUAL_SLOTS
	for slot in slots:
		add_child(_slot_row(slot, mode))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	var back := UIStyle.button(tr("Back  [Esc]"), 200)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): closed.emit())
	add_child(back)


func _slot_row(slot: String, mode: String) -> Control:
	var meta := SaveSystem.info(slot)
	var panel := PanelContainer.new()
	var style := UIStyle.box(Color(0.1, 0.08, 0.06), Color(0.35, 0.27, 0.19), 2)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	info.add_child(UIStyle.label(SaveSystem.slot_label(slot), 16, UIStyle.GOLD))
	if meta.is_empty():
		info.add_child(UIStyle.label(tr("Empty"), 14, UIStyle.MUTED))
	else:
		info.add_child(UIStyle.wrapped_label(SaveSystem.summary(meta), 14, UIStyle.TEXT))
		var detail := tr("Saved on %s") % meta.get("saved_text", "?")
		if str(meta.get("leader", "")) != "":
			detail += tr(" · leader: %s") % meta["leader"]
		info.add_child(UIStyle.wrapped_label(detail, 13, UIStyle.MUTED))
	row.add_child(info)

	var text := tr("Load")
	if mode == "save":
		text = tr("Save here") if meta.is_empty() else tr("Overwrite")
	var button := UIStyle.button(text, 150)
	button.disabled = mode == "load" and meta.is_empty()
	button.pressed.connect(func(): slot_chosen.emit(slot))
	row.add_child(button)
	return panel
