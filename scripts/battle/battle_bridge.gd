class_name BattleBridge
extends RefCounted
## Step 46a: the Kalinov bridge, and what comes over it (docs/chudo_yudo.md). Every fighter stands on one tile, and this changes nothing of that:
## - the Chudo-Yudo's **body is ground**: BODY tiles nobody enters, across the bridge from side to side. It is never struck.
## - each **head is a fighter** on a tile of its own, bound to the body by its neck: never more than NECK tiles from it, over people and over the burning river;
## - every HEAVE_EVERY rounds **all of it moves** a tile toward the company's bank, shoving whole files of people before it. Somebody who has planted their feet holds it
##   back, at the cost of their breath. When it reaches the bank the night is lost.
## What a battle asks of it goes through Battle.bridge (null in every other battle).

const BOARD := Vector2i(30, 18)
## The burning river's columns, the bridge's rows, the body's tiles and the column its breast begins in.
const RIVER := Vector2i(10, 21)
const PLANKS := Vector2i(6, 11)
const BODY := Vector2i(4, 6)
const START := 20
const NECK := 3
const HEAVE_EVERY := 2
## What it costs somebody to hold all of it back: whoever cannot be moved (heels in the mud, spiked shoes, deck legs...).
const HOLD_BREATH := 25
## What the river does to whoever is pushed into it: Health, whatever the armor, and a condition of the armor. They are out again at once.
const SCORCH := Vector2i(8, 14)
## Who comes on each of the three nights.
const NIGHTS := {
	1: {"chudo_biter": 4, "chudo_burner": 2},
	2: {"chudo_biter": 5, "chudo_burner": 3, "chudo_old_head": 1, "chudo_hand": 1},
	3: {"chudo_biter": 7, "chudo_burner": 4, "chudo_old_head": 1, "chudo_hand": 1},
}
## Step 46b. A stump grows a head again this many rounds after the head fell, with this share of its Health; what a brand costs whoever carries it, to hit; what a
## swallowed fire does going the wrong way; what the old head's word gives the others against the one it names, to hit.
const REGROW := 2
const REGROWN := 0.5
const BRAND_LESS := 10
const CHOKE := Vector2i(12, 20)
const NAMED_HIT := 15
## The two braziers on the near bank, where a brand is taken.
const BRAZIERS := [Vector2i(8, 5), Vector2i(8, 12)]
## Where the necks leave the body, as shares of its picture (which faces left): the first six, spread over the whole breast, are the first night's.
## Read off the painted body (chudo_body_design, 2026-12-26), which has eleven: the twelfth comes out between two of them, behind.
const COLLARS := [Vector2(0.23, 0.30), Vector2(0.145, 0.21), Vector2(0.15, 0.30), Vector2(0.265, 0.14), Vector2(0.185, 0.48), Vector2(0.33, 0.315),
	Vector2(0.105, 0.35), Vector2(0.21, 0.14), Vector2(0.275, 0.475), Vector2(0.365, 0.18), Vector2(0.12, 0.48), Vector2(0.30, 0.22)]
## How far its far forefoot reaches out before the front, in the picture's own pixels.
const FOREFOOT := 18.0
## Where the arm with the fiery finger comes out: low, at the breast's near side.
const SHOULDER := Vector2(0.40, 0.58)
## A head hangs this high over its tile, in the figures' own pixels.
const HANGS := 13

var battle: Battle
var night := 1
## The column of the body's breast.
var front := START
## The heads as they came, the fallen too: the place in the list is the neck.
var heads: Array = []
var crossed := false
## Step 46d: the company has the fiery finger of an earlier one: a brand can be lit at it anywhere.
var finger := false
## Step 46b: neck -> {"kit", "row" (of the bridge, where it hangs down before the breast), "grows" (the round), "burned"}.
var stumps := {}

var _body: Sprite2D = null
var _necks: Node2D = null


func _init(for_battle: Battle, which: int) -> void:
	battle = for_battle
	night = clampi(which, 1, NIGHTS.size())
	finger = Game.pending_battle.get("finger", false) == true
	front = START + (FARTHER if night == SLEEPY_NIGHT else 0)


# ------------------------------------------------------------------ the night (step 46c)

## The night on which half the company sleeps; how many nights may be lost before there is nothing left there to defend.
const SLEEPY_NIGHT := 3
const NIGHTS_TO_LOSE := 3
## That night it is this much farther off when they see it.
const FARTHER := 2


## Puts the company on the near bank: on the third night half of it asleep before the hut.
func take_the_bank(company: Array) -> void:
	if night != SLEEPY_NIGHT:
		battle._spawn_army(company, GameData.TEAM_PLAYER)
		return
	for c in body_cells(START):
		battle.grid.blocked.erase(c)
		battle.grid.obstacles.erase(c)
	for c in body_cells(front):
		battle.grid.blocked[c] = true
		battle.grid.obstacles[c] = "body"
	var tired := BattleHut.who_sleeps(company)
	battle._spawn_army(company.filter(func(c): return not tired.has(c)), GameData.TEAM_PLAYER)
	var hut := BattleHut.new(battle)
	battle.camp = hut
	hut.bed(tired)


## What a night leaves behind it: "night": the next one's heads (the same after a lost one: it comes again with as many); "lost": the nights lost so far; "burned": it
## was over the bridge, and the village is as after a sack; "over": "" while it goes on, "won" after the third, "gone" when there is nothing left to defend.
static func after_night(which: int, lost: int, won: bool) -> Dictionary:
	if won:
		return {"night": which + 1, "lost": lost, "burned": false, "over": "won" if which >= NIGHTS.size() else ""}
	return {"night": which, "lost": lost + 1, "burned": true, "over": "gone" if lost + 1 >= NIGHTS_TO_LOSE else ""}


## The end window's words for it.
func farewell(won: bool) -> Dictionary:
	if won:
		return {"title": battle.tr("The bridge is held"), "body": [
			battle.tr("Six heads went into the river, one after another, and the rest of it after them. By cockcrow there is only the smell. The village sleeps; nobody there will ever know how near it was."),
			battle.tr("Nine heads this time, and a hand. Whatever sends them has counted yours. Nobody says aloud what comes after six and nine."),
			battle.tr("Twelve heads. The bridge is quiet, and the river burns lower than it did. Somebody goes to look for a boot.")][night - 1]}
	return {"title": battle.tr("It is over the bridge"), "body": battle.tr("Behind you the sky over the village goes red. At cockcrow it comes back the way it went, slowly, full, and does not look at anybody. Tomorrow night it will come again, with as many heads.")}


# ------------------------------------------------------------------ the ground

## Lays the field on a grid of BOARD: the near bank, the river of fire ("flames": nobody stands in it, and it hides nobody), the bridge, the far bank, the body.
static func lay(grid: BattleGrid, rng: RandomNumberGenerator) -> void:
	grid.terrain.clear()
	grid.blocked.clear()
	grid.obstacles.clear()
	grid.mud.clear()
	grid._tile_tex.clear()
	for y in grid.height:
		for x in grid.width:
			var c := Vector2i(x, y)
			var river := x >= RIVER.x and x <= RIVER.y
			var bridge := river and y >= PLANKS.x and y <= PLANKS.y
			grid.terrain[c] = "planks" if bridge else "flames" if river else "road" if y >= PLANKS.x + 1 and y <= PLANKS.y - 1 else "grass"
			if river and not bridge:
				grid.blocked[c] = true
				grid.obstacles[c] = "flames"
			grid._tile_tex[c] = planks(rng.randi_range(0, 3)) if bridge else ember() if river else PixelArt.ground_texture(grid.terrain[c], rng.randi_range(0, 3), grid.climate)
	# A few stones on the near bank, off the deploying columns and the road to the bridge.
	for i in 7:
		var c := Vector2i(rng.randi_range(0, RIVER.x - 4), rng.randi_range(0, grid.height - 1))
		if grid.terrain[c] == "grass":
			grid.blocked[c] = true
			grid.obstacles[c] = "rock"
	for c in body_cells(START):
		grid.blocked[c] = true
		grid.obstacles[c] = "body"
	for c in BRAZIERS:
		grid.blocked[c] = true
		grid.obstacles[c] = "brazier"
	for c in BattleHut.cells():
		grid.blocked[c] = true
		grid.obstacles[c] = "hut"
	grid.pieces.clear()
	grid.queue_redraw()


static func body_cells(at: int) -> Array:
	var out: Array = []
	for x in range(at, at + BODY.x):
		for y in range(PLANKS.x, PLANKS.x + BODY.y):
			out.append(Vector2i(x, y))
	return out


static var _tiles := {}


## A tile of old oak planks laid across the way, charred at their ends, a nail here and there.
static func planks(which: int) -> Texture2D:
	if not _tiles.has(which):
		var dice := RandomNumberGenerator.new()
		dice.seed = hash(["planks", which])
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for x in 16:
			var plank := x / 4
			var tone := 0.88 + 0.16 * absf(sin(plank * 2.3 + which * 1.7))
			for y in 16:
				var c := Color8(98, 72, 50) if x % 4 != 0 else Color8(38, 28, 24)
				c = Color(c.r * tone, c.g * tone, c.b * tone)
				if x % 4 != 0 and dice.randf() < 0.12:
					c = c.darkened(0.22)
				elif x % 4 == 1:
					c = c.lightened(0.1)
				img.set_pixel(x, y, c)
			if x % 4 == 2 and dice.randf() < 0.5:
				img.set_pixel(x, 3 if dice.randf() < 0.5 else 12, Color8(150, 140, 126))
		_tiles[which] = ImageTexture.create_from_image(img)
	return _tiles[which]


## What lies under the river's fire where its picture is not drawn (a headless battle, the map of the board).
static func ember() -> Texture2D:
	if not _tiles.has("ember"):
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color8(120, 34, 14))
		_tiles["ember"] = ImageTexture.create_from_image(img)
	return _tiles["ember"]


# ------------------------------------------------------------------ the heads

## Brings the night's heads in, each on its tile.
func bring_in() -> Array:
	var kits: Array = []
	for kit in NIGHTS[night]:
		for i in int(NIGHTS[night][kit]):
			kits.append(kit)
	var roster: Array = battle._create_army(kits, true, GameData.MAX_TIER)
	var spots := _spots()
	for i in roster.size():
		var u := battle.put(roster[i], GameData.TEAM_ENEMY, spots[i])
		if u.sprite != null:
			u.sprite.offset.y -= HANGS
		heads.append(u)
	_join()
	return roster


## Which collar each head's neck comes out of: the highest head's the highest, so that they cross as little as may be.
var _collar_of: Array = []


func _join() -> void:
	var by_height := range(heads.size()).filter(func(i): return not is_hand(heads[i]))  # (the hand's arm has a place of its own)
	by_height.sort_custom(func(a, b): return [heads[a].cell.y, -heads[a].cell.x, a] < [heads[b].cell.y, -heads[b].cell.x, b])
	var holes := range(by_height.size())
	holes.sort_custom(func(a, b): return COLLARS[a].y < COLLARS[b].y)
	_collar_of.resize(heads.size())
	for k in by_height.size():
		_collar_of[by_height[k]] = holes[k]


## Where they begin: a row before the breast, one nearer, one farther; then the river's two sides, then farther out.
func _spots() -> Array:
	var out: Array = []
	for i in BODY.y:
		out.append(Vector2i(front - 1 - i % 2, PLANKS.x + i))
	out += [Vector2i(front - 1, PLANKS.x - 1), Vector2i(front - 1, PLANKS.y + 1), Vector2i(front - 3, PLANKS.x + 1), Vector2i(front - 3, PLANKS.x + 3),
		Vector2i(front + 1, PLANKS.x - 1), Vector2i(front + 1, PLANKS.y + 1)]
	# The hand comes last, whichever night: over the river before the breast, a tile farther out than the first heads: a hand nobody can get at would be no answer.
	if NIGHTS[night].has("chudo_hand"):
		var n := 0
		for kit in NIGHTS[night]:
			n += int(NIGHTS[night][kit])
		var at := Vector2i(front - 2, PLANKS.x - 1)
		out.erase(at)
		out.insert(n - 1, at)
	return out


static func is_hand(u: BattleUnit) -> bool:
	return is_head(u) and u.data.kit_id == "chudo_hand"


func hand() -> BattleUnit:
	for u in heads:
		if is_instance_valid(u) and is_hand(u) and u.is_alive() and battle.units.has(u):
			return u
	return null


func head_count() -> int:
	return heads.filter(func(u): return is_instance_valid(u) and not is_hand(u)).size()


# ------------------------------------------------------------------ the stumps (step 46b)

## A head has fallen: its neck draws back and hangs before the breast, in the row nearest to where it fell. (A hand is only gone.)
func fell(u: BattleUnit) -> void:
	var neck := heads.find(u)
	if neck < 0 or is_hand(u):
		if is_hand(u):
			battle.hud.log_message("[color=#9fe0a0]%s[/color]" % battle.tr("The finger goes out. What falls now stays down."))
		return
	stumps[neck] = {"kit": u.data.kit_id, "row": clampi(u.cell.y, PLANKS.x, PLANKS.y), "grows": battle.round_number + REGROW, "burned": false}
	if regrows():
		battle.hud.log_message(battle.tr("The neck draws back, and something is already moving in the stump. Burn it: a head will be there again in %d rounds.") % REGROW)


## Do its heads come back? On the first night by themselves; afterwards as long as the hand is there.
func regrows() -> bool:
	return night == 1 or hand() != null


## The necks a head may yet come out of.
func open_stumps() -> Array:
	return stumps.keys().filter(func(n): return not stumps[n]["burned"])


## Is there still something to fight, with no head up?
func lives() -> bool:
	return not crossed and regrows() and not open_stumps().is_empty()


## The tile of the body before which a stump hangs.
func stump_cell(neck: int) -> Vector2i:
	return Vector2i(front, int(stumps[neck]["row"]))


## The open stumps somebody standing on "c" could hold a brand to: before the breast, in its row or the ones beside it.
func stumps_beside(c: Vector2i) -> Array:
	var near := open_stumps().filter(func(n): return c.x < front and BattleGrid.manhattan(c, stump_cell(n)) <= 2)
	near.sort_custom(func(a, b): return [int(stumps[a]["grows"]), a] < [int(stumps[b]["grows"]), b])
	return near


func burn(neck: int, by: BattleUnit) -> void:
	stumps[neck]["burned"] = true
	battle.hud.log_message(battle.tr("%s holds the fire to the stump until it stops moving. %d of %d necks are done with.") % [battle._name_bb(by), stumps.values().filter(func(s): return s["burned"]).size(), head_count()])
	battle._float_text(by, battle.tr("Burned!"), Color(1.0, 0.72, 0.35))


## A fire pot broken on these tiles: every stump beside one of them.
func pot(cells: Array, by: BattleUnit) -> void:
	for n in open_stumps():
		if cells.any(func(c): return BattleGrid.manhattan(c, stump_cell(n)) <= 1):
			burn(n, by)


## A head comes out of a stump again: the same kind, with half its Health, over the nearest tile that is free.
func grow(neck: int) -> void:
	var cell := _another_near(stump_cell(neck) + Vector2i.LEFT)
	if cell == Battle.NO_CELL:
		stumps[neck]["grows"] = battle.round_number + 1  # no room: next round
		return
	var u := battle.mech.summon(str(stumps[neck]["kit"]), GameData.TEAM_ENEMY, cell)
	u.data.hp = maxi(1, roundi(u.data.max_hp * REGROWN))
	if u.sprite != null:
		u.sprite.offset.y -= HANGS
	heads[neck] = u
	stumps.erase(neck)
	battle.hud.log_message("[color=#ffb070]%s[/color]" % battle.tr("A new head comes out of the stump, wet and blinking: %s.") % battle._name_bb(u))
	battle._float_text(u, battle.tr("Grown again!"), Color(0.75, 0.95, 0.5))


func _another_near(c: Vector2i) -> Vector2i:
	var best := Battle.NO_CELL
	var best_key := []
	for x in range(front - NECK, front + BODY.x + NECK):
		for y in range(PLANKS.x - NECK, PLANKS.x + BODY.y + NECK):
			var at := Vector2i(x, y)
			if within_neck(at) and battle.unit_at(at) == null:
				var key := [BattleGrid.manhattan(at, c), at.x, at.y]
				if best == Battle.NO_CELL or key < best_key:
					best = at
					best_key = key
	return best


## At the start of a round: the stumps whose time has come.
func grow_back() -> void:
	if not regrows():
		return
	for n in open_stumps():
		if battle.round_number >= int(stumps[n]["grows"]):
			grow(n)


# ------------------------------------------------------------------ fire (step 46b)

## Can they take a brand here: from a brazier beside them, or lit from the one a friend beside them carries?
func brand_here(u: BattleUnit) -> bool:
	return not u.brand and (finger or BRAZIERS.any(func(c): return BattleGrid.manhattan(c, u.cell) == 1) \
		or battle.units.any(func(o): return o.team == u.team and o.brand and o.is_alive() and BattleGrid.manhattan(o.cell, u.cell) == 1))


## Everybody a breath toward "target" goes over: the straight line from the head, as far as it reaches.
func in_breath(u: BattleUnit, target: BattleUnit) -> Array:
	var dir := (target.cell - u.cell).sign()
	var out: Array = []
	for k in range(1, battle.mech.act_range(u, "breathe_fire") + 1):
		var o := battle.unit_at(u.cell + dir * k)
		if o != null and o.team != u.team and o.is_alive():
			out.append(o)
	return out


func breath_tiles(u: BattleUnit, target: BattleUnit) -> Array:
	var dir := (target.cell - u.cell).sign()
	return range(1, battle.mech.act_range(u, "breathe_fire") + 1).map(func(k): return u.cell + dir * k).filter(func(c): return battle.grid.is_walkable(c))


## A wound while the fire is on its way down: into the head itself and the one nearest to it.
func choke(u: BattleUnit) -> void:
	u.gathered = false
	battle.hud.log_message("[color=#9fe0a0]%s[/color]" % battle.tr("The fire goes down the wrong way!"))
	var others := heads.filter(func(o): return is_instance_valid(o) and o != u and o.is_alive() and battle.units.has(o) and not is_hand(o))
	others.sort_custom(func(a, b): return [BattleGrid.manhattan(a.cell, u.cell), a.number] < [BattleGrid.manhattan(b.cell, u.cell), b.number])
	for o in [u] + others.slice(0, 1):
		if o.is_alive():
			Flasks.burn(battle, o, CHOKE)


static func is_head(u: BattleUnit) -> bool:
	return u != null and u.data != null and u.data.has_skill("on_a_neck")


## How far a tile is from the nearest of the body's.
func from_body(c: Vector2i, at := -1) -> int:
	var f := front if at < 0 else at
	var dx := maxi(0, maxi(f - c.x, c.x - (f + BODY.x - 1)))
	var dy := maxi(0, maxi(PLANKS.x - c.y, c.y - (PLANKS.x + BODY.y - 1)))
	return dx + dy


## Whether a head may be over this tile: within its neck of the body, not in it; over the river as well as over the planks.
func within_neck(c: Vector2i, at := -1) -> bool:
	var far := from_body(c, at)
	return far >= 1 and far <= NECK and battle.grid.in_bounds(c) and (battle.grid.is_walkable(c) or battle.grid.obstacles.get(c, "") == "flames")


# ------------------------------------------------------------------ the heave

## At the start of a round: every HEAVE_EVERY rounds the whole of it comes a tile nearer.
func heave() -> void:
	if crossed or battle.round_number <= 1 or battle.round_number % HEAVE_EVERY != 1 or not (lives() or heads.any(func(u): return is_instance_valid(u) and u.is_alive() and battle.units.has(u))):
		return
	var files := range(PLANKS.x, PLANKS.x + BODY.y).map(func(y): return file(y))
	# Whoever has planted their feet holds all of it back, while they have the breath for it.
	for u in files.reduce(func(all, f): return all + f, []):
		if not is_head(u) and battle.immovable(u) and u.fatigue + HOLD_BREATH <= u.max_fatigue:
			u.add_fatigue(HOLD_BREATH)
			battle._float_text(u, battle.tr("Holds!"), Color(0.85, 0.9, 1.0))
			battle.hud.log_message(battle.tr("The Chudo-Yudo throws its weight against %s, who has planted their feet, and does not get by (%d fatigue).") % [battle._name_bb(u), HOLD_BREATH])
			return
	for f in files:
		if not f.is_empty() and not _room(f[-1].cell + Vector2i.LEFT):
			battle.hud.log_message(battle.tr("The Chudo-Yudo throws its weight against the crowd before it, and there is nowhere left for them to go."))
			return
	battle.hud.log_message("[color=#ffb070]%s[/color]" % battle.tr("The bridge groans: the Chudo-Yudo heaves itself a step nearer."))
	var next := front - 1
	var gone := {}
	for f in files:
		var back: Array = f.duplicate()
		back.reverse()
		for u in back:  # the hindmost first, to make room
			gone[u] = true
			await u.move_along([u.cell + Vector2i.LEFT], battle.grid, is_head(u))
		if f.any(func(u): return not is_head(u)):
			battle.hud.log_message(battle.tr("%s shoved back.") % ", ".join(f.filter(func(u): return not is_head(u)).map(func(u): return battle._name_bb(u))))
	# The other heads go with it, the foremost first; one that has no room to stays where it is while its neck still reaches, or finds itself another tile.
	var live: Array = heads.filter(func(u): return is_instance_valid(u) and u.is_alive() and battle.units.has(u) and not gone.has(u))
	live.sort_custom(func(a, b): return [a.cell.x, a.cell.y] < [b.cell.x, b.cell.y])
	for u in live:
		var to: Vector2i = u.cell + Vector2i.LEFT
		if not (within_neck(to, next) and battle.unit_at(to) == null):
			to = u.cell if within_neck(u.cell, next) else _another(u, next)
		if to != u.cell and to != Battle.NO_CELL:
			await u.move_along([to], battle.grid, true)
	for c in body_cells(front):
		battle.grid.blocked.erase(c)
		battle.grid.obstacles.erase(c)
	front = next
	for c in body_cells(front):
		battle.grid.blocked[c] = true
		battle.grid.obstacles[c] = "body"
	battle.grid.queue_redraw()
	battle.mech.check_holds()
	if _body != null:
		var t := _body.create_tween()
		t.tween_property(_body, "position", body_place(), 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
		await t.finished
	battle.refresh_fog()
	if front < RIVER.x:
		crossed = true
		battle.hud.log_message("[color=#ff8a70]%s[/color]" % battle.tr("It is over. Its breast is on the bank, and there is nothing behind you but the village."))


## Everybody who stands one behind another from the breast on, in a row of the bridge: they are shoved together.
func file(row: int) -> Array:
	var out: Array = []
	var c := Vector2i(front - 1, row)
	while battle.unit_at(c) != null:
		out.append(battle.unit_at(c))
		c.x -= 1
	return out


func _room(c: Vector2i) -> bool:
	return battle.grid.is_walkable(c) and battle.unit_at(c) == null


## Where a head can go with so many steps: over people and over the river, as far as its neck; as BattleGrid.flood gives it.
func ways(u: BattleUnit, steps: int, danger: Dictionary) -> Dictionary:
	var seen := {u.cell: {"dist": 0, "prev": u.cell, "risk": 0, "path": []}}
	if is_hand(u):
		return seen  # it lies where it lies
	var edge: Array = [u.cell]
	while not edge.is_empty():
		var cur: Vector2i = edge.pop_front()
		if int(seen[cur]["dist"]) >= steps:
			continue
		for dir in BattleGrid.DIRS:
			var n: Vector2i = cur + dir
			if seen.has(n) or not within_neck(n):
				continue
			seen[n] = {"dist": int(seen[cur]["dist"]) + 1, "prev": cur, "risk": int(seen[cur]["risk"]) + (1 if danger.has(cur) else 0), "path": (seen[cur]["path"] as Array) + [n]}
			edge.append(n)
	for c in seen.keys():
		if c != u.cell and battle.unit_at(c) != null:
			seen.erase(c)  # over somebody, but not onto them
	return seen


func _another(u: BattleUnit, at: int) -> Vector2i:
	var best := Battle.NO_CELL
	var best_key := []
	for x in range(at - NECK, at + BODY.x + NECK):
		for y in range(PLANKS.x - NECK, PLANKS.x + BODY.y + NECK):
			var c := Vector2i(x, y)
			if within_neck(c, at) and battle.unit_at(c) == null and not body_cells(at).has(c):
				var key := [BattleGrid.manhattan(c, u.cell), c.x, c.y]
				if best == Battle.NO_CELL or key < best_key:
					best = c
					best_key = key
	return best


## Pushed into the river from the bridge or the bank: scorched, and out again where they stood.
func scorch(u: BattleUnit, by: BattleUnit) -> void:
	battle.hud.log_message(battle.tr("%s goes into the burning river to the knees, and is out again faster.") % battle._name_bb(u))
	battle.mech.knock_armor(u)
	await battle._shield_wound(by, u, battle.rng.randi_range(SCORCH.x, SCORCH.y))


# ------------------------------------------------------------------ what is seen

## The burning river, the body and its necks. Only drawn: nothing in the rules asks them.
func draw_in() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var shader: Shader = load("res://shaders/burning_river.gdshader")
	for rows in [Vector2i(0, PLANKS.x - 1), Vector2i(PLANKS.y + 1, BOARD.y - 1)]:
		var fire := ColorRect.new()
		fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fire.position = Vector2(RIVER.x, rows.x) * BattleGrid.TILE
		fire.size = Vector2(RIVER.y - RIVER.x + 1, rows.y - rows.x + 1) * BattleGrid.TILE
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("tiles", fire.size / BattleGrid.TILE)
		m.set_shader_parameter("from", Vector2(RIVER.x, rows.x))
		fire.material = m
		battle.board.add_child(fire)
		battle.board.move_child(fire, battle.grid.get_index() + 1)
	_body = Sprite2D.new()
	_body.texture = load("res://assets/units/beasts/chudo_body.png")
	_body.centered = false
	_body.scale = Vector2(2, 2)
	_body.offset = Vector2(-BODY.x * 16.0 - FOREFOOT, -_body.texture.get_height())  # its breast at the front, its haunches and tail out behind
	_body.position = body_place()
	battle.entities.add_child(_body)
	_necks = NeckLayer.new()
	_necks.bridge = self
	battle.entities.add_child(_necks)
	for c in BRAZIERS:
		var s := Sprite2D.new()
		s.texture = brazier()
		s.centered = false
		s.scale = Vector2(2, 2)
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
		s.position = battle.grid.cell_to_world(c)
		battle.entities.add_child(s)
	BattleHut.draw_in(battle)
	var dusk := CanvasModulate.new()  # night, and the fire's light on everything
	dusk.color = Color(0.86, 0.68, 0.66)
	battle.add_child(dusk)


## An iron basket of coals on three legs.
static func brazier() -> Texture2D:
	if not _tiles.has("brazier"):
		var img := Image.create(22, 30, false, Image.FORMAT_RGBA8)
		var iron := Color8(38, 34, 36)
		for y in range(17, 29):
			for x in [5 - (y - 17) / 5, 11, 16 + (y - 17) / 5]:
				img.fill_rect(Rect2i(x, y, 2, 1), iron)
		for y in range(11, 18):
			img.fill_rect(Rect2i(3 + (y - 11) / 2, y, 16 - (y - 11) / 2 * 2, 1), iron if y % 3 != 1 else Color8(196, 70, 24))
		for p in [[4, 9, 14, 3, "f0902c"], [6, 5, 10, 5, "ffb84a"], [8, 1, 5, 6, "e86a1c"], [9, 6, 4, 5, "ffe9a0"]]:
			img.fill_rect(Rect2i(p[0], p[1], p[2], p[3]), Color(p[4]))
		_tiles["brazier"] = ImageTexture.create_from_image(img)
	return _tiles["brazier"]


func body_place() -> Vector2:
	return Vector2((front + BODY.x / 2.0) * BattleGrid.TILE, (PLANKS.x + BODY.y) * BattleGrid.TILE - 6.0)


## Where a neck leaves the body, on the board.
func collar(i: int) -> Vector2:
	var size := _body.texture.get_size() * 2.0
	var at: Vector2 = SHOULDER if i >= COLLARS.size() or _collar_of[i] == null else COLLARS[_collar_of[i]]
	return _body.position + _body.offset * 2.0 + at * size


## The necks: each a picture of its own (NeckArt), drawn anew only when its head or the body has moved; sorted with the people by where its head stands.
class NeckLayer extends Node2D:
	var bridge: BattleBridge
	var _sprites: Array = []
	var _was: Array = []
	const CHARRED := [Color8(10, 8, 8), Color8(22, 18, 18), Color8(34, 28, 27), Color8(48, 40, 38), Color8(74, 58, 52), Color8(30, 24, 23), Color8(150, 52, 20)]

	## Over each open stump that will be a head again: in how many rounds.
	var _marks := Node2D.new()
	var _marked := []

	func _ready() -> void:
		y_sort_enabled = true
		_marks.z_index = 20
		_marks.draw.connect(_draw_marks)
		add_child(_marks)

	func _stump_place(i: int) -> Vector2:
		return Vector2(bridge._body.position.x - BattleGrid.TILE * (BattleBridge.BODY.x / 2.0 + 0.1), int(bridge.stumps[i]["row"]) * BattleGrid.TILE + 30.0)

	func _draw_marks() -> void:
		for m in _marked:
			_marks.draw_circle(m[0], 11.0, Color(0.06, 0.05, 0.05, 0.9))
			_marks.draw_arc(m[0], 11.0, 0.0, TAU, 24, Color(0.62, 0.86, 0.36), 2.0)
			_marks.draw_string(ThemeDB.fallback_font, m[0] + Vector2(-11, 6), str(m[1]), HORIZONTAL_ALIGNMENT_CENTER, 22, 16, Color(0.85, 1.0, 0.6))

	func _process(_delta: float) -> void:
		var marks := []
		if bridge.regrows():
			for i in bridge.open_stumps():
				marks.append([_stump_place(i) + Vector2(-16, 0), maxi(1, int(bridge.stumps[i]["grows"]) - bridge.battle.round_number)])
		if marks != _marked:
			_marked = marks
			_marks.queue_redraw()
		for i in bridge.heads.size():
			if i >= _sprites.size():
				var s := Sprite2D.new()
				s.centered = false
				s.scale = Vector2(2, 2)
				add_child(s)
				_sprites.append(s)
				_was.append([])
			var from := bridge.collar(i)
			var to := from + Vector2(-34, 20)  # (a fallen head's: a stump, hanging)
			var hide: Array = NeckArt.HIDE
			if bridge.stumps.has(i):  # down before the breast, in its row; burned, it is black
				to = _stump_place(i)
				if bridge.stumps[i]["burned"]:
					hide = CHARRED
			var u = bridge.heads[i]
			var on: bool = is_instance_valid(u) and u.is_alive() and not u.is_queued_for_deletion()
			if on:
				to = u.position + u.sprite.position + Vector2(26, -HANGS * 2 - 34)
			var key := [Vector2i((from / 2.0).round()), Vector2i((to / 2.0).round()), hide == CHARRED]
			if key == _was[i]:
				continue
			_was[i] = key
			var neck := NeckArt.draw(Vector2(key[0]), Vector2(key[1]), sin(i * 1.7), hide)
			var s: Sprite2D = _sprites[i]
			s.texture = ImageTexture.create_from_image(neck["image"])
			var foot: float = (u.position.y if on else bridge.body_place().y) - 1.0
			s.position = Vector2(0, foot)
			s.offset = Vector2(neck["at"]) - Vector2(0, foot / 2.0)
