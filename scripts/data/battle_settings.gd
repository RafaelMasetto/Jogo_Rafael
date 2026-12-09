class_name BattleSettings
extends RefCounted
## How battles play, kept in user://settings.cfg (section "battle"), apart from the saves.

const SECTION := "battle"

## When the acting man has nothing left to do (no move, no blow, no ability), his turn ends by itself.
## Off: he waits for Space (or the End turn button).
static var auto_end_turn := true


## At startup (Game._ready).
static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Loc.SETTINGS_PATH) == OK:
		auto_end_turn = bool(cfg.get_value(SECTION, "auto_end_turn", auto_end_turn))


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Loc.SETTINGS_PATH)  # keeps the language, the display and any other setting
	cfg.set_value(SECTION, "auto_end_turn", auto_end_turn)
	cfg.save(Loc.SETTINGS_PATH)


static func set_auto_end_turn(value: bool) -> void:
	auto_end_turn = value
	save()
