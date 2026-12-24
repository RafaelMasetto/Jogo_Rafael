class_name BattlePit
extends RefCounted
## Step 42f (Pit): a bout in the fighting pit as a battle: who stands where in the ring, and the crowd round it. What a bout changes in the
## rules asks Battle.bout: nobody is injured or scarred, a lost nerve is a lost bout, an animal may hold the ring alone.

const BOARD := Vector2i(18, 12)
## How far from the middle each begins, in tiles.
const APART := 3
const CROWD := 22

var battle: Battle
## Pending battle's "bout": "foe" (their sheet), "animal": 0 a person's bout, 1 or 2 which of the handler's animals goes in.
var animal := 0


func _init(for_battle: Battle, bout: Dictionary) -> void:
	battle = for_battle
	animal = int(bout.get("animal", 0))


static func middle() -> Vector2i:
	return Vector2i(BOARD.x / 2, BOARD.y / 2)


## The company's one: a person in the ring with nothing on the leash; or, for an animal's bout, its handler, at the rail.
func bring_in(ours: Combatant) -> void:
	var c := middle() - Vector2i(APART if animal == 0 else BattleGrid.PIT_RING.x + 2, 0)
	var u := battle.put(ours, GameData.TEAM_PLAYER, c)
	for second in [false, true]:
		if animal != (2 if second else 1):
			if second:
				u.leashed2 = null
				ours.second_at_heel = false
			else:
				u.leashed = null
				ours.at_heel = false


func bring_foe(foe: Combatant) -> void:
	battle.put(foe, GameData.TEAM_ENEMY, middle() + Vector2i(APART, 0))


## Once the sides are counted: the animal goes in, and its handler has no part in the fight but to give it orders.
func let_in() -> void:
	if animal == 0:
		return
	var u: BattleUnit = battle.units.filter(func(o): return o.is_company())[0]
	battle.units.erase(u)
	battle.mech.unleash(u, middle() - Vector2i(APART, 0), animal == 2)


## Townspeople round the ring: only drawn. Their dice are their own.
func draw_crowd(dice_seed: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([dice_seed, "crowd"])
	var cells: Array = battle.grid.blocked.keys().filter(func(c): return c.y > 0 and not battle.grid.obstacles.has(c) and BattleGrid.pit_depth(c, BOARD.x, BOARD.y) < 1.75)
	var races := GameData.playable_races()
	for i in mini(CROWD, cells.size()):
		var c: Vector2i = cells.pop_at(dice.randi() % cells.size())
		if animal > 0 and BattleGrid.manhattan(c, middle() - Vector2i(BattleGrid.PIT_RING.x + 2, 0)) <= 1:
			continue  # the handler's place
		var who := Combatant.create(["militia", "merchant", "caravan_guard", "thug"][dice.randi() % 4], dice, false, str(races[dice.randi() % races.size()]))
		for slot in ["right_hand", "left_hand"]:
			who.set_gear(slot, "")
		var s := Sprite2D.new()
		s.texture = PixelArt.unit_texture(who, GameData.TEAM_PLAYER)
		s.centered = false
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
		var k := PixelArt.pixel_scale(s.texture)
		s.scale = Vector2(k if c.x < middle().x else -k, k)
		s.position = battle.grid.cell_to_world(c)
		s.modulate = Color(0.72, 0.7, 0.72)
		battle.entities.add_child(s)
