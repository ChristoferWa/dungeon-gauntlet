extends SceneTree
var app

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	app = preload("showcase.tscn").instantiate()
	root.add_child(app)
	if "--film" in OS.get_cmdline_user_args():
		await film()
		quit()
		return
	for page in app.PAGES:
		app.show_page(page)
		await process_frame
		await process_frame
		await snap(page)
		if page=="abilities":
			app.demo_states()
			await create_timer(.55).timeout
			await snap("states")
		if page=="treasure":
			for b in app.screen.get_children():
				if b is Button and b.text=="Open chest":
					b.pressed.emit()
			await create_timer(.27).timeout
			await snap("opened")
		if page=="characters":
			for i in range(1,4):
				app.unit = i
				app.show_page(page)
				await snap("enemy"+str(i))
			app.unit = 0
	quit()

func snap(id:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(480,800))
	assert(img.save_png("res://ui/cartoon/review/"+id+".png")==OK)
	print(id," canvas ",root.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))

func film() -> void:
	for i in 192:
		match i:
			0: app.show_page("combat")
			10: app.command("pummel")
			29: app.command("block")
			48: app.show_page("upgrades")
			76: app.show_page("characters")
			86: app.swap()
			92: app.play("attack")
			111: app.swap()
			121: app.play("cast")
			141:
				app.unit = 3
				app.show_page("characters")
			149: app.play("cast")
			168: app.play("die")
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/toon/%03d.png"%i)
