extends SceneTree
var game
const Game = preload("res://main.gd")
const OUT = "res://tests/progression/"
var failed := false

func _initialize():
	call_deferred("verify")

func check(ok:bool):
	if not ok:
		failed = true
		push_error(get_stack())

func snap(id):
	for i in 3: await process_frame
	if DisplayServer.get_name()=="headless" or "--capture" not in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OUT+id+".png")==OK)

func equip(slot,rank,family=""):
	var item
	for i in 25000:
		item = game.loot.item(Game.GEAR[slot],"boss" if rank>1 else "combat",4 if rank==4 else 1)
		if item.rarity==rank and (family=="" or item.family==family): break
	check(item.rarity==rank)
	check(game.equip_item(item))
	check(game.cartoon_canvas.pieces[item.slot].visible)

func verify():
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_size = Vector2i(480,800)
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://progression.test"
	seed(711)
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	game.loot.rng.seed = 711
	game.loot.rarity_bonus = 1.
	for row in 10:
		game.loot.row = row
		for source in ["elite","combat","boss","shop","treasure"]:
			for i in 500:
				check(game.loot.rarity(source,1)<4)
				if source in ["combat","shop","treasure"]:
					check(game.loot.rarity(source,2)<4)
					if row<3: check(game.loot.rarity(source,1)<=1)
	game.loot.rarity_bonus = 0.
	await snap("route")
	game.choose_node(1)
	check(not game.dungeon.enter(1))
	await snap("start")
	equip(1,1)
	await snap("helmet")
	equip(2,1)
	await snap("shoulders")
	equip(3,1)
	await snap("chest")
	equip(0,1,"Axe")
	await snap("weapon")
	for slot in 6: equip(slot,2,"Polearm" if slot==0 else "")
	await snap("rare")
	for slot in 6: equip(slot,3,"Sword" if slot==0 else "")
	await snap("epic")
	game.act = 4
	for slot in 6: equip(slot,4,"Axe" if slot==0 else "")
	await snap("legendary")
	game.show_map()
	game.open_inventory()
	await snap("inventory")
	var previews = game.inventory_layer.find_children("*","SubViewportContainer",true,false)
	check(previews.size()==1)
	for slot in game.cartoon_canvas.pieces:
		var live = game.cartoon_canvas.pieces[slot]
		var preview = previews[0].pieces[slot]
		check(live.texture==preview.texture and live.pixel_size==preview.pixel_size)
		check(game.hero_visual.fighter.torso.is_ancestor_of(live))
	game.close_inventory_layer()
	game.game_over()
	await create_timer(1.3).timeout
	check(not game.hero_visual.anchor.visible)
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	for slot in ["helmet","chest","shoulders","cape"]:
		check(not game.cartoon_canvas.pieces[slot].visible)
	game.hp = 63.
	game.dungeon.nodes[1].type = "campfire"
	game.choose_node(1)
	await snap("camp")
	game.campfire_choice(true)
	game.campfire_choice(false)
	check(game.hp==93 and game.power==12)
	game.dungeon.nodes[4].type = "campfire"
	game.choose_node(4)
	game.campfire_choice(false)
	game.campfire_choice(true)
	check(game.hp==93 and game.power==13)
	for row in range(2,9): check(game.dungeon.enter(row*3+1))
	game.choose_node(27)
	if game.chapters: game.chapters._finish(true)
	game.finish_wave()
	await snap("boss")
	check(game.phase=="item_offer" and game.gold==60 and game.boon_offers.is_empty())
	game.take_item(game.item_offers[0])
	await snap("ultimate")
	check(game.phase=="ultimate_choice" and game.unlocked==[1,2])
	game.choose_ultimate("Wrath")
	if game.chapters: game.chapters._finish(true)
	check(game.act==2 and game.hp==93 and game.owned_relics.is_empty())
	game.queue_free()
	for i in 5: await process_frame
	print("Progression checks failed = ",failed)
	quit(int(failed))
