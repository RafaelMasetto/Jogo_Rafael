class_name BandSize
extends RefCounted
## Step 44a (docs/company_size.md, *Warbands that scale*): how many fighters a warband or a garrison has against this company.
##
## A band's list of kits (GameData.FACTIONS) was tuned for a company of EXPECTED fighters. It is multiplied by the company's
## size over that, and by the band's **own size**, rolled when it appears and kept for life (KINDS): stragglers at one end, a
## host at the other, and some that do not scale at all ("own"). Only numbers scale, never levels or gear.
## Whoever survived a fight with the company is counted as they are: nobody fills their ranks ("numbered").

## The company each strength's list was tuned for, by the balance runs (step 23e-1).
const EXPECTED := [5, 5, 5, 8, 8, 8]
## A small company meets fewer, down to this share of the list.
const LEAST_SCALE := 0.5
const LEAST := 2
## The most of them in one battle, however large the company: past this the turns take too long (measured in step 44b).
const MOST := 80
## "share": of the usual number (a range); "weight": how often; "pace": its speed on the map.
const KINDS := {
	"stragglers": {"share": [0.5, 0.5], "weight": 15, "pace": 1.0},
	"small": {"share": [0.75, 0.75], "weight": 20, "pace": 1.0},
	"even": {"share": [1.0, 1.0], "weight": 30, "pace": 1.0},
	"large": {"share": [1.5, 1.5], "weight": 15, "pace": 0.9},
	"host": {"share": [2.0, 2.5], "weight": 5, "pace": 0.75},
	"own": {"share": [1.0, 1.0], "weight": 15, "pace": 1.0},
}
## The bands that keep to a number of their own: between these, by strength.
const OWN_NUMBERS := [[3, 8], [4, 12], [6, 18], [8, 24], [10, 32], [12, 40]]
## ... which march as slowly as a large band, or a host, from these on.
const OWN_LARGE := 18
const OWN_HOST := 28
## Hosts roam from this day on, and never have their home this near (in tiles) to the settlement where the campaign began.
const HOST_DAY := 10.0
const HOST_GAP := 14.0
## Contracts pay for this share of what the company's size adds to a band (docs/company_size.md, *Money and food*).
const PAY_SHARE := 0.5
## Beasts whose kind has few of them, however large the brood (the peoples' few are their leaders).
const FEW_BEASTS := ["spider_broodmother", "ant_queen", "old_bronze", "pond_master"]


## A new band's or garrison's own size: {"size": KINDS, "share", "own": its number, 0 when it scales}. "hosts": whether one may be
## a host here and now; "lair": a garrison never keeps to a number.
static func roll(dice: RandomNumberGenerator, tier: int, list_size: int, hosts: bool, lair := false) -> Dictionary:
	var kinds: Array = KINDS.keys().filter(func(k): return k != "own" or not lair)
	var total: int = kinds.reduce(func(sum, k): return sum + int(KINDS[k]["weight"]), 0)
	var at := dice.randi_range(1, total)
	var kind := "even"
	for k in kinds:
		at -= int(KINDS[k]["weight"])
		if at <= 0:
			kind = k
			break
	if kind == "host" and not hosts:
		kind = "large"
	var share: Array = KINDS[kind]["share"]
	var out := {"size": kind, "share": snappedf(dice.randf_range(share[0], share[1]), 0.01), "own": 0}
	if kind == "own":
		var span: Array = OWN_NUMBERS[clampi(tier, 0, OWN_NUMBERS.size() - 1)]
		out["own"] = dice.randi_range(int(span[0]), int(span[1]))
		if not hosts:  # in the first days no more than its list, whoever the company is
			out["own"] = mini(out["own"], maxi(LEAST, list_size))
	return out


## The company's size over the one the lists of this strength were tuned for.
static func scale(tier: int, company: int) -> float:
	if company <= 0:
		return 1.0
	return maxf(LEAST_SCALE, float(company) / float(EXPECTED[clampi(tier, 0, EXPECTED.size() - 1)]))


## How many there are against "company" fighters.
static func count(list_size: int, tier: int, company: int, share := 1.0, own := 0) -> int:
	if own > 0:
		return mini(own, MOST)
	return clampi(roundi(list_size * scale(tier, company) * share), mini(LEAST, list_size), maxi(MOST, 1))


## How many of them a contract pays for: what the company's size adds counts for PAY_SHARE.
static func paid_count(list_size: int, tier: int, company: int, share := 1.0, own := 0) -> int:
	if own > 0:
		return mini(own, MOST)
	return clampi(roundi(list_size * lerpf(1.0, scale(tier, company), PAY_SHARE) * share), mini(LEAST, list_size), MOST)


## Whether a band has only a few of this kit, however many it counts: a people's leaders, a brood's mothers.
static func is_few(kit_id: String) -> bool:
	var kit: Dictionary = GameData.KITS.get(kit_id, {})
	return FEW_BEASTS.has(kit_id) or (bool(kit.get("leader", false)) and str(kit.get("race", "")) != "beast")


## "wanted" fighters after the list: the rank and file in the list's own proportions, the few one more for each doubling (the
## least of them), never under one. With no dice: the same list and number always give the same band.
static func field(list: Array, wanted: int) -> Array:
	if wanted == list.size() or list.is_empty():
		return list.duplicate()
	var few: Array = list.filter(func(k): return is_few(k))
	var rank: Array = list.filter(func(k): return not is_few(k))
	if rank.is_empty():
		rank = few
		few = []
	var heads := 0
	if not few.is_empty():
		var times := float(wanted) / list.size()
		heads = few.size() + floori(log(times) / log(2.0)) if times >= 1.0 else ceili(few.size() * times)
		heads = clampi(heads, 1, maxi(1, wanted - 1))
	var out: Array = []
	for i in heads:
		out.append(few[mini(i, few.size() - 1)])
	var left := maxi(0, wanted - heads)
	for i in left / rank.size():
		out.append_array(rank)
	var rest := left % rank.size()
	for i in rest:  # spread evenly over the list, so no kind is lost first
		out.append(rank[int((i + 0.5) * rank.size() / rest)])
	return out


## Its speed on the map, of a usual band's.
static func pace(kind: String, own := 0) -> float:
	if own >= OWN_HOST:
		return float(KINDS["host"]["pace"])
	if own >= OWN_LARGE:
		return float(KINDS["large"]["pace"])
	return float(KINDS.get(kind, KINDS["even"])["pace"])


## A saved size, or what an older save's band gets: "numbered", the fighters it had.
static func clean(d: Dictionary) -> Dictionary:
	if not KINDS.has(d.get("size")):
		return {"size": "even", "share": 1.0, "own": 0, "numbered": true}
	return {"size": str(d["size"]), "share": clampf(float(d.get("share", 1.0)), 0.1, 5.0), "own": clampi(int(d.get("own", 0)), 0, 100),
		"numbered": bool(d.get("numbered", false))}


# ------------------------------------------------------------------ texts (in words: the player is never told the number)

## How their number stands to the company's: 0 far fewer ... 5 several times as many.
static func against(there: int, company: int) -> int:
	var ratio := float(there) / maxi(1, company)
	for i in AGAINST_MOST.size():
		if ratio < float(AGAINST_MOST[i]):
			return i
	return AGAINST_MOST.size()


const AGAINST_MOST := [0.6, 0.9, 1.2, 1.75, 2.6]


static func against_text(there: int, company: int) -> String:
	match against(there, company):
		0:
			return Loc.t("far fewer than the company")
		1:
			return Loc.t("fewer than the company")
		2:
			return Loc.t("about as many as the company")
		3:
			return Loc.t("more than the company")
		4:
			return Loc.t("about twice the company")
	return Loc.t("several times the company")


## The word under a band on the map: pale when they are no more than the company, amber when more, red from twice as many on.
static func color(there: int, company: int) -> Color:
	var a := against(there, company)
	return Color(1, 0.92, 0.85) if a <= 2 else Color(1.0, 0.76, 0.35) if a == 3 else Color(1.0, 0.48, 0.4)


## What the band's own size means, for its tooltip.
static func tip(kind: String, own: int, numbered: bool, lair := false) -> String:
	if numbered:
		return Loc.t("These are whoever is left of them: nobody fills their ranks.")
	if lair:
		match kind:
			"stragglers":
				return Loc.t("A half-empty lair: half its usual fighters. Garrisons grow with the company.")
			"small":
				return Loc.t("A small garrison: three quarters of the usual one. Garrisons grow with the company.")
			"large":
				return Loc.t("A large garrison: half again the usual one. Garrisons grow with the company.")
			"host":
				return Loc.t("A crowded lair: at least twice its usual fighters. Garrisons grow with the company.")
		return Loc.t("A garrison of the usual size. Garrisons grow with the company.")
	if own > 0:
		var slow := pace(kind, own) < 1.0
		return Loc.t("A band with a number of its own: it does not grow with the company, as others do.") \
			+ (" " + Loc.t("So many march slowly.") if slow else "")
	match kind:
		"stragglers":
			return Loc.t("Stragglers: half as many as usual. Warbands grow with the company.")
		"small":
			return Loc.t("A small band: three quarters of the usual number. Warbands grow with the company.")
		"large":
			return Loc.t("A large band: half again the usual number, and a tenth slower on the march. Warbands grow with the company.")
		"host":
			return Loc.t("A host: at least twice the usual number. It marches a quarter slower, so the company can outrun it.")
	return Loc.t("A band of the usual size. Warbands grow with the company.")
