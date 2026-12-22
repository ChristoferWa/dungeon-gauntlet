extends Node3D
## Stylized articulated character. Geometry is replaceable with imported models.

var body: Node3D
var arm: Node3D
var left_arm: Node3D
var head: Node3D
var phase: float = 0.0
var dying: bool = false
var attack_motion: Tween
var hit_motion: Tween

func pivot(parent: Node3D, p: Vector3) -> Node3D:
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func part(parent: Node3D, mesh: Mesh, p: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	if glow:
		mat.emission_enabled = true
		mat.emission = color
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = p
	return n

func block(parent: Node3D, p: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	return part(parent,mesh,p,color)

func orb(parent: Node3D, p: Vector3, size: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var mesh = SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 8
	var n = part(parent,mesh,p,color,glow)
	n.scale = size
	return n

func taper(parent: Node3D,p: Vector3,top: float,bottom: float,height: float,color: Color) -> MeshInstance3D:
	var mesh = CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 6
	return part(parent,mesh,p,color)

func setup(kind: String) -> void:
	var undead = kind != "Warrior"
	var boss = kind == "Bone King"
	var bone = Color("#d9c9a6")
	var steel = Color("#466b8b") if not undead else Color("#514555")
	var gold = Color("#d3a35b")
	var trim = gold if not undead or boss else Color("#866658")
	var cloth = Color("#792b43") if not undead else Color("#47304d")
	body = pivot(self,Vector3.ZERO)
	for side in [-1,1]:
		var leg = pivot(body,Vector3(side*0.23,0.65,0))
		taper(leg,Vector3(0,-0.23,0),0.14,0.18,0.48,bone if undead else steel)
		orb(leg,Vector3(0,-0.49,0.07),Vector3(0.43,0.29,0.57),trim)
	orb(body,Vector3(0,0.75,0),Vector3(0.65,0.38,0.48),cloth)
	taper(body,Vector3(0,1.08,0),0.46,0.29,0.64,steel)
	if undead:
		for y in [0.91,1.04,1.17,1.3]:
			orb(body,Vector3(0,y,0.22),Vector3(0.73,0.09,0.25),bone)
	else:
		orb(body,Vector3(0,1.18,0.18),Vector3(0.78,0.49,0.23),steel.lightened(0.24))
		block(body,Vector3(0,0.82,0.19),Vector3(0.61,0.12,0.18),gold)
		var cape = taper(body,Vector3(0,0.93,-0.33),0.22,0.48,0.95,cloth)
		cape.scale.z = 0.17
	head = pivot(body,Vector3(0,1.53,0))
	orb(head,Vector3(0,0.27,0),Vector3(0.73,0.73,0.66),bone if undead else steel)
	if undead:
		orb(head,Vector3(0,0.02,0.16),Vector3(0.45,0.25,0.42),bone)
		for side in [-1,1]:
			orb(head,Vector3(side*0.14,0.3,0.29),Vector3(0.21,0.18,0.13),Color("#25202b"))
			orb(head,Vector3(side*0.14,0.3,0.35),Vector3(0.10,0.09,0.06),Color("#ff7041"),true)
	else:
		block(head,Vector3(0,0.24,0.3),Vector3(0.55,0.14,0.13),Color("#20283c"))
		for side in [-1,1]:
			orb(head,Vector3(side*0.13,0.24,0.38),Vector3(0.17,0.045,0.05),Color("#83dcff"),true)
		taper(head,Vector3(0,0.62,0),0.02,0.14,0.30,gold)
	if boss:
		for i in range(6):
			var a = TAU*i/6.0
			taper(head,Vector3(cos(a)*0.27,0.66,sin(a)*0.27),0.02,0.10,0.38,gold)
	arm = pivot(body,Vector3(-0.49,1.35,0))
	left_arm = pivot(body,Vector3(0.49,1.35,0))
	for limb in [arm,left_arm]:
		orb(limb,Vector3.ZERO,Vector3(0.64,0.43,0.64),trim)
		taper(limb,Vector3(0,-0.3,0),0.13,0.16,0.52,bone if undead else steel)
		orb(limb,Vector3(0,-0.58,0),Vector3(0.32,0.32,0.32),trim)
	if kind == "Necromancer":
		block(arm,Vector3(0,-0.1,0.12),Vector3(0.10,1.45,0.10),cloth)
		orb(arm,Vector3(0,0.65,0.12),Vector3(0.43,0.43,0.43),Color("#bb69ff"),true)
	else:
		var blade = taper(arm,Vector3(0,-0.76,0.32),0.16,0.03,0.97,Color("#c1d5e0"))
		blade.scale.z = 0.35
		block(arm,Vector3(0,-0.34,0.32),Vector3(0.48,0.10,0.14),trim)
	if kind == "Guard" or not undead:
		orb(left_arm,Vector3(0,-0.26,0.24),Vector3(0.72,0.88,0.18),trim)
		orb(left_arm,Vector3(0,-0.26,0.35),Vector3(0.49,0.65,0.12),steel)
		orb(left_arm,Vector3(0,-0.26,0.43),Vector3(0.19,0.19,0.13),gold)
	if boss:
		scale = Vector3.ONE*1.65
	if not undead:
		rotation.y = PI
	phase = randf()*TAU

func _process(delta: float) -> void:
	if dying or not is_instance_valid(body):
		return
	phase += delta*3.0
	body.position.y = sin(phase)*0.025
	head.rotation.z = sin(phase*0.5)*0.035

func attack() -> void:
	if dying:
		return
	if attack_motion and attack_motion.is_running():
		attack_motion.kill()
	attack_motion = create_tween()
	attack_motion.tween_property(arm,"rotation:x",-1.1,0.10)
	attack_motion.tween_property(arm,"rotation:x",1.25,0.13)
	attack_motion.tween_property(arm,"rotation:x",0.0,0.22)

func hit() -> void:
	if dying:
		return
	if hit_motion and hit_motion.is_running():
		hit_motion.kill()
	hit_motion = create_tween()
	hit_motion.tween_property(body,"rotation:x",0.16,0.07)
	hit_motion.tween_property(body,"rotation:x",0.0,0.18)

func die() -> void:
	if dying:
		return
	dying = true
	if hit_motion:
		hit_motion.kill()
	if attack_motion:
		attack_motion.kill()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(body,"rotation:z",1.35,0.35)
	tween.tween_property(body,"position:y",-0.65,0.35)
	tween.chain().tween_callback(hide)
