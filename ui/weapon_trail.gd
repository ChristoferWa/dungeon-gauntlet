extends MeshInstance3D

# World-space blade samples prevent the trail from following the returning actor.
const MAX_SAMPLES := 22
const LIFETIME := .19
var weapon: Node3D
var samples: Array[Dictionary] = []
var recording := true
var remaining := .29
var clock := 0.0
var blade_root := Vector3(0,.27,0)
var blade_tip := Vector3(0,1.46,0)
var tint := Color("#ffd48b")
var surface := ImmediateMesh.new()
var paint := StandardMaterial3D.new()

func configure(anchor: Node3D, grip: String, effect: int) -> void:
	weapon = anchor
	if grip == "cleaver":
		blade_root = Vector3(.20,.53,0)
		blade_tip = Vector3(.39,1.27,0)
	match effect:
		0: tint = Color("#ffae48")
		2: tint = Color("#86ddff")
		3: tint = Color("#ff425f")
		4: tint = Color("#ffe476")
		5: tint = Color("#acdfff")
		_: tint = Color("#91ffe4") if grip=="eclipse" else Color("#ffdb9c")
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = surface
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	paint.no_depth_test = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	process_priority = 100
	_sample()

func stop_recording() -> void:
	recording = false

func _sample() -> void:
	if not is_instance_valid(weapon):
		recording = false
		return
	var root := weapon.to_global(blade_root)
	var tip := weapon.to_global(blade_tip)
	if not samples.is_empty():
		var previous: Dictionary = samples.back()
		var old_tip: Vector3 = previous.tip
		var old_root: Vector3 = previous.root
		var distance := maxf(old_tip.distance_to(tip),old_root.distance_to(root))
		if distance < .008:
			return
		# Subdivide quick movements so the ribbon stays continuous.
		var steps := clampi(ceili(distance/.12),1,5)
		for j in range(1,steps+1):
			var t := float(j)/float(steps)
			samples.append({"root":old_root.lerp(root,t),"tip":old_tip.lerp(tip,t),"time":clock})
	else:
		samples.append({"root":root,"tip":tip,"time":clock})
	while samples.size()>MAX_SAMPLES:
		samples.pop_front()

func _process(delta: float) -> void:
	clock += delta
	remaining -= delta
	if recording and remaining>0:
		_sample()
	else:
		recording = false
	while not samples.is_empty() and clock-float(samples[0].time)>LIFETIME:
		samples.pop_front()
	if not recording and samples.is_empty():
		queue_free()
		return
	surface.clear_surfaces()
	if samples.size()<2:
		return
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLES,paint)
	for i in range(samples.size()-1):
		_segment(samples[i],samples[i+1],0.0,.84,false)
		_segment(samples[i],samples[i+1],.84,1.0,true)
	surface.surface_end()

func _segment(a: Dictionary,b: Dictionary,inner: float,outer: float,edge: bool) -> void:
	var ar: Vector3 = a.root
	var at: Vector3 = a.tip
	var br: Vector3 = b.root
	var bt: Vector3 = b.tip
	var ca := _color(float(a.time),edge)
	var cb := _color(float(b.time),edge)
	_vertex(ar.lerp(at,inner),ca)
	_vertex(ar.lerp(at,outer),ca)
	_vertex(br.lerp(bt,outer),cb)
	_vertex(ar.lerp(at,inner),ca)
	_vertex(br.lerp(bt,outer),cb)
	_vertex(br.lerp(bt,inner),cb)

func _color(time: float,edge: bool) -> Color:
	var fade := pow(clampf(1.0-(clock-time)/LIFETIME,0.0,1.0),1.6)
	var c := tint.lerp(Color.WHITE,.65) if edge else tint
	c.a = fade*(.85 if edge else .28)
	return c

func _vertex(pos: Vector3,color: Color) -> void:
	surface.surface_set_color(color)
	surface.surface_add_vertex(pos)
