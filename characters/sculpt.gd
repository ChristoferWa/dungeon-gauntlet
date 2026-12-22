extends RefCounted
## One triangle surface per moving part. Ring rows are [height, x radius,
## z radius, optional x shift, optional z shift].
var tool := SurfaceTool.new()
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
		tool.set_uv(Vector2(p.x+p.z*.61,p.y+p.z*.36))
		tool.set_smooth_group(-1)
		tool.add_vertex(p)

func loft(hex: String, origin: Vector3, rows: Array, sides := 8, basis := Basis.IDENTITY) -> void:
	var prev: Array[Vector3] = []
	var color := Color(hex)
	for row in rows:
		var ring: Array[Vector3] = []
		var center := Vector3(row[3] if row.size()>3 else 0,row[0],row[4] if row.size()>4 else 0)
		for i in sides:
			var a := TAU*i/sides
			ring.append(origin + basis*(center+Vector3(sin(a)*row[1],0,cos(a)*row[2])))
		for i in sides:
			var j := (i+1)%sides
			if prev.is_empty():
				face(origin+basis*center,ring[i],ring[j],color.darkened(.3))
			else:
				var shade := color.darkened(.055*(i%3))
				face(prev[i],ring[i],ring[j],shade)
				face(prev[i],ring[j],prev[j],shade)
			if row == rows.back():
				face(origin+basis*center,ring[j],ring[i],color.lightened(.14))
		prev = ring

func link(hex: String,a: Vector3,b: Vector3,r: float,end := .003,sides := 6) -> void:
	var d := b-a
	loft(hex,a,[[0,r,r],[d.length(),end,end]],sides,Basis(Quaternion(Vector3.UP,d.normalized())))

func gem(hex: String,p: Vector3,w: float,h: float,d: float) -> void:
	loft(hex,p,[[-h,.002,.002],[0,w,d],[h,.002,.002]],4)
