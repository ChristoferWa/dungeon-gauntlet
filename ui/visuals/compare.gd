extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func snap(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var state := "before" if "--before" in OS.get_cmdline_user_args() else "after"
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(480,800))
	assert(img.save_png("res://ui/visuals/review/"+state+"_"+id+".png")==OK)
	print(id," ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	var preview := preload("../../characters/preview.tscn").instantiate()
	root.add_child(preview)
	await snap("sword")
	preview._cycle("weapon")
	await snap("axe")
	for i in 6:
		preview._select(1)
		await snap(preview.actor.kind.to_snake_case())
	preview.free()
	var game := preload("../../main.tscn").instantiate()
	root.add_child(game)
	game.start_run()
	await snap("combat")
	if "--before" in OS.get_cmdline_user_args():
		game.best = 9999
		game.finish_wave()
		await snap("reward")
		game.phase = "chest"
		game.show_gear_rewards()
		await snap("gear")
	quit()
