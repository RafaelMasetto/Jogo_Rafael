class_name BattleSettings
extends RefCounted
## How battles play, kept in user://settings.cfg (section "battle"), apart from the saves.

const SECTION := "battle"

## The animation speeds Options offers.
const SPEEDS := [1.0, 2.0, 4.0]
## Holding Space while the enemies or allies act multiplies the speed by this much more.
const HURRY := 4.0

## When the acting man has nothing left to do (no move, no blow, no ability), his turn ends by itself.
## Off: he waits for Space (or the End turn button).
static var auto_end_turn := true
## How fast everything in a battle moves: 1, 2 or 4 (Engine.time_scale while a battle is on).
static var anim_speed := 1.0


## At startup (Game._ready).
static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Loc.SETTINGS_PATH) == OK:
		auto_end_turn = bool(cfg.get_value(SECTION, "auto_end_turn", auto_end_turn))
		var speed := float(cfg.get_value(SECTION, "anim_speed", anim_speed))
		anim_speed = speed if SPEEDS.has(speed) else 1.0


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Loc.SETTINGS_PATH)  # keeps the language, the display and any other setting
	cfg.set_value(SECTION, "auto_end_turn", auto_end_turn)
	cfg.set_value(SECTION, "anim_speed", anim_speed)
	cfg.save(Loc.SETTINGS_PATH)


static func set_auto_end_turn(value: bool) -> void:
	auto_end_turn = value
	save()


static func set_anim_speed(value: float) -> void:
	anim_speed = value
	save()
