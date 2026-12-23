extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _save(label: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var prefix := "before" if "--before" in OS.get_cmdline_user_args() else "after"
	var path := "res://characters/review/v8/%s_%s.png" % [prefix,label]
	assert(root.get_texture().get_image().save_png(path)==OK)
	print(label," calls=",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," primitives=",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))

func _run() -> void:
	var preview := preload("preview.tscn").instantiate()
	root.add_child(preview)
	for i in 5:
		if i:
			preview._select(1)
		await _save(preview.actor.kind.to_snake_case())
	preview.free()
	var demo := preload("../environments/demo.tscn").instantiate()
	root.add_child(demo)
	var room = demo.get_node("Dungeon")
	for biome in [&"cave",&"crypt"]:
		room.load_biome(biome)
		room.show_paths(1)
		await create_timer(.48).timeout
		await _save(biome+"_single")
		room.show_paths()
		await create_timer(.48).timeout
		await _save(biome+"_double")
	demo.free()
	var game := preload("../main.tscn").instantiate()
	root.add_child(game)
	game.start_run()
	await create_timer(.24).timeout
	await _save("game")
	quit()
