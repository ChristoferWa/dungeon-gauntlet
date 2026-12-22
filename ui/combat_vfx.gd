extends RefCounted

static func ribbon(parent: Node3D, center: Vector3, radius: float, color: Color, start: float, arc: float, width: float, tilt: float = 0.0) -> void:
	var mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,mat)
	for i in range(41):
		var t := float(i)/40.0
		var a := start+arc*t
		var w := width*sin(t*PI)*0.85+0.015
		for r in [radius-w,radius+w]:
			mesh.surface_add_vertex(Vector3(cos(a)*r,0,sin(a)*r))
	mesh.surface_end()
	var node := MeshInstance3D.new()
	node.mesh = mesh
	parent.add_child(node)
	node.position = center
	node.rotation.z = tilt
	var tween := node.create_tween().set_parallel(true)
	tween.tween_property(node,"scale",Vector3.ONE*1.22,.32)
	tween.tween_property(mat,"albedo_color:a",0.0,.32)
	tween.chain().tween_callback(node.queue_free)

static func burst(parent: Node3D, center: Vector3, color: Color, radius: float, count: int) -> void:
	ribbon(parent,center+Vector3.UP*.1,radius,color,0,TAU,.18)
	var fx := CPUParticles3D.new()
	fx.emitting = false
	fx.amount = count
	fx.one_shot = true
	fx.explosiveness = 1.0
	fx.lifetime = .45
	fx.direction = Vector3.UP
	fx.spread = 85.0
	fx.gravity = Vector3(0,-5,0)
	fx.initial_velocity_min = 2.0
	fx.initial_velocity_max = 5.0
	var shard := PrismMesh.new()
	shard.size = Vector3(.07,.34,.07)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	shard.material = mat
	fx.mesh = shard
	parent.add_child(fx)
	fx.position = center
	fx.finished.connect(fx.queue_free)
	fx.emitting = true

static func strike(parent: Node3D, from: Vector3, target: Vector3, effect: int) -> void:
	var center := target+Vector3.UP*1.0
	var angle := atan2(from.z-target.z,from.x-target.x)
	match effect:
		0:
			ribbon(parent,center,1.25,Color("#ffb34f"),angle-1.6,3.8,.30,.22)
			ribbon(parent,center+Vector3.UP*.12,1.13,Color("#fff1b0"),angle-1.4,3.1,.10,.22)
		2:
			burst(parent,center,Color("#8feaff"),.65,14)
			ribbon(parent,center,.8,Color("#d9faff"),0,TAU,.12,PI/2)
		3:
			ribbon(parent,center,1.05,Color("#ff345a"),-1.5,3.0,.28,PI/2)
			burst(parent,target,Color("#e93855"),.85,20)
		4:
			for i in range(3):
				ribbon(parent,center+Vector3.UP*(i*.18),1.2+i*.17,Color("#ffba42"),i*1.7,4.7,.22,i*.45)
			burst(parent,target,Color("#ffda79"),1.45,25)
		_:
			ribbon(parent,center,.82,Color("#ffe5b5"),angle-1.0,2.4,.15,.4)

static func guard(parent: Node3D, hero: Node3D) -> void:
	var shell := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.05
	sphere.height = 2.1
	sphere.radial_segments = 24
	sphere.rings = 12
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(.22,.65,1.0,.17)
	shell.mesh = sphere
	shell.material_override = mat
	hero.add_child(shell)
	shell.position = Vector3.UP*1.0
	var tween := shell.create_tween()
	tween.tween_property(mat,"albedo_color:a",.05,3.7)
	tween.tween_property(mat,"albedo_color:a",0.0,.3)
	tween.tween_callback(shell.queue_free)
	burst(parent,hero.position,Color("#7cdcff"),1.0,12)
