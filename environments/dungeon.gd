extends Node3D

signal biome_loaded(id: StringName)
signal path_selected(side: int)
signal transition_started(side: int)
signal encounter_ready
signal chest_opening
signal chest_opened

const CARTOON_HALL = preload("res://ui/cartoon/art/hall.webp")
const CATALOG := "res://environments/biomes/catalog.gd"
var catalog = load(CATALOG) if ResourceLoader.exists(CATALOG) else null

func supports(id: StringName) -> bool:
	for definition in preload("../progression/worlds.gd").ACTS:
		if definition.id == id:
			return true
	return false

func present_arena(stage: Node, variant: int, boss: bool) -> void:
	if catalog:
		if not catalog.present(self,stage,biome,variant,boss):
			push_error("Missing arena for " + biome)
	else:
		push_warning("Biome catalog unavailable, using original stage")
const SINGLE := {&"cave":"res://environments/passage.png", &"crypt":"res://environments/sanctum.png"}
var banks := preload("depth.gd").new()
var previous := Sprite3D.new()
var dissolve: Tween
const Arrow = preload("arrow.gd")
const HOME := Vector3(0,0,2)
const VIEW := Vector3(0,9,10)
const HEIGHT := 12.0

@onready var chest := $Chest
var biome := &"cave"
var camera := Camera3D.new()
var backdrop := Sprite3D.new()
var key := DirectionalLight3D.new()
var rim := DirectionalLight3D.new()
var dust := CPUParticles3D.new()
var paths := Control.new()
var tap := Button.new()
var veil := ColorRect.new()
var busy := false

func _ready() -> void:
	add_shadow(chest, 3.2)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = HEIGHT
	camera.position = VIEW
	camera.look_at(Vector3(0,.5,-.6))
	camera.current = true
	# Parallel to the camera, well behind the entire combat volume.
	add_child(backdrop)
	backdrop.transform = camera.transform.translated_local(Vector3(0,0,-26))
	backdrop.pixel_size = HEIGHT / float(CARTOON_HALL.get_height())
	backdrop.transparent = false
	backdrop.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	add_child(previous)
	previous.transform = backdrop.transform.translated_local(Vector3(0,0,.05))
	previous.pixel_size = backdrop.pixel_size
	previous.hide()
	add_child(banks)
	add_child(key)
	key.rotation_degrees = Vector3(-48,-35,0)
	add_child(rim)
	rim.rotation_degrees = Vector3(-30,145,0)
	rim.light_energy = 1.6
	add_child(dust)
	dust.amount = 42
	dust.lifetime = 5
	dust.preprocess = 5
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(3.6,.3,7)
	dust.gravity = Vector3(.04,.18,0)
	dust.scale_amount_min = .3
	var mote := BoxMesh.new()
	mote.size = Vector3.ONE * .044
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mote.material = mat
	dust.mesh = mote
	$Overlay.add_child(paths)
	paths.hide()
	for side in [-1,1]:
		var button := Arrow.new()
		button.side = side
		paths.add_child(button)
		button.position = Vector2(192 + side * 124, 110)
		button.pressed.connect(_choose.bind(side))
	$Overlay.add_child(tap)
	tap.flat = true
	tap.size = Vector2(146,116)
	tap.position = camera.unproject_position(chest.position + Vector3.UP * .6) - tap.size / 2
	tap.hide()
	tap.pressed.connect(open_chest)
	chest.opening.connect(chest_opening.emit)
	chest.opened.connect(_opened)
	$Overlay.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.color = Color("100d20")
	veil.modulate.a = 0
	load_biome(biome)

func hero_spawn() -> Vector3:
	return HOME

func enemy_spawns(count: int) -> Array[Vector3]:
	var slots: Array[Vector3] = []
	for i in range(clampi(count,0,3)):
		slots.append(Vector3((i - (mini(count,3)-1)*.5)*1.95,0,-1.85))
	return slots

func load_biome(id: StringName) -> bool:
	if busy or not supports(id):
		return false
	_set_room(id)
	return true

func _set_room(id: StringName) -> void:
	paths.hide()
	tap.hide()
	chest.hide()
	chest.reset()
	biome = id
	if dissolve:
		dissolve.kill()
	previous.hide()
	previous.texture = null
	backdrop.flip_h = false
	backdrop.texture = CARTOON_HALL
	banks.hide()
	key.light_color = Color("ffdeb8") if id == &"cave" else Color("dbc1ff")
	rim.light_color = Color("54dcff") if id == &"cave" else Color("52ffab")
	dust.color = Color("ffcb73") if id == &"cave" else Color("92ffce")
	biome_loaded.emit(id)

func show_paths(single_side: int = 0) -> void:
	if not busy and not tap.visible:
		_layout(single_side)
		for button in paths.get_children():
			button.visible = single_side == 0 or button.side == single_side
		paths.show()

func _choose(side: int) -> void:
	if paths.visible and not busy:
		paths.hide()
		path_selected.emit(side)

func show_chest() -> void:
	if busy or chest.visible:
		return
	paths.hide()
	chest.show()
	tap.show()

func open_chest() -> void:
	if busy or not tap.visible:
		return
	busy = true
	tap.hide()
	chest.open()

func _opened() -> void:
	busy = false
	chest_opened.emit()

func transition_to(hero: Node3D, side: int, destination: StringName = &"") -> bool:
	if destination == &"":
		destination = biome
	if busy or not supports(destination) or side not in [-1,1] or not is_instance_valid(hero):
		return false
	busy = true
	paths.hide()
	tap.hide()
	transition_started.emit(side)
	var turn := hero.rotation
	var exit := Vector3(side * 1.88,0,-6.45)
	var change := destination != biome
	veil.color = Color("472263") if change else Color("100d20")
	var walk := create_tween()
	walk.tween_property(hero,"rotation:y",turn.y - side * .24,.22)
	walk.tween_method(_stride.bind(hero,hero.position,exit),0.0,1.0,1.85)
	walk.parallel().tween_property(camera,"size",8.0,1.85).set_trans(Tween.TRANS_SINE)
	walk.parallel().tween_property(camera,"position",VIEW + Vector3(side*.85,0,-2.25),1.85).set_trans(Tween.TRANS_SINE)
	walk.parallel().tween_property(veil,"modulate:a",1.0,.48).set_delay(1.37)
	walk.tween_callback(_arrive.bind(hero,turn,destination))
	walk.tween_property(veil,"modulate:a",0.0,.85 if change else .5)
	walk.parallel().tween_property(camera,"size",HEIGHT,.85).set_trans(Tween.TRANS_SINE)
	walk.parallel().tween_property(hero,"position",HOME,.85).set_trans(Tween.TRANS_SINE)
	walk.tween_callback(_finish)
	return true

func _stride(t: float, hero: Node3D, start: Vector3, end: Vector3) -> void:
	var p := start.lerp(end,t)
	p.x = lerpf(start.x,end.x,smoothstep(.15,.83,t))
	p.y += absf(sin(t*PI*12))*.018
	hero.position = p
	hero.rotation.z = sin(t*PI*12)*.021

func _arrive(hero: Node3D, turn: Vector3, destination: StringName) -> void:
	camera.position = VIEW
	camera.size = 10.5
	hero.rotation = turn
	hero.position = HOME + Vector3.BACK * 1.3
	_set_room(destination)

func _finish() -> void:
	busy = false
	encounter_ready.emit()

func add_shadow(actor: Node3D, width := 2.45) -> void:
	var shadow := preload("radial.gd").new(Color("180d21de"), width)
	actor.add_child(shadow)

func _layout(side: int) -> void:
	var art: Texture2D = CARTOON_HALL if side==0 or not SINGLE.has(biome) else load(SINGLE[biome])
	if backdrop.texture==art and backdrop.flip_h==(side<0):
		return
	if dissolve:
		dissolve.kill()
	previous.texture = backdrop.texture
	previous.flip_h = backdrop.flip_h
	previous.modulate.a = 1.0
	previous.show()
	backdrop.texture = art
	backdrop.flip_h = side<0
	dissolve = create_tween()
	dissolve.tween_property(previous,"modulate:a",0.0,.38).set_trans(Tween.TRANS_SINE)
	dissolve.tween_callback(previous.hide)
	dissolve.tween_callback(previous.set_texture.bind(null))

func _process(_delta: float) -> void:
	banks.animate(camera.position-VIEW)
