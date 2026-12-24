extends SceneTree
# Automated player. Use only legal destinations, offered rewards and normal combat inputs.
var game
const PRIORITY = ["campfire","treasure","shop","combat","event","elite","boss"]

func _initialize():
	call_deferred("run")

func score(item):
	return item.get("damage",0)*6 + item.get("health",0)

func decide():
	if game.chapters.active in ["boss","defeated","intro"]:
		game.chapters._finish(true)
		return
	match game.phase:
		"map":
			var options = game.dungeon.available()
			var pick = options[0]
			for id in options:
				if PRIORITY.find(game.dungeon.nodes[id].type)<PRIORITY.find(game.dungeon.nodes[pick].type):
					pick = id
			game.choose_node(pick)
		"room":
			if game.room_kind=="event": game.event_choice(false)
			else: game.campfire_choice(game.hp<game.max_hp*.82)
		"item_offer":
			var best = null
			var gain = 0
			for item in game.item_offers:
				if game.shop_mode and item.price>game.gold: continue
				var improvement = score(item)-score(game.gear.get(item.slot,{}))
				if improvement>gain:
					best = item
					gain = improvement
			if best: game.take_item(best)
			else: game.finish_node()
		"reward":
			var best = game.boon_offers[0]
			for boon in game.boon_offers:
				if boon.id=="damage": best = boon
			game.take_boon(best)
		"ability_choice":
			for ability in [5,3,0]:
				if not game.unlocked.has(ability):
					game.learn_ability(ability)
					break
		"ultimate_choice": game.choose_ultimate("Wrath")
		"relic_choice": game.take_relic(game.relic_offers[0].id)
		"combat":
			for i in game.foes.size():
				var foe = game.foes[i]
				if foe.hp<=0 or foe.timer>.45: continue
				if foe.magic:
					game.select_target(i)
					game.use_ability(2 if game.cooldowns[2]<=0 else 5)
				elif game.shield<foe.timer:
					game.use_ability(1)
			game.use_ability(4)
			game.use_ability(3)
			game.use_ability(0)

func run():
	game = preload("res://main.tscn").instantiate()
	game.save_path = "user://adventure.test"
	root.add_child(game)
	seed(711)
	game.start_run()
	game.loot.rng.seed = 711
	var rooms := 0
	for frame in 36000:
		await process_frame
		if game.phase in ["dead","victory"]: break
		if game.phase=="map" and game.chapters.active=="":
			rooms += 1
			if game.dungeon.current_id<0: print("Act ",game.act," HP ",game.hp," power ",game.power)
		decide()
	var ok = game.completed and rooms==50 and game.act==5
	print(game.phase," rooms ",rooms," encounters ",game.wave," HP ",game.hp)
	if not ok: push_error("Adventure incomplete")
	for player in game.find_children("*","AudioStreamPlayer",true,false): player.stop()
	OS.delay_msec(100)
	game.queue_free()
	await process_frame
	quit(int(not ok))
