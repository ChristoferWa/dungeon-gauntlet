extends Node3D

signal opening
signal opened

enum State { CLOSED, OPENING, OPEN }
var state := State.CLOSED
var lid := Node3D.new()
var light := OmniLight3D.new()
var sparks := CPUParticles3D.new()
var treasure: MeshInstance3D
var flare := preload("radial.gd").new(Color("ffb52eaa"), 3.7, true)

func _box(parent: Node3D, at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dimensions
	piece.mesh = shape
	var finish := StandardMaterial3D.new()
	finish.albedo_color = tint
	piece.material_override = finish
	parent.add_child(piece)
	piece.position = at
	return piece

func _ready() -> void:
	var brass := Color("f6ae45")
	var wood := Color("802f21")
	add_child(lid)
	lid.position = Vector3(0, .72, -.5)
	_box(self, Vector3(0,.35,0), Vector3(1.7,.7,1), wood)
	for y in [.08, .66]:
		_box(self, Vector3(0,y,0), Vector3(1.8,.12,1.08), brass)
	_box(lid, Vector3(0,.15,.5), Vector3(1.72,.3,1), wood)
	_box(lid, Vector3(0,.35,.5), Vector3(1.72,.15,.72), Color("b64e28"))
	for x in [-.69, .69]:
		_box(self, Vector3(x,.36,0), Vector3(.16,.7,1.07), brass)
		_box(lid, Vector3(x,.16,.5), Vector3(.16,.32,1.07), brass)
		_box(lid, Vector3(x,.36,.5), Vector3(.16,.17,.76), brass)
	_box(lid, Vector3(0,0,1.08), Vector3(.34,.38,.09), brass)
	_box(lid, Vector3(0,0,1.14), Vector3(.14,.14,.05), Color("10bfac")).rotation.z = PI/4
	treasure = _box(self, Vector3(0,.73,0), Vector3(1.54,.06,.86), Color("fff096"))
	treasure.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(flare)
	flare.position = Vector3(0, .92, .85)
	_box(lid, Vector3(0,-.015,.5), Vector3(1.48,.04,.76), Color("451a22"))
	_box(lid, Vector3(0,-.05,.5), Vector3(.35,.04,.35), brass).rotation.y = PI/4
	add_child(light)
	light.position.y = 1.12
	light.light_color = Color("ffac2a")
	light.omni_range = 4
	add_child(sparks)
	sparks.position.y = .85
	sparks.amount = 32
	sparks.one_shot = true
	sparks.lifetime = 1.4
	sparks.explosiveness = .78
	sparks.direction = Vector3.UP
	sparks.spread = 32
	sparks.initial_velocity_min = 2
	sparks.initial_velocity_max = 4
	sparks.gravity = Vector3.DOWN * 4
	var coin := BoxMesh.new()
	coin.size = Vector3(.08,.13,.06)
	coin.material = treasure.material_override
	sparks.mesh = coin
	reset()

func reset() -> void:
	state = State.CLOSED
	lid.rotation.x = 0
	light.light_energy = 0
	treasure.hide()
	flare.hide()
	sparks.emitting = false

func open() -> void:
	if state != State.CLOSED:
		return
	state = State.OPENING
	opening.emit()
	var tween := create_tween()
	tween.tween_property(lid, "rotation:x", -1.94, .55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(light, "light_energy", 5.0, .28)
	flare.modulate.a = 0
	flare.show()
	tween.parallel().tween_property(flare, "modulate:a", .85, .36)
	tween.parallel().tween_callback(treasure.show).set_delay(.1)
	tween.parallel().tween_callback(sparks.restart).set_delay(.22)
	tween.tween_property(light, "light_energy", 1.2, .4)
	tween.parallel().tween_property(flare, "modulate:a", .42, .4)
	await tween.finished
	state = State.OPEN
	opened.emit()
