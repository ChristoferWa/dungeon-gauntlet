extends Node3D
# Bind an authoritative actor to one fighter in the approved portrait stage.
const Forge = preload("res://equipment/forge.gd")
const Stage = preload("res://ui/cartoon/stage.gd")
const S = preload("res://ui/cartoon/skin.gd")
const KINDS := {"Warrior":0,"Bonecrawler":1,"Crypt Guard":2,"Grave Hexer":3,"Bone King":2,"Flesh Hound":4,"Broodmother":5}

var stage: Stage
var fighter: Dictionary
var portrait: Texture2D
var body: Sprite3D
var anchor: Node3D
var base: Vector3
var approach := Vector3.ZERO
var active := ""
var glow: Sprite3D
var spin := 0.0
var perspective := 1.0
var shield_tween: Tween
var blade_color := Color.WHITE

func attach(kind: String, canvas: Stage, placement: Vector3, art_id := "") -> void:
	stage = canvas
	suppress_original()
	if kind=="Warrior":
		stage.weapon = "sword"
		get_parent().layered_equipment = true
	var texture: Texture2D
	const CATALOG := "res://characters/biome_enemies/catalog.gd"
	if art_id!="" and ResourceLoader.exists(CATALOG):
		var catalog = load(CATALOG)
		if catalog.has_method("enemy_texture"):
			texture = catalog.enemy_texture(art_id)
		if catalog.has_method("portrait_texture"):
			portrait = catalog.portrait_texture(art_id)
	var alias: String = kind if KINDS.has(kind) else Stage.Actor.BaseActor.ALIASES.get(kind,kind)
	var index: int = 6 if texture else KINDS.get(alias,6)
	fighter = stage.fighter(index,placement.x,placement.y,placement.z,texture,kind)
	body = fighter.sprite
	anchor = fighter.anchor
	base = anchor.position
	if kind!="Warrior":
		return
	glow = preload("res://environments/radial.gd").new(Color.WHITE,255)
	anchor.add_child(glow)
	glow.position.y = 70
	glow.rotation = Vector3.ZERO
	glow.scale.y = .94
	glow.render_priority = -2
	glow.hide()

func suppress_original() -> void:
	# Hide the entire subtree, including future gear, particles and death debris.
	get_parent().hide()
	get_parent().rig.hide()
	for instance in get_parent().find_children("*","VisualInstance3D",true,false):
		instance.layers = 0

func equip_weapon(id: String) -> void:
	suppress_original()
	var art: String = {"bloodrage":"bloodrage","worldbreaker":"worldbreaker","eye_of_the_storm":"storm"}.get(id,Forge.family(id))
	stage.equip(art)
	stage.hero_blade.modulate = {"flamefang":Color("ff993c"),"deathbringer":Color("df8eff"),"eclipse":Color("92eaff"),"glaive":Color("acf88a")}.get(id,Color.WHITE)

func aim_at(target: Node) -> void:
	# Interpolate with the gameplay tween, keeping contact at the same instant.
	var feet: Vector3 = target.base
	perspective = .74 if feet.y > -330 else 1.
	var contact_x := feet.x - 180.*perspective
	var contact_y := feet.y - (40. if perspective<1. else 4.)
	approach = Vector3(contact_x,contact_y,0)-base

func stride(progress: float) -> void:
	anchor.scale = Vector3.ONE*lerpf(1.,perspective,progress)
	anchor.position = base + approach*progress + Vector3.UP*absf(sin(progress*TAU))*7.

func travel(feet: Vector2) -> void:
	anchor.position = Vector3(feet.x,-feet.y+absf(sin(stage.clock*12.))*7.,0)

func prepare_swing(effect: int) -> void:
	const COLORS := ["ffbf43","ffffff","65efff","ff4141","ffffff","508fff"]
	stage.trail_color = Color(COLORS[effect]) if effect>=0 else Color("78dcff")
	if active=="Wrath":
		stage.trail_color = Color("ffaf33")

func animate(move: String) -> void:
	if fighter.dead:
		return
	# Blocking can coincide with a queued swing. Animate the shield independently.
	if move=="block":
		if shield_tween:
			shield_tween.kill()
		shield_tween = stage.shield.create_tween().set_trans(Tween.TRANS_SINE)
		shield_tween.tween_property(stage.shield,"position",Vector3(54,73,4),.15)
		shield_tween.tween_interval(.41)
		shield_tween.tween_property(stage.shield,"position",Vector3(-32,52,5),.24)
		return
	if move=="hit" and fighter.action and fighter.action.is_running():
		var flash := body.create_tween()
		body.modulate = Color(2,.42,.44)
		flash.tween_property(body,"modulate",Color.WHITE,.2)
		return
	stage.animate(stage.fighters.find(fighter),move)

func number(amount: int) -> void:
	var y := 263. if base.y > -330 else -base.y-86.
	var label := S.label(stage,str(amount),Rect2(base.x-85,y,64,32),26,S.GOLD)
	var t := label.create_tween()
	t.tween_property(label,"position:y",label.position.y-48,.55)
	t.parallel().tween_property(label,"modulate:a",0.,.55).set_ease(Tween.EASE_IN)
	t.tween_callback(label.queue_free)

func start_wrath() -> void:
	active = "Wrath"
	blade_color = stage.hero_blade.modulate
	stage.hero_blade.modulate = Color(1.7,.77,.26)
	for slot in ["chest","shoulders","far_shoulder","helmet","shield"]:
		stage.pieces[slot].modulate = Color(1.28,1.,.85)
	glow.modulate = Color("ff5400")
	glow.show()

func start_whirlwind() -> void:
	active = "Whirlwind"
	stage.trail_color = Color("5effff")
	glow.modulate = Color("5effff")
	glow.show()

func _process(delta: float) -> void:
	if active!="":
		glow.modulate.a = .78+.21*sin(stage.clock*12.)
	if active=="Whirlwind":
		spin += delta*TAU*1.75
		fighter.rig.rotation.y = spin

func stop() -> void:
	if active=="Wrath":
		stage.hero_blade.modulate = blade_color
		for slot in ["chest","shoulders","far_shoulder","helmet","shield"]:
			stage.pieces[slot].modulate = Color.WHITE
	active = ""
	glow.hide()
	spin = 0.
	fighter.rig.rotation.y = 0.

func _exit_tree() -> void:
	if is_instance_valid(stage):
		stage.fighters.erase(fighter)
	if is_instance_valid(anchor):
		anchor.queue_free()
