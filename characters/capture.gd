extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _save(id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.save_png("res://characters/review/"+id+".png")==OK)

func _run() -> void:
	var demo := preload("preview.tscn").instantiate()
	root.add_child(demo)
	await process_frame
	await _save("knight")
	demo._play("attack")
	await demo.actor.contact
	await _save("contact")
	demo._select(0)
	for i in 2:
		for slot in ["weapon","shoulders","helmet"]:
			demo._cycle(slot)
		if i==1:
			for slot in ["cape","chest","shield"]:
				demo._cycle(slot)
		await _save("gear"+str(i+1))
	for i in 6:
		demo._select(1)
		await _save(demo.actor.kind.to_snake_case())
		if demo.actor.kind=="Bonecrawler":
			demo._play("die")
			await create_timer(.62).timeout
			await _save("bones")
		if demo.actor.kind=="Grave Hexer":
			demo._play("cast")
			await create_timer(.52).timeout
			await _save("casting")
	quit()
