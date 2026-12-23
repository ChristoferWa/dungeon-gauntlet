extends Node3D
# Add to an initialized Warrior. Signals are presentation cues only.
signal started(id: String)
signal ended(id: String)
signal impact(index: int)

var actor
var active := ""
var elapsed := 0.0
var count := 0
var initial_yaw := 0.0
var aura: MeshInstance3D
var trail
var sparks: CPUParticles3D
var equipped := ""

func _ready() -> void:
	actor = get_parent()
	process_priority = 20

func start_wrath() -> void:
	_start("wrath")

func start_whirlwind() -> void:
	_start("whirlwind")

func _start(id: String) -> void:
	if actor.dying or not actor.hero or active==id:
		return
	stop()
	active = id
	elapsed = 0
	count = 0
	initial_yaw = actor.rig.rotation.y
	var fire := active=="wrath"
	actor.paint.set_shader_parameter("fury",.77 if fire else 0.)
	aura = _circle(fire,3.3 if fire else 4.7)
	sparks = actor._particles(self,Vector3.ZERO,Color("ff3825" if fire else "86efff"),false)
	_embers(sparks,.12)
	sparks.amount = 42
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = .79
	sparks.initial_velocity_max = 2.8
	_refresh_trail()
	_pulse(fire)
	started.emit(active)

func _refresh_trail() -> void:
	if is_instance_valid(trail):
		trail.queue_free()
	equipped = actor.grip
	trail = preload("../equipment/trail.gd").new()
	add_child(trail)
	trail.configure(actor.weapon,equipped,4 if active=="wrath" else 5)

func _circle(fire: bool,diameter: float) -> MeshInstance3D:
	var circle := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE*diameter
	var mat := ShaderMaterial.new()
	# The material is unique so simultaneous waves fade independently.
	mat.shader = preload("sigil.gdshader")
	mat.set_shader_parameter("fire",fire)
	mat.set_shader_parameter("opacity",1.)
	plane.material = mat
	circle.mesh = plane
	circle.position.y = .056
	add_child(circle)
	return circle

func _pulse(fire: bool) -> void:
	var wave := _circle(fire,1.)
	var t := wave.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(wave,"scale",Vector3.ONE*6,.42)
	t.parallel().tween_property(wave.mesh.material,"shader_parameter/opacity",0.,.42)
	t.tween_callback(wave.queue_free)
	var pos: Vector3 = Vector3.UP if fire else to_local(actor.blade_tip.global_position)
	var burst: CPUParticles3D = actor._particles(self,pos,Color("ffba33" if fire else "8defff"),true)
	_embers(burst,.19)
	burst.finished.connect(burst.queue_free)

func _process(delta: float) -> void:
	if active.is_empty():
		return
	if actor.dying:
		stop()
		return
	if equipped!=actor.grip or not is_instance_valid(trail):
		_refresh_trail()
	trail.remaining = 1.
	elapsed += delta
	aura.scale = Vector3.ONE*(1.+.04*sin(elapsed*8.))
	if active=="whirlwind":
		actor.rig.rotation.y = initial_yaw+elapsed*TAU/.72
		actor.arm.rotation.x = -1.32
		actor.sleeves[0].bend = -.22
		actor.weapon.rotation = Vector3(3.12,0,.07)
		actor.body.position.y -= .11
		if elapsed>=(count+1)*.36:
			count += 1
			_pulse(false)
			impact.emit(count)

func stop() -> void:
	if active.is_empty():
		return
	var old := active
	active = ""
	_restore(old)
	aura.queue_free()
	sparks.queue_free()
	if is_instance_valid(trail):
		trail.stop_recording()
	_pulse(old=="wrath")
	ended.emit(old)

func _restore(old: String) -> void:
	actor.paint.set_shader_parameter("fury",0.)
	if old=="whirlwind":
		actor.rig.rotation.y = initial_yaw

func _exit_tree() -> void:
	if active!="" and is_instance_valid(actor.rig):
		_restore(active)

func _embers(fx: CPUParticles3D,width: float) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(width,width*1.6)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = fx.mesh.material.albedo_color
	var halo := GradientTexture2D.new()
	halo.gradient = Gradient.new()
	halo.gradient.offsets = PackedFloat32Array([0,.17,.48,1])
	halo.gradient.colors = PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,.28),Color.TRANSPARENT])
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(.5,.5)
	halo.fill_to = Vector2(1,.5)
	mat.albedo_texture = halo
	quad.material = mat
	fx.mesh = quad
