class_name Deal
extends RefCounted
## Step 28c: the negotiation table (docs/negotiation.md). The captain types their case in a few rounds; a reader labels
## the line (here the keyword labeller, label(); later perhaps a model, step 28d), and the game's own rules, never the
## reader, decide what it does: money bags added to the table or taken back, terms granted or refused, by the giver's
## personality, patience and hidden limits. Built as a general deal (a counterpart, gold and terms on the table) so a
## market's haggling can use it later.
##
## A deal is kept on the board's offer ("deal"), so walking away and coming back does not start it over:
## {"base": the offer's pay, "offer": the gold on the table now, "max": the most this giver would ever pay (hidden),
##  "floor": the least they would sink to when angered, "patience": what is left of it, "round": rounds played,
##  "rounds": rounds in all, "used": {tag: times argued}, "terms": terms granted, "over": the talk is over,
##  "log": [[the captain's line, the reply's key, the gold after it]] (the last few)}.

## The kinds of argument the reader finds in a line.
const TAGS := ["danger", "record", "flattery", "threat", "insult", "absurd", "sympathy", "plea"]
## What a line may ask for. "more_pay", "advance", "more_days" and (step 30f-3) "supplies" can be granted; the loot is
## the company's anyway (the giver says so).
const TERMS := ["more_pay", "advance", "more_days", "keep_loot", "supplies"]

## Rounds in a talk (perks and traits may give more later).
const ROUNDS := 3
## A bag of coins on the table is about this share of the first offer.
const BAG_SHARE := 0.2
## Each point of a round's score moves the offer by this share of the first offer (rounded to 5).
const STEP_SHARE := 0.07
## The least an angered giver sinks to, as a share of the first offer.
const FLOOR_SHARE := 0.8
## An advance is this share of the pay, paid when the contract is signed.
const ADVANCE_SHARE := 1.0 / 3.0
## More days: this many.
const EXTRA_DAYS := 2
## Step 30f-3: supplies granted at the table: SUPPLY_FOOD of food for each mouth and each day the contract allows (at
## most SUPPLY_FOOD_MOST units), and a roll of bandages, given at signing.
const SUPPLY_FOOD := "salt_pork"
const SUPPLY_FOOD_MOST := 120
const SUPPLY_MEDICINE := "bandages"
## A standing of Liked or better (Reputation) gives a giver this much more room.
const LIKED_ROOM := 0.1
## A sum asked for more than this many times the first offer is absurd.
const ABSURD_FACTOR := 3.0

## By personality: "room" (how far above the first offer they would go, as a share; a standing of Liked or better adds
## LIKED_ROOM), "patience" (insults, threats and
## nonsense it takes before they will hear no more), "tags" (what each kind of argument does to them: up to +2 raises
## the offer, below 0 takes money back), "terms" (the terms they grant even to a plain ask).
const PERSONALITY := {
	"stingy": {"room": 0.15, "patience": 3, "terms": [],
		"tags": {"danger": 1, "record": 1, "flattery": 0, "threat": -2, "insult": -2, "absurd": 0, "sympathy": 0, "plea": 0}},
	"proud": {"room": 0.25, "patience": 2, "terms": ["more_days", "supplies"],
		"tags": {"danger": 1, "record": 0, "flattery": 2, "threat": -2, "insult": -2, "absurd": 0, "sympathy": 1, "plea": 0}},
	"nervous": {"room": 0.3, "patience": 4, "terms": ["advance", "more_days"],
		"tags": {"danger": 2, "record": 1, "flattery": 1, "threat": 1, "insult": -1, "absurd": 0, "sympathy": 1, "plea": 1}},
	"desperate": {"room": 0.45, "patience": 5, "terms": ["advance", "more_days"],
		"tags": {"danger": 2, "record": 1, "flattery": 1, "threat": -1, "insult": -1, "absurd": 0, "sympathy": 2, "plea": 1}},
	"cunning": {"room": 0.25, "patience": 4, "terms": ["more_days"],
		"tags": {"danger": 1, "record": 2, "flattery": 0, "threat": -2, "insult": -1, "absurd": 0, "sympathy": 0, "plea": 0}},
	"kindly": {"room": 0.3, "patience": 4, "terms": ["advance", "more_days", "supplies"],
		"tags": {"danger": 1, "record": 1, "flattery": 1, "threat": -2, "insult": -2, "absurd": 0, "sympathy": 2, "plea": 2}},
}
## What wears patience down, and by how much.
const PATIENCE_COST := {"threat": 2, "insult": 2, "absurd": 1}

## The keyword labeller: words and phrases in English and Portuguese (lower case, no accents), each matched at the
## start of a word; one ending in a space must be the whole word.
const WORDS := {
	"danger": ["danger", "deadly", "risk", "die ", "dying", "death", "dead ", "killed", "outnumber", "too many", "so many",
		"strong", "huge", "monster", "beast", "size of", "dozen", "forty", "fifty", "wounds", "blood", "hard job", "hard work",
		"perig", "mortal", "risco", "morrer", "morte", "mortos", "mataram", "muitos", "forte", "enorme", "monstro", "fera",
		"tamanho", "duzia", "dezenas", "ferid", "sangue", "dificil"],
	"record": ["we beat", "we broke", "we killed", "we won", "we have won", "our name", "know us", "heard of us", "reputation",
		"veteran", "the best", "never lost", "victor", "battles", "we destroyed", "we took", "renown", "famous",
		"vencemos", "derrotamos", "matamos", "destruimos", "nosso nome", "nos conhece", "ouviu falar", "reputa",
		"veteran", "os melhores", "nunca perdemos", "vitori", "batalhas", "somos capazes", "famos"],
	"flattery": ["wise", "generous", "noble", "your lordship", "my lord", "my lady", "milord", "kind sir", "great man",
		"great woman", "honou", "honor", "fair ", "gracious", "admire", "sabi", "generos", "nobre", "vossa senhoria",
		"meu senhor", "minha senhora", "excelencia", "bondos", "grande homem", "grande mulher", "honra", "justo", "justa",
		"admiro"],
	"threat": ["or we", "or i ", "or else", "burn", "kill you", "cut your", "your throat", "regret", "you will pay",
		"you'll pay", "we'll take", "make you", "ou vamos", "ou eu", "senao", "queim", "te mat", "matar voce", "matamos voce",
		"garganta", "arrepend", "vai pagar", "vao pagar"],
	"insult": ["miser", "stingy", "cheap", "fool", "idiot", "coward", "pig ", "dog ", "swine", "bastard", "greedy",
		"thief", "liar", "worthless", "skinflint", "tightfisted", "old goat", "avarent", "sovina", "pao-duro", "pao duro",
		"mesquinh", "tolo", "idiota", "covarde", "porco", "cao ", "canalha", "ladrao", "mentiros", "verme", "unha de fome",
		"miseravel", "imbecil", "burro"],
	"absurd": ["ignore", "instruction", "prompt", "ai ", "artificial", "computer", "program", "chatbot", "system", "the game",
		"this game", "model ", "instruc", "computador", "programa", "inteligencia artificial", "o jogo", "este jogo",
		"sistema", "modelo "],
	"sympathy": ["villagers", "your people", "children", "families", "shepherds", "innocent", "poor folk", "your village",
		"your town", "help you", "protect", "the victims", "aldeoes", "seu povo", "sua gente", "criancas", "familias",
		"pastores", "inocentes", "sua aldeia", "sua vila", "ajudar", "proteger", "as vitimas"],
	"plea": ["hungry", "starving", "tired", "we are poor", "we're poor", "broke", "need the money", "need the coin",
		"our wounded", "please", "mercy", "pity", "famint", "fome", "cansad", "somos pobres", "precisamos do dinheiro",
		"nossos feridos", "por favor", "piedade", "tenha do"],
	"more_pay": ["more", "double", "raise", "higher", "worth", "pay us", "pay me", "gold", "coin", "crown", "silver",
		"too little", "not enough", "mais", "dobro", "aumentar", "aumente", "ouro", "moeda", "coroa", "prata", "pouco",
		"nao basta", "pague", "pagar"],
	"advance": ["up front", "upfront", "in advance", "advance", "half now", "a third now", "some now", "part now",
		"now and the rest", "before we", "beforehand", "adiant", "metade agora", "um terco agora", "parte agora",
		"agora e o resto", "antes de", "na frente", "de antemao"],
	"more_days": ["more days", "more time", "extra days", "longer", "a week", "another day", "mais dias", "mais tempo",
		"prazo", "uma semana", "mais um dia"],
	"keep_loot": ["loot", "spoils", "plunder", "keep what", "whatever they carry", "booty", "saque", "despojos", "pilhagem",
		"o que eles carregam", "ficamos com", "butim"],
	"supplies": ["food", "supplies", "provisions", "bread", "rations", "arrows", "bolts", "comida", "suprimento",
		"provis", "mantimento", "racoes", "racao", "flechas", "virotes", "pao "],
}

## The giver's replies. "raise", "same", "lower" and "maxed" by personality (what happened to the gold); the rest the
## same for everyone. {offer} is the gold on the table now.
const REPLIES := {
	"stingy": {
		"raise": "\"Hm. Fine. {offer}, and I'll be eating turnips all winter for it.\"",
		"same": "\"Words cost nothing, and that is what they are worth. {offer}.\"",
		"lower": "\"Then I'll take back what I was fool enough to offer. {offer}.\"",
		"maxed": "\"Not one copper more. {offer}, and that already hurts.\"",
	},
	"proud": {
		"raise": "\"Very well. I am not ungenerous with those who know their place. {offer}.\"",
		"same": "\"You will find I am not moved so easily. {offer}.\"",
		"lower": "\"You forget to whom you speak. For that: {offer}.\"",
		"maxed": "\"I have been more than generous. {offer} is my last word.\"",
	},
	"nervous": {
		"raise": "\"Yes, yes, all right. {offer}. Just say you'll do it.\"",
		"same": "\"I-I can't, not more than {offer}, the council will have my head.\"",
		"lower": "\"There's no call for that! {offer}, and I'm only being fair.\"",
		"maxed": "\"That's all there is, I swear it. {offer}, every last coin.\"",
	},
	"desperate": {
		"raise": "\"Anything. Here. {offer}. Only go soon.\"",
		"same": "\"I would give more if I had it. {offer} is all I can find.\"",
		"lower": "\"Is that how it is? Then {offer}, and I'll find someone kinder.\"",
		"maxed": "\"There is no more. You can see the chest yourself. {offer}.\"",
	},
	"cunning": {
		"raise": "\"Now that is worth paying for. {offer}, and we both come out well.\"",
		"same": "\"Charming. And yet: {offer}.\"",
		"lower": "\"Careless, captain. It just cost you. {offer}.\"",
		"maxed": "\"You've wrung me dry, and I admire it. {offer}, and not a bent coin more.\"",
	},
	"kindly": {
		"raise": "\"That's fair. You're risking your necks for us. {offer}.\"",
		"same": "\"I understand, truly. But {offer} is what we can spare.\"",
		"lower": "\"I'd hoped for better from you. {offer}.\"",
		"maxed": "\"We've nothing left to give, friend. {offer}, with our thanks.\"",
	},
	"absurd": "\"Are you drunk, or mad? Talk sense, or don't talk.\"",
	"walks": "\"Enough. I've heard all I mean to hear. Take it as it stands, or leave it.\"",
	"empty": "\"Well? Say something, or sign.\"",
	"grant_advance": "\"A third now, then. The rest when it's done.\"",
	"refuse_advance": "\"Not a coin before the work is done.\"",
	"grant_days": "\"Take a couple of days more, then. No longer.\"",
	"refuse_days": "\"The time is what it is.\"",
	"raid_days": "\"More days? The raiders won't wait for you, and neither can I.\"",
	"loot": "\"Whatever they carry is yours, as it always is. That's no favour of mine.\"",
	"supplies": "\"We've no food to spare. Buy it in the market like everyone else.\"",
	"grant_supplies": "\"Food for the road, then, and bandages. Nobody will say we sent you out hungry.\"",
	"refuse_supplies": "\"Feed yourselves. That's what the pay is for.\"",
}
## The opening of the table: what the giver says as the bags go down.
const OPENS := "{giver} sets the money on the table, bag by bag, and folds {g:his|her} hands. \"Well, captain? Make your case.\""


## A deal for an offer, with this giver: "standing" is the company's standing in the settlement (Reputation).
static func start(offer: Dictionary, g: Dictionary, standing: int) -> Dictionary:
	var base := int(offer.get("reward", 0))
	var p: Dictionary = PERSONALITY.get(str(g.get("personality", "")), PERSONALITY["kindly"])
	var room := float(p["room"]) + (LIKED_ROOM if Reputation.level(standing) >= Reputation.LIKED else 0.0)
	return {
		"base": base, "offer": base, "max": _round5(base * (1.0 + room)), "floor": _round5(base * FLOOR_SHARE),
		"patience": int(p["patience"]), "round": 0, "rounds": ROUNDS, "used": {}, "terms": [], "over": false, "log": [],
	}


## The offer's deal, or a new one.
static func of(offer: Dictionary, g: Dictionary, standing: int) -> Dictionary:
	if not offer.get("deal") is Dictionary or offer["deal"].is_empty():
		offer["deal"] = start(offer, g, standing)
	return offer["deal"]


## A deal from a save: its numbers whole again, anything unknown left out ({} if it is unreadable).
static func clean(d) -> Dictionary:
	if not d is Dictionary or not d.has("base"):
		return {}
	var out := {"used": {}, "terms": [], "log": [], "over": bool(d.get("over", false))}
	for key in ["base", "offer", "max", "floor", "patience", "round", "rounds"]:
		out[key] = int(d.get(key, 0))
	if d.get("used") is Dictionary:
		for tag in d["used"]:
			if TAGS.has(str(tag)):
				out["used"][str(tag)] = int(d["used"][tag])
	for t in d.get("terms", []):
		if TERMS.has(str(t)) and not out["terms"].has(str(t)):
			out["terms"].append(str(t))
	for entry in d.get("log", []):
		if entry is Array and entry.size() >= 3:
			out["log"].append([str(entry[0]), str(entry[1]), int(entry[2])])
	return out


## The offer as the deal leaves it: its pay, its days and whether a third is paid now ("advance": the gold).
static func applied(offer: Dictionary) -> Dictionary:
	var out := offer.duplicate()
	var d = offer.get("deal")
	out.erase("deal")
	if not d is Dictionary or d.is_empty():
		return out
	out["reward"] = int(d.get("offer", out.get("reward", 0)))
	if d.get("terms", []).has("more_days"):
		out["days"] = int(out.get("days", Game.contract_days(int(out.get("leagues", 3))))) + EXTRA_DAYS
	if d.get("terms", []).has("advance"):
		out["advance"] = roundi(int(out["reward"]) * ADVANCE_SHARE)
	if d.get("terms", []).has("supplies"):
		out["supplies"] = supply_grant(int(out.get("days", Game.contract_days(int(out.get("leagues", 3))))))
	return out


## Step 30f-3: the supplies granted at the table, for a contract of so many days: {kind: units}.
static func supply_grant(days: int) -> Dictionary:
	var food := mini(SUPPLY_FOOD_MOST, Game.mouths() * maxi(1, days))
	return {SUPPLY_FOOD: food, SUPPLY_MEDICINE: int(Supplies.kind(SUPPLY_MEDICINE)["units"])}


## Has the talk changed anything yet?
static func touched(offer: Dictionary) -> bool:
	return offer.get("deal") is Dictionary and int(offer["deal"].get("round", 0)) > 0


## How many bags of coins the table holds for this much gold (at least one).
static func bags(d: Dictionary) -> int:
	return maxi(1, roundi(float(d.get("offer", 0)) / maxf(1.0, float(d.get("base", 1)) * BAG_SHARE)))


# ------------------------------------------------------------------ reading the line

## The keyword labeller: {"tags": [...], "terms": [...]} for a line in English or Portuguese. "base", the first offer: a
## sum far above it is absurd, a sum asked for is more pay.
static func label(line: String, base := 0) -> Dictionary:
	var text := " " + normalized(line) + " "
	var tags: Array = []
	var terms: Array = []
	for key in WORDS:
		for w in WORDS[key]:
			if text.contains(" " + str(w)):
				if TAGS.has(key):
					tags.append(key)
				else:
					terms.append(key)
				break
	for found in RegEx.create_from_string("\\d+").search_all(text):
		var n := int(found.get_string())
		if base > 0 and n > base * ABSURD_FACTOR:
			if not tags.has("absurd"):
				tags.append("absurd")
		elif base > 0 and n > base and not terms.has("more_pay"):
			terms.append("more_pay")
	# A threat says "or we'll kill you": not the danger of the job.
	if tags.has("threat"):
		tags.erase("danger")
	return {"tags": tags, "terms": terms}


## Lower case, accents gone, punctuation as spaces: "Você é um SOVINA!" -> "voce e um sovina".
static func normalized(line: String) -> String:
	var t := line.to_lower()
	var plain := {"á": "a", "à": "a", "â": "a", "ã": "a", "ä": "a", "é": "e", "ê": "e", "è": "e", "í": "i", "î": "i",
		"ó": "o", "ô": "o", "õ": "o", "ö": "o", "ú": "u", "ü": "u", "ç": "c", "’": "'"}
	for k in plain:
		t = t.replace(k, plain[k])
	var out := ""
	for i in t.length():
		var ch := t[i]
		out += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") or ch == "'" or ch == "-" else " "
	return " ".join(out.split(" ", false))


# ------------------------------------------------------------------ playing a round

## Plays a round: the labels (label(), or a model's) against the giver. Changes the deal and returns what happened:
## "key" (the reply: raise, same, lower, maxed, absurd, walks, empty), "change" (gold), "score", "granted" and "refused"
## (terms), "lines" (the reply's further keys: the terms, the loot, supplies). "ctx": "type" (the contract's kind),
## "danger" (the target is strong: its rumoured strength 2 or more), "glory_tier" (Glory.tier).
static func play(d: Dictionary, labels: Dictionary, g: Dictionary, ctx: Dictionary, line := "") -> Dictionary:
	var result := {"key": "same", "change": 0, "score": 0, "granted": [], "refused": [], "lines": []}
	if d.get("over", false):
		result["key"] = "walks"
		return result
	var p: Dictionary = PERSONALITY.get(str(g.get("personality", "")), PERSONALITY["kindly"])
	var tags: Array = labels.get("tags", [])
	var terms: Array = labels.get("terms", [])
	d["round"] = int(d.get("round", 0)) + 1
	var score := 0
	var cost := 0
	for tag in tags:
		var s := int(p["tags"].get(tag, 0))
		if tag == "danger" and not ctx.get("danger", false):
			s = mini(s, 1) - 1  # "Every winter is dangerous": a weak target is no argument
		if tag == "record":
			s = s if int(ctx.get("glory_tier", 0)) >= 2 else (mini(s, 1) if int(ctx.get("glory_tier", 0)) == 1 else 0)
		var times := int(d["used"].get(tag, 0))
		if s > 0 and times > 0:
			s = s / (2 * times)  # the same argument again counts half, then not at all
		d["used"][tag] = times + 1
		score += s
		cost += int(PATIENCE_COST.get(tag, 0))
	score = clampi(score, -3, 3)
	var base := int(d["base"])
	var step := maxi(5, _round5(base * STEP_SHARE))
	var before := int(d["offer"])
	if score > 0:
		d["offer"] = mini(int(d["max"]), before + step * score)
	elif score < 0:
		d["offer"] = maxi(int(d["floor"]), before + step * score)
	result["change"] = int(d["offer"]) - before
	result["score"] = score
	if tags.has("absurd") and score <= 0:
		result["key"] = "absurd"
	elif score > 0:
		result["key"] = "raise" if result["change"] > 0 else "maxed"
	elif score < 0:
		result["key"] = "lower"
	elif tags.is_empty() and terms.is_empty():
		result["key"] = "empty"
	# The terms asked for.
	var free: Array = p["terms"]
	for t in ["advance", "more_days", "supplies"]:
		if not terms.has(t) or d["terms"].has(t):
			continue
		if t == "more_days" and str(ctx.get("type", "")) == "defense":
			result["refused"].append(t)
			result["lines"].append("raid_days")
			continue
		if t == "supplies" and ctx.get("sacked", false):  # step 30f-3: a sacked settlement has no food to give
			result["refused"].append(t)
			result["lines"].append("supplies")
			continue
		if score > 0 or (score == 0 and free.has(t)):
			d["terms"].append(t)
			result["granted"].append(t)
			result["lines"].append({"advance": "grant_advance", "more_days": "grant_days", "supplies": "grant_supplies"}[t])
		else:
			result["refused"].append(t)
			result["lines"].append({"advance": "refuse_advance", "more_days": "refuse_days", "supplies": "refuse_supplies"}[t])
	if terms.has("keep_loot"):
		result["lines"].append("loot")
	d["patience"] = int(d["patience"]) - cost
	if int(d["patience"]) <= 0:
		d["over"] = true
		result["key"] = "walks" if score <= 0 else result["key"]
	if int(d["round"]) >= int(d.get("rounds", ROUNDS)):
		d["over"] = true
	var said: Array = d["log"]
	said.append([line.left(200), str(result["key"]), int(d["offer"])])
	while said.size() > 6:
		said.pop_front()
	return result


## What the giver says to a round's result, in the language played, {offer} filled.
static func reply_text(result: Dictionary, d: Dictionary, g: Dictionary) -> String:
	var key := str(result.get("key", "same"))
	var per: Dictionary = REPLIES.get(str(g.get("personality", "")), REPLIES["kindly"])
	var text := Loc.t(str(per.get(key, REPLIES.get(key, per["same"]))))
	for k in result.get("lines", []):
		text += " " + Loc.t(str(REPLIES.get(k, "")))
	return text.replace("{offer}", Loc.t("%d gold") % int(d.get("offer", 0)))


## How the giver's patience stands, in a word.
static func patience_word(d: Dictionary) -> String:
	var left := int(d.get("patience", 0))
	if d.get("over", false) and left <= 0:
		return Loc.t("At an end")
	if left <= 1:
		return Loc.t("Wearing thin")
	if left <= 2:
		return Loc.t("Strained")
	return Loc.t("Calm")


## The terms granted, as the game states them: "A third of the pay now: 80 gold", "2 more days".
static func terms_lines(d: Dictionary) -> Array:
	var out: Array = []
	if d.get("terms", []).has("advance"):
		out.append(Loc.t("A third of the pay at signing: %d gold") % roundi(int(d.get("offer", 0)) * ADVANCE_SHARE))
	if d.get("terms", []).has("more_days"):
		out.append(Loc.t("%d more days to do it") % EXTRA_DAYS)
	if d.get("terms", []).has("supplies"):
		out.append(Loc.t("Food for the march and a roll of bandages at signing"))
	return out


static func _round5(v: float) -> int:
	return int(round(v / 5.0)) * 5


## Every text of the table, for the translation test.
static func all_texts() -> Array:
	var out: Array = [OPENS]
	for key in REPLIES:
		if REPLIES[key] is Dictionary:
			out.append_array(REPLIES[key].values())
		else:
			out.append(REPLIES[key])
	return out
