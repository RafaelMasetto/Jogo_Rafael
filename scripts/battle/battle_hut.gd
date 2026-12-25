class_name BattleHut
extends BattleCamp
## Step 46c: the third night at the Kalinov bridge. Half the company sleeps before the hut on the near bank, after two nights on their feet, and no noise from the
## bridge wakes them (unlike a camp caught at night). What does, as in the tale: something thrown at the hut, from anywhere, one thing a round: the first thing takes the
## door off and wakes one, the second brings half the roof down and wakes two, the third brings the hut down and wakes everybody. Or a hand on the shoulder
## (*Shake awake*: at once), the smelling salts, a din close by, a war horn. When nobody else is left standing, the quiet wakes them.

## The hut's tiles, its corner and its size; how many each thing thrown at it wakes.
const HUT := Rect2i(3, 12, 3, 2)
const WAKES := [1, 2, 99]

var thrown := 0
## The round of the last one: one a round, for everybody waits to see whether it did any good.
var thrown_round := 0
var _picture: Sprite2D = null


static func cells() -> Array:
	var out: Array = []
	for x in range(HUT.position.x, HUT.end.x):
		for y in range(HUT.position.y, HUT.end.y):
			out.append(Vector2i(x, y))
	return out


## Who sleeps: every other one of the company, so that no kind of fighter is missing at the bridge. The odd one stays up.
static func who_sleeps(company: Array) -> Array:
	return range(company.size()).filter(func(i): return i % 2 == 1).map(func(i): return company[i])


## Lays them down round the hut's door, the nearest tiles first, none within an arm's reach of another while there is room (or one would wake the next).
func bed(sleepers: Array) -> void:
	var door := Vector2i(HUT.position.x + 1, HUT.end.y)
	var beds: Array = []
	for x in range(0, BattleBridge.RIVER.x - 3):
		for y in range(HUT.position.y - 1, battle.grid.height):
			var c := Vector2i(x, y)
			var behind := c.y < HUT.position.y and c.y >= HUT.position.y - 2 and c.x >= HUT.position.x and c.x < HUT.end.x  # (its roof would hide them)
			if battle.grid.is_walkable(c) and battle.unit_at(c) == null and not behind:
				beds.append(c)
	beds.sort_custom(func(a, b): return [BattleGrid.manhattan(a, door), a.x, a.y] < [BattleGrid.manhattan(b, door), b.x, b.y])
	for c in sleepers:
		if beds.is_empty():
			break
		var apart := beds.filter(func(at): return not battle.units.any(func(o): return BattleGrid.manhattan(o.cell, at) == 1))
		var bed_cell: Vector2i = beds[0] if apart.is_empty() else apart[0]
		beds.erase(bed_cell)
		var u := battle.put(c, GameData.TEAM_PLAYER, bed_cell)
		u.set_asleep(true)
		u.unbuckle()


func sleepers() -> Array:
	return battle.units.filter(func(u): return u.asleep and u.is_alive())


## The fight does not wake them.
func noise() -> void:
	pass


## A new round: whoever was getting up is up. With nobody else on their feet, the rest wake.
func all_up() -> void:
	for u in battle.units:
		u.groggy = false
	if not sleepers().is_empty() and not battle.units.any(func(u): return u.is_company() and not u.is_animal() and u.is_alive() and not u.asleep and not u.is_fleeing()):
		wake(sleepers())
		for u in battle.units:
			u.groggy = false
		battle.hud.log_message("[color=#e0b060]%s[/color]" % battle.tr("It is the quiet that wakes them. Nobody is left on the bridge."))


## Up, but not yet in the fight: from the next round.
func wake(who: Array) -> void:
	for u in who:
		u.set_asleep(false)
		u.groggy = true
		battle._float_text(u, battle.tr("Huh?"), Color(0.95, 0.76, 0.3))
	if not who.is_empty():
		battle.refresh_fog()


func can_throw(u: BattleUnit) -> bool:
	return u.is_company() and not u.is_animal() and thrown_round < battle.round_number and thrown < WAKES.size() and not sleepers().is_empty()


## Those the next thing thrown would wake: the nearest to the hut's door.
func next_awake() -> Array:
	var door := Vector2i(HUT.position.x + 1, HUT.end.y)
	var who := sleepers()
	who.sort_custom(func(a, b): return [BattleGrid.manhattan(a.cell, door), a.number] < [BattleGrid.manhattan(b.cell, door), b.number])
	return who.slice(0, WAKES[mini(thrown, WAKES.size() - 1)])


func throw_at(u: BattleUnit) -> void:
	thrown_round = battle.round_number
	var said: String = [battle.tr("%s throws a mitten at the hut. It takes the door off its hinges. Somebody sits up."),
		battle.tr("%s throws a cap at the hut. Half the roof comes down."),
		battle.tr("%s pulls off a boot and throws it. The hut comes down, all of it, and everybody is awake.")][thrown] % battle._name_bb(u)
	battle.hud.log_message("[color=#e0b060]%s[/color]" % said)
	var who := next_awake()
	if not who.is_empty():
		battle.look_at_unit(who[0])  # the view goes to the hut: something happens there
	wake(who)
	thrown += 1
	if _picture != null:
		_picture.texture = picture(thrown)
		_picture.offset = Vector2(-_picture.texture.get_width() / 2.0, -_picture.texture.get_height())


## A din, or a horn ("far" for as far as anybody hears it).
func heard(u: BattleUnit, far := false) -> void:
	wake(sleepers().filter(func(o): return far or BattleGrid.manhattan(o.cell, u.cell) <= GameData.DIN_RANGE))


## The hut on the board, on every night (asleep before it only on the third).
static func draw_in(battle: Battle) -> void:
	var s := Sprite2D.new()
	s.texture = picture(0)
	s.centered = false
	s.scale = Vector2(2, 2)
	s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	s.position = Vector2((HUT.position.x + HUT.size.x / 2.0) * BattleGrid.TILE, HUT.end.y * BattleGrid.TILE - 2.0)
	battle.entities.add_child(s)
	if battle.camp is BattleHut:
		(battle.camp as BattleHut)._picture = s


static var _pictures := {}


## A log hut with a thatched roof, drawn by code until it is painted: whole, without its door, with half its roof, and a heap.
static func picture(state: int) -> Texture2D:
	if _pictures.has(state):
		return _pictures[state]
	var w := 62
	var img := Image.create(w, 60, false, Image.FORMAT_RGBA8)
	var ink := Color8(24, 18, 16)
	var logs := [Color8(104, 74, 48), Color8(86, 60, 40), Color8(122, 90, 58)]
	var straw := [Color8(150, 120, 66), Color8(124, 97, 54), Color8(172, 142, 82)]
	var dice := RandomNumberGenerator.new()
	dice.seed = 46
	if state >= 3:  # a heap of logs and straw
		for i in 26:
			var y := 58 - int(i * 0.8)
			var half := int(29.0 - i * 0.85)
			var x := w / 2 - half + dice.randi_range(0, 5)
			var long := dice.randi_range(14, maxi(15, half + 8))
			img.fill_rect(Rect2i(x, y - 3, mini(long, w - x), 4), ink)
			img.fill_rect(Rect2i(x + 1, y - 2, mini(long, w - x) - 2, 2), logs[i % 3] if i % 3 != 1 else straw[i % 2])
		_pictures[state] = ImageTexture.create_from_image(img)
		return _pictures[state]
	for row in 7:  # the walls
		img.fill_rect(Rect2i(6, 30 + row * 4, 50, 4), ink)
		img.fill_rect(Rect2i(7, 30 + row * 4, 48, 3), logs[row % 3])
		for x in [6, 53]:
			img.fill_rect(Rect2i(x, 31 + row * 4, 3, 2), logs[2])
	img.fill_rect(Rect2i(25, 37, 13, 21), ink)  # the door, and the dark behind it
	if state == 0:
		img.fill_rect(Rect2i(26, 38, 11, 20), logs[1])
		for x in [29, 33]:
			img.fill_rect(Rect2i(x, 38, 1, 20), ink)
		img.fill_rect(Rect2i(35, 47, 1, 3), Color8(150, 140, 126))
	else:
		img.fill_rect(Rect2i(39, 54, 17, 4), ink)
		img.fill_rect(Rect2i(40, 55, 15, 2), logs[1])
	img.fill_rect(Rect2i(11, 40, 8, 7), ink)
	img.fill_rect(Rect2i(12, 41, 6, 5), Color8(196, 138, 58))
	for y in range(4, 34):  # the roof
		var half := int(8 + (y - 4) * 0.78)
		for x in range(w / 2 - half, w / 2 + half):
			if x < 0 or x >= w or (state >= 2 and x > w / 2 + 2 and y < 30 - (x % 5)):
				continue
			var edge := y == 4 or y == 33 or x == w / 2 - half or x == w / 2 + half - 1
			img.set_pixel(x, y, ink if edge else straw[(x * 3 + y / 3 + dice.randi_range(0, 1)) % 3])
	if state >= 2:  # bare rafters
		for k in 3:
			for y in range(8 + k * 6, 32):
				img.fill_rect(Rect2i(w / 2 + 4 + k * 8, y, 2, 1), ink if y % 4 == 0 else logs[1])
	_pictures[state] = ImageTexture.create_from_image(img)
	return _pictures[state]
