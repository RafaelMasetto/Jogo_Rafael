class_name Players
extends RefCounted
## Step 40a (docs/coop.md): the people playing one company together. Each fighter is some player's (Combatant.player, an
## index into Game.players; 0 is the captain), who gives their orders in battle and spends their level-up points.
## Everything else is shared. On one PC the game only shows whose fighter is whose and whose turn it is: it forbids
## nothing. Somebody playing alone has no players at all (Game.players is empty) and sees none of this.

## How many the game offers. The rest is ready for as many as there are COLORS.
const MOST := 2
## Each player's colour, the captain's first: the company's own blue, then others unlike the enemy's red, the allies'
## green and the gold of whoever must survive.
const COLORS := [Color(0.4, 0.65, 1.0), Color(0.93, 0.5, 0.9), Color(0.96, 0.96, 0.92), Color(0.35, 0.88, 0.86)]
const NAME_LENGTH := 14


## Whether more than one person plays this campaign.
static func shared() -> bool:
	return Game.players.size() > 1


## The names as the campaign keeps them (from the picker, a save or --players): as many as there are colours, each cut to
## its length; "" for one left without a name (name_of gives it one). Fewer than two: nobody, somebody plays alone.
static func clean(names) -> Array:
	var out: Array = []
	if names is Array:
		for n in names.slice(0, COLORS.size()):
			out.append(str(n).strip_edges().left(NAME_LENGTH))
	return out if out.size() > 1 else []


static func name_of(player: int) -> String:
	var given := str(Game.players[player]) if player >= 0 and player < Game.players.size() else ""
	return given if given != "" else default_name(player)


static func default_name(player: int) -> String:
	return Loc.t("Player %d") % (player + 1)


static func color(player: int) -> Color:
	return COLORS[clampi(player, 0, COLORS.size() - 1)]


## Shares these fighters out in turn: the first to the captain, the second to the next player...
static func share_out(members: Array) -> void:
	for i in members.size():
		members[i].player = i % maxi(1, Game.players.size())


## Who gets the next one to join: whoever has the fewest fighters (the captain, then the others, when they are level).
static func fewest() -> int:
	var best := 0
	for p in Game.players.size():
		if fighters_of(p).size() < fighters_of(best).size():
			best = p
	return best


static func fighters_of(player: int) -> Array:
	return Game.company.filter(func(m): return m.player == player)


## The player after this one, round to the captain again.
static func after(player: int) -> int:
	return (player + 1) % maxi(1, Game.players.size())


## Whoever is at this PC: on one PC the game refuses nobody.
const HERE := -1


## Step 40c: whether "player" may give this order of a battle (BattleOrder) for fighter "m". Their own fighters only; the retreat, and the word to
## begin once the company is placed, are the captain's.
static func may_order(player: int, what: String, m: Combatant) -> bool:
	if player == HERE or not shared():
		return true
	if what == "retreat" or what == "begin":
		return player == 0
	return m != null and m.player == player


## What a fighter's mark says on hover.
static func tip(m: Combatant) -> String:
	return Loc.t("Player: %s") % name_of(m.player) + "\n" \
		+ Loc.t("Whoever plays this fighter gives their orders in battle and spends their level-up points. The gold, the stash and the road belong to everybody. The Company screen can hand a fighter over.")


## The mark: a dot and the name, in the player's colour.
static func tag(m: Combatant, font_size := 14) -> Label:
	var l := UIStyle.label("", font_size)
	l.name = "PlayerTag"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # a name is never a text of the game's
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	set_tag(l, m)
	return l


static func set_tag(l: Label, m: Combatant) -> void:
	l.text = "● " + name_of(m.player)
	l.add_theme_color_override("font_color", color(m.player))
	l.tooltip_text = tip(m)


## The level ups of a battle, for its end window: [[Combatant, text], ...] on one line, or a line for each player.
static func level_ups_text(list: Array) -> String:
	if not shared():
		return Loc.t("▲ Level up: %s") % ", ".join(list.map(func(e): return e[1]))
	var lines: Array = []
	for p in Game.players.size():
		var theirs := list.filter(func(e): return e[0].player == p)
		if not theirs.is_empty():
			lines.append(Loc.t("▲ Level up, %s: %s") % [name_of(p), ", ".join(theirs.map(func(e): return e[1]))])
	return "\n".join(lines)
