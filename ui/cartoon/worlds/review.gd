extends SceneTree
const C = preload("catalog.gd")
const S = C.S
var view := C.new()
var frame := 0
var output := OS.get_environment("DEPTHS_OUTPUT")

func _initialize() -> void:
	run.call_deferred()

func shot(file:String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if file.begins_with("frames/"):
		assert(img.save_jpg(output+"/"+file+".jpg",.94)==OK)
		return
	assert(img.save_png(output+"/"+file+".png")==OK)

func run() -> void:
	assert(not output.is_empty())
	root.add_child(view)
	var original := view.audio.settings.duplicate()
	view.set_audio_settings({"music":.37,"mute":true})
	view.free()
	view = C.new()
	root.add_child(view)
	assert(view.audio.settings.music==.37 and view.audio.settings.mute)
	view.set_audio_settings(original)
	view.set_world_audio("cave",false)
	assert(view.audio.tracks.is_empty())
	view.audio.unlock()
	for i in 12:
		view.set_world_audio("crypt",true)
		view.set_world_audio("cave",false)
	await create_timer(1).timeout
	assert(view.audio.tracks.size()==3 and view.audio.get_child_count()==4)
	for p in view.audio.tracks.values():
		assert(p.playing and p.stream.loop)
	print("PASS preferences, input gate, loop flags and restart count")
	var act := 0
	var encounters := 0
	for id in C.DATA:
		act += 1
		view.set_world_audio(id,false)
		view.show_intro(id,act)
		for j in 60:
			await shot("frames/%04d"%frame)
			frame += 1
			if j==20:
				await shot(id+"-intro")
		assert(view.active=="")
		var map := Control.new()
		root.add_child(map)
		C.backdrop(map,id)
		S.label(map,C.DATA[id][0],Rect2(0,10,480,65),36,S.GOLD)
		var graph := preload("../map.gd").new()
		S.put(map,graph,Rect2(5,86,470,704))
		var dungeon := preload("res://progression/dungeon_map.gd").new()
		dungeon.generate(act,71)
		dungeon.enter(1)
		graph.display(dungeon.snapshot())
		await process_frame
		await process_frame
		await shot(id+"-map")
		map.free()
		while dungeon.available():
			dungeon.enter(dungeon.available()[0])
		encounters += dungeon.visited.size()
		for room in C.ROOMS:
			var host := Control.new()
			root.add_child(host)
			C.backdrop(host,id,.28)
			C.room_header(host,id,room)
			await shot(id+"-"+room)
			host.free()
	view.show_boss_intro("abyss","The Abyssal King")
	await create_timer(.65).timeout
	await shot("boss")
	view._finish(true)
	assert(view.active=="")
	view.show_boss_defeated("abyss","The Abyssal King")
	await create_timer(.65).timeout
	await shot("defeated")
	view.show_settings("frost")
	await shot("settings")
	for control in view.page.get_children():
		if control is HSlider:
			control.value = .52
	assert(view.audio.settings.effects==.52 and view.audio.settings.master==.52 and view.audio.settings.music==.52)
	view.set_audio_settings(original)
	var loot := preload("res://progression/loot.gd").new()
	loot.rng.seed = 73
	var gear := {}
	var names := []
	for base in loot.GEAR:
		var item := loot.item(base,"boss",act)
		gear[item.slot] = item
		names.append(item.name)
	view.show_victory({"gear":gear,"equipment":names,"acts":act,"encounters":encounters})
	await process_frame
	await shot("victory")
	view.free()
	await create_timer(.5).timeout
	print("PASS gallery")
	quit()
