extends SceneTree
const Stage = preload("res://ui/cartoon/stage.gd")
const Adapter = preload("adapter.gd")
const Catalog = preload("catalog.gd")
const OUT := "res://characters/biome_enemies/review/"

func _initialize():
	run.call_deferred()

func capture(stage, file:String):
	await RenderingServer.frame_post_draw
	var image:Image = stage.world.get_texture().get_image()
	assert(image.get_size()==Vector2i(480,800))
	var result := image.save_png(OUT+file+".png")
	assert(result==OK)

func run():
	assert(Catalog.ROWS.size()==24 and Catalog.lookup("missing").is_empty())
	for act in 5:
		var stage := Stage.new()
		stage.live = true
		root.add_child(stage)
		stage.size = Vector2(480,800)
		stage.world.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var ids:Array = Catalog.ACTS[act]
		var actors := []
		for i in 5:
			var p := Catalog.lookup(ids[i])
			assert(Catalog.lookup(p.name).id==ids[i] and p.body!=null)
			var pos := Vector2(120+240*(i%2),210+215*(i/2)) if i<4 else Vector2(240,715)
			actors.append(Adapter.attach(stage,ids[i],pos))
		await process_frame
		await capture(stage,"lineup%d"%act)
		for f in actors:
			f.anchor.free()
		stage.fighters.clear()
		stage.arena()
		stage.fighter(0,104,550,150)
		var boss := Adapter.attach(stage,ids[4],Vector2(323,518))
		await capture(stage,"boss%d"%act)
		var first := Adapter.attach(stage,ids[0],Vector2(345,683),123.)
		var second := Adapter.attach(stage,ids[3 if act==3 else 2],Vector2(320,295),114.)
		for frame in 64:
			match frame:
				10:
					Adapter.play(stage,boss,"attack",.8)
					Adapter.play(stage,first,"attack",.8)
				26:
					Adapter.play(stage,second,"cast",.8,Vector2(-216,-185))
					Adapter.play(stage,boss,"cast",.8,Vector2(-219,38))
				41:
					for f in [first,second,boss]:
						Adapter.play(stage,f,"hit")
				47:
					for f in [first,second,boss]:
						Adapter.play(stage,f,"die")
			await capture(stage,"act%d_%02d"%[act,frame])
		assert(boss.dead and first.dead and second.dead)
		stage.free()
		print("PASS act ",act+1)
	quit()
