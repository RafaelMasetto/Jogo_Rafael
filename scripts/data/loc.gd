class_name Loc
extends RefCounted
## Languages the players can choose.
##
## The game is written in English. Every text shown to players goes through tr() (in methods)
## or Loc.t() (in static functions); the translations live in locale/<language>.po
## (gettext files: msgid = the English text, msgstr = the translation).
## Data tables (item names, classes, skills...) stay in English and are translated where
## they are shown (GameData.item_name(), skill_name()...).
##
## The chosen language is kept in user://settings.cfg, apart from the saves.
## tests/translation_test.tscn lists every English text that has no translation yet.

const LANGUAGES := ["en", "pt_BR"]
const LANGUAGE_NAMES := {"en": "English", "pt_BR": "Português (Brasil)"}
const SETTINGS_PATH := "user://settings.cfg"
## The .po context of a woman's form of a text (see tg()).
const FEMALE := "female"


## The text in the current language (the English text itself if there is no translation).
static func t(text: String, context := "") -> String:
	if text == "":
		return ""  # the empty msgid is the .po file's header
	return String(TranslationServer.translate(text, context))


## A text about one person, in their grammatical gender: languages like Portuguese say "Lanceira",
## "Abalada", "a Ruiva" for a woman. The woman's form is the .po entry with msgctxt "female";
## without one, the plain translation is used (and in English the text itself).
static func tg(text: String, female: bool) -> String:
	if female and text != "":
		var form := String(TranslationServer.translate(text, FEMALE))
		if form != text:
			return form
	return t(text)


## Singular or plural, in the current language: Loc.tn("%d day", "%d days", n) % n
static func tn(singular: String, plural: String, n: int, context := "") -> String:
	return String(TranslationServer.translate_plural(singular, plural, n, context))


## A small number with a decimal only if it has one, the language's way: 2, 1.5 (in Portuguese 1,5).
static func decimal(value: float) -> String:
	var text := str(snappedf(value, 0.1)).trim_suffix(".0")
	return text.replace(".", ",") if language() == "pt_BR" else text


## Current language code ("en" or "pt_BR").
static func language() -> String:
	var locale := TranslationServer.get_locale()
	for code in LANGUAGES:
		if locale == code or locale.begins_with(code + "_"):
			return code
	return "pt_BR" if locale.begins_with("pt") else "en"


## Switches the language now. save = also remember it for the next time the game opens.
static func set_language(code: String, save := true) -> void:
	if not LANGUAGES.has(code):
		code = "en"
	TranslationServer.set_locale(code)
	if save:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)  # keeps any other setting already there
		cfg.set_value("game", "language", code)
		cfg.save(SETTINGS_PATH)


## At startup: the saved language or, the first time, the computer's language.
static func load_language() -> void:
	var cfg := ConfigFile.new()
	var code := default_language()
	if cfg.load(SETTINGS_PATH) == OK:
		code = str(cfg.get_value("game", "language", code))
	set_language(code, false)


static func default_language() -> String:
	return "pt_BR" if OS.get_locale_language() == "pt" else "en"
