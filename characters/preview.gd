extends Node3D

const Actor = preload("../character_actor.gd")
const Gear = preload("../equipment/armory.gd")
const MOVES := ["Idle","Walk","Run","Attack","Cast","Hit","Die"]
var actor
var index := 0
var title := Label.new()
var layer := CanvasLayer.new()
var buttons := {}
var current := {}
var camera := Camera3D.new()
var opponent: Node3D
var duel: Tween
var facing: float
var status := Label.new()

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("131220")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8986b8")
	env.ambient_light_energy = .66
	world.environment = env
	add_child(world)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position = Vector3(0,3.8,9)
	camera.look_at(Vector3(0,1.04,0))
	for data in [[Vector3(-42,-32,0),"ffdfb6",1.24],[Vector3(-28,144,0),"74ddff",2.5]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = data[0]
		light.light_color = Color(data[1])
		light.light_energy = data[2]
		add_child(light)
	var stage := preload("sculpt.gd").new(preload("sculpt.gd").palette())
	stage.loft("453551",Vector3.ZERO,[[-.27,1.49,1.49],[-.11,1.6,1.6],[-.02,1.5,1.5]],32)
	stage.loft("c48850",Vector3.ZERO,[[-.12,1.612,1.612],[-.09,1.61,1.61]],32)
	stage.loft("28253b",Vector3.ZERO,[[-.02,1.494,1.494],[0,1.43,1.43]],32)
	stage.finish(self)
	add_child(layer)
	_label(Label.new(),"D U N G E O N    /    G A U N T L E T",14,13,"d6a467")
	_label(title,"",42,28,"fff0cc")
	_label(status,"",83,14,"dfbe96")
	_button("<",16,42,58,_select.bind(-1))
	_button(">",406,42,58,_select.bind(1))
	_button("Turn left",16,554,140,_turn.bind(-PI/4))
	_button("Reset",170,554,140,_select.bind(0))
	_button("Turn right",324,554,140,_turn.bind(PI/4))
	for i in MOVES.size():
		_button(MOVES[i],16+i*64,609,61,_play.bind(MOVES[i].to_lower()))
	for i in Gear.ITEMS.size():
		var slot: String = Gear.ITEMS.keys()[i]
		buttons[slot] = _button("",16+i%3*151,672+i/3*56,146,_cycle.bind(slot))
	_select(0)

func _label(label: Label,value: String,y: int,points: int,color: String) -> void:
	layer.add_child(label)
	label.position.y = y
	label.size = Vector2(480,40)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",points)
	label.modulate = Color(color)
	label.text = value

func _button(value: String,x: int,y: int,w: int,callback: Callable) -> Button:
	var b := Button.new()
	layer.add_child(b)
	b.position = Vector2(x,y)
	b.size = Vector2(w,49)
	b.text = value
	b.add_theme_font_size_override("font_size",14)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("29263c")
	panel.border_color = Color("624858")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(7)
	b.add_theme_stylebox_override("normal",panel)
	b.pressed.connect(callback)
	return b

func _select(step: int) -> void:
	_end_duel()
	if actor:
		actor.queue_free()
	index = posmod(index+step,Actor.KINDS.size())
	actor = Actor.new()
	add_child(actor)
	actor.setup(Actor.KINDS[index])
	actor.rotation.y = .32
	camera.size = 5.36
	camera.position.y = 3.40
	if actor.boss:
		camera.size = 10.1 if actor.beast else 8.7
		camera.position.y = 2.85 if actor.beast else 4.04
	elif actor.beast:
		camera.size = 5.36
		camera.position.y = 2.91
		actor.rotation.y = .87
	elif actor.kind == "Bonecrawler":
		camera.position.y = 3.12
		camera.size = 4.65
	title.text = actor.kind
	status.text = "0%d   /   07      ·      IDLE" % (index+1)
	for slot in buttons:
		current[slot] = 0
		buttons[slot].visible = actor.hero
		_caption(slot)

func _caption(slot: String) -> void:
	var options: Array = Gear.ITEMS[slot]
	var id: String = options[current[slot]] if current[slot]<options.size() else "none"
	buttons[slot].text = slot.capitalize()+"\n"+id.to_upper()

func _cycle(slot: String) -> void:
	if actor.dying:
		return
	var options: Array = Gear.ITEMS[slot]
	current[slot] = (current[slot]+1)%(options.size()+1)
	actor.equip(slot,options[current[slot]] if current[slot]<options.size() else "")
	_caption(slot)

func _turn(angle: float) -> void:
	_end_duel()
	actor.rotate_y(angle)

func _play(move: String) -> void:
	_end_duel()
	if actor.dying:
		_select(0)
	status.text = "0%d   /   07      ·      %s" % [index+1,move.to_upper()]
	if move=="attack" and actor.hero:
		facing = actor.rotation.y
		actor.rotation.y = PI/2
		actor.position.x = -.62
		opponent = Actor.new()
		add_child(opponent)
		opponent.setup("Bonecrawler")
		opponent.position.x = .48
		opponent.rotation.y = -PI/2
		actor.contact.connect(_impact,CONNECT_ONE_SHOT)
		duel = create_tween()
		duel.tween_interval(.83)
		duel.tween_callback(_end_duel)
	actor.call(move)

func _impact() -> void:
	if opponent:
		opponent.hit()

func _end_duel() -> void:
	if not opponent:
		return
	if actor.contact.is_connected(_impact):
		actor.contact.disconnect(_impact)
	duel.kill()
	opponent.queue_free()
	opponent = null
	actor.position.x = 0
	actor.rotation.y = facing
