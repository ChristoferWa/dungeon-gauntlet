extends SceneTree
## Run with a graphical display and --fixed-fps 15.
const Catalog = preload("catalog.gd")
const OUT := "res://environments/biomes/review/"

func _initialize() -> void:
	call_deferred("capture")

func frames(count: int) -> void:
	for i in count:
		await process_frame

func tap(at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.pressed = down
		root.push_input(event, true)
	await frames(3)

func capture() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_size = Vector2i(480, 800)
	seed(101)
	var game = preload("res://main.tscn").instantiate()
	game.save_path = "user://environment_review.save"
	game.loot.rng.seed = 101
	root.add_child(game)
	await frames(5)
	await tap(Vector2(239, 503))
	var graph = game.map_layer.find_children("*", "ScrollContainer", true, false)[0]
	await tap(graph.controls[1].get_global_rect().get_center())
	assert(game.active)
	game.loot.row = 2
	for id in Catalog.WORLDS:
		game.room.load_biome(&"cave" if id == &"cave" else &"crypt")
		for index in 5:
			var boss := index == 4
			game.room_kind = "boss" if boss else "combat"
			game.next_wave()
			game.auto_timer = 100
			var applied := Catalog.present(game.room, game.cartoon_canvas, id, index, boss)
			assert(applied)
			await frames(4)
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			assert(shot.get_size() == Vector2i(480, 800))
			var result := shot.save_webp(OUT + "%s_%s.webp" % [id, "boss" if boss else str(index)], false, 0.94)
			assert(result == OK)
			if index == 0 and "--motion" in OS.get_cmdline_user_args():
				for frame in 45:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(OS.get_user_data_dir() + "/%s%03d.png" % [id, frame])
	quit()
