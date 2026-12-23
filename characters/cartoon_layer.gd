extends Node3D
const Skin = preload("res://ui/cartoon/skin.gd")
const Forge = preload("res://equipment/forge.gd")

var actor: Node3D
var visual_root: Node2D
var pose: Node2D
var body: Sprite2D
var held: Sprite2D
var guard: Sprite2D
var clock := 0.0
var action: Tween
var dying := false
var finished := false
var reference_width := 150.0
var weapon_rest := 0.0

func attach(source: Node3D, kind: String, canvas: Node2D) -> void:
	actor = source
	suppress_original()
	visual_root = Node2D.new()
	canvas.add_child(visual_root)
	pose = Node2D.new()
	visual_root.add_child(pose)
	var index: int = {"Warrior":0,"Bonecrawler":1,"Crypt Guard":2,"Grave Hexer":3,"Bone King":2}.get(kind,1)
	reference_width = 170.0 if kind=="Warrior" else (196.0 if kind=="Bone King" else 144.0)
	body = make_sprite("actor"+str(index),reference_width,Vector2.ZERO)
	body.position.y = -body.texture.get_height()*body.scale.y*.5
	if kind=="Warrior":
		held = make_sprite("sword",114.0,Vector2(70,-85))
		guard = make_sprite("shield",77.0,Vector2(-12,-54))
		weapon_rest = -.24
	elif kind=="Grave Hexer":
		held = make_sprite("ember_core",43.0,Vector2(-55,-102))
	else:
		held = make_sprite("axe",83.0,Vector2(-64,-77))
	if is_instance_valid(held):
		held.flip_h = kind!="Warrior"
		held.rotation = weapon_rest
	sync()

func suppress_original() -> void:
	if not is_instance_valid(actor):
		return
	var original: Node3D = actor.get("rig")
	if not is_instance_valid(original):
		return
	original.hide()
	for instance in original.find_children("*","VisualInstance3D",true,false):
		instance.layers = 0

func make_sprite(id: String, width: float, at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = Skin.art(id)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.scale = Vector2.ONE*width/float(sprite.texture.get_width())
	sprite.position = at
	pose.add_child(sprite)
	return sprite

func sync() -> void:
	if not is_instance_valid(actor) or not is_instance_valid(visual_root):
		return
	var cam := actor.get_viewport().get_camera_3d()
	if not is_instance_valid(cam):
		visual_root.hide()
		return
	visual_root.visible = actor.is_visible_in_tree() and not finished and not cam.is_position_behind(actor.global_position)
	var feet := cam.unproject_position(actor.global_position)
	visual_root.position = feet
	visual_root.z_index = clampi(roundi(feet.y),0,1000)
	visual_root.scale = Vector2.ONE*12.0/maxf(cam.size,0.01)

func _process(delta: float) -> void:
	if not is_instance_valid(actor) or not is_instance_valid(visual_root):
		return
	sync()
	if dying:
		return
	clock += delta
	var moving: bool = actor.get("motion") in ["walk","run"]
	pose.position.y = -absf(sin(clock*12.0))*8.0 if moving else sin(clock*3.2)*1.5
	body.scale.y = body.scale.x*(1.0+sin(clock*3.2)*.018)

func equip_weapon(id: String) -> void:
	suppress_original()
	if not is_instance_valid(held):
		return
	var art: String = {"bloodrage":"bloodrage","worldbreaker":"worldbreaker","eye_of_the_storm":"storm"}.get(id,Forge.family(id))
	held.texture = Skin.art(art)
	held.scale = Vector2.ONE*(132.0 if Forge.family(id)=="polearm" else 114.0)/float(held.texture.get_width())

func animate(move: String) -> void:
	if dying or not is_instance_valid(pose):
		return
	if action and action.is_running():
		action.kill()
	pose.rotation = 0.0
	body.modulate = Color.WHITE
	if is_instance_valid(held):
		held.rotation = weapon_rest
	if is_instance_valid(guard):
		guard.position.x = -12.0
	action = pose.create_tween().set_trans(Tween.TRANS_SINE)
	var sign_x := 1.0 if actor.get("hero") else -1.0
	match move:
		"attack","cast":
			if is_instance_valid(held):
				action.tween_property(held,"rotation",weapon_rest-sign_x*.85,.08)
				action.tween_property(held,"rotation",weapon_rest+sign_x*1.25,.12)
				action.tween_property(held,"rotation",weapon_rest,.2)
			else:
				action.tween_interval(.2)
		"hit":
			body.modulate = Color(1.7,.45,.45)
			action.tween_property(pose,"rotation",-sign_x*.15,.08)
			action.tween_property(pose,"rotation",0.0,.18)
			action.parallel().tween_property(body,"modulate",Color.WHITE,.18)
		"block":
			if is_instance_valid(guard):
				action.tween_property(guard,"position:x",42.0,.15)
				action.tween_interval(.5)
				action.tween_property(guard,"position:x",-12.0,.18)
			else:
				action.tween_interval(.1)
		"die":
			dying = true
			action.tween_property(pose,"rotation",-sign_x*1.45,.46)
			action.parallel().tween_property(pose,"modulate:a",0.0,.46)
			action.tween_callback(finish_death)
		_:
			action.tween_interval(.01)

func finish_death() -> void:
	finished = true
	if is_instance_valid(visual_root):
		visual_root.hide()

func _exit_tree() -> void:
	if is_instance_valid(visual_root):
		visual_root.queue_free()
