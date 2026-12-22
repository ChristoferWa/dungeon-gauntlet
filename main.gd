extends Node3D

const Actor = preload("res://character_actor.gd")
var attack_busy: bool = false
var attack_queue: Array[Dictionary] = []
var attack_tween: Tween
var home = Vector3(0,0,2)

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
	e.ambient_light_energy = 0.48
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
	camera.size = 12
	camera.current = true
	decorate_room()
	hero = character(false,false)
	hero.position = Vector3(0,0,2)

func character(skeleton: bool, boss: bool, kind: String = "Skeleton") -> Node3D:
	var n = Actor.new()
	add_child(n)
	n.setup("Warrior" if not skeleton else ("Bone King" if boss else kind))
	return n

func build_ui() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = fantasy_theme()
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
	reset_attack()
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
		var n = character(true,boss,["Skeleton","Necromancer","Guard"][i])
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

func apply_hit(i: int, amount: float) -> void:
	if i >= foes.size() or foes[i].hp <= 0:
		return
	var f = foes[i]
	f.hp = maxf(0,f.hp-amount)
	var n = f.node
	n.hit()
	var flash = ball(self,n.position+Vector3(0,1.2,0),Vector3(0.8,0.8,0.8),Color("#ff9b43"),true)
	var t = create_tween()
	t.tween_property(flash,"scale",Vector3.ONE*0.05,0.25)
	t.tween_callback(flash.queue_free)
	impact_sparks(n.position+Vector3(0,1.2,0),Color("#ffb44c"),6)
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
		n.die()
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
		pulse(hero.position,Color("#ff823a"),4.5)
		for j in range(foes.size()):
			queue_attack(j,power*4)
		return
	if cooldowns[i]>0:
		return
	cooldowns[i] = [4.0,12.0,7.0,7.0][i]
	match i:
		0:
			pulse(hero.position,Color("#ffb651"),3.2)
			for j in range(foes.size()):
				queue_attack(j,power*2)
		1:
			shield = 4
			pulse(hero.position,Color("#65cfff"),1.4)
			status.text = "Shield Wall!"
		2:
			if enemy_timer<1.6:
				enemy_timer = 4
				status.text = "Interrupted!"
			pulse(foes[selected].node.position,Color("#8ce8ff"),1.3)
			queue_attack(selected,power)
		3:
			var f = foes[selected]
			pulse(f.node.position,Color("#ff4359"),1.7)
			queue_attack(selected,power*(4 if f.hp/f.max<0.35 else 1.5))

func _process(delta: float) -> void:
	elapsed += delta
	if active:
		shield = maxf(0,shield-delta)
		for i in range(4):
			cooldowns[i] = maxf(0,cooldowns[i]-delta)
		auto_timer -= delta
		enemy_timer -= delta
		if auto_timer<=0 and not attack_busy and attack_queue.is_empty():
			auto_timer = 0.9
			queue_attack(selected,power)
			rage = minf(100,rage+8)
		var alive = 0
		for f in foes:
			if f.hp>0:
				alive += 1
		if alive == 0 and not attack_busy:
			finish_wave()
		elif alive > 0 and enemy_timer<=0:
			for f in foes:
				if f.hp>0:
					f.node.attack()
			hero.call("hit")
			impact_sparks(hero.position+Vector3(0,1.1,0),Color("#ff6262"),8)
			hp -= (5+wave*1.3)*alive*(0.25 if shield>0 else 1.0)
			enemy_timer = 3.5
			if hp<=0:
				hp = 0
				game_over()
		elif enemy_timer<1.6:
			status.text = "ENEMY CAST: %.1fs — Pummel!" % enemy_timer
	hud.text = "DUNGEON GAUNTLET  v0.0.4\nEncounter %d  |  Best %d" % [wave,best]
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
	reset_attack()
	status.text = "GAME OVER — Cleared %d encounters" % (wave-1)
	clear_rewards()
	var b = Button.new()
	b.text = "New Run"
	b.custom_minimum_size.y = 60
	b.pressed.connect(start_run)
	rewards.add_child(b)

func decorate_room() -> void:
	var key = DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees = Vector3(-58,-30,0)
	key.light_color = Color("#d6dfff")
	key.light_energy = 0.85
	key.shadow_enabled = true
	for x in [-3.6,3.6]:
		for z in [-4.3,0.0]:
			box(self,Vector3(1.05,0.25,1.05),Vector3(x,0.05,z),Color("#63546a"))
			box(self,Vector3(0.65,2.7,0.65),Vector3(x,1.45,z),Color("#51485f"))
			for y in [0.35,1.2,2.55]:
				box(self,Vector3(0.83,0.16,0.83),Vector3(x,y,z),Color("#786579"))
			box(self,Vector3(1.0,0.3,1.0),Vector3(x,2.9,z),Color("#60536a"))
	for x in [-1.65,1.65]:
		box(self,Vector3(0.55,3.0,0.65),Vector3(x,1.5,-4.85),Color("#776477"))
	for i in range(9):
		var angle = PI*float(i)/8.0
		var p = Vector3(cos(angle)*1.65,2.5+sin(angle)*1.3,-4.85)
		var stone = box(self,Vector3(0.65,0.55,0.7),p,Color("#877084"))
		stone.rotation.z = angle-PI/2
	box(self,Vector3(2.4,2.7,0.1),Vector3(0,1.35,-5.15),Color("#211b32"))
	for x in [-2.7,2.7]:
		box(self,Vector3(0.95,1.7,0.12),Vector3(x,1.9,-4.8),Color("#713547"))
		box(self,Vector3(1.15,0.13,0.17),Vector3(x,2.78,-4.65),Color("#b28a56"))
		box(self,Vector3(0.09,1.5,0.04),Vector3(x,1.9,-4.71),Color("#b28a56"))
	for z in range(-3,4):
		for x in [-1.2,1.2]:
			box(self,Vector3(0.07,0.018,0.88),Vector3(x,0.025,z*0.52),Color("#a27a48"))
	for i in range(12):
		var angle = TAU*i/12.0
		var rune = box(self,Vector3(0.13,0.025,0.38),Vector3(cos(angle)*2.5,0.025,sin(angle)*2.5-1.6),Color("#6357a8"),true)
		rune.rotation.y = -angle
	for x in [-3.1,3.1]:
		for i in range(4):
			var rubble = box(self,Vector3(0.22,0.18,0.32),Vector3(x+randf_range(-0.3,0.3),0.05,-2+i*0.9),Color("#63576c"))
			rubble.rotation.y = randf()*TAU

func detail_character(n: Node3D, skeleton: bool, boss: bool) -> void:
	var gold = Color("#cfa05c")
	var dark = Color("#26283e")
	if skeleton:
		for y in [0.94,1.1,1.25]:
			box(n,Vector3(0.62,0.07,0.07),Vector3(0,y,0.25),Color("#f0dcad"))
		box(n,Vector3(0.39,0.17,0.28),Vector3(0,1.53,0.12),Color("#c1ab83"))
		for x in [-0.13,0.13]:
			box(n,Vector3(0.17,0.13,0.035),Vector3(x,1.77,0.29),dark)
			ball(n,Vector3(x,1.77,0.32),Vector3(0.09,0.09,0.05),Color("#ff784e"),true)
	else:
		box(n,Vector3(0.62,0.94,0.10),Vector3(0,0.96,0.29),Color("#763b55"))
		box(n,Vector3(0.64,0.12,0.5),Vector3(0,0.8,0),gold)
		box(n,Vector3(0.18,0.18,0.07),Vector3(0,0.8,0.29),Color("#ffe09a"))
		box(n,Vector3(0.57,0.1,0.57),Vector3(0,1.72,0),gold)
		box(n,Vector3(0.12,0.24,0.62),Vector3(0,1.99,0),Color("#784254"))
		for x in [-0.49,0.49]:
			box(n,Vector3(0.43,0.09,0.48),Vector3(x,1.37,0),gold)
	var shadow = ball(n,Vector3(0,0.015,0),Vector3(1.4,0.04,0.95),Color("#201b2a"))
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if boss:
		for x in [-0.52,0.52]:
			box(n,Vector3(0.36,0.17,0.55),Vector3(x,1.5,0),gold)

func fantasy_theme() -> Theme:
	var theme = Theme.new()
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("#252338") if state == "normal" else Color("#41354a")
		if state == "disabled":
			style.bg_color = Color("#191923")
		style.border_color = Color("#9c7951") if state != "disabled" else Color("#51495b")
		style.set_border_width_all(1)
		style.set_corner_radius_all(7)
		style.content_margin_left = 5
		style.content_margin_right = 5
		theme.set_stylebox(state,"Button",style)
	theme.set_color("font_color","Button",Color("#f5dfb6"))
	theme.set_color("font_color","Label",Color("#f3deb7"))
	return theme

func impact_sparks(pos: Vector3, color: Color, count: int) -> void:
	for i in range(count):
		var spark = ball(self,pos,Vector3(0.12,0.12,0.12),color,true)
		var dest = pos + Vector3(randf_range(-0.7,0.7),randf_range(0.2,0.9),randf_range(-0.6,0.6))
		var tween = create_tween().set_parallel(true)
		tween.tween_property(spark,"position",dest,0.28)
		tween.tween_property(spark,"scale",Vector3.ONE*0.01,0.28)
		tween.chain().tween_callback(spark.queue_free)

func pulse(pos: Vector3, color: Color, radius: float) -> void:
	var ring = Node3D.new()
	add_child(ring)
	ring.position = pos + Vector3(0,0.12,0)
	for i in range(18):
		var angle = TAU*i/18.0
		ball(ring,Vector3(cos(angle),0,sin(angle)),Vector3(0.25,0.14,0.25),color,true)
	var tween = create_tween()
	tween.tween_property(ring,"scale",Vector3(radius,0.15,radius),0.35)
	tween.tween_callback(ring.queue_free)

func reset_attack() -> void:
	if attack_tween and attack_tween.is_running():
		attack_tween.kill()
	attack_queue.clear()
	attack_busy = false
	hero.position = home
	hero.rotation.y = PI

func queue_attack(i: int, damage: float) -> void:
	if not active or i >= foes.size() or foes[i].hp <= 0:
		return
	attack_queue.append({"index":i,"damage":damage})
	play_next_attack()

func play_next_attack() -> void:
	if attack_busy or not active:
		return
	while not attack_queue.is_empty():
		var request: Dictionary = attack_queue.pop_front()
		var i: int = request.index
		if i >= foes.size() or foes[i].hp <= 0:
			continue
		var target: Node3D = foes[i].node
		var direction: Vector3 = (target.position-home).normalized()
		var contact: Vector3 = target.position-direction*(1.1 if target.scale.x<1.5 else 1.6)
		attack_busy = true
		hero.rotation.y = atan2(direction.x,direction.z)
		attack_tween = create_tween()
		attack_tween.tween_property(hero,"position",contact,0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		attack_tween.tween_callback(func(): hero.call("attack"))
		attack_tween.tween_interval(0.20)
		attack_tween.tween_callback(resolve_contact.bind(i,float(request.damage)))
		attack_tween.tween_interval(0.06)
		attack_tween.tween_property(hero,"position",home,0.20)
		attack_tween.tween_callback(end_attack)
		return

func resolve_contact(i: int, damage: float) -> void:
	if not active or i >= foes.size() or foes[i].hp<=0:
		return
	var target: Node3D = foes[i].node
	var center: Vector3 = target.position+Vector3(0,1.25,0)
	var direction: Vector3 = (target.position-hero.position).normalized()
	var sideways: Vector3 = Vector3(-direction.z,0,direction.x)
	for k in range(9):
		var angle = -1.15+float(k)*0.28
		var p = center + sideways*sin(angle)*0.95 - direction*cos(angle)*0.45
		var streak = ball(self,p,Vector3(0.30,0.10,0.20),Color("#ffe6a5"),true)
		var t = create_tween()
		t.tween_property(streak,"scale",Vector3.ONE*0.01,0.19)
		t.tween_callback(streak.queue_free)
	apply_hit(i,damage)

func end_attack() -> void:
	attack_busy = false
	hero.rotation.y = PI
	play_next_attack()
