extends SceneTree

var opened := 0

func _initialize() -> void:
	_run.call_deferred()

func _capture(label: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_png("res://environments/screenshots/" + label + ".png") == OK)

func _run() -> void:
	var demo := preload("demo.tscn").instantiate()
	root.add_child(demo)
	var room = demo.get_node("Dungeon")
	room.chest_opened.connect(func(): opened += 1)
	assert(not room.load_biome(&"invalid"))
	assert(room.enemy_spawns(3).size() == 3)
	await process_frame
	await _capture("cave")
	for side in [1,-1]:
		var fork = room.backdrop.texture
		room.show_paths(side)
		assert(room.backdrop.texture != fork)
		assert(room.backdrop.flip_h == (side<0))
		assert(room.paths.get_child(0).visible == (side<0))
		assert(room.paths.get_child(1).visible == (side>0))
		_tap(Vector2(240 - side * 124,158))
		assert(not room.busy)
		room.show_paths()
		assert(room.backdrop.texture == fork and not room.backdrop.flip_h)
		assert(room.paths.get_child(0).visible and room.paths.get_child(1).visible)
		room.show_paths(side)
		await create_timer(.48).timeout
		_tap(Vector2(240 + side * 124,158))
		assert(room.busy)
		assert(not room.transition_to(demo.hero,side))
		await room.encounter_ready
		assert(room.biome == &"crypt")
		assert(demo.hero.position.is_equal_approx(room.hero_spawn()))
		assert(room.tap.visible)
		await _capture("closed")
		_tap(Vector2(240,355))
		room.open_chest()
		await room.chest_opened
		assert(room.paths.visible)
		await _capture("crypt")
	assert(opened == 2)
	print("PASS dungeon smoke")
	quit()

func _tap(at: Vector2) -> void:
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = at
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		root.push_input(click,true)
