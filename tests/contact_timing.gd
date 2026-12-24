extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	seed(101)
	game.start_run()
	game.chapters._finish(true)
	await physics_frame
	game.choose_node(1)
	var initial: float = game.foes[0].hp
	var start := -1
	var contact := -1
	var pummel := -1
	for tick in range(1,151):
		await physics_frame
		if start<0 and game.attack_busy:
			start = tick
		if contact<0 and game.foes[0].hp<initial:
			contact = tick
			game.use_ability(2)
		if contact>=0 and game.foes[0].hp==initial-2*game.power:
			pummel = tick
			break
	print("Attack, contact, queued Pummel ticks ",[start,contact,pummel])
	var ok := [start,contact,pummel]==[42,65,105]
	if not ok: push_error("Combat cadence changed")
	for player in game.find_children("*","AudioStreamPlayer",true,false): player.stop()
	OS.delay_msec(100)
	game.queue_free()
	await process_frame
	quit(int(not ok))
