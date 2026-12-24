class_name Training
extends RefCounted
## Step 42d (docs/facilities.md, *Men and beasts*): the training ground. A member stays behind some days and comes back a level higher, never nearer than
## BEHIND levels to the company's best: it is for those who lag. Or somebody unlearns what they know, and has every skill point back to spend anew.

const BEHIND := 2
## XP taught a day; the fewest and the most days of a stay; gold a day, and for each XP; the mood they come back with, on top of their own.
const XP_A_DAY := 50
const DAYS := Vector2i(3, 12)
const DAY_PRICE := 12
const XP_PRICE := 0.5
const MOOD := 3
## Learning anew: gold, and more for each skill.
const ANEW_PRICE := 40
const ANEW_SKILL_PRICE := 20


## The highest level they train anybody to.
static func cap() -> int:
	return Game.company.reduce(func(most, m): return maxi(most, m.level), 1) - BEHIND


## What a stay would teach "m": what is left to their next level.
static func xp_for(m: Combatant) -> int:
	return maxi(1, m.next_level_xp() - m.xp)


static func days_for(m: Combatant) -> int:
	return clampi(ceili(xp_for(m) / float(XP_A_DAY)), DAYS.x, DAYS.y)


static func price(t: Town, m: Combatant) -> int:
	return maxi(1, roundi((days_for(m) * DAY_PRICE + xp_for(m) * XP_PRICE) / Game.price_factor(t)))


## Why "m" cannot stay to train here ("" if they can; the gold aside).
static func block_reason(m: Combatant) -> String:
	if m.next_level_xp() < 0 or m.level >= cap():
		return Loc.t("They train nobody past level %d: two below the company's best.") % maxi(1, cap())
	if Game.company.size() < 2:
		return Loc.t("Somebody has to go on.")
	if Game.company.filter(func(o): return o != m and o.hp > 0).is_empty():
		return Loc.t("Somebody has to go on.")
	return ""


static func send(t: Town, m: Combatant) -> bool:
	var cost := price(t, m)
	if not Facilities.has(t, "training_ground") or t.is_sacked(Game.day()) or not Game.company.has(m) or block_reason(m) != "" or Game.gold < cost:
		return false
	Game.gold -= cost
	var xp := xp_for(m)
	var days := days_for(m)
	Game.add_log(Loc.t("%s stays at the training ground of %s (%d gold).") % [m.display_name, t.display_name, cost])
	Game.send_away(m, days, "drill", m.mood + MOOD)
	Game.away[-1]["xp"] = xp
	return true


static func anew_price(t: Town, m: Combatant) -> int:
	return maxi(1, roundi((ANEW_PRICE + ANEW_SKILL_PRICE * m.skills.size()) / Game.price_factor(t)))


static func learn_anew(t: Town, m: Combatant) -> bool:
	var cost := anew_price(t, m)
	if not Facilities.has(t, "training_ground") or t.is_sacked(Game.day()) or not Game.company.has(m) or m.skills.is_empty() or Game.gold < cost:
		return false
	Game.gold -= cost
	var back := m.unlearn_skills()
	if m.has_two_weapons() and not m.can_hold_second():  # a second weapon needs its skill
		Game.unequip_to_stash(m, "left_hand")
	Game.rest_pet(m, true)  # step 43d: and a second leash its own
	Game.add_log(Loc.t("%s begins anew at the training ground of %s (%d gold): %d skill points to spend.") % [m.display_name, t.display_name, cost, back])
	return true
