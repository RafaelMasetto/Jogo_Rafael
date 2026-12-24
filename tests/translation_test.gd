extends Node
## Every English text players can see has a translation in each locale/<language>.po file,
## with the same placeholders (%d, %s, %%, {race}...).
##
## Texts are found in two places:
## - tr("...") and Loc.t("...") literals in the scripts;
## - the data tables, whose texts are translated where they are shown (item names, classes,
##   skills, races, factions...).
## A missing text is printed in .po format, ready to paste into the file and translate.
## Texts about one person (titles, epithets, race adjectives, morale, Loc.tg lines) also need a woman's
## form: an entry with msgctxt "female" (see Loc.tg).
## Run: godot --headless --path . res://tests/translation_test.tscn

const LOCALES := ["pt_BR"]
## tr("..."), Loc.t("..."), Loc.tg("...", ...) and Loc.tn("...", ...): the first string literal is the msgid.
const CALL_PATTERN := "(?:\\btr|\\bLoc\\.t[gn]?)\\(\\s*\"((?:[^\"\\\\]|\\\\.)*)\""
## Loc.tg("...", ...): a line about one person, which also needs a woman's form.
const GENDERED_PATTERN := "\\bLoc\\.tg\\(\\s*\"((?:[^\"\\\\]|\\\\.)*)\""
## %d, %s, %5.1f, %02d, %% and {named} placeholders (GDScript has no space flag: "10% more" is plain text).
const PERCENT_PATTERN := "%(?:%|[-+0]*[0-9]*(?:\\.[0-9]+)?[sdifxXoc])"
const NAMED_PATTERN := "\\{[a-z_]+\\}"

var _checks := 0
var _failures: Array = []


func _ready() -> void:
	Loc.set_language("en", false)
	var texts := {}  # msgid -> where it was found
	var female := {}  # msgid -> where it was found: texts that need a woman's form too
	_scan_scripts("res://scripts", texts, female)
	_add_data_texts(texts, female)
	_check(texts.size() > 300, "found only %d texts: the scan is broken" % texts.size())
	for locale in LOCALES:
		_test_locale(locale, texts, female)
	_test_switching()
	_test_glossary()
	if _failures.is_empty():
		print("TRANSLATION TEST: PASSED (%d checks, %d texts)" % [_checks, texts.size()])
	else:
		for f in _failures:
			print("FAIL: ", f)
		print("TRANSLATION TEST: FAILED (%d of %d checks)" % [_failures.size(), _checks])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _test_locale(locale: String, texts: Dictionary, female: Dictionary) -> void:
	var path := "res://locale/%s.po" % locale
	var po = load(path)
	_check(po is Translation, "%s does not load as a Translation" % path)
	if not po is Translation:
		return
	var translation: Translation = po
	_check(translation.locale == locale, "%s says its language is %s" % [path, translation.locale])
	var missing: Array = []
	for msgid in texts:
		var msgstr := String(translation.get_message(msgid))
		_checks += 1
		if msgstr == "":
			missing.append(msgid)
			continue
		_check(_percent_placeholders(msgid) == _percent_placeholders(msgstr),
			"%s: the %%-placeholders differ (same ones, same order)\n  %s\n  %s" % [locale, msgid, msgstr])
		_check(_named_placeholders(msgid) == _named_placeholders(msgstr),
			"%s: the {named} placeholders differ\n  %s\n  %s" % [locale, msgid, msgstr])
	if not missing.is_empty():
		_failures.append("%s: %d texts have no translation (printed below in .po format)" % [locale, missing.size()])
		print("\n# ---- missing in %s: paste these at the end of the file and translate them" % path)
		for msgid in missing:
			var where: String = texts[msgid]
			var comment := "#: " + where.get_slice(":", 0) if where.begins_with("scripts/") else "#. data table: " + where
			print("\n%s\nmsgid %s\nmsgstr \"\"" % [comment, _po_quote(msgid)])
		print("")
	# Women's forms ("Lanceira", "a Ruiva", "Abalada").
	var missing_female: Array = []
	for msgid in female:
		var form := String(translation.get_message(msgid, Loc.FEMALE))
		_checks += 1
		if form == "":
			missing_female.append(msgid)
			continue
		_check(_percent_placeholders(msgid) == _percent_placeholders(form),
			"%s: the woman's form has other %%-placeholders\n  %s\n  %s" % [locale, msgid, form])
	if not missing_female.is_empty():
		_failures.append("%s: %d texts have no woman's form (printed below in .po format)" % [locale, missing_female.size()])
		print("\n# ---- missing women's forms in %s: paste these at the end of the file and translate them" % path)
		for msgid in missing_female:
			print("\n#. %s\nmsgctxt \"%s\"\nmsgid %s\nmsgstr \"\"" % [female[msgid], Loc.FEMALE, _po_quote(msgid)])
		print("")
	# Entries no script uses any more: only a warning, they do no harm.
	var unused: Array = []
	for msgid in translation.get_message_list():
		# (a woman's form is listed as "female" + char(4) + the msgid: checked above)
		if msgid != "" and not texts.has(msgid) and not msgid.contains(char(4)):
			unused.append(msgid)
	if not unused.is_empty():
		print("NOTE: %s has %d entries no script uses any more: %s" % [path, unused.size(), ", ".join(unused.map(_po_quote))])


## The language switch: tr() and Loc.t() follow it at once.
func _test_switching() -> void:
	Loc.set_language("pt_BR", false)
	_check(Loc.language() == "pt_BR", "set_language(pt_BR) did not switch: %s" % Loc.language())
	_check(Loc.t("Options") == "Opções", "Loc.t in pt_BR gave %s" % Loc.t("Options"))
	_check(tr("Options") == "Opções", "tr in pt_BR gave %s" % tr("Options"))
	_check(GameData.item_name("sword") != str(GameData.item("sword")["name"]), "item names are not translated")
	_check(Loc.t("") == "", "the empty text must stay empty, not become the .po header")
	_check(Loc.tg("the Red", true) == "a Ruiva", "a woman's epithet in pt_BR gave %s" % Loc.tg("the Red", true))
	_check(Loc.tg("the Red", false) == "o Ruivo", "a man's epithet in pt_BR gave %s" % Loc.tg("the Red", false))
	_check(Loc.tg("Options", true) == "Opções", "a text with no woman's form must fall back to the plain translation")
	Loc.set_language("en", false)
	_check(Loc.tg("Shaken", true) == "Shaken", "in English a woman's form is the text itself: %s" % Loc.tg("Shaken", true))
	_check(Loc.t("Options") == "Options", "back in English Loc.t gave %s" % Loc.t("Options"))
	Loc.set_language("xx", false)
	_check(Loc.language() == "en", "an unknown language must fall back to English")
	Loc.set_language("en", false)


## Step 21a: one text per term, its names in both languages, and terms made hoverable in rich text.
func _test_glossary() -> void:
	Loc.set_language("en", false)
	var ok := true
	for id in Glossary.TERMS:
		var tip := Glossary.tip(id)
		if not tip.begins_with(Glossary.term_name(id) + ":") or tip.contains("%d") or tip.contains("%s"):
			ok = false
			print("  glossary: ", id, ": ", tip.substr(0, 60))
	_check(ok, "every glossary tip starts with its term's name and has its numbers filled in")
	_check(Glossary.tip("injury").contains("%d%%" % roundi(GameData.INJURY_CHANCE_LOW * 100)), "the injuries' tip carries the chance")
	_check(BattleHUD.injuries_tip() == Glossary.tip("injury") and BattleHUD.scars_tip() == Glossary.tip("scar"),
		"the injuries' and scars' tooltips are the glossary's")
	_check(Mood.tooltip(60).contains(Loc.t(str(Glossary.TERMS["mood"]["lines"][1]))), "the mood's tooltip uses the glossary's text")
	var hud := BattleHUD.new()
	_check(hud._stat_entries().all(func(e): return e.size() > 2 and Glossary.TERMS.has(str(e[2]))),
		"every stat of the battle panel and sheet has its glossary term")
	hud.free()
	for stat in GameData.STAT_NAMES:
		_check(Glossary.TERMS.has(stat) and Glossary.term_name(stat) == Loc.t(str(GameData.STAT_NAMES[stat])),
			"the stat %s has its glossary term, under the sheet's name" % stat)
	# Linking: the first appearance, a whole word, never inside a tag or a name's link.
	var line := Glossary.linked("Resolve holds. Resolve again.")
	_check(line.begins_with("[hint=") and line.count("[hint=") == 1 and line.ends_with("[/hint] holds. Resolve again."),
		"the first Resolve becomes hoverable, once: %s" % line.substr(0, 40))
	_check(Glossary.linked("Aimed shot") == "Aimed shot", "a word that only begins with a term stays as it is")
	_check(Glossary.linked("[url=unit:5]Aim[/url] shoots") == "[url=unit:5]Aim[/url] shoots", "a name's link is left alone")
	_check(Glossary.linked("Ranged Def. 30").begins_with("[hint="), "a term with a dot")
	var two := Glossary.linked("Morale and Resolve")
	_check(two.count("[hint=") == 2 and two.count("[/hint]") == 2, "two terms in a line, each its own hint")
	var rich := UIStyle.term_text("•  Glory: +2")
	_check(rich.text.contains("[hint=") and rich.bbcode_enabled, "an event's change line: Glory hoverable")
	var bracket := UIStyle.term_text("a [b] here")
	_check(bracket.get_parsed_text() == "a [b] here", "a bracket in a plain line stays text: %s" % bracket.get_parsed_text())
	rich.free()
	bracket.free()
	Loc.set_language("pt_BR", false)
	_check(Glossary.term_name("resolve") == "Determinação" and Glossary.tip("resolve").begins_with("Determinação:"), "the terms in Portuguese")
	_check(Glossary.linked("Teste de Determinação").contains("]Determinação[/hint]"), "Portuguese terms are linked by their Portuguese name")
	Loc.set_language("en", false)

# ------------------------------------------------------------------ gathering the texts

func _scan_scripts(dir_path: String, texts: Dictionary, female: Dictionary) -> void:
	var regex := RegEx.create_from_string(CALL_PATTERN)
	var gendered := RegEx.create_from_string(GENDERED_PATTERN)
	var dir := DirAccess.open(dir_path)
	for sub in dir.get_directories():
		_scan_scripts(dir_path.path_join(sub), texts, female)
	for file_name in dir.get_files():
		if file_name.get_extension() != "gd":
			continue
		var path := dir_path.path_join(file_name)
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			if lines[i].strip_edges().begins_with("#"):
				continue
			for m in regex.search_all(lines[i]):
				_add(texts, _unescape(m.get_string(1)), "%s:%d" % [path.trim_prefix("res://"), i + 1])
			for m in gendered.search_all(lines[i]):
				_add(female, _unescape(m.get_string(1)), "%s:%d" % [path.trim_prefix("res://"), i + 1])


## Texts kept in English in the data tables and translated where they are shown.
func _add_data_texts(texts: Dictionary, female: Dictionary) -> void:
	for table in [GameData.WEAPONS, GameData.ARMORS]:
		for id in table:
			_add(texts, str(table[id].get("name", "")), "item " + id)
			_add(texts, str(table[id].get("desc", "")), "item " + id)
			_add(texts, str(table[id].get("story", "")), "item " + id)  # step 23c: the named pieces' stories
	for id in GameData.KITS:
		var c: Dictionary = GameData.KITS[id]
		for key in ["title", "plural", "desc"]:
			_add(texts, str(c.get(key, "")), "class " + id)
		# Classes whose people can be women: their title in a woman's form.
		if float(GameData.race(str(c.get("race", "human"))).get("female_share", 0.0)) > 0.0:
			_add(female, str(c.get("title_female", c["title"])), "class " + id)
	for id in GameData.BACKGROUNDS:
		var b: Dictionary = GameData.BACKGROUNDS[id]
		for key in ["name", "plural", "desc", "perk"]:
			_add(texts, str(b.get(key, "")), "background " + id)
		# Anyone can be a woman: every background needs a woman's form.
		_add(female, str(b.get("name_female", b["name"])), "background " + id)
	for stat in GameData.PRACTICE_FROM:
		for text in GameData.PRACTICE_FROM[stat]:
			_add(texts, str(text), "practice " + stat)
	for id in GameData.FACTIONS:
		_add(texts, str(GameData.FACTIONS[id].get("name", "")), "faction " + id)
		_add(texts, str(GameData.FACTIONS[id].get("band", "")), "faction " + id)
		for band in GameData.FACTIONS[id].get("bands", []):  # step 33g
			_add(texts, str(band), "warband of " + id)
	for id in GameData.BEAST_LOOK_NAMES:
		_add(texts, str(GameData.BEAST_LOOK_NAMES[id]), "beast " + id)
	for entry in GameData.SIZE_WORDS:
		_add(texts, str(entry[1]), "how many enemies (GameData.SIZE_WORDS)")
	for group in Tips.GROUPS:
		_add(texts, str(Tips.GROUPS[group]), "tips' group " + group)
	for id in Tips.TIPS:  # step 39a
		_add(texts, str(Tips.TIPS[id]["title"]), "tip " + id)
		_add(texts, str(Tips.TIPS[id]["text"]), "tip " + id)
	for id in ContractTypes.TYPES:
		_add(texts, str(ContractTypes.TYPES[id]["name"]), "contract type " + id)
		_add(texts, str(ContractTypes.TYPES[id]["desc"]), "contract type " + id)
	for treasure in ContractTypes.TREASURES:
		_add(texts, str(treasure), "stolen treasure (ContractTypes.TREASURES)")
	for cargo in ContractTypes.CARGOES:
		_add(texts, str(cargo), "valuable cargo (ContractTypes.CARGOES)")
	for entry in Reputation.LEVELS:
		_add(texts, str(entry[1]), "standing (Reputation.LEVELS)")
	for entry in GameData.ARMOR_CONDITIONS:
		_add(texts, str(entry[2]), "armor condition (GameData.ARMOR_CONDITIONS)")  # step 33b-1
	for grade in GameData.GRADE_NAMES:
		_add(texts, str(GameData.GRADE_NAMES[grade]), "grade (GameData.GRADE_NAMES)")  # step 33a
	for kind in GameData.ARMOR_KIND_NAMES:
		_add(texts, str(GameData.ARMOR_KIND_NAMES[kind]), "armor kind (GameData.ARMOR_KIND_NAMES)")  # step 33e
	for entry in Glory.TIERS:
		_add(texts, str(entry[1]), "Glory tier (Glory.TIERS)")
	for entry in Mood.LEVELS:
		_add(texts, str(entry[1]), "mood (Mood.LEVELS)")
	for text in Events.all_texts():
		_add(texts, str(text), "event (Events.EVENTS)")
	for text in Givers.all_texts():  # step 28a
		_add(texts, str(text), "contract giver (Givers)")
	for text in Deal.all_texts():  # step 28c
		_add(texts, str(text), "the negotiation table (Deal)")
	for text in Supplies.all_texts():  # step 30a
		_add(texts, str(text), "supplies (Supplies)")
	for text in Trade.all_texts() + Facilities.all_texts() + Attachments.all_texts() + Gifts.all_texts() + Goods.all_texts():  # steps 32a, 32d and 32f
		_add(texts, str(text), "wares and attachments (Trade, Attachments)")
	for id in Pets.WILD_TEXTS:  # step 43d
		_add(texts, str(Pets.WILD_TEXTS[id]), "a tamed beast's actions (Pets.WILD_TEXTS)")
	for text in Seasons.all_texts():  # step 31a
		_add(texts, str(text), "the seasons (Seasons)")
	for text in Givers.gendered_texts():  # a giver's role and personality: a woman's form too
		_add(texts, str(text), "contract giver (Givers)")
		_add(female, str(text), "contract giver (Givers)")
	for id in GameData.RACES:
		var r: Dictionary = GameData.RACES[id]
		for key in ["name", "plural", "adjective"]:
			_add(texts, str(r.get(key, "")), "race " + id)
		for epithet in r.get("epithets", []):
			_add(texts, str(epithet), "race %s epithet" % id)
		if float(r.get("female_share", 0.0)) > 0.0:
			_add(female, str(r.get("adjective", "")), "race " + id)
			for epithet in r.get("female_epithets", []):
				_add(female, str(epithet), "race %s woman's epithet" % id)
	for epithet in GameData.EPITHETS:
		_add(texts, str(epithet), "epithet")
	for epithet in GameData.FEMALE_EPITHETS:
		_add(female, str(epithet), "woman's epithet")
	for id in GameData.TRAITS:
		_add(texts, str(GameData.TRAITS[id]["name"]), "trait " + id)
		for key in ["desc", "gift", "cost"]:  # step 22a: common traits have two sides
			if GameData.TRAITS[id].has(key):
				_add(texts, str(GameData.TRAITS[id][key]), "trait " + id)
	for stat in GameData.LEVEL_UP_STATS:
		_add(texts, str(stat[1]), "level-up stat " + str(stat[0]))
	for id in GameData.SKILLS:
		_add(texts, str(GameData.SKILLS[id]["name"]), "skill " + id)
		_add(texts, str(GameData.SKILLS[id]["desc"]), "skill " + id)
	for id in GameData.SKILL_BRANCHES:
		_add(texts, str(GameData.SKILL_BRANCHES[id]["name"]), "skill branch " + id)
		_add(texts, str(GameData.SKILL_BRANCHES[id]["hint"]), "skill branch " + id)
	for id in GameData.SKILL_GROUPS:
		_add(texts, str(GameData.SKILL_GROUPS[id]), "skill group " + id)
	for id in GameData.WEAPON_FAMILIES:
		_add(texts, str(GameData.WEAPON_FAMILIES[id]), "weapon type " + id)
	for id in GameData.ACTIONS:  # step 17a
		_add(texts, str(GameData.ACTIONS[id]["name"]), "action " + id)
		_add(texts, str(GameData.ACTIONS[id]["short"]), "action " + id)
	for id in GameData.INJURIES:
		_add(texts, str(GameData.INJURIES[id]["name"]), "injury " + id)
	for id in GameData.STAT_NAMES:
		_add(texts, str(GameData.STAT_NAMES[id]), "stat " + id)
	for word in Events.WHO_WORDS.values():  # step 21e
		_add(texts, str(word), "event choice tooltip")
	for id in WorldSettings.PRESET_DESCS:
		_add(texts, str(WorldSettings.PRESET_DESCS[id]), "world preset " + id)
	for id in WorldSettings.FIELD_DESCS:
		_add(texts, str(WorldSettings.FIELD_DESCS[id]), "world setting " + id)
	for id in Glossary.TERMS:  # step 21a
		_add(texts, str(Glossary.TERMS[id]["name"]), "glossary term " + id)
		for line in Glossary.TERMS[id]["lines"]:
			_add(texts, str(line), "glossary tip " + id)
	for name in GameData.MORALE_NAMES:
		_add(texts, str(name), "morale")
		_add(female, str(name), "morale")
	for id in GameData.SLOT_NAMES:
		_add(texts, str(GameData.SLOT_NAMES[id]), "gear slot " + id)
	for id in WorldSettings.PRESETS:
		_add(texts, str(WorldSettings.PRESETS[id]["name"]), "world preset " + id)
	for id in WorldSettings.SIZE_NAMES:
		_add(texts, str(WorldSettings.SIZE_NAMES[id]), "world size " + id)
	for name in WorldSettings.DENSITY_NAMES:
		_add(texts, str(name), "world density")
	for id in Lair.KINDS:
		_add(texts, str(Lair.KINDS[id]["name"]), "lair " + id)
	for id in Town.KIND_NAMES:
		_add(texts, str(Town.KIND_NAMES[id]), "settlement kind " + id)
	for name in EnemyParty.TIER_NAMES:
		_add(texts, str(name), "warband strength")
	for name in WorldState.REGION_NAMES:
		_add(texts, str(name), "region")


func _add(texts: Dictionary, text: String, where: String) -> void:
	if text != "" and not texts.has(text):
		texts[text] = where


# ------------------------------------------------------------------ helpers

static func _percent_placeholders(text: String) -> Array:
	return RegEx.create_from_string(PERCENT_PATTERN).search_all(text).map(func(m): return m.get_string())


static func _named_placeholders(text: String) -> Array:
	var names: Array = RegEx.create_from_string(NAMED_PATTERN).search_all(text).map(func(m): return m.get_string())
	names.sort()
	return names


## A GDScript string literal's body as the text it stands for.
static func _unescape(body: String) -> String:
	var out := ""
	var i := 0
	while i < body.length():
		var ch := body[i]
		if ch == "\\" and i + 1 < body.length():
			i += 1
			match body[i]:
				"n": out += "\n"
				"t": out += "\t"
				_: out += body[i]
		else:
			out += ch
		i += 1
	return out


## A text as a .po string: "...", with \n, \t, \" and \\ escaped.
static func _po_quote(text: String) -> String:
	return "\"%s\"" % text.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\t", "\\t")


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(message)
