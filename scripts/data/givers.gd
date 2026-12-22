class_name Givers
extends RefCounted
## The contract givers (step 28a, docs/negotiation.md): each settlement has one person who hands out its contracts, with
## a role by the kind of settlement, a name, a personality and a painted portrait. A settlement keeps its giver: coming
## back means the same face. Taking a contract opens a talk with them (the opening, Accept as offered or Decline), and
## collecting the pay another (the closing). The personality colours what they say now; the negotiation table (28c) will
## read it too.
##
## A giver (Town.giver): {"name", "female", "role", "personality"}. Texts are in English here and in Portuguese in
## locale/pt_BR.po; {giver} is the giver's name with their role, {settlement} the settlement, {deed} what the contract
## is about, {target} its target, {reward} and {days} its pay and time; {g:his|her} takes the giver's sex (in Portuguese
## {g:o|a}).

## Who hands out contracts, by the kind of settlement (a town has a guild master or a merchant).
const ROLES_BY_KIND := {"village": ["reeve"], "town": ["guild_master", "merchant"], "city": ["steward"], "castle": ["castellan"]}
## "name": the role's title (a woman's form in Portuguese, Loc.tg). "desc": the tooltip's line.
const ROLES := {
	"reeve": {"name": "Reeve", "desc": "The village's reeve: chosen by the villagers to keep the peace, gather the lord's dues and speak for them."},
	"guild_master": {"name": "Guild master", "desc": "The head of the town's guilds: the council's purse is in that hand."},
	"merchant": {"name": "Merchant", "desc": "The richest merchant in town, who speaks for the council when there is fighting to pay for."},
	"steward": {"name": "Steward", "desc": "The city's steward: the council's keeper of the treasury and the walls."},
	"castellan": {"name": "Castellan", "desc": "The castellan: keeps the castle and its lands for the noble house."},
}

## The personalities. "name" (a woman's form in Portuguese), "desc" (the tooltip's line), "greeting" (how the opening
## starts), "accept" (said when the contract is taken as offered), "paid" (said as the pay goes on the table).
const PERSONALITIES := {
	"stingy": {
		"name": "Stingy", "desc": "Counts every coin twice, and parts with each one as if it were a tooth.",
		"greeting": "{giver} counts a stack of coins twice before looking up, then sweeps them into a drawer that locks.",
		"accept": "\"Then it is agreed.\" {giver} writes the sum down, frowns at it, and writes it again a little smaller before catching your eye.",
		"paid": "{giver} sets the purse down one coin at a time, as if every one of them hurt. \"Every last crown. Count it, if you must.\"",
	},
	"proud": {
		"name": "Proud", "desc": "Expects to be treated as a great person, and takes any slight to heart.",
		"greeting": "{giver} keeps you standing a long moment, chin raised, before deigning to notice the company at all.",
		"accept": "\"Good. See that you are worthy of the trust I place in you.\" {giver} waves you off like a servant.",
		"paid": "\"As promised. {settlement} keeps its word, which is more than most can say.\" {giver} pushes the purse across without looking at it.",
	},
	"nervous": {
		"name": "Nervous", "desc": "Jumps at every noise and frets over everything that could go wrong.",
		"greeting": "{giver} jumps when the door opens, then laughs too loudly and wipes damp hands on a sleeve.",
		"accept": "\"Thank the gods. Thank the gods.\" {giver} grips your hand with both of {g:his|her} own, and does not quite let go.",
		"paid": "{giver} lets out a breath that seems to have been held since the day you left. \"You're back. It's done. Here, here, take it.\"",
	},
	"desperate": {
		"name": "Desperate", "desc": "At the end of the rope: would give anything to see this done.",
		"greeting": "{giver} looks as if sleep has been a stranger for days, and is on {g:his|her} feet before you reach the table.",
		"accept": "\"You'll do it? You'll truly do it?\" For a moment {giver} cannot say anything more at all.",
		"paid": "{giver} counts nothing. \"Take it. Take all of it. You've given {settlement} back its nights.\"",
	},
	"cunning": {
		"name": "Cunning", "desc": "Smiles a great deal and means very little of it: always looking for the better side of a deal.",
		"greeting": "{giver} smiles a warm, easy smile that never quite reaches the eyes, and pours you a cup of something good.",
		"accept": "\"A pleasure doing business.\" {giver} raises the cup, and you have the feeling of having been weighed and found useful.",
		"paid": "\"Splendid work. Truly.\" The purse comes out with a smile. {giver} watches you weigh it, as if wondering whether you'll notice anything.",
	},
	"kindly": {
		"name": "Kindly", "desc": "Plain and decent, and fair with those who are fair in turn.",
		"greeting": "{giver} rises to greet the company, offers bread and ale, and asks after the wounded before speaking of business.",
		"accept": "\"Then go with the gods. And come back, all of you, if you can.\" {giver} means it.",
		"paid": "\"Well done, and thank you. From all of {settlement}.\" {giver} counts the purse out fairly, and adds a loaf for the road.",
	},
}

## What the giver asks, by the kind of contract (after the greeting). Spoken as if across the table.
const OPENINGS := {
	"warband": "\"{target} has been on the roads too long. Travellers robbed, a farm burned, a carter left in a ditch. I want them gone, and I don't much care how. {reward} gold, and {days} days to do it.\"",
	"hunt": "\"Something is killing our flocks: {target}. The shepherds won't go out, and soon it'll be children it takes, not sheep. Hunt it down. {reward} gold, and {days} days.\"",
	"bounty": "\"There is one I want dead: {deed}, who leads {target}. The rest are only hands; that one is the head. Bring proof it has fallen. {reward} gold, and {days} days.\"",
	"lair": "\"Every band that troubles us crawls out of the same hole: {deed}. Burn it out, garrison and all, and they'll stop coming. {reward} gold, and {days} days.\"",
	"stolen": "\"{target} took {deed} from us. It means more to {settlement} than any sum of coin. Bring it back. {reward} gold, and {days} days to do it.\"",
	"rescue": "\"{target} came in the night and took our people. Mothers, sons, a girl of nine. Bring them home, whatever it takes. {reward} gold, and {days} days.\"",
	"caravan": "\"I have a caravan going out: {deed}. The roads are watched, and my own guards won't be enough. Walk with them. {reward} gold, paid when it arrives, and {days} days.\"",
	"escort": "\"Someone important must travel: {deed}. If anything happens on the road, it'll be my head as well. Keep them alive. {reward} gold on arrival, and {days} days.\"",
	"cargo": "\"This goes out under your guard: {deed}. If thieves hear of it, and they will, they'll come for it. Don't let them break it open. {reward} gold on arrival, and {days} days.\"",
	"defense": "\"Riders came in at dawn: a raid is coming, {target}, in {days} days. We have walls of a sort and a militia of a sort. We need swords that know their work. {reward} gold.\"",
	"clear": "\"They walked in and sat down as if it were theirs: {target}. {deed}, that half of us live by, and nobody dares go near. Every day they stay we grow poorer. Drive them out. {reward} gold, and {days} days.\"",
	"bring": "\"Our stores are empty and the carts don't come. I need {deed}, and I don't ask what you pay for it or where. Put it on my scales within {days} days and there are {reward} gold for you.\"",
}

## What the giver says when the pay is collected, by the kind of contract (before the pay goes on the table).
const CLOSINGS := {
	"warband": "\"So {target} is done for. The carters are already talking about it.\"",
	"hunt": "\"{target}, gone at last. The shepherds were out at first light today, for the first time in weeks.\"",
	"bounty": "\"{deed} has fallen, then. Good. Without the head, the rest will scatter like crows.\"",
	"lair": "\"{deed}, burned out. There'll be fewer bands on the roads this season. Maybe none.\"",
	"stolen": "\"{deed}!\" The whole room seems to breathe out at once. \"Back where it belongs.\"",
	"rescue": "Outside, the captives are already in their families' arms; someone in the square is weeping and laughing at once.",
	"caravan": "\"Every wagon in one piece, they tell me. My factor won't stop praising your people.\"",
	"escort": "\"They arrived whole, and spoke well of the company. That will be remembered.\"",
	"cargo": "\"It arrived sealed and untouched. Not one coin short, they wrote me. Well done.\"",
	"defense": "\"The raiders are broken and {settlement} still stands. The militia are drinking to you already.\"",
	"clear": "\"{deed}: they were back at work before your dust had settled. You can hear it from here, if the wind is right.\"",
	"bring": "\"{deed}, weighed and stored.\" Outside, a queue has formed already, and for once nobody in it is shouting.",
}

## The portraits (painted by the owner in Gemini from art_source/gemini/contract_givers_prompts.md), one for each role
## and sex: "<role>_<m|f>.jpg". A giver whose portrait is not painted yet shows a drawn bust in its place.
const PORTRAIT_DIR := "res://assets/illustrations/givers/"


## The settlement's giver: the one it keeps, or a new one, rolled on dice seeded by the settlement's name and place
## (the same each time, so an old save gets the giver it would have had).
static func of(town: Town) -> Dictionary:
	if town == null:
		return {}
	if not is_valid(town.giver, town.kind):
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([town.display_name, town.id, town.cell])
		town.giver = roll(town.kind, dice)
	return town.giver


## A new giver for a kind of settlement.
static func roll(kind: String, dice: RandomNumberGenerator) -> Dictionary:
	var roles: Array = ROLES_BY_KIND.get(kind, ROLES_BY_KIND["town"])
	var female := dice.randf() < 0.4
	var names: Array = GameData.FEMALE_FIRST_NAMES if female else GameData.FIRST_NAMES
	var traits: Array = PERSONALITIES.keys()
	return {
		"name": str(names[dice.randi() % names.size()]),
		"female": female,
		"role": str(roles[dice.randi() % roles.size()]),
		"personality": str(traits[dice.randi() % traits.size()]),
	}


## Is a saved giver whole and right for this kind of settlement?
static func is_valid(g: Dictionary, kind: String) -> bool:
	return str(g.get("name", "")) != "" and ROLES_BY_KIND.get(kind, []).has(str(g.get("role", ""))) \
		and PERSONALITIES.has(str(g.get("personality", "")))


## A giver as saved (only the known keys, the right types).
static func clean(d) -> Dictionary:
	if not d is Dictionary:
		return {}
	return {"name": str(d.get("name", "")), "female": bool(d.get("female", false)), "role": str(d.get("role", "")),
		"personality": str(d.get("personality", ""))}


## "Reeve Adela", "Guild master Tobias": the role's title (a woman's form) and the name.
static func title(g: Dictionary) -> String:
	return "%s %s" % [role_name(g), str(g.get("name", ""))]


static func role_name(g: Dictionary) -> String:
	return Loc.tg(str(ROLES.get(str(g.get("role", "")), ROLES["reeve"])["name"]), bool(g.get("female", false)))


static func personality_name(g: Dictionary) -> String:
	return Loc.tg(str(PERSONALITIES.get(str(g.get("personality", "")), PERSONALITIES["kindly"])["name"]), bool(g.get("female", false)))


## The tooltip of a giver's name and personality: who they are, what the personality means, and that they stay.
static func tip(g: Dictionary, town: Town) -> String:
	var role: Dictionary = ROLES.get(str(g.get("role", "")), ROLES["reeve"])
	var p: Dictionary = PERSONALITIES.get(str(g.get("personality", "")), PERSONALITIES["kindly"])
	return "%s\n%s: %s\n%s" % [Loc.t(str(role["desc"])), personality_name(g), Loc.t(str(p["desc"])),
		Loc.t("%s hands out every contract of %s: coming back means the same face.") % [title(g), town.display_name if town != null else ""]]


## The portrait's path ("" if it is not painted yet).
static func portrait_path(g: Dictionary) -> String:
	return PlacePictures.path("%s_%s" % [str(g.get("role", "reeve")), "f" if bool(g.get("female", false)) else "m"], PORTRAIT_DIR)


## The opening's text: the greeting (by personality), then what the giver asks (by the kind of contract).
static func opening_text(g: Dictionary, town: Town, offer: Dictionary, days: int) -> String:
	var p: Dictionary = PERSONALITIES.get(str(g.get("personality", "")), PERSONALITIES["kindly"])
	var ask := str(OPENINGS.get(ContractTypes.type_of(offer), OPENINGS["warband"]))
	return fill(Loc.t(str(p["greeting"])) + "\n\n" + Loc.t(ask), g, town, offer, days)


## Said as the contract is taken as offered.
static func accept_text(g: Dictionary, town: Town, offer: Dictionary) -> String:
	var p: Dictionary = PERSONALITIES.get(str(g.get("personality", "")), PERSONALITIES["kindly"])
	return fill(Loc.t(str(p["accept"])), g, town, offer, 0)


## The closing's text: the reaction (by the kind of contract), then the pay on the table (by personality).
static func closing_text(g: Dictionary, town: Town, c: Dictionary) -> String:
	var p: Dictionary = PERSONALITIES.get(str(g.get("personality", "")), PERSONALITIES["kindly"])
	var said := str(CLOSINGS.get(ContractTypes.type_of(c), CLOSINGS["warband"]))
	return fill(Loc.t(said) + "\n\n" + Loc.t(str(p["paid"])), g, town, c, 0)


## Fills a text's names and numbers, and {g:his|her} by the giver's sex. The first letter of a paragraph is made a
## capital ("{deed}" may start one: "the silver chalice").
static func fill(text: String, g: Dictionary, town: Town, d: Dictionary, days: int) -> String:
	text = text.replace("{giver}", title(g))
	text = text.replace("{settlement}", town.display_name if town != null else "")
	text = text.replace("{deed}", Game.contract_deed(d))
	text = text.replace("{target}", _target_text(d))
	text = text.replace("{reward}", str(int(d.get("reward", 0))))
	text = text.replace("{days}", str(days))
	var re := RegEx.create_from_string("\\{g:([^{}|]*)\\|([^{}|]*)\\}")
	var female := bool(g.get("female", false))
	for found in re.search_all(text):
		text = text.replace(found.get_string(0), found.get_string(2) if female else found.get_string(1))
	var out: Array = []
	for para in text.split("\n"):
		out.append(_capital_after_quote(para))
	return "\n".join(out)


## The target, as the giver names it: a warband by its name, a lair as "the orc warcamp", raiders by their people, beasts
## in lower case inside the sentence ("a sounder of boars", as the board says it).
static func _target_text(d: Dictionary) -> String:
	if ContractTypes.is_defense(d):
		return GameData.faction_name(str(d.get("faction", "bandits"))).to_lower()
	if ContractTypes.type_of(d) == "hunt":
		return Game.target_phrase(d).to_lower()
	return Game.target_phrase(d)


## "the silver chalice!" at the start of a paragraph, or just after its opening quote, starts with a capital.
static func _capital_after_quote(para: String) -> String:
	var at := 1 if para.begins_with("\"") else 0
	if para.length() <= at:
		return para
	return para.left(at) + para.substr(at, 1).to_upper() + para.substr(at + 1)


## Step 28b: the giver's wax seal, pressed beside the captain's signature: a red disc with a lumpy rim, a raised ring, and
## the mark of their office (a sheaf for a reeve, a hammer for a guild master, a balance for a merchant, a key for a
## steward, a tower for a castellan).
const SEAL_WAX := Color(0.55, 0.09, 0.07)
const SEAL_DARK := Color(0.33, 0.04, 0.03)
const SEAL_LIGHT := Color(0.76, 0.24, 0.18)


## Step 28e: a seal's painted picture (tools/cut_negotiation.gd), one for each role and "drop" (the wax poured, not yet
## pressed); null until it is in, and the seal is drawn in code.
## Kept once loaded: a picture first loaded while drawing comes out a white block, so the windows load them before.
static var _seal_pictures := {}


static func seal_texture(role: String) -> Texture2D:
	if not _seal_pictures.has(role):
		var path := "res://assets/ui/negotiation/seal_%s.png" % role
		_seal_pictures[role] = load(path) if ResourceLoader.exists(path) else null
	return _seal_pictures[role]


## Draws the seal of a role centred on c, about 2r across: its painted picture, or (until it is in) drawn in code.
static func draw_seal(ci: CanvasItem, c: Vector2, r: float, role: String) -> void:
	var t := seal_texture(role)
	if t != null:
		var fit := minf(2.2 * r / t.get_width(), 2.2 * r / t.get_height())
		var size := t.get_size() * fit
		ci.draw_texture_rect(t, Rect2((c - size / 2.0).round(), size), false)
		return
	if role == "drop":
		return
	# The wax spreads unevenly: a ring of bumps, the same for a role each time.
	var rim := PackedVector2Array()
	var bumps := 22
	for i in bumps:
		var a := TAU * i / bumps
		var wobble := 1.0 + 0.07 * sin(i * 2.3 + role.length()) + 0.04 * sin(i * 5.1)
		rim.append(c + Vector2(cos(a), sin(a)) * r * wobble)
	ci.draw_colored_polygon(rim, SEAL_WAX)
	rim.append(rim[0])
	ci.draw_polyline(rim, SEAL_DARK, 1.5, true)
	ci.draw_arc(c, r * 0.72, 0.0, TAU, 36, SEAL_DARK, 2.0, true)
	ci.draw_arc(c + Vector2(-1, -1), r * 0.72, PI * 1.05, PI * 1.6, 12, SEAL_LIGHT, 1.2, true)
	var s := r * 0.42
	var w := maxf(2.0, r * 0.09)
	match role:
		"reeve":  # a sheaf: three stalks bound in the middle
			for k in [-1, 0, 1]:
				ci.draw_line(c + Vector2(k * s * 0.35, s), c + Vector2(k * s * 0.6, -s), SEAL_DARK, w, true)
			ci.draw_line(c + Vector2(-s * 0.4, 0), c + Vector2(s * 0.4, 0), SEAL_DARK, w, true)
		"guild_master":  # a hammer
			ci.draw_line(c + Vector2(0, -s * 0.4), c + Vector2(0, s), SEAL_DARK, w, true)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.6, -s), Vector2(s * 1.2, s * 0.6)), SEAL_DARK)
		"merchant":  # a balance
			ci.draw_line(c + Vector2(0, -s), c + Vector2(0, s), SEAL_DARK, w, true)
			ci.draw_line(c + Vector2(-s, -s * 0.5), c + Vector2(s, -s * 0.5), SEAL_DARK, w, true)
			ci.draw_arc(c + Vector2(-s * 0.8, 0), s * 0.35, 0.0, PI, 8, SEAL_DARK, w, true)
			ci.draw_arc(c + Vector2(s * 0.8, 0), s * 0.35, 0.0, PI, 8, SEAL_DARK, w, true)
		"steward":  # a key
			ci.draw_arc(c + Vector2(0, -s * 0.6), s * 0.38, 0.0, TAU, 14, SEAL_DARK, w, true)
			ci.draw_line(c + Vector2(0, -s * 0.22), c + Vector2(0, s), SEAL_DARK, w, true)
			ci.draw_line(c + Vector2(0, s * 0.6), c + Vector2(s * 0.4, s * 0.6), SEAL_DARK, w, true)
			ci.draw_line(c + Vector2(0, s * 0.9), c + Vector2(s * 0.3, s * 0.9), SEAL_DARK, w, true)
		_:  # a tower with its battlements
			ci.draw_rect(Rect2(c + Vector2(-s * 0.5, -s * 0.5), Vector2(s, s * 1.5)), SEAL_DARK)
			for k in [-1, 0, 1]:
				ci.draw_rect(Rect2(c + Vector2(k * s * 0.4 - s * 0.12, -s), Vector2(s * 0.24, s * 0.5)), SEAL_DARK)


## Every text of the givers, for the translation test.
static func all_texts() -> Array:
	var out: Array = []
	for id in ROLES:
		out.append(str(ROLES[id]["desc"]))
	for id in PERSONALITIES:
		for key in ["desc", "greeting", "accept", "paid"]:
			out.append(str(PERSONALITIES[id][key]))
	out.append_array(OPENINGS.values())
	out.append_array(CLOSINGS.values())
	return out


## The texts about one giver that need a woman's form (role titles and personalities).
static func gendered_texts() -> Array:
	var out: Array = []
	for id in ROLES:
		out.append(str(ROLES[id]["name"]))
	for id in PERSONALITIES:
		out.append(str(PERSONALITIES[id]["name"]))
	return out
