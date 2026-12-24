extends SceneTree

const Game = preload("res://main.gd")
const Worlds = Game.Worlds
const IDS = ["cave","crypt","forge","frost","abyss"]
const BOSSES = ["broodmother","bone_king","infernal_smith","frozen_warlord","abyssal_king"]
const ROSTERS = [
	"bonecrawler flesh_hound grave_hexer venom_spider",
	"crypt_guard grave_hexer restless_specter skeletal_reaper",
	"flame_imp molten_golem forge_guardian fire_elemental",
	"frost_wolf frozen_guard ice_elemental frost_mage",
	"void_stalker corrupted_knight abyssal_caster shadow_beast"
]
var failed := false
var changes := []

func _initialize():
	call_deferred("verify")

func check(ok:bool, message:String):
	if not ok:
		failed = true
		push_error(message)

func maps():
	var map = Game.DungeonMap.new()
	var layouts := {}
	for seed_value in 1000:
		var act := 1+seed_value%5
		map.generate(act,seed_value)
		var original = map.snapshot()
		map.generate(act,seed_value)
		check(original==map.snapshot(),"Unstable map")
		layouts[hash(map.nodes)] = true
		var reached = map.available()
		var camps := 0
		for node in map.nodes:
			check(node.id in reached,"Disconnected room")
			if node.type=="campfire": camps += 1
			if node.row==0: check(node.type=="combat","Opening")
			var arena := Worlds.arena(seed_value,act,node)
			check(arena==Worlds.arena(seed_value,act,node),"Unstable arena")
			if node.type=="boss":
				check(node.row==9 and node.next.is_empty() and arena==-1,"Boss arena")
				continue
			check(node.next.size()>0 and arena in range(4),"Dead end or invalid arena")
			for id in node.next:
				var next = map.nodes[id]
				check(next.row==node.row+1,"Back edge")
				check(Worlds.arena(seed_value,act,next)!=arena,"Repeated arena")
				reached.append(id)
		check(camps==2 and map.enter(1) and not map.enter(1),"Recovery or repeat")
	check(layouts.size()>100,"Insufficient variation")
	print(layouts.size()," layouts in 1000 seeds")

func snap(id):
	for i in 4: await process_frame
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("/tmp/"+id+".png")==OK,"Capture")

const Catalog = preload("res://characters/biome_enemies/catalog.gd")

func check_actor(foe):
	var visual = foe.node.get_node("CartoonLayer")
	var profile = visual.fighter.profile
	check(not foe.node.visible and not foe.node.rig.visible,"Procedural actor visible")
	check(profile.id==foe.id and profile.body==visual.body.texture and visual.body.texture!=null,"Wrong texture "+foe.id)
	check(visual.body.is_visible_in_tree() and visual.fighter.has("cue") and visual.fighter.has("fx"),"Disconnected actor "+foe.id)
	if profile.kind<0:
		check(profile.body.resource_path==Catalog.ART+foe.id+".webp","Mismatched illustration "+foe.id)

func elites(game):
	for index in 5:
		game.act = index+1
		game.enter_world()
		game.chapters._finish(true)
		var elite = game.dungeon.nodes.filter(func(n): return n.type=="elite")[0]
		for row in elite.row:
			check(game.dungeon.enter(row*3+elite.lane),"Elite fixture path")
		game.show_map()
		game.choose_node(elite.id)
		var first_pair := Worlds.arena(game.run_seed,game.act,elite)/2
		var seen := {}
		for group in 2:
			if group==1:
				for candidate in 100:
					if Worlds.arena(candidate,game.act,elite)/2!=first_pair:
						game.run_seed = candidate
						break
				game.next_wave()
			for foe in game.foes:
				seen[foe.id] = true
				foe.timer = .44
			await physics_frame
			await physics_frame
			await snap(IDS[index]+"-elite-"+str(group))
			for foe in game.foes:
				check_actor(foe)
				check(foe.striking and foe.node.get_node("CartoonLayer").fighter.action.is_running(),"Attack "+foe.id)
		check(seen.size()==4 and seen.has_all(Array(ROSTERS[index].split(" "))),"Rendered roster")
		game.active = false

func verify():
	maps()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_size = Vector2i(480,800)
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://depths.test"
	game.world_changed.connect(func(data): changes.append(data.id))
	seed(711)
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	game.loot.rng.seed = 711
	game.equip_item(game.loot.item(Game.GEAR[0],"combat",1))
	var gear = game.gear.duplicate(true)
	game.owned_relics.append("hourglass")
	game.hp = 63
	for index in 5:
		if index>0 and game.chapters:
			check(game.chapters.active=="intro","World intro")
			game.chapters._finish(true)
		var act := index+1
		var data := Worlds.world(act)
		check(game.act==act and game.room.biome==IDS[index],"World order")
		var seen := {}
		for variant in 4:
			if game.room.catalog:
				game.room.present_arena(game.cartoon_canvas,variant,false)
				var texture = game.room.catalog.arena_texture(data.id,variant)
				check(texture!=null and game.room.backdrop.texture==texture,"Ordinary arena")
			for slot in 3:
				seen[Worlds.enemy(act,3,"elite",slot,variant).id] = true
		check(seen.size()==4 and seen.has_all(Array(ROSTERS[index].split(" "))),"Roster")
		for row in 9: check(game.dungeon.enter(row*3+1),"Fixture path")
		game.choose_node(27)
		if game.chapters:
			check(not game.active and game.chapters.active=="boss","Boss gate")
			game.chapters._finish(true)
		check(game.foes[0].id==BOSSES[index] and game.active,"Boss selection")
		if game.room.catalog:
			check(game.room.backdrop.texture==game.room.catalog.boss_texture(data.id),"Boss art")
		await snap(data.id)
		check_actor(game.foes[0])
		game.apply_hit(0,game.foes[0].hp)
		check(game.foes[0].node.get_node("CartoonLayer").fighter.dead,"Boss death")
		for frame in 120:
			if game.phase=="item_offer": break
			await process_frame
		check(game.phase=="item_offer","Boss drop")
		game.finish_node()
		if act==1:
			check(game.phase=="ultimate_choice","Ultimate offer")
			game.choose_ultimate("Whirlwind")
		else:
			if game.phase=="ability_choice": game.learn_ability([0,3,5][index-1])
			check(game.phase=="relic_choice","Relic offer")
			game.take_relic(game.relic_offers[0].id)
		if game.chapters:
			check(game.chapters.active=="defeated" and game.act==act,"Reward gate")
			game.chapters._finish(true)
		check(game.gear==gear and game.owns_relic("hourglass") and game.hp==63,"Persistence")
		check(game.ultimate=="Whirlwind" and 4 in game.unlocked,"Ultimate persistence")
	check(changes==IDS and game.completed and game.phase=="victory","Victory")
	check(game.final_stats.act==5 and game.final_stats.encounters==5,"Statistics")
	await snap("victory")
	if game.chapters:
		check(game.chapters.active=="victory","Victory page")
		game.chapters._leave(false)
	else:
		game.show_start_screen()
	game.start_run()
	if game.chapters: game.chapters._finish(true)
	check(not game.completed and game.final_stats.is_empty() and game.act==1 and game.wave==0,"Reset")
	check(game.hp==100 and game.gear.is_empty() and game.owned_relics.is_empty() and game.ultimate=="","Loadout reset")
	await elites(game)
	for voice in game.audio.voices:
		voice.stop()
	OS.delay_msec(100)
	game.queue_free()
	for i in 5: await process_frame
	print("Depths failed = ",failed)
	quit(int(failed))
