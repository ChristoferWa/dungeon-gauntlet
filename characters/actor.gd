extends Node3D

signal contact
signal death_finished

const Sculpt = preload("sculpt.gd")
const Gear = preload("../equipment/armory.gd")
const Beast = preload("beasts.gd")
const KINDS := ["Dungeon Knight","Bonecrawler","Crypt Guard","Grave Hexer","Flesh Hound","Bone King","Broodmother"]
const ALIASES := {"Warrior":"Dungeon Knight","Skeleton":"Bonecrawler","Guard":"Crypt Guard","Necromancer":"Grave Hexer"}
const O := Vector3.ZERO
var kind: String
var rig: Node3D
var approach: Tween
var body: Node3D
var head: Node3D
var arm: Node3D
var weapon: Node3D
var grip := ""
var cape: Node3D
var legs: Array[Node3D] = []
var loose_bones: Array[Node3D] = []
var arms: Array[Node3D] = []
var sockets := {}
var gear := {}
var paint: ShaderMaterial
var dying := false
var boss := false
var beast := false
var hero := false
var height: float
var motion := "idle"
var phase := 0.0
var action: Tween
var reaction: Tween

func pivot(parent: Node3D,p: Vector3) -> Node3D:
	var joint := Node3D.new()
	parent.add_child(joint)
	joint.position = p
	return joint

func setup(id: String) -> void:
	if body:
		return
	kind = ALIASES.get(id,id)
	if kind not in KINDS:
		kind = "Bonecrawler"
	hero = kind == KINDS[0]
	boss = kind in ["Bone King","Broodmother"]
	beast = kind in ["Flesh Hound","Broodmother"]
	paint = Sculpt.palette()
	scale = Vector3.ONE * (1.55 if boss else 1.0)
	rotation.y = PI if hero else 0.0
	height = .73 if beast else (1.05 if kind=="Bonecrawler" else 1.22)
	rig = pivot(self,O)
	body = pivot(rig,Vector3.UP*height)
	var torso := Sculpt.new(paint)
	if hero:
		torso.loft("332339",O,[[-.64,.35,.21],[-.26,.284,.221],[.17,.435,.242]])
		torso.loft("865034",O,[[-.47,.36,.25],[-.341,.34,.254]])
		torso.gem(Gear.GOLD,Vector3(0,-.404,.26),.125,.114,.05)
	else:
		Beast.torso(torso,kind)
	torso.finish(body)
	if beast:
		head = pivot(body,Vector3(0,.04,.68))
	else:
		head = pivot(body,Vector3(0,.247,.41) if kind=="Bonecrawler" else Vector3(0,.49,.064))
	var face := Sculpt.new(paint)
	if hero:
		face.loft("262137",O,[[-.32,.17,.178],[.16,.236,.245]])
	elif beast:
		Beast.maw(face,kind=="Broodmother")
	else:
		Beast.skull(face,kind)
	face.finish(head)
	for side in [-1,1]:
		if not beast:
			_build_arm(side)
		_build_legs(side)
	if beast:
		return
	arm = arms[0]
	weapon = pivot(arm,Vector3(0,-.71,.12))
	cape = pivot(body,Vector3(0,.25,-.235))
	sockets = {"weapon":[weapon],"helmet":[head],"shoulders":arms,"chest":[body],
		"shield":[pivot(arms[1],Vector3(.087,-.56,.33))],"cape":[cape]}
	if hero:
		for slot in Gear.ITEMS:
			equip(slot,Gear.ITEMS[slot][0])
	elif boss or kind=="Crypt Guard":
		equip("shoulders","wings" if boss else "spikes")
		equip("weapon","eclipse" if boss else "cleaver")
		equip("cape","violet")
		if not boss:
			equip("shield","ward")
			equip("chest","obsidian")
	elif kind=="Grave Hexer":
		var staff := Sculpt.new(paint)
		staff.link("65394c",Vector3(0,-.46,0),Vector3(0,1.31,0),.05,.076)
		for s in [-1,1]:
			staff.link(Gear.GOLD,Vector3(0,1.21,0),Vector3(.24*s,1.68,0),.093)
		staff.gem(Beast.SOUL,Vector3(0,1.55,0),.124,.225,.124)
		staff.finish(weapon)
		_particles(weapon,Vector3(0,1.53,0),Color("57ffb4"),false)

func _build_arm(s: int) -> void:
	var joint := pivot(body,Vector3(.524*s,.126,0))
	arms.append(joint)
	var m := Sculpt.new(paint)
	var armor := hero or kind=="Crypt Guard"
	var col := Gear.BLUE if hero else Beast.PLATE
	var hand := Vector3(0,-.736,.12)
	m.link(col if armor else Beast.BONE,O,Vector3(0,-.42,0),.147 if armor else .072,.073)
	m.link(col if armor else Beast.BONE,Vector3(0,-.379,0),hand,.178 if armor else .086,.105)
	m.loft("342438" if armor else Beast.BONE,hand,[[-.117,.106,.08],[0,.145,.14],[.119,.095,.09]])
	if armor:
		m.loft(Gear.GOLD if hero else "aa7252",O,[[-.45,.181,.18],[-.385,.186,.184]])
	else:
		for i in range(-1,2):
			m.link(Beast.BONE,hand+Vector3(i*.079,0,.035),hand+Vector3(i*.094,-.25,.184),.048)
	m.finish(joint)

func _build_legs(s: int) -> void:
	var spider := kind=="Broodmother"
	for i in range(4 if spider else (2 if beast else 1)):
		var joint := pivot(body,Vector3(.24*s,0 if beast else -.48,(.49-i*(.34 if spider else .98)) if beast else 0.0))
		legs.append(joint)
		var m := Sculpt.new(paint)
		var foot := Vector3(.075*s,-height-joint.position.y+.1,0)
		if spider:
			var knee := Vector3(s*(.78+sin(i)*.25),.61,(1.5-i)*.37)
			m.link("5c3161",O,knee,.14,.109)
			m.link("251a36",knee,Vector3(knee.x*1.35,-height,knee.z*1.65),.14)
			m.link("de6395",knee,knee+Vector3(s*.19,.28,0),.112)
		else:
			var col := Beast.FLESH if beast else (Gear.BLUE if hero else Beast.BONE)
			var knee := foot*.53+Vector3(0,0,-.165 if i==1 else .126)
			m.link(col,O,knee,.172 if hero or beast else .084,.108)
			if kind in ["Bonecrawler","Bone King","Crypt Guard"]:
				# Keep the femur separate so it can detach on death.
				m.gem(Beast.BONE,knee,.116,.103,.119)
				loose_bones.append(m.finish(joint))
				m = Sculpt.new(paint)
			m.link(col,knee,foot,.19 if hero else .107,.108)
			m.loft("302134" if hero or beast else Beast.BONE,foot,[[-.1,.19,.276,0,.078],[.045,.18,.242,0,.042],[.132,.134,.138]])
			if hero:
				m.gem(Gear.GOLD,knee+Vector3(0,0,.12),.171,.186,.098)
			if beast:
				for x in [-.11,0,.11]:
					m.link(Beast.BONE,foot+Vector3(x,0,.164),foot+Vector3(x,-.088,.45),.074)
		m.finish(joint)

func equip(slot: String,id: String) -> bool:
	if dying or not sockets.has(slot) or (id!="" and id not in Gear.ITEMS[slot]):
		return false
	if slot=="weapon":
		grip = id
	for old in gear.get(slot,[]):
		old.free()
	gear[slot] = []
	if id=="":
		return true
	for joint in sockets[slot]:
		var m := Sculpt.new(paint)
		Gear.build(m,slot,id,-1 if joint==arm else 1)
		var piece := m.finish(joint)
		gear[slot].append(piece)
		if id=="eclipse":
			_particles(piece,Vector3(0,.89,0),Color("63ffd8"),false)
	return true

func _particles(parent: Node3D,p: Vector3,color: Color,burst: bool) -> CPUParticles3D:
	var fx := CPUParticles3D.new()
	fx.emitting = false
	fx.amount = 38 if burst else 11
	fx.lifetime = .86
	fx.one_shot = burst
	fx.explosiveness = .84 if burst else 0
	fx.direction = Vector3.UP
	fx.spread = 66
	fx.initial_velocity_min = .32
	fx.initial_velocity_max = 2.4 if burst else .83
	fx.gravity = Vector3.UP*.43
	fx.scale_amount_min = .26
	var shard := PrismMesh.new()
	shard.size = Vector3(.105,.18,.086) if burst else Vector3(.037,.081,.037)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	shard.material = mat
	fx.mesh = shard
	parent.add_child(fx)
	fx.position = p
	fx.emitting = true
	return fx

func idle() -> void:
	motion = "idle"

func walk() -> void:
	motion = "walk"

func run() -> void:
	motion = "run"

func _process(delta: float) -> void:
	if not body or dying:
		return
	var moving := motion!="idle"
	var sprint := motion=="run"
	phase += delta*(13.0 if sprint else (7.5 if moving else 2.7))
	var wave := sin(phase)
	body.position.y = height + (absf(wave)*(.128 if sprint else .07) if moving else wave*.029)
	head.rotation.z = wave*.042
	for i in legs.size():
		var pair := legs.size() >> 1
		var sign_side := 1 if (i%pair+int(i>=pair))%2==0 else -1
		legs[i].rotation.x = sign_side * wave * (.72 if sprint else .44) if moving else 0.0
	if cape:
		cape.rotation.x = (.44 if moving else .08)+wave*.061
	if action and action.is_running():
		return
	body.position.z = 0
	if not beast:
		for i in arms.size():
			arms[i].rotation.x = -.16+wave*(.51 if moving else .039)*(1 if i==0 else -1)
		weapon.rotation.x = .58 if kind!="Grave Hexer" else .23
		weapon.rotation.z = .29 if kind!="Grave Hexer" else .08

func _begin() -> void:
	if action:
		action.kill()
	action = create_tween()
	action.set_trans(Tween.TRANS_SINE)
	action.set_ease(Tween.EASE_IN_OUT)

func attack() -> void:
	_strike()

func _strike() -> void:
	if dying:
		return
	if kind=="Grave Hexer":
		cast()
		return
	_begin()
	if beast:
		action.tween_property(body,"position:z",-.17,.08)
		action.tween_property(body,"position:z",.49,.12)
	else:
		action.tween_property(arm,"rotation:x",-.78,.08)
		action.parallel().tween_property(weapon,"rotation:x",.37,.08)
		# Angle the blade inward from the weapon side. The axe needs a longer reach.
		var extended := grip=="cleaver" or grip==""
		var shoulder := Vector3(-.32,.126,-.23) if extended else Vector3(-.41,.126,-.49)
		var aim := Basis(Vector3.RIGHT,1.27)*Basis(Vector3.UP,.34)*Basis(Vector3.RIGHT,PI/2)
		action.tween_property(arm,"rotation:x",-1.27,.12)
		action.parallel().tween_property(arm,"position",shoulder,.12)
		action.parallel().tween_property(weapon,"quaternion",aim.get_rotation_quaternion(),.12)
		action.parallel().tween_property(body,"position:z",.115,.12)
	action.tween_callback(contact.emit)
	action.tween_interval(.055)
	action.tween_property(body,"position:z",0.0,.206)
	if not beast:
		action.parallel().tween_property(arm,"position",Vector3(-.524,.126,0),.206)
		action.parallel().tween_property(arm,"rotation:x",-.16,.206)
		action.parallel().tween_property(weapon,"rotation",Vector3(.58,0,.29),.206)

func cast() -> void:
	if dying:
		return
	_begin()
	if arm:
		arm.position = Vector3(-.524,.126,0)
	var focus := head if beast else arm
	action.tween_property(focus,"rotation:x",-1.08 if not beast else -.36,.32)
	if kind=="Grave Hexer":
		action.parallel().tween_property(weapon,"rotation:x",1.33,.32)
	action.parallel().tween_property(body,"position:z",-.14,.32)
	action.tween_callback(_spell)
	action.tween_property(focus,"rotation:x",0.0,.34)
	if kind=="Grave Hexer":
		action.parallel().tween_property(weapon,"rotation:x",.23,.34)
	action.parallel().tween_property(body,"position:z",0.0,.34)

func _spell() -> void:
	var fx := _particles(rig,Vector3(.51,height+.23,.68),Color("7affcf"),true)
	fx.finished.connect(fx.queue_free)

func hit() -> void:
	if dying:
		return
	if reaction:
		reaction.kill()
	reaction = create_tween()
	reaction.tween_property(body,"rotation:x",-.33,.084)
	reaction.tween_property(body,"rotation:x",0.0,.18)

func die() -> void:
	if dying:
		return
	dying = true
	if approach:
		approach.kill()
	if action:
		action.kill()
	if reaction:
		reaction.kill()
	var t := create_tween()
	if boss:
		t.tween_property(body,"rotation:x",-.46,.48)
		t.parallel().tween_property(body,"position:y",height+.39,.48)
		t.tween_callback(_spell)
		t.tween_property(body,"rotation:z",.24,.39)
	t.tween_property(body,"position:z",-.29,.17)
	t.parallel().tween_property(body,"rotation:x",-.31,.17)
	if kind in ["Bonecrawler","Crypt Guard","Bone King"]:
		t.tween_callback(_scatter)
		t.tween_interval(.72)
	else:
		t.tween_property(body,"rotation:z",1.56,.54 if boss else .33)
		t.parallel().tween_property(body,"position:y",.23,.54 if boss else .33)
	t.tween_callback(_ashes)
	t.tween_method(_fade,0.0,1.1,.94 if boss else .69)
	t.tween_callback(hide)
	t.tween_callback(death_finished.emit)

func _scatter() -> void:
	# Separate articulated bone groups in actor space, including the skull.
	var pieces := body.get_children()
	pieces.append_array(loose_bones)
	for i in pieces.size():
		var part := pieces[i] as Node3D
		part.reparent(rig)
		var a := i*2.4
		var radius := .65 if i<7 else .85
		var fall := create_tween()
		fall.tween_property(part,"position",Vector3(cos(a)*radius,.154,sin(a)*radius),.46+i*.018).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		fall.parallel().tween_property(part,"rotation",Vector3(1.54,a,.19),.43)

func _ashes() -> void:
	_particles(rig,Vector3.UP*.28,Color("22142d"),true)

func _fade(value: float) -> void:
	paint.set_shader_parameter("fade",value)

## Animate only the visual rig. Combat continues to own the actor transform.
func attack_toward(target: Node3D) -> void:
	if dying or not is_instance_valid(target):
		return
	var offset := to_local(target.global_position)
	offset.y = 0
	var reach := 1.46 if beast else (1.1 if grip!="" else .73)
	if approach:
		approach.kill()
	approach = create_tween()
	approach.tween_property(rig,"position",offset.limit_length(maxf(0,offset.length()-reach)),.19)
	approach.parallel().tween_property(rig,"rotation:y",atan2(offset.x,offset.z),.14)
	approach.tween_interval(.074)
	approach.tween_property(rig,"position",O,.22)
	approach.parallel().tween_property(rig,"rotation:y",0.0,.22)
	_strike()
