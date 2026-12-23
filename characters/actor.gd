extends Node3D

signal contact
signal death_finished

const Sleeve = preload("sleeve.gd")
var sleeves: Array[Sleeve] = []
const Plate = preload("plate.gd")
const Mantle = preload("mantle.gd")
var cloth: Mantle
var knees: Array[Node3D] = []
var pace := 0.0
var span := .524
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
const Forge = preload("../equipment/forge.gd")
var blade_root: Marker3D
var blade_tip: Marker3D
var rarity := {}
var layered_equipment := false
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
	if hero:
		height = 1.34
		span = .381
	elif kind=="Crypt Guard":
		span = .418
	rig = pivot(self,O)
	body = pivot(rig,Vector3.UP*height)
	var torso := Sculpt.new(paint)
	if hero:
		Plate.foundation(torso)
	else:
		Beast.torso(torso,kind)
	torso.finish(body)
	if beast:
		head = pivot(body,Vector3(0,.04,.68))
	else:
		head = pivot(body,Vector3(0,.247,.41) if kind=="Bonecrawler" else Vector3(0,.49,.064))
	var face := Sculpt.new(paint)
	if hero:
		face.loft("262137",O,[[-.23,.104,.118],[-.12,.148,.166],[.087,.166,.171],[.171,.089,.113]],12)
	elif beast:
		Beast.maw(face,kind=="Broodmother")
	else:
		Beast.skull(face,kind)
	if not hero:
		Beast.regalia(face,kind)
	face.finish(head)
	for side in [-1,1]:
		if not beast:
			_build_arm(side)
		_build_legs(side)
	if beast:
		return
	arm = arms[0]
	weapon = pivot(arm,Vector3(0,-.71,.12))
	blade_root = Marker3D.new()
	blade_tip = Marker3D.new()
	blade_root.name = "BladeRoot"
	blade_tip.name = "BladeTip"
	weapon.add_child(blade_root)
	weapon.add_child(blade_tip)
	cape = pivot(body,Vector3(0,.25,-.218))
	cloth = Mantle.new()
	cape.add_child(cloth)
	sockets = {"weapon":[weapon],"helmet":[head],"shoulders":arms,"chest":[body],
		"shield":[pivot(arms[1],Vector3(.087,-.56,.33))],"cape":[cape]}
	if not sleeves.is_empty():
		weapon.reparent(sleeves[0].hinge)
		sockets.shield[0].reparent(sleeves[1].hinge)
	sockets.shield[0].rotation.y = .32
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
	var joint := pivot(body,Vector3(span*s,.126,0))
	arms.append(joint)
	var m := Sculpt.new(paint)
	if hero or kind=="Crypt Guard":
		var sleeve := Sleeve.new()
		sleeves.append(sleeve)
		joint.add_child(sleeve)
		m.sleeve = true
		Plate.arm(m,s)
		sleeve.bind_mesh(m.finish(joint))
		return
	var elbow := Vector3(.093*s,-.351,-.071)
	var hand := Vector3(0,-.736,.12)
	m.link(Beast.BONE,O,elbow,.061,.041)
	m.gem(Beast.BONE,elbow,.073,.064,.073)
	for k in [-1,1]:
		m.link(Beast.BONE,elbow+Vector3(k*.029,0,0),hand+Vector3(k*.022,0,0),.032,.023)
	if kind=="Bonecrawler":
		m.loft("464055",hand,[[.039,.094,.102],[.073,.107,.116],[.149,.099,.098,0,-.059],[.168,.082,.084,0,-.071]],12)
		for j in [-1,0,1]:
			m.gem("835336",hand+Vector3(j*.063,.091,.092-.018*abs(j)),.017,.02,.021)
	m.loft(Beast.BONE,hand,[[-.09,.089,.051],[0,.078,.073],[.057,.042,.044]])
	for i in range(-2,3):
		var knuckle := hand+Vector3(i*.047,-.173+abs(i)*.024,.068)
		m.link(Beast.BONE,hand+Vector3(i*.032,-.062,0),knuckle,.024,.016)
		m.link("ac895f",knuckle,knuckle+Vector3(-i*.018,-.115,.119),.02)
	m.finish(joint)

func _build_legs(s: int) -> void:
	if hero:
		var hip := pivot(body,Vector3(.143*s,-.43,.052*s))
		hip.rotation.y = s*.148
		legs.append(hip)
		var upper := Sculpt.new(paint)
		Plate.thigh(upper,s)
		upper.finish(hip)
		var knee := pivot(hip,Vector3(.039*s,-.44,.038))
		knees.append(knee)
		var lower := Sculpt.new(paint)
		Plate.shin(lower,s)
		lower.finish(knee)
		return
	var spider := kind=="Broodmother"
	for i in range(4 if spider else (2 if beast else 1)):
		var joint := pivot(body,Vector3((.24 if beast else .194)*s,0 if beast else -.48,(.49-i*(.34 if spider else .98)) if beast else 0.0))
		legs.append(joint)
		var m := Sculpt.new(paint)
		var foot := Vector3(.075*s,-height-joint.position.y+.1,0)
		if spider:
			var knee := Vector3(s*(.78+sin(i)*.25),.61,(1.5-i)*.37)
			m.link("5c3161",O,knee,.14,.109)
			m.loft("251a36",knee,[[-.139,.089,.091],[-.032,.162,.135],[.086,.103,.122],[.157,.056,.063]],9)
			m.link("ac926c",knee,knee+Vector3(.28*s,.023,.174),.071)
			m.link("251a36",knee,Vector3(knee.x*1.35,-height,knee.z*1.65),.14)
			m.link("de6395",knee,knee+Vector3(s*.19,.28,0),.112)
		else:
			var knee := foot*.53+Vector3(0,0,-.165 if i==1 else .126)
			if beast:
				m.loft(Beast.FLESH,O,[[knee.y,.085,.089,knee.x,knee.z],[knee.y*.81,.116,.127,knee.x,knee.z*.864],[-.084,.156,.198,0,.019],[.096,.161,.183],[.221,.084,.141]],12)
				m.link("39192a",knee,foot,.101,.078,9)
				m.loft("39192a",knee,[[-.082,.071,.085],[0,.113,.108],[.058,.094,.091]],9)
				m.loft("321425",foot,[[-.093,.138,.164,0,.063],[-.029,.151,.174,0,.075],[.052,.128,.139,0,.067],[.119,.077,.081]],10)
				for x in [-.092,0,.092]:
					m.link("b68465",foot+Vector3(x,0,.16),foot+Vector3(x,-.088,.345),.047)
			else:
				m.link(Beast.BONE,Vector3(-.055*s,.041,0),knee,.054,.041)
				m.loft(Beast.BONE,knee,[[-.05,.048,.057],[0,.077,.081],[.06,.049,.048]])
				loose_bones.append(m.finish(joint))
				m = Sculpt.new(paint)
				for k in [-1,1]:
					m.link(Beast.BONE,knee+Vector3(.034*k,0,0),foot+Vector3(.022*k,0,0),.032,.024)
				if kind=="Crypt Guard":
					m.link(Beast.PLATE,knee,foot,.113,.079,10)
					m.gem("835336",knee+Vector3(0,0,.08),.109,.139,.058)
				for j in range(-2,3):
					var toe := foot+Vector3(j*.044,-.042,.131-abs(j)*.012)
					m.link(Beast.BONE,foot,toe,.033,.026)
					m.link("a89276",toe,toe+Vector3(j*.011,-.051,.109),.026,.009)
		m.finish(joint)

func equip(slot: String,id: String) -> bool:
	return equip_visual(slot,id,"epic" if id=="eclipse" else "common")

func equip_visual(slot: String,id: String,tier: String) -> bool:
	var rank := Forge.TIERS.find(tier)
	if rank<0 or dying or not sockets.has(slot) or (id!="" and id not in Gear.ITEMS[slot]):
		return false
	rarity[slot] = tier
	if slot=="weapon":
		grip = id
		var edge := Forge.edge(id)
		blade_root.position = edge[0] if id!="" else Vector3.ZERO
		blade_tip.position = edge[1] if id!="" else Vector3.ZERO
	for old in gear.get(slot,[]):
		old.free()
	gear[slot] = []
	if id=="" or layered_equipment:
		return true
	for joint in sockets[slot]:
		var m := Sculpt.new(paint)
		Gear.build(m,slot,id,-1 if joint==arm else 1,rank)
		var piece := m.finish(joint)
		if slot=="cape":
			piece.skeleton = piece.get_path_to(cloth)
			piece.skin = cloth.create_skin_from_rest_transforms()
		gear[slot].append(piece)
		if rank>=3:
			var focus := blade_root.position.lerp(blade_tip.position,.59) if slot=="weapon" else Vector3.ZERO
			_particles(piece,focus,Color(Forge.COLORS[rank]),false)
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
	var target := 1.0 if motion=="run" else (.56 if motion=="walk" else 0.0)
	pace = lerpf(pace,target,1.0-exp(-15.0*delta))
	phase += delta*(2.45+pace*10.4)
	var wave := sin(phase)
	body.position.y = height + lerpf(wave*.019,-.034+.029*cos(phase*2.0),pace)
	head.rotation.z = wave*.025
	head.rotation.y = sin(.54*phase)*.077
	for i in legs.size():
		var pair := legs.size() >> 1
		var sign_side := 1 if (i%pair+int(i>=pair))%2==0 else -1
		var lift := maxf(0.0,cos(phase)*sign_side)*pace
		legs[i].rotation.x = sign_side * wave * .564*pace-.23*lift
		if hero:
			knees[i].rotation.x = lift*.94+.064
	if cloth:
		cloth.ripple(delta,pace)
	if not sleeves.is_empty():
		sleeves[1].bend = -.24-.09*wave*pace
	if action and action.is_running():
		return
	if not sleeves.is_empty():
		sleeves[0].bend = -.17-.13*pace
	body.position.z = 0
	body.rotation.y = lerp_angle(body.rotation.y,wave*(.032+pace*.121),1.0-exp(-14*delta))
	if not beast:
		for i in arms.size():
			arms[i].rotation.x = -.16+wave*(.31*pace+.032)*(1 if i==0 else -1)
		weapon.rotation = Vector3(.58,0,.29) if kind!="Grave Hexer" else Vector3(.23,0,.08)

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
		var hinged := not sleeves.is_empty()
		action.tween_property(arm,"rotation:x",.23 if hinged else -.78,.08)
		if hinged:
			action.parallel().tween_property(sleeves[0],"bend",-.93,.08)
		action.parallel().tween_property(weapon,"rotation:x",.37,.08)
		action.parallel().tween_property(body,"rotation:y",-.39,.08)
		action.parallel().tween_property(body,"position:z",-.096,.08)
		# Angle the blade inward from the weapon side. The axe needs a longer reach.
		var extended := Forge.family(grip)=="axe" or grip==""
		var shoulder := Vector3(-.32,.126,-.155) if extended else Vector3(-.41,.126,-.419)
		var swing := 1.68 if hinged else 1.27
		var aim := Basis(Vector3.RIGHT,swing)*Basis(Vector3.UP,.34)*Basis(Vector3.RIGHT,PI/2)
		action.tween_property(arm,"rotation:x",-.50 if hinged else -1.27,.12)
		if hinged:
			action.parallel().tween_property(sleeves[0],"bend",-1.18,.12)
		else:
			action.parallel().tween_property(arm,"position",shoulder,.12)
		action.parallel().tween_property(weapon,"quaternion",aim.get_rotation_quaternion(),.12)
		action.parallel().tween_property(body,"position:z",.152 if extended else .046,.12)
		action.parallel().tween_property(body,"rotation:y",0.0,.12)
	action.tween_callback(contact.emit)
	action.tween_property(body,"rotation:y",.186,.055)
	action.tween_property(body,"position:z",0.0,.206)
	action.parallel().tween_property(body,"rotation:y",0.0,.206)
	if not beast:
		action.parallel().tween_property(arm,"position",Vector3(-span,.126,0),.206)
		if not sleeves.is_empty():
			action.parallel().tween_property(sleeves[0],"bend",-.17,.206)
		action.parallel().tween_property(arm,"rotation:x",-.16,.206)
		action.parallel().tween_property(weapon,"rotation",Vector3(.58,0,.29),.206)

func cast() -> void:
	if dying:
		return
	_begin()
	if arm:
		arm.position = Vector3(-span,.126,0)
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
	t.tween_property(body,"position:z",-.29,.17).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(head,"rotation:x",-.43,.17)
	for limb in arms:
		t.parallel().tween_property(limb,"rotation:z",-.41 if limb==arm else .41,.17)
	t.parallel().tween_property(body,"rotation:x",-.31,.17)
	if kind in ["Bonecrawler","Crypt Guard","Bone King"]:
		t.tween_callback(_scatter)
		t.tween_interval(.72)
	else:
		t.tween_property(body,"rotation:z",1.56,.54 if boss else .33).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(body,"position:y",.23,.54 if boss else .33).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(body,"rotation:z",1.39,.14).set_trans(Tween.TRANS_SINE)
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
