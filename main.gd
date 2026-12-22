extends Node3D

var hp: float = 100
var max_hp: float = 100
var power: float = 12
var wave: int = 0
var best: int = 0
var rage: float = 0
var shield: float = 0
var auto_timer: float = 0
var enemy_timer: float = 3
var cooldowns: Array[float] = [0.0,0.0,0.0,0.0]
var foes: Array[Dictionary] = []
var selected: int = 0
var active: bool = false
var hero: Node3D
var camera: Camera3D
var hud: Label
var status: Label
var health: ProgressBar
var buttons: Array[Button] = []
var targets: HBoxContainer
var rewards: VBoxContainer
var target_buttons: Array[Button] = []
var elapsed: float = 0
var save_path = "user://record.save"

func _ready() -> void:
	if FileAccess.file_exists(save_path):
		best = int(FileAccess.get_file_as_string(save_path))
	build_room()
	build_ui()
	start_run()

func material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	if glow:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.8
	return m

func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var obj = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	obj.material_override = material(color, glow)
	parent.add_child(obj)
	obj.position = pos
	return obj

func ball(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var obj = MeshInstance3D.new()
	var mesh = SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	obj.mesh = mesh
	obj.material_override = material(color, glow)
	parent.add_child(obj)
	obj.position = pos
	obj.scale = size
	return obj

func light_at(pos: Vector3, color: Color, energy: float) -> void:
	var l = OmniLight3D.new()
	add_child(l)
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = 6

func build_room() -> void:
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#171522")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#9396c9")
	e.ambient_light_energy = 0.65
	env.environment = e
	add_child(env)
	for x in range(-4,5):
		for z in range(-5,5):
			var c = Color("#343444").lightened(randf_range(-0.06,0.09))
			box(self, Vector3(0.98,0.22,0.98), Vector3(x,-0.16,z),c)
	for x in [-4.5,4.5]:
		for z in range(-5,4):
			for y in range(3):
				box(self,Vector3(0.8,0.85,0.98),Vector3(x,y*0.9+0.35,z),Color("#444052").darkened(randf()*0.16))
		for z in [-3.5,1.0]:
			box(self,Vector3(0.35,0.85,0.35),Vector3(x*0.9,1.7,z),Color("#765130"))
			ball(self,Vector3(x*0.9,2.25,z),Vector3(0.35,0.65,0.35),Color("#ff9a42"),true)
			light_at(Vector3(x*0.82,2.3,z),Color("#ff9c4a"),2.4)
	for x in range(-4,5):
		for y in range(4):
			if abs(x)>1 or y>2:
				box(self,Vector3(0.97,0.85,0.8),Vector3(x,y*0.9+0.35,-5.3),Color("#484353"))
	box(self,Vector3(2.5,0.04,3.8),Vector3(0,0,-0.7),Color("#503247"))
	light_at(Vector3(0,3,-3),Color("#a69aff"),3)
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,9,10)
	camera.look_at(Vector3(0,0.5,-0.6))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13
	camera.current = true
	hero = character(false,false)
	hero.position = Vector3(0,0,2)

func character(skeleton: bool, boss: bool) -> Node3D:
	var n = Node3D.new()
	add_child(n)
	var armor = Color("#d3c4a0") if skeleton else Color("#517da0")
	var trim = Color("#855a3f") if skeleton else Color("#d2a35a")
	for x in [-0.23,0.23]:
		box(n,Vector3(0.35,0.34,0.5),Vector3(x,0.17,0),trim)
		box(n,Vector3(0.23,0.58,0.25),Vector3(x,0.58,0),armor)
	box(n,Vector3(0.7,0.72,0.44),Vector3(0,1.1,0),armor)
	for x in [-0.49,0.49]:
		ball(n,Vector3(x,1.32,0),Vector3(0.55,0.48,0.52),trim)
		box(n,Vector3(0.23,0.55,0.25),Vector3(x,0.96,0),armor)
	ball(n,Vector3(0,1.73,0),Vector3(0.65,0.67,0.6),Color("#e4d7b4") if skeleton else trim)
	for x in [-0.13,0.13]:
		ball(n,Vector3(x,1.77,0.27 if skeleton else -0.27),Vector3(0.12,0.12,0.08),Color("#ff6b46") if skeleton else Color("#81dcff"),true)
	var sword = box(n,Vector3(0.15,1.15,0.12),Vector3(0.67,1.05,0),Color("#b9c9dd"))
	sword.rotation.z = -0.35
	box(n,Vector3(0.48,0.12,0.2),Vector3(0.5,0.63,0),trim)
	if not skeleton:
		box(n,Vector3(0.6,0.75,0.15),Vector3(-0.52,0.9,-0.22),trim)
	if boss:
		n.scale = Vector3.ONE*1.65
		for x in [-0.25,0.0,0.25]:
			box(n,Vector3(0.12,0.35,0.15),Vector3(x,2.15,0),Color("#e1b14d"))
	return n

func build_ui() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top = VBoxContainer.new()
	root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_right = -12
	top.offset_top = 12
	hud = Label.new()
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_theme_font_size_override("font_size",22)
	top.add_child(hud)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",17)
	top.add_child(status)
	var bottom = VBoxContainer.new()
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -190
	bottom.offset_left = 10
	bottom.offset_right = -10
	bottom.offset_bottom = -8
	targets = HBoxContainer.new()
	bottom.add_child(targets)
	health = ProgressBar.new()
	health.custom_minimum_size.y = 25
	bottom.add_child(health)
	var row = HBoxContainer.new()
	bottom.add_child(row)
	for i in range(5):
		var b = Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0,68)
		b.add_theme_font_size_override("font_size",13)
		b.pressed.connect(use_ability.bind(i))
		row.add_child(b)
		buttons.append(b)
	rewards = VBoxContainer.new()
	root.add_child(rewards)
	rewards.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rewards.offset_left = -155
	rewards.offset_right = 155
	rewards.offset_top = -110
	rewards.hide()

func start_run() -> void:
	hp = 100
	max_hp = 100
	power = 12
	rage = 0
	wave = 0
	next_wave()

func next_wave() -> void:
	for f in foes:
		if is_instance_valid(f.node):
			f.node.queue_free()
	foes.clear()
	for b in target_buttons:
		b.queue_free()
	target_buttons.clear()
	wave += 1
	var boss = wave % 10 == 0
	var count = 1 if boss else mini(3,1+wave%3)
	for i in range(count):
		var n = character(true,boss)
		n.position = Vector3((i-(count-1)*0.5)*2.1,0,-2.1)
		var life = (65.0+wave*11.0)*(3.0 if boss else 1.0)
		foes.append({"node":n,"hp":life,"max":life,"name":"Bone King" if boss else ["Skeleton","Necromancer","Guard"][i]})
		var b = Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 42
		b.add_theme_font_size_override("font_size",13)
		b.pressed.connect(select_target.bind(i))
		targets.add_child(b)
		target_buttons.append(b)
	selected = 0
	cooldowns = [0.0,0.0,0.0,0.0]
	shield = 0
	enemy_timer = 3
	auto_timer = 0.7
	active = true
	status.text = "Tap a target. Stop the enemy cast with Pummel."
	rewards.hide()

func select_target(i: int) -> void:
	if i < foes.size() and foes[i].hp > 0:
		selected = i

func strike(i: int, amount: float) -> void:
	if i >= foes.size() or foes[i].hp <= 0:
		return
	var f = foes[i]
	f.hp = maxf(0,f.hp-amount)
	var n: Node3D = f.node
	var flash = ball(self,n.position+Vector3(0,1.2,0),Vector3(0.8,0.8,0.8),Color("#ff9b43"),true)
	var t = create_tween()
	t.tween_property(flash,"scale",Vector3.ONE*0.05,0.25)
	t.tween_callback(flash.queue_free)
	var label = Label3D.new()
	add_child(label)
	label.position = n.position+Vector3(0,2.3,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.text = str(int(amount))
	label.font_size = 64
	label.modulate = Color("#ffcf76")
	var lt = create_tween()
	lt.tween_property(label,"position:y",label.position.y+0.8,0.65)
	lt.tween_callback(label.queue_free)
	if f.hp <= 0:
		n.hide()
		for j in range(foes.size()):
			if foes[j].hp>0:
				selected=j
				break

func use_ability(i: int) -> void:
	if not active:
		return
	if i == 4:
		if rage < 100:
			return
		rage = 0
		for j in range(foes.size()):
			strike(j,power*4)
		return
	if cooldowns[i]>0:
		return
	cooldowns[i] = [4.0,12.0,7.0,7.0][i]
	match i:
		0:
			for j in range(foes.size()):
				strike(j,power*2)
		1:
			shield = 4
			status.text = "Shield Wall!"
		2:
			if enemy_timer<1.6:
				enemy_timer = 4
				status.text = "Interrupted!"
			strike(selected,power)
		3:
			var f = foes[selected]
			strike(selected,power*(4 if f.hp/f.max<0.35 else 1.5))

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(hero):
		hero.position.y = sin(elapsed*3)*0.035
	if active:
		shield = maxf(0,shield-delta)
		for i in range(4):
			cooldowns[i] = maxf(0,cooldowns[i]-delta)
		auto_timer -= delta
		enemy_timer -= delta
		if auto_timer<=0:
			auto_timer = 0.9
			strike(selected,power)
			rage = minf(100,rage+8)
			var tween = create_tween()
			tween.tween_property(hero,"position:z",1.65,0.1)
			tween.tween_property(hero,"position:z",2.0,0.15)
		var alive = 0
		for f in foes:
			if f.hp>0:
				alive += 1
		if alive == 0:
			finish_wave()
		elif enemy_timer<=0:
			hp -= (5+wave*1.3)*alive*(0.25 if shield>0 else 1.0)
			enemy_timer = 3.5
			if hp<=0:
				hp = 0
				game_over()
		elif enemy_timer<1.6:
			status.text = "ENEMY CAST: %.1fs — Pummel!" % enemy_timer
	hud.text = "DUNGEON GAUNTLET  v0.0.2\nEncounter %d  |  Best %d" % [wave,best]
	health.max_value = max_hp
	health.value = hp
	for i in range(target_buttons.size()):
		var f = foes[i]
		target_buttons[i].text = ("%s\n%s %d HP" % [f.name,"▶" if i==selected else "",int(f.hp)])
		target_buttons[i].disabled = f.hp<=0 or not active
	for i in range(5):
		var name_text = ["Cleave","Shield","Pummel","Execute","Wrath"][i]
		buttons[i].disabled = not active or (rage<100 if i==4 else cooldowns[i]>0)
		buttons[i].text = name_text+"\n"+("%d%%"%int(rage) if i==4 else ("%.1fs"%cooldowns[i] if cooldowns[i]>0 else "Ready"))

func clear_rewards() -> void:
	for child in rewards.get_children():
		child.queue_free()
	rewards.show()

func finish_wave() -> void:
	active = false
	if wave>best:
		best = wave
		var file = FileAccess.open(save_path,FileAccess.WRITE)
		if file:
			file.store_string(str(best))
	status.text = "VICTORY — Choose an upgrade"
	clear_rewards()
	var options = ["Sharpen Blade: +5 damage","Iron Heart: +20 max HP","Restoration: heal 35 HP","Blood Pact: +9 damage, lose 8 HP","Fortify: +12 max HP and +2 damage"]
	var ids = [0,1,2,3,4]
	ids.shuffle()
	for i in ids.slice(0,3):
		var b = Button.new()
		b.text = options[i]
		b.custom_minimum_size.y = 55
		b.pressed.connect(reward.bind(i))
		rewards.add_child(b)

func reward(i: int) -> void:
	if active:
		return
	match i:
		0: power += 5
		1:
			max_hp += 20
			hp += 20
		2: hp = minf(max_hp,hp+35)
		3:
			power += 9
			hp = maxf(1,hp-8)
		4:
			max_hp += 12
			hp += 12
			power += 2
	next_wave()

func game_over() -> void:
	active = false
	status.text = "GAME OVER — Cleared %d encounters" % (wave-1)
	clear_rewards()
	var b = Button.new()
	b.text = "New Run"
	b.custom_minimum_size.y = 60
	b.pressed.connect(start_run)
	rewards.add_child(b)
