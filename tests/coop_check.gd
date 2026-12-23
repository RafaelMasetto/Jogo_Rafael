extends Node
## Step 40c: does a battle come out the same on two PCs? Not a suite: tools/coop_check.ps1 runs it. With --record it plays whole battles
## (tests/battle_bot.gd gives the orders) and writes them into tests/coop_records/, which go into git; without it, on the other PC, it plays
## those again and holds every turn against what the first PC wrote.
## Options after --: --record, --battles=a,b; --version only prints the rules' version.

const Bot := preload("res://tests/battle_bot.gd")
const FOLDER := "res://tests/coop_records/"
## Enough rounds for the lines to meet, people to fall and leaders to do what they do.
const ROUNDS := 9


func _ready() -> void:
	var names: Array = Bot.BATTLES.keys()
	var recording := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--record":
			recording = true
		elif arg.begins_with("--battles="):
			names = Array(arg.get_slice("=", 1).split(",", false))
	if OS.get_cmdline_user_args().has("--version"):  # step 40d: for tools/build_release.ps1
		print("RULES VERSION: ", BattleRecord.rules_version())
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute(FOLDER)
	Engine.time_scale = 60.0
	var apart := 0
	for name in names:
		if recording:
			await _record(name)
		elif not await _check(name):
			apart += 1
		Bot.tidy()
	get_tree().quit(1 if apart > 0 else 0)


func _record(name: String) -> void:
	Bot.set_up(name, 100 + Bot.BATTLES.keys().find(name))
	var b: Battle = await Bot.play(self, 9, ROUNDS)
	var ok := b.state == Battle.State.ENDED and b.record.write(FOLDER + name + ".json")
	print("COOP CHECK %s: %s (%d orders, %d turns)" % [name, "recorded" if ok else "NOT RECORDED", b.record.orders.size(), b.record.prints.size()])
	b.queue_free()
	await get_tree().process_frame


func _check(name: String) -> bool:
	var record := BattleRecord.read(FOLDER + name + ".json")
	if record.is_empty():
		print("COOP CHECK %s: NO RECORD (tools\\coop_check.ps1 -Record on the first PC, then commit and pull)" % name)
		return false
	var other: bool = record["rules"] != BattleRecord.rules_version()
	var b: Battle = await Bot.play_again(self, record)
	var same := b.replay.done and b.replay.fault == ""
	print("COOP CHECK %s: %s (%d orders, %d turns)%s" % [name, "the same" if same else "CAME APART: " + (b.replay.fault if b.replay.fault != "" else "it never ended"),
		record["orders"].size(), record["prints"].size(),
		" [the battle's scripts have changed since it was recorded%s]" % ("" if same else ": that may be why; record again and compare") if other else ""])
	b.queue_free()
	await get_tree().process_frame
	return same
