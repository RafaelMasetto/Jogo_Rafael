extends Node
## Step 42f: how good the fighting pit's odds are (Pit.chance): whole bouts, the game's own battles played by the AI on both sides. A line a bout: the house's guess for the one
## on the company's side, whether they won, the rounds, the levels, and what the guess is made of (Health and armor of both, each one's blows). Then, for each fifth of the guesses, how many won.
##
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 5 --path . res://tools/pit_sim.tscn -- --fast [--bouts=40] [--from=1] [--animals]

const BATTLE := preload("res://scenes/battle.tscn")
const STUCK := 60.0


func _ready() -> void:
	Loc.set_language("en", false)
	var want := {"--bouts": "40", "--from": "1", "--animals": ""}
	for arg in OS.get_cmdline_user_args():
		want[str(arg).get_slice("=", 0)] = str(arg).get_slice("=", 1) if str(arg).contains("=") else "yes"
	Engine.time_scale = 60.0
	Game.debug_fast = true
	Game.autoplay = true
	var fifths := []
	for i in 5:
		fifths.append([0, 0, 0.0])
	var stuck := 0
	for s in range(int(want["--from"]), int(want["--from"]) + int(want["--bouts"])):
		var dice := RandomNumberGenerator.new()
		dice.seed = s
		var animals: bool = want["--animals"] != ""
		var level := dice.randi_range(1, 9)
		var foe := Pit.beast(clampi(level + dice.randi_range(-1, 2), 1, Pets.MAX_LEVEL), dice) if animals else Pit.fighter(maxi(1, level + dice.randi_range(-2, 3)), dice)
		var ours := Pit.beast(level, dice) if animals else Pit.fighter(level, dice)
		ours.hp = roundi(ours.max_hp * dice.randf_range(0.6, 1.0))
		var guess := Pit.chance(ours, foe)
		var parts := [ours.hp, ours.armor_left(), foe.hp, foe.armor_left(), Pit.parts(ours, foe), Pit.parts(foe, ours)]
		var kits := "%s/%s" % [ours.gear("right_hand"), foe.gear("right_hand")]
		var goes := ours
		if animals:
			goes = Combatant.create("militia", dice, false)
			goes.pet = ours
		Game.company = [goes]
		Game.pending_battle = {"party_id": -1, "lair_id": -1, "faction": "", "party_name": foe.display_name, "enemies": [foe.kit_id], "tier": 0, "terrain": "pit", "climate": "temperate",
			"region": 0, "loot": 0, "battle_seed": s * 7919, "bout": {"foe": foe.to_dict(), "animal": 1 if animals else 0, "town": 0, "index": 0, "stake": 10, "prize": 10}}
		var b: Battle = BATTLE.instantiate()
		b.debug_stay = true
		add_child(b)
		var began := Time.get_ticks_msec()
		while b.state != Battle.State.ENDED and Time.get_ticks_msec() - began < STUCK * 1000.0:
			await get_tree().process_frame
		if b.state != Battle.State.ENDED:
			stuck += 1
			print("STUCK %d" % s)
		else:
			var won := b._outcome == GameData.Outcome.VICTORY
			print("BOUT %d %.3f %d %d %d %d %s %s" % [s, guess, int(won), b.round_number, level, foe.level, " ".join(parts.map(func(p): return str(p))).replace("[", "").replace("]", "").replace(",", ""), kits])
			var f: Array = fifths[mini(4, int(guess * 5.0))]
			f[0] += 1
			f[1] += int(won)
			f[2] += guess
		b.queue_free()
		await get_tree().process_frame
	for i in 5:
		if fifths[i][0] > 0:
			print("GUESS %d%%-%d%%: %d bouts, guessed %.0f%%, won %.0f%%" % [i * 20, i * 20 + 20, fifths[i][0], fifths[i][2] / fifths[i][0] * 100.0, 100.0 * fifths[i][1] / fifths[i][0]])
	print("STUCK: %d" % stuck)
	get_tree().quit()
