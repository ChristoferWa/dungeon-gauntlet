extends SceneTree

var failed := false

func _initialize() -> void:
	call_deferred("verify")

func check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("Live cartoon smoke: "+message)

func verify_actor(actor: Node3D, expected_art: String) -> void:
	var rig: Node3D = actor.get("rig")
	check(not rig.visible, "Legacy rig remains visible")
	for instance in rig.find_children("*","VisualInstance3D",true,false):
		check(instance.layers==0,"Legacy visual has active render layers")
	var visual := actor.get_node_or_null("CartoonLayer")
	check(is_instance_valid(visual),"Missing cartoon controller")
	if not is_instance_valid(visual):
		return
	var sprite: Sprite2D = visual.get("body")
	check(is_instance_valid(sprite),"Missing illustrated body")
	if not is_instance_valid(sprite):
		return
	check(sprite.texture!=null,"Missing illustrated texture")
	check(sprite.texture==preload("res://ui/cartoon/skin.gd").art(expected_art),"Incorrect illustrated body")
	check(sprite.is_visible_in_tree(),"Illustrated body not visible")
	check(sprite.global_position.is_finite(),"Invalid projected coordinates")

func verify() -> void:
	var game := preload("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.call("start_run")
	game.get("map_layer").queue_free()
	game.set("map_layer",null)
	game.set("room_kind","combat")
	game.call("next_wave")
	await process_frame
	await process_frame
	game.set("active",false)
	verify_actor(game.get("hero"),"actor0")
	var foes: Array = game.get("foes")
	var found := false
	for foe in foes:
		if foe.name=="Bonecrawler":
			found = true
			verify_actor(foe.node,"actor1")
	check(found,"First encounter did not include Bonecrawler")
	if failed:
		quit(1)
	else:
		print("Live cartoon smoke passed")
		quit(0)
