extends SceneTree

const Art = preload("res://ui/cartoon/skin.gd")
var game
var failed := false
var rendered := DisplayServer.get_name()!="headless"

func _initialize() -> void:
	call_deferred("verify")

func check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("Live cartoon smoke: "+message)

func wait_until(condition: Callable, seconds: float) -> void:
	var deadline := Engine.get_physics_frames()+ceili(seconds*Engine.physics_ticks_per_second)
	while not condition.call() and Engine.get_physics_frames()<deadline:
		await process_frame

func frames(count: int) -> void:
	for i in count:
		await process_frame

func tap(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.pressed = down
		root.push_input(event,true)
	await frames(3)

func snap(id: String) -> void:
	print(id," ",game.phase)
	if not rendered:
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.get_size()==Vector2i(480,800),"Unexpected viewport")
	if "--capture" in OS.get_cmdline_user_args():
		check(image.save_png("res://tests/review/"+id+".png")==OK,"Save "+id)

func verify_actor(actor: Node3D, art: String) -> void:
	check(not actor.visible and not actor.rig.visible,"Legacy actor visible")
	for instance in actor.find_children("*","VisualInstance3D",true,false):
		check(not instance.is_visible_in_tree() and instance.layers==0,"Legacy geometry enabled")
	var visual := actor.get_node("CartoonLayer")
	var sprite: Sprite3D = visual.body
	check(sprite.texture==(preload("res://ui/cartoon/warrior.gd").tile(74) if art=="actor0" else Art.art(art)) and sprite.is_visible_in_tree(),"Wrong or hidden "+art)
	check(sprite.get_viewport()==game.cartoon_canvas.world and game.cartoon_canvas.is_visible_in_tree(),"Disconnected stage")
	if not rendered:
		return
	# Measure the body's contribution to the FINAL composite, including any occlusion.
	paused = true
	await RenderingServer.frame_post_draw
	var before := root.get_texture().get_image()
	sprite.hide()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var after := root.get_texture().get_image()
	sprite.show()
	await RenderingServer.frame_post_draw
	paused = false
	var center: Vector3 = sprite.global_position
	var changed := 0
	for x in range(maxi(0,int(center.x)-84),mini(480,int(center.x)+84),2):
		for y in range(maxi(0,int(-center.y)-84),mini(800,int(-center.y)+84),2):
			var diff := before.get_pixel(x,y)-after.get_pixel(x,y)
			if absf(diff.r)+absf(diff.g)+absf(diff.b)>.16:
				changed += 1
	print(art," changed samples ",changed)
	check(changed>420,"No substantial rendered body for "+art)

func verify() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_size = Vector2i(480,800)
	seed(101)
	game = preload("res://main.tscn").instantiate()
	game.save_path = "user://cartoon_test.save"
	game.loot.rng.seed = 101
	root.add_child(game)
	await frames(5)
	await snap("menu")
	seed(101)
	await tap(Vector2(239,503))
	if game.chapters: await tap(Vector2(240,745))
	if not is_instance_valid(game.map_layer):
		push_error("Start button failed")
		quit(1)
		return
	await snap("map")
	var graph = game.map_layer.find_children("*","ScrollContainer",true,false)[0]
	await tap(graph.controls[1].get_global_rect().get_center())
	if not game.active or game.foes.size()!=1:
		push_error("Map did not enter first encounter")
		quit(1)
		return
	check(game.auto_timer>0,"Missed initial state")
	await snap("combat")
	await verify_actor(game.hero,"actor0")
	await verify_actor(game.foes[0].node,"actor1")
	for slot in game.cartoon_hud.loadout.slots.values():
		check(slot.size==Vector2(90,90),"Distorted ability")
	await wait_until(func(): return game.attack_busy,1.0)
	check(game.attack_busy,"Expected automatic attack")
	await snap("auto")
	await wait_until(func(): return game.foes[0].hp<game.foes[0].max,.5)
	check(game.foes[0].hp<game.foes[0].max,"Auto did not damage target")
	await tap(Vector2(190,648))
	await frames(4)
	check(game.shield>0,"Block failed")
	await snap("block")
	await tap(Vector2(290,648))
	await wait_until(func(): return game.foes[0].hp<game.foes[0].max-game.power,.85)
	check(game.cooldowns[2]>0,"Pummel failed")
	await snap("pummel")
	check(game.foes[0].hp<game.foes[0].max-game.power,"Pummel contact")
	await wait_until(func(): return game.foes[0].hp<=0,8.)
	check(game.foes[0].hp<=0,"Combat timeout")
	await frames(13)
	check(not game.cartoon_hud.enemies[0].buttons[0].visible and game.selected==0,"Dead selector")
	await snap("death")
	await wait_until(func(): return game.phase in ["reward","item_offer"],3.)
	await frames(5)
	check((game.phase=="reward" and game.boon_offers.size()==3 and game.item_offers.is_empty()) or (game.phase=="item_offer" and game.item_offers.size()==3 and game.boon_offers.is_empty()),"Missing upgrades")
	await snap("upgrade")
	# Fixture for a reproducible bag and boss without modifying loot or progression code.
	game.show_map()
	game.loot.rng.seed = 13
	for i in 40:
		var item = game.loot.item(game.GEAR[0],"treasure",1)
		if item.family=="Axe":
			game.backpack.append(item)
			break
	await frames(4)
	await tap(Vector2(410,73))
	check(is_instance_valid(game.inventory_layer),"Bag failed")
	await snap("inventory")
	await tap(Vector2(64,484))
	await tap(Vector2(82,670))
	check(game.gear.has("weapon") and game.cartoon_canvas.weapon in ["axe","worldbreaker"],"Equip failed")
	await snap("equipment")
	await tap(Vector2(240,760))
	for row in range(1,9):
		check(game.dungeon.enter(row*3+1),"Fixture path")
	game.show_map()
	await frames(5)
	graph = game.map_layer.find_children("*","ScrollContainer",true,false)[0]
	await tap(graph.controls[27].get_global_rect().get_center())
	if game.chapters: await tap(Vector2(240,745))
	check(game.room_kind=="boss" and game.active,"Boss entry")
	await snap("boss")
	await verify_actor(game.hero,"actor0")
	await verify_actor(game.foes[0].node,"actor5")
	game.act = 2
	game.enter_world()
	if game.chapters: game.chapters._finish(true)
	game.dungeon.enter(1)
	game.next_wave()
	await frames(4)
	await snap("king")
	await verify_actor(game.foes[0].node,"actor2")
	game.room_kind = "elite"
	game.next_wave()
	await frames(4)
	await snap("crypt")
	for foe in game.foes:
		if foe.name in ["Crypt Guard","Grave Hexer"]:
			await verify_actor(foe.node,{"Crypt Guard":"actor2","Grave Hexer":"actor3"}[foe.name])
		else:
			check(foe.id=="restless_specter" and not foe.node.visible,"Unexpected crypt actor")
	await tap(Vector2(214,243))
	check(game.selected==1,"Tap illustrated target")
	game.foes[1].timer = 1.0
	await tap(Vector2(290,648))
	check(game.foes[1].timer>3.0,"Interrupt failed")
	await frames(10)
	await snap("interrupt")
	for choice in ["Wrath","Whirlwind"]:
		game.next_wave()
		game.ultimate = choice
		if not game.unlocked.has(4):
			game.unlocked.append(4)
		game.refresh_ultimate_button()
		game.rage = 100
		game.wrath_cooldown = 0
		await frames(4)
		game.use_ability(4)
		await frames(5)
		check(game.hero_visual.active==choice,"Ultimate failed")
		await snap(choice.to_lower())
		game.hero_visual.stop()
	if game.chapters:
		for player in game.chapters.audio.find_children("*","AudioStreamPlayer",true,false):
			player.stop()
	for voice in game.audio.voices:
		voice.stop()
	# Let the audio mixer release the last synthesized sound, even at fixed FPS.
	OS.delay_msec(100)
	game.queue_free()
	await frames(4)
	if not failed:
		print("Live cartoon smoke passed; rendered=",rendered)
	quit(1 if failed else 0)
