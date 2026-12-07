class_name SaveSlotsList
extends VBoxContainer
## Lista dos espaços de save, usada no menu principal, no menu de pausa e no fim de jogo.
##   mode "load": mostra também o automático; botão "Carregar".
##   mode "save": só os espaços manuais; botão "Salvar aqui" ou "Sobrescrever".

signal slot_chosen(slot: String)
signal closed


## Tamanho da janela que cabe a lista (o modo "load" tem um espaço a mais).
static func panel_size(mode: String) -> Vector2:
	return Vector2(660, 500 if mode == "load" else 420)


func _init(mode: String, status := "") -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var title := UIStyle.label("Carregar jogo" if mode == "load" else "Salvar jogo", 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var note := UIStyle.label(status, 14, UIStyle.GOLD)
	if status == "":
		note.text = "O espaço automático é atualizado sozinho." if mode == "load" else "Escolha onde guardar a campanha."
		note.add_theme_color_override("font_color", UIStyle.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(note)

	var slots: Array = SaveSystem.all_slots() if mode == "load" else SaveSystem.MANUAL_SLOTS
	for slot in slots:
		add_child(_slot_row(slot, mode))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	var back := UIStyle.button("Voltar  [Esc]", 200)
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
		info.add_child(UIStyle.label("Vazio", 14, UIStyle.MUTED))
	else:
		info.add_child(UIStyle.label(str(meta.get("summary", "")), 14))
		var detail := "Salvo em %s" % meta.get("saved_text", "?")
		if str(meta.get("leader", "")) != "":
			detail += " · líder: %s" % meta["leader"]
		info.add_child(UIStyle.label(detail, 12, UIStyle.MUTED))
	row.add_child(info)

	var text := "Carregar"
	if mode == "save":
		text = "Salvar aqui" if meta.is_empty() else "Sobrescrever"
	var button := UIStyle.button(text, 150)
	button.disabled = mode == "load" and meta.is_empty()
	button.pressed.connect(func(): slot_chosen.emit(slot))
	row.add_child(button)
	return panel
