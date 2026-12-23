extends Node3D
const Skin = preload("res://ui/cartoon/skin.gd")
const Forge = preload("res://equipment/forge.gd")
var actor: Node3D
var body: Sprite3D
var held: Sprite3D
var guard: Sprite3D
var clock := 0.0
var action: Tween
var dying := false
var pose: Node3D

func attach(source: Node3D,kind: String) -> void:
	actor = source
	# Keep the original rig alive for gameplay signals and equipment validation.
	var original: Node3D = actor.get("rig")
	original.hide()
	# Explicitly hide geometry, including independently skinned pieces.
	for mesh in original.find_children("*","MeshInstance3D",true,false):
		mesh.hide()
	set_as_top_level(true)
	pose = Node3D.new()
	add_child(pose)
	var index: int = {"Warrior":0,"Bonecrawler":1,"Crypt Guard":2,"Grave Hexer":3,"Bone King":2}.get(kind,1)
	body = make_sprite("actor"+str(index),2.65,Vector3(0,1.32,0))
	if kind=="Warrior":
		held = make_sprite("sword",1.25,Vector3(.68,1.0,.07))
		guard = make_sprite("shield",.83,Vector3(-.43,.78,.12))
	elif kind=="Grave Hexer":
		held = make_sprite("ember_core",.53,Vector3(-.64,1.12,.1))
	else:
		held = make_sprite("axe",1.1,Vector3(-.65,.88,.08))
	if held:
		held.flip_h = kind!="Warrior"
	sync()

func make_sprite(id: String,width: float,at: Vector3) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = Skin.art(id)
	sprite.pixel_size = width/float(sprite.texture.get_width())
	sprite.position = at
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sprite.shaded = false
	sprite.no_depth_test = true
	sprite.render_priority = 2 if at.z>0 else 1
	pose.add_child(sprite)
	return sprite

func sync() -> void:
	var cam := get_viewport().get_camera_3d()
	if not is_instance_valid(cam):
		return
	global_transform = Transform3D(cam.global_transform.basis.orthonormalized(),actor.global_position)
	scale = Vector3.ONE*(1.3 if actor.get("boss") else 1.0)

func _process(delta: float) -> void:
	if not is_instance_valid(actor):
		return
	sync()
	var original: Node3D = actor.get("rig")
	if original.visible:
		original.hide()
	if dying:
		return
	clock += delta
	var moving: bool = actor.get("motion") in ["walk","run"]
	pose.position.y = absf(sin(clock*12.0))*.12 if moving else sin(clock*3.2)*.025
	body.scale.y = 1.0+sin(clock*3.2)*.018

func equip_weapon(id: String) -> void:
	if not is_instance_valid(held):
		return
	var art: String = {"bloodrage":"bloodrage","worldbreaker":"worldbreaker","eye_of_the_storm":"storm"}.get(id,Forge.family(id))
	held.texture = Skin.art(art)
	held.pixel_size = (1.45 if Forge.family(id)=="polearm" else 1.25)/float(held.texture.get_width())

func animate(move: String) -> void:
	if dying:
		return
	if action and action.is_running():
		action.kill()
	pose.rotation.z = 0.0
	body.modulate = Color.WHITE
	if held:
		held.rotation.z = 0.0
	action = create_tween().set_trans(Tween.TRANS_SINE)
	var sign_x := -1.0 if actor.get("hero") else 1.0
	match move:
		"attack","cast":
			if held:
				action.tween_property(held,"rotation:z",sign_x*.75,.08)
				action.tween_property(held,"rotation:z",-sign_x*1.1,.12)
				action.tween_property(held,"rotation:z",0.0,.2)
			else:
				action.tween_interval(.2)
		"hit":
			body.modulate = Color(1.7,.45,.45)
			action.tween_property(pose,"rotation:z",sign_x*.15,.08)
			action.tween_property(pose,"rotation:z",0.0,.18)
			action.parallel().tween_property(body,"modulate",Color.WHITE,.18)
		"block":
			if guard:
				action.tween_property(guard,"position:x",.35,.15)
				action.tween_interval(.5)
				action.tween_property(guard,"position:x",-.43,.18)
			else:
				action.tween_interval(.1)
		"die":
			dying = true
			action.tween_property(pose,"rotation:z",sign_x*1.45,.46)
			action.parallel().tween_property(body,"modulate:a",0.0,.46)
			if held:
				action.parallel().tween_property(held,"modulate:a",0.0,.46)
			if guard:
				action.parallel().tween_property(guard,"modulate:a",0.0,.46)
			action.tween_callback(hide)
		_:
			action.tween_interval(.01)
