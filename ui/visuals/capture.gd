extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	var preview := preload("preview.tscn").instantiate()
	root.add_child(preview)
	for id in preview.PAGES:
		preview.show_page(id)
		await create_timer(.48 if id in ["wrath","whirlwind"] else .11).timeout
		await snap(id)
		if id=="armory" and is_instance_valid(preview.model):
			for i in preview.S.Forge.IDS.size():
				preview.weapon_index = i
				preview.show_page(id)
				await snap("model_"+preview.S.Forge.IDS[i])
			preview.weapon_index = 3
	quit()

func snap(id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(480,800))
	assert(img.save_png("res://ui/visuals/review/"+id+".png")==OK)
	print(id," canvas ",root.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," 3d ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
