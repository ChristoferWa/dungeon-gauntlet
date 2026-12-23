extends Node3D
## Differential motion for an orthographic camera. Paint is anchored to the
## battle floor, with nearer ledges moving faster than the rear banks.
const BANK = preload("bank.png")
const SHRINE = preload("shrine.png")
var banks: Array[Node3D] = []
var vapor := ShaderMaterial.new()

func _ready() -> void:
	var fog := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(10,2.4)
	fog.mesh = sheet
	vapor.shader = preload("vapour.gdshader")
	var clouds := FastNoiseLite.new()
	clouds.frequency = .052
	var texture := ImageTexture.create_from_image(clouds.get_seamless_image(128,128))
	vapor.set_shader_parameter("clouds",texture)
	fog.material_override = vapor
	add_child(fog)
	fog.position = Vector3(0,.84,-4.88)
	fog.rotation.x = -.676
	for i in 2:
		var bank := Node3D.new()
		add_child(bank)
		banks.append(bank)
		for side in [-1,1]:
			var ledge := Sprite3D.new()
			bank.add_child(ledge)
			ledge.rotation.x = -.676
			ledge.flip_h = side>0
			ledge.position = Vector3(side*(3.46+.19*i),.57,(-3.39 if i==0 else 4.64)+side*.54)
			ledge.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			ledge.render_priority = i+1

func dress(crypt: bool) -> void:
	vapor.set_shader_parameter("tint",Color("a98bdf64") if crypt else Color("94cdc854"))
	for i in 2:
		for ledge: Sprite3D in banks[i].get_children():
			ledge.texture = SHRINE if crypt else BANK
			ledge.pixel_size = (1.63+i*1.27)/ledge.texture.get_width()
			ledge.modulate = Color("ac9cba") if crypt else Color("d7d4ca")

func animate(travel: Vector3) -> void:
	banks[0].position = travel*.125
	banks[1].position = travel*-.36
