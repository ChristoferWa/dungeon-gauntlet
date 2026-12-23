extends RefCounted
## One triangle surface per moving part. Ring rows are [height, x radius,
## z radius, optional x shift, optional z shift].
var tool := SurfaceTool.new()
# 0-8 material tiles. 9-17 use the painted heraldry sheet.
var motif := -1
var region := Rect2(-.5,-.5,1,1)
var surface_id := -1
var smooth := false
var metal := 0.0
var drape := false
var sleeve := false
var paint: ShaderMaterial
static var grain: ImageTexture

static func palette() -> ShaderMaterial:
	if not grain:
		var img := Image.create(128,128,false,Image.FORMAT_L8)
		var noise := FastNoiseLite.new()
		noise.frequency = .085
		for x in 128:
			for y in 128:
				var v := .5 + noise.get_noise_2d(x*2+y*.6,y*.65)*.4 + noise.get_noise_2d(x*7,y*4)*.16
				img.set_pixel(x,y,Color(v,v,v))
		img.generate_mipmaps()
		grain = ImageTexture.create_from_image(img)
	var mat := ShaderMaterial.new()
	mat.shader = preload("paint.gdshader")
	mat.set_shader_parameter("brush",grain)
	mat.set_shader_parameter("fabric",preload("../assets/power/materials.webp"))
	mat.set_shader_parameter("heraldry",preload("../assets/power/heraldry.webp"))
	return mat

func _init(material: ShaderMaterial) -> void:
	paint = material
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish(parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	tool.generate_normals()
	tool.index()
	part.mesh = tool.commit()
	part.material_override = paint
	parent.add_child(part)
	return part

func face(a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	for p: Vector3 in [a,b,c]:
		tool.set_color(tint)
		var uv := Vector2(p.x+p.z*.61,p.y+p.z*.36)
		var tile := surface_id
		if motif>=0:
			tile = motif
			uv = (Vector2(p.x,-p.y)-region.position)/region.size
		if drape:
			tile = 3 if tint.r>tint.b else 7
			uv = Vector2(.5-p.x/.915,-p.y/1.49)
			if tint.g>.38:
				tile = 2
		tool.set_uv(uv)
		tool.set_uv2(Vector2(metal,float(tile+1)))
		tool.set_smooth_group(0 if smooth else -1)
		if sleeve:
			var weight := smoothstep(.286,.416,-p.y)
			tool.set_bones(PackedInt32Array([0,1,0,0]))
			tool.set_weights(PackedFloat32Array([1.0-weight,weight,0,0]))
		elif drape:
			var segment := clampf(-p.y/.48,0,2.999)
			var joint := int(segment)
			tool.set_bones(PackedInt32Array([joint,joint+1,0,0]))
			tool.set_weights(PackedFloat32Array([1.0-segment+joint,segment-joint,0,0]))
		tool.add_vertex(p)

func loft(hex: String, origin: Vector3, rows: Array, sides := 8, basis := Basis.IDENTITY) -> void:
	var prev: Array[Vector3] = []
	var color := Color(hex)
	metal = 1.0 if hex in ["d6a354","ffb94e","c7d7f0","b99ddd","ad82ef","b299c7","ebad47"] else .0
	if hex in ["395377","464055","493569","985647","476495","283850","6684a3","835336"]:
		metal = .72
	surface_id = -1
	if metal>0:
		surface_id = 2 if hex in ["d6a354","ebad47","ffb94e"] else 1
		if hex in ["395377","493569","464055"]:
			surface_id = 0 if hex=="395377" else 7
	elif hex in ["222337","211e39","211626"]:
		surface_id = 8
	elif hex in ["c3b293","ab936a","ac926c","a89276"]:
		surface_id = 5
	elif hex in ["612236","39192a","843442","472353"]:
		surface_id = 6
	elif hex in ["301835","70405a","392042","552747","35192e"]:
		surface_id = 7
	elif hex in ["442c2d","573039"]:
		surface_id = 4
	for row in rows:
		var ring: Array[Vector3] = []
		var center := Vector3(row[3] if row.size()>3 else 0,row[0],row[4] if row.size()>4 else 0)
		for i in sides:
			var a := TAU*i/sides
			ring.append(origin + basis*(center+Vector3(sin(a)*row[1],0,cos(a)*row[2])))
		for i in sides:
			var j := (i+1)%sides
			smooth = false
			if prev.is_empty():
				face(origin+basis*center,ring[i],ring[j],color.darkened(.3))
			else:
				smooth = sides>4
				var shade := color
				face(prev[i],ring[i],ring[j],shade)
				face(prev[i],ring[j],prev[j],shade)
			smooth = false
			if row == rows.back():
				face(origin+basis*center,ring[j],ring[i],color.lightened(.14))
		prev = ring

func link(hex: String,a: Vector3,b: Vector3,r: float,end := .003,sides := 6) -> void:
	var d := b-a
	loft(hex,a,[[0,r,r],[d.length(),end,end]],sides,Basis(Quaternion(Vector3.UP,d.normalized())))

func gem(hex: String,p: Vector3,w: float,h: float,d: float) -> void:
	loft(hex,p,[[-h,.002,.002],[0,w,d],[h,.002,.002]],4)
