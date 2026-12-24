extends SceneTree
# Equip actual generated items on main.tscn. No production cheat path.
const Game = preload("res://main.gd")
const Art = preload("res://ui/cartoon/warrior.gd")
const D = Art.Designs
const OUT = "res://tests/armory/"
var game
var stage
var items := {}
var failed := false
var capture := DisplayServer.get_name()!="headless" and "--capture" in OS.get_cmdline_user_args()

func _initialize():
	call_deferred("verify")

func check(ok:bool,what:String):
	if not ok:
		failed = true
		push_error(what)

func collect():
	var loot := Game.Loot.new()
	loot.rng.seed = 6141
	var images := {}
	var atlas := Art.ATLAS.get_image()
	for base in Game.GEAR:
		for i in 1800:
			var item := loot.item(base,"boss" if i%2 else "combat",4)
			var id:String = item.visual_id
			if items.has(id): continue
			check(D.valid(item) and item.icon_id==id,id)
			var pixels := atlas.get_region(Art.layer(id,false).region)
			check(not pixels.is_invisible(),id+" blank")
			var signature := hash(pixels.get_data())
			check(not images.has(signature),id+" duplicate")
			images[signature] = true
			items[id] = item
	check(items.size()==66 and items.size()==D.catalog().size(),"incomplete catalog")
	print("Distinct loot designs ",items.size())

func snap(id):
	if not capture: return
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OUT+id+".png")==OK,id)

func wear(ids:Array):
	for id in ids:
		var item = items[id]
		var before := {}
		for key in stage.pieces:
			before[key] = stage.pieces[key].texture
		check(game.equip_item(item),"equip "+id)
		for key in stage.pieces:
			var sprite = stage.pieces[key]
			if key==item.slot or (key=="far_shoulder" and item.slot=="shoulders"):
				check(sprite.visible and sprite.texture==Art.layer(id,key=="far_shoulder"),id+" layer")
			else:
				check(sprite.texture==before[key],"changed "+key)
		check(stage.enchanted.has(item.slot)==(item.rarity>=3),id+" effects")
		check(not game.hero.visible and not game.hero.rig.visible,"legacy visible")
		game.backpack.clear()

func sequence(label:String,count:int,still:int):
	for i in count:
		await process_frame
		for piece in stage.pieces.values():
			check(game.hero_visual.fighter.torso.is_ancestor_of(piece),label+" detached")
		if capture:
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if i==still: check(image.save_png(OUT+label+".png")==OK,label)
			check(image.save_png("/tmp/motion/%s%02d.png"%[label,i])==OK,label)

func benchmark():
	var start := Time.get_ticks_usec()
	for i in 1000: stage.dress(game.gear)
	print("1000 cached legendary dress calls (us) ",Time.get_ticks_usec()-start)
	print("Effect sprites ",stage.enchanted.size()*4)

func verify():
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_size = Vector2i(480,800)
	if capture: DirAccess.make_dir_recursive_absolute("/tmp/motion")
	collect()
	if failed:
		quit(1)
		return
	game = create_game()
	stage = game.cartoon_canvas
	seed(875)
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	game.choose_node(1)
	for i in 4: await process_frame
	# Hold one idle frame for consistent scale, breathing and hand alignment.
	game.set_process(false)
	game.set_physics_process(false)
	stage.set_process(false)
	await snap("start")
	wear(["helmet_iron","shield_planks","sword_longsword","chest_vest"])
	await snap("early")
	wear(["shoulders_steel","cape_torn","sword_crescent","shield_round"])
	await snap("traveler")
	wear(["helmet_horns","cape_battle","shoulders_spikes","chest_knight","shield_tower","axe_twins"])
	await snap("mid")
	wear(["helmet_open","shield_kite","chest_mail","shoulders_layered","polearm_halberd"])
	await snap("sentry")
	wear(["helmet_iron","shield_buckler","chest_royal","shoulders_bone","cape_cloth","sword_runic"])
	await snap("mixed")
	wear(["helmet_wings","shield_lion","cape_royal","polearm_partisan"])
	await snap("rare")
	wear(["helmet_skull","chest_runic","shoulders_royal","cape_shadow","axe_infernal","shield_dragonhide"])
	await snap("epic")
	wear(["helmet_spellbreaker","shield_reprisal","axe_worldbreaker","shoulders_rage","chest_celestial","cape_quickstep"])
	await snap("legendary")
	benchmark()
	game.show_map()
	game.open_inventory()
	await snap("inventory")
	var preview = game.inventory_layer.find_children("*","SubViewportContainer",true,false)[0]
	for key in stage.pieces:
		check(preview.pieces[key].texture==stage.pieces[key].texture,"preview "+key)
	game.backpack.append(items.axe_frostcleaver)
	game.inspect_backpack(0)
	await snap("compare")
	game.discard_from_bag(0)
	check(stage.hero_blade.texture==Art.layer("axe_worldbreaker",false),"discard or inspect changed weapon")
	game.close_inventory_layer()
	game.show_item_choices("shop",true)
	game.backpack.append(items.axe_hatchet)
	game.sell_from_bag(0)
	check(stage.hero_blade.texture==Art.layer("axe_worldbreaker",false),"sale changed weapon")
	game.close_inventory_layer()
	game.show_map()
	for slot in game.gear.keys():
		game.unequip_item(slot)
		check(not stage.enchanted.has(slot),"stale effect")
		if slot in Art.START:
			check(stage.pieces[slot].texture==Art.layer(Art.START[slot],false),"starter missing")
		else:
			check(not stage.pieces[slot].visible and stage.pieces[slot].texture==null,"stale layer")
	check(game.power==12 and game.max_hp==100 and not stage.pieces.far_shoulder.visible,"remove stats and far shoulder")
	game.close_inventory_layer()
	for id in items: wear([id])
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	game.choose_node(1)
	check(stage.enchanted.is_empty() and not stage.pieces.helmet.visible,"restart")
	stage.set_process(true)
	game.set_process(true)
	game.set_physics_process(true)
	game.unlocked.assign([0,1,2,3,4,5])
	game.ultimate = "Wrath"
	game.refresh_ultimate_button()
	game.room_kind = "boss"
	for id in ["shield_round","shield_runic"]:
		game.next_wave()
		wear([id])
		game.auto_timer = 5.
		game.use_ability(1)
		await sequence(id,26,8)
		check(stage.shield.texture==Art.layer(id,false),"blocking with wrong shield")
	wear(["helmet_spellbreaker","shoulders_rage","cape_quickstep","chest_celestial","shield_reprisal"])
	for id in ["sword_bloodrage","axe_worldbreaker","polearm_storm"]:
		game.next_wave()
		wear([id])
		game.auto_timer = .03
		await sequence(id,23,10)
		check(game.foes[0].hp<game.foes[0].max,id+" attack missed")
	game.next_wave()
	game.foes[0].magic = true
	game.foes[0].timer = 1.
	game.use_ability(2)
	check(stage.enchanted.helmet.flash>0,"interrupt glow")
	await sequence("pummel",23,10)
	for ability in [0,3,5]:
		game.next_wave()
		game.use_ability(ability)
		await sequence(Game.ABILITY_NAMES[ability],22,10)
	for choice in ["Wrath","Whirlwind"]:
		game.next_wave()
		wear(["sword_bloodrage" if choice=="Wrath" else "axe_worldbreaker"])
		game.ultimate = choice
		game.refresh_ultimate_button()
		game.rage = 100
		game.wrath_cooldown = 0
		game.auto_timer = .04
		game.use_ability(4)
		check(stage.enchanted.shoulders.flash>0,"ultimate glow")
		await sequence(choice,32,8)
		game.hero_visual.stop()
	for voice in game.audio.voices: voice.stop()
	OS.delay_msec(100)
	game.queue_free()
	for i in 5: await process_frame
	print("Armory checks failed = ",failed)
	quit(int(failed))

func create_game():
	var scene = preload("res://main.tscn").instantiate()
	scene.save_path = "user://armory.test"
	root.add_child(scene)
	return scene
