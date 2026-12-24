extends Node3D

const DungeonMap = preload("res://progression/dungeon_map.gd")
const Loot = preload("res://progression/loot.gd")
const Relics = preload("res://progression/relics.gd")
var owned_relics: Array[String] = []
var relic_offers: Array[Dictionary] = []
var phoenix_used := false
var relic_reward_resolved := false
const BOSS_WINDUP := 3.2
const BOSS_FINAL_WINDUP := 2.6
var dungeon = DungeonMap.new()
var loot = Loot.new()
const Worlds = preload("res://progression/worlds.gd")
signal world_changed(definition: Dictionary)
var run_seed := 0
var completed := false
var final_stats := {}
var act := 1
var camp: Control
var drain_left := 0.
var reprisal := false
var gold := 0
var room_kind := "combat"
var boon_offers: Array[Dictionary] = []
var item_offers: Array[Dictionary] = []
var unlocked: Array[int] = [1,2]
var rage_bonus := 0.0
var cooldown_bonus := 0.0
var armor_bonus := 0.0
var map_layer: CanvasLayer
var shop_mode := false
var backpack: Array[Dictionary] = []
var inventory_layer: CanvasLayer
var inventory_list: VBoxContainer
var inventory_return := "map"
var inventory_selection := -1
var inventory_details: VBoxContainer
const BAG_CAPACITY := 24
var ultimate := ""
var wrath_left := 0.0
var whirlwind_hits := 0
var whirlwind_timer := 0.0
var wrath_extension := 0.0
const Actor = preload("res://character_actor.gd")

const VisualAbility = preload("res://ui/cartoon/skill.gd")
const CartoonSkin = preload("res://ui/cartoon/skin.gd")
const CartoonLayer = preload("res://characters/cartoon_layer.gd")
const CartoonHud = preload("res://ui/cartoon/hud.gd")
const CartoonInventory = preload("res://ui/cartoon/inventory.gd")
var cartoon_hud: Control
var cartoon_canvas := preload("res://ui/cartoon/stage.gd").new()
var hud_snapshot: Dictionary = {}
var pause_layer: CanvasLayer
const VisualMap = preload("res://ui/cartoon/map.gd")
const VisualReward = preload("res://ui/cartoon/reward.gd")
const VisualEquipment = preload("res://ui/visuals/equipment_card.gd")
const Forge = preload("res://equipment/forge.gd")

var hero_visual: CartoonLayer

const SpellOrb = preload("res://ui/spell_orb.gd")
const ABILITY_NAMES = ["Cleave","Block","Pummel","Execute","Wrath","Slam"]
const ABILITY_CD = [9.0,9.0,7.0,7.0,25.0,12.0]
var camera_impact: float = 0.0
var attack_busy: bool = false
var attack_queue: Array[Dictionary] = []
var attack_tween: Tween
var home = Vector3(0,0,2)
var room: Node3D
var start_layer: CanvasLayer
var version: String = str(ProjectSettings.get_setting("application/config/version","unknown"))
var phase: String = "combat"
var pending_side: int = 1
var pending_destination: StringName = &"cave"
var gear: Dictionary = {}
var deaths_pending: int = 0
var gear_power: float = 0
var gear_hp: float = 0

var ability_colors = [Color("#f18a4d"),Color("#55b9ff"),Color("#d4ac69"),Color("#e35b69"),Color("#f3cf65"),Color("#98bfff")]
const GEAR = Loot.GEAR

var hp: float = 100
var max_hp: float = 100
var power: float = 12
var wave: int = 0
var best: int = 0
var rage: float = 0
var wrath_cooldown: float = 0
var shield: float = 0
var auto_timer: float = 0
const SFX = preload("res://ui/combat_audio.gd")
var audio: Node

var cooldowns: Array[float] = [0.0,0.0,0.0,0.0,0.0]
var foes: Array[Dictionary] = []
var selected: int = 0
var active: bool = false
var hero: Node3D
var camera: Camera3D

var status: Label

var buttons: Array[BaseButton] = []

var rewards: VBoxContainer

var elapsed: float = 0
var save_path = "user://record.save"

const CHAPTERS := "res://ui/cartoon/worlds/catalog.gd"
var chapters

func mount_chapters() -> void:
	if not ResourceLoader.exists(CHAPTERS):
		return
	var overlay := CanvasLayer.new()
	overlay.layer = 30
	add_child(overlay)
	chapters = load(CHAPTERS).new()
	overlay.add_child(chapters)
	chapters.audio.bind_combat(audio)
	chapters.completed.connect(chapter_closed)
	chapters.skipped.connect(chapter_closed)
	chapters.menu_requested.connect(show_start_screen)
	chapters.new_run_requested.connect(start_run)
	world_changed.connect(func(data):
		chapters.set_world_audio(data.id,false)
		chapters.show_intro(data.id,data.act)
	)

func chapter_closed(kind: String) -> void:
	match kind:
		"boss":
			if phase=="boss_intro":
				next_wave()
		"defeated":
			if phase=="boss_defeated":
				resolve_world()

func _ready() -> void:
	if FileAccess.file_exists(save_path):
		best = int(FileAccess.get_file_as_string(save_path))
	audio = SFX.new()
	add_child(audio)
	build_room()
	build_ui()
	mount_chapters()
	show_start_screen()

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
	var presentation := CanvasLayer.new()
	presentation.layer = 0
	add_child(presentation)
	cartoon_canvas.live = true
	cartoon_canvas.size = Vector2(480,800)
	presentation.add_child(cartoon_canvas)
	room = preload("res://environments/dungeon.tscn").instantiate()
	add_child(room)
	camera = room.get("camera")
	home = room.call("hero_spawn")
	hero = character(false,false)
	hero_visual = hero.get_node("CartoonLayer")
	hero.position = home
	room.connect("path_selected",on_path_selected)
	room.connect("encounter_ready",next_wave)
	room.connect("chest_opened",show_gear_rewards)

func character(skeleton: bool, boss: bool, kind: String = "Bonecrawler", placement := Vector3(118,495,177), art_id := "") -> Node3D:
	var n = Actor.new()
	n.hide()
	add_child(n)
	n.setup("Warrior" if not skeleton else kind)
	if not skeleton:
		n.scale = Vector3(0.84,1.14,0.87)
	elif kind not in ["Flesh Hound","Broodmother"]:
		n.scale = n.scale * Vector3(0.88,1.10,0.88)
	var visual := CartoonLayer.new()
	visual.name = "CartoonLayer"
	n.add_child(visual)
	visual.attach("Warrior" if not skeleton else kind,cartoon_canvas,placement,art_id)
	return n

func build_ui() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = fantasy_theme()
	cartoon_hud = CartoonHud.new()
	root.add_child(cartoon_hud)
	cartoon_hud.size = Vector2(480,800)
	cartoon_hud.command.connect(cartoon_command)
	status = CartoonSkin.label(root,"",Rect2(12,115,456,30),16)
	rewards = VBoxContainer.new()
	root.add_child(rewards)
	rewards.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rewards.offset_left = -220
	rewards.offset_right = 220
	rewards.offset_top = -180
	rewards.hide()
	rebuild_cartoon_loadout()

func rebuild_cartoon_loadout() -> void:
	var entries: Array = []
	for i in range(6):
		if unlocked.has(i):
			entries.append({"id":ability_key(i),"ultimate":i==4})
	var extent := 90 if entries.size()<=4 else 66
	cartoon_hud.loadout.set_loadout(entries,extent)
	for entry in entries:
		var button = cartoon_hud.loadout.slots[entry.id]
		var caption: String = {"block":"Shield Block","slam":"Shield Slam"}.get(entry.id,entry.id.capitalize())
		CartoonSkin.label(button,caption,Rect2(-4,extent+1,extent+8,26),16 if extent==90 else 12)

func ability_key(i: int) -> String:
	return "whirlwind" if i==4 and ultimate=="Whirlwind" else ABILITY_NAMES[i].to_lower()

func start_run() -> void:
	if is_instance_valid(start_layer):
		start_layer.queue_free()
		start_layer = null
	phase = "combat"
	reset_attack()
	for f in foes:
		if is_instance_valid(f.node):
			f.node.free()
	foes.clear()
	cartoon_hud.clear_targets()
	gear.clear()
	backpack.clear()
	owned_relics.clear()
	relic_offers.clear()
	phoenix_used = false
	relic_reward_resolved = false
	loot.rarity_bonus = 0.0
	if is_instance_valid(inventory_layer):
		inventory_layer.queue_free()
		inventory_layer = null
	gear_power = 0
	gear_hp = 0
	if is_instance_valid(hero):
		hero.free()
	hero = character(false,false)
	hero_visual = hero.get_node("CartoonLayer")
	hero.position = home
	completed = false
	final_stats.clear()
	run_seed = randi()
	hp = 100
	max_hp = 100
	power = 12
	rage = 0
	wrath_cooldown = 0
	wave = 0
	act = 1
	gold = 0
	unlocked = [1,2]
	ultimate = ""
	wrath_left = 0.0
	whirlwind_hits = 0
	wrath_extension = 0.0
	refresh_ultimate_button()
	rage_bonus = 0.0
	cooldown_bonus = 0.0
	armor_bonus = 0.0
	enter_world()
	show_map()

func next_wave() -> void:
	boon_offers.clear()
	item_offers.clear()
	drain_left = 5.
	reprisal = false
	relic_reward_resolved = false
	if owns_relic("hourglass"):
		rage = maxf(rage,25.0)
	wrath_left = 0.0
	whirlwind_hits = 0
	phase = "combat"
	reset_attack()
	deaths_pending = 0
	hero.call("idle")
	cartoon_hud.clear_targets()
	for f in foes:
		if is_instance_valid(f.node):
			f.node.queue_free()
	foes.clear()
	wave += 1
	var boss = room_kind == "boss"
	hero_visual.base.x = 94 if boss else 118
	hero_visual.stride(0.)
	var variant := -1 if boss else Worlds.arena(run_seed,act,dungeon.nodes[dungeon.current_id])
	room.present_arena(cartoon_canvas,variant,boss)
	var count = Loot.count_for(room_kind,loot.row,act)
	for i in range(count):
		var actor := Worlds.enemy(act,loot.row,room_kind,i,variant)
		var kind: String = actor.name
		# x, baseline and width in the same 480x800 space as the approved stage.
		var feet := Vector3(351,481,147)
		var tag := Vector2(325,260)
		if boss:
			feet = Vector3(374,480,192)
			tag = Vector2(278,136)
		elif i>0:
			feet = Vector3(267,301,100)
			tag = Vector2(154,114)
			if count==3:
				feet = Vector3(214 if i==1 else 385,291,90)
				tag = Vector2(feet.x-75,114)
		if count==3 and i==0:
			feet = Vector3(351,521,132)
			tag = Vector2(325,297)
		var n = character(true,boss,kind,feet,actor.id)
		n.position = room.call("enemy_spawns",count)[i]
		var life = Loot.life_for(room_kind,loot.row,act)
		actor.merge({"node":n,"hp":life,"max":life,"timer":3.0+i*1.6,"warned":false})
		foes.append(actor)
		if boss:
			foes[i]["boss"] = true
			foes[i]["attack_index"] = 0
			foes[i]["enraged"] = false
			configure_boss_attack(foes[i],true)
		cartoon_hud.add_target(tag,feet,select_target.bind(i))
		if boss:
			var visual: CartoonLayer = n.get_node("CartoonLayer")
			var portrait := visual.portrait if visual.portrait else visual.body.texture
			if portrait:
				var icon := TextureRect.new()
				icon.texture = portrait
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				icon.position = Vector2(-60,8)
				icon.size = Vector2(56,56)
				cartoon_hud.enemies[i].tag.add_child(icon)
	selected = 0
	cooldowns = [0.0,0.0,0.0,0.0,0.0]
	shield = 0
	auto_timer = 0.7
	active = true
	status.text = ""
	rewards.hide()

func select_target(i: int) -> void:
	if i < foes.size() and foes[i].hp > 0:
		selected = i

func apply_hit(i: int, amount: float) -> void:
	if i >= foes.size() or foes[i].hp <= 0:
		return
	var f = foes[i]
	if owns_relic("execution_seal") and f.hp/f.max<.30:
		amount *= 1.2
	if owns_relic("war_banner") and room_kind in ["elite","boss"]:
		amount *= 1.1
	var actual_damage := minf(float(f.hp),amount)
	f.hp = maxf(0,f.hp-amount)
	if owns_relic("ancient_fang"):
		var drain := minf(drain_left,actual_damage*.02)
		drain_left -= drain
		hp = minf(max_hp,hp+drain)
	var n = f.node
	n.hit()
	cartoon_motion(n,"hit")
	n.get_node("CartoonLayer").number(int(amount))
	if f.hp <= 0:
		if owns_relic("bloodstone"):
			hp = minf(max_hp,hp+2.0)
		if wrath_left>0 and has_legendary("bloodrage") and wrath_extension<4.0:
			wrath_left += 2.0
			wrath_extension += 2.0
		deaths_pending += 1
		n.death_finished.connect(on_enemy_death_finished,CONNECT_ONE_SHOT)
		audio.play_sound("death")
		n.die()
		cartoon_motion(n,"die")
		for j in range(foes.size()):
			if foes[j].hp>0:
				selected=j
				break

func use_ability(i: int) -> void:
	if not active or not unlocked.has(i) or selected >= foes.size() or foes[selected].hp<=0:
		return
	if i == 4:
		if rage < 100 or wrath_cooldown > 0 or ultimate=="":
			return
		rage = 0
		wrath_cooldown = 25.0
		if has_legendary("endless_rage"):
			cartoon_canvas.flare_design("shoulders","shoulders_rage")
			for slot in cooldowns.size():
				cooldowns[slot] = maxf(0.,cooldowns[slot]-3.)
		if ultimate=="Wrath":
			wrath_left = 8.0
			hero_visual.start_wrath()
			wrath_extension = 0.0
		else:
			reset_attack()
			hero.call("idle")
			hero_visual.start_whirlwind()
			whirlwind_hits = 4
			whirlwind_timer = 0.0
			if has_legendary("storm"):
				for f in foes:
					if f.hp>0 and f.magic and f.timer<=warning_window(f):
						cancel_enemy_cast(f)
		return
	var cd_index: int = 4 if i==5 else i
	if cooldowns[cd_index]>0:
		return
	cooldowns[cd_index] = [9.0,9.0,7.0,7.0,12.0][cd_index]*(1.0-cooldown_bonus/100.0)
	match i:
		0:
			for j in range(foes.size()):
				queue_attack(j,power*2*ability_multiplier(0),0)
		1:
			shield = 4*ability_multiplier(1)
			cartoon_motion(hero,"block")
			status.text = "Shield Block!"
			audio.play_sound("block")
		2:
			interrupt_target()
			queue_attack(selected,power*ability_multiplier(2),2)
		3:
			var f = foes[selected]
			queue_attack(selected,power*(4 if f.hp/f.max<0.35 else 1.5)*ability_multiplier(3),3)

		5:
			interrupt_target()
			queue_attack(selected,power*1.5*ability_multiplier(5),5)

func _process(delta: float) -> void:
	elapsed += delta
	if active:
		wrath_cooldown = maxf(0,wrath_cooldown-delta)
		wrath_left = maxf(0,wrath_left-delta)
		if wrath_left<=0 and whirlwind_hits==0 and hero_visual.active!="":
			hero_visual.stop()
		if whirlwind_hits>0:
			whirlwind_timer -= delta
			if whirlwind_timer<=0:
				whirlwind_timer += 1.0
				whirlwind_hits -= 1
				whirlwind_pulse()
		shield = maxf(0,shield-delta)
		for i in range(5):
			cooldowns[i] = maxf(0,cooldowns[i]-delta)
		auto_timer -= delta
		if auto_timer<=0 and not attack_busy and attack_queue.is_empty() and whirlwind_hits==0:
			auto_timer = maxf(.75,float(gear.get("weapon",{}).get("speed",0.9))/(1.2 if wrath_left>0 else 1.0))
			queue_attack(selected,power*(1.4 if reprisal else 1.))
			reprisal = false
			rage = minf(100,rage+8+rage_bonus+(2.0 if owns_relic("ember_core") else 0.0))
		var alive = 0
		for f in foes:
			if f.hp>0:
				alive += 1
		if alive == 0 and not attack_busy and deaths_pending == 0:
			finish_wave()
		elif alive > 0:
			update_enemy_attacks(delta)

	cartoon_canvas.visible = active or phase in ["dead","travel","path"]
	status.position.y = 545 if active else 115
	if phase=="travel":
		hero_visual.travel(camera.unproject_position(hero.global_position))
	var snapshot: Dictionary = {"hp":hp,"maximum":max_hp,"rage":rage,"act":act,"encounter":wave,"gold":gold}
	if snapshot!=hud_snapshot:
		cartoon_hud.set_hero(snapshot,hud_snapshot.is_empty())
		hud_snapshot = snapshot
	update_telegraphs()
	for i in range(6):
		var key := ability_key(i)
		if not cartoon_hud.loadout.slots.has(key):
			continue
		var cd_index: int = 4 if i==5 else i
		var left: float = wrath_cooldown if i==4 else cooldowns[cd_index]
		var unavailable: bool = not active or (i==4 and (rage<100 or wrath_left>0 or whirlwind_hits>0))
		cartoon_hud.loadout.slots[key].update_state(left,ABILITY_CD[i]*(1.0 if i==4 else 1.0-cooldown_bonus/100.0),rage/100.0,unavailable)
	cartoon_hud.loadout.visible = active
	update_camera_impact(delta)

func clear_rewards() -> void:
	for child in rewards.get_children():
		rewards.remove_child(child)
		child.queue_free()
	rewards.show()

func finish_wave() -> void:
	if chapters and room_kind=="boss":
		chapters.set_world_audio(Worlds.world(act).id,false)
	hero_visual.stop()
	active = false
	phase = "reward"
	var earned_gold: int = 35 if room_kind=="elite" else (60 if room_kind=="boss" else 15)
	gold += roundi(earned_gold*(1.25 if owns_relic("fortune") else 1.0))
	if room_kind=="boss" and owns_relic("broken_crown"):
		hp = minf(max_hp,hp+max_hp*.15)
	if wave>best:
		best = wave
		var file = FileAccess.open(save_path,FileAccess.WRITE)
		if file:
			file.store_string(str(best))
	if room_kind in ["elite","boss"] or randf()<.25:
		show_item_choices(room_kind,false)
		if room_kind=="boss" and act==1:
			status.text = "Victory  •  Choose gear, then your ultimate"
		return
	status.text = "VICTORY — Choose a blessing"
	clear_rewards()
	boon_offers = loot.boons(room_kind)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",4)
	rewards.add_child(row)
	row.position.x = 0
	for offer in boon_offers:
		var card := VisualReward.new()
		row.add_child(card)
		card.custom_minimum_size = Vector2(144,334)
		card.size = Vector2(144,334)
		var unit := "%" if offer.id in ["armor","cooldown"] else ""
		card.configure({"id":offer.id,"name":offer.name,"rarity":offer.rarity,"stat":"+%d%s" % [offer.value,unit],"effect":str(offer.id).capitalize(),"art":offer.id})
		card.selected.connect(on_visual_boon_selected)

func take_boon(offer: Dictionary) -> void:
	if phase != "reward":
		return
	phase = "resolved"
	var value: float = offer.value
	match offer.id:
		"damage": power += value
		"health":
			max_hp += value
			hp += value
		"heal": hp = minf(max_hp,hp+value)
		"rage": rage_bonus = minf(4.,rage_bonus+value)
		"cooldown": cooldown_bonus = minf(25,cooldown_bonus+value)
		"armor": armor_bonus = minf(25,armor_bonus+value)
	finish_node()

func style_rarity(b: Button,tier: int) -> void:
	var color := Color(Loot.COLORS[tier])
	b.add_theme_color_override("font_color",color)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#181620")
	panel.border_color = color
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal",panel)

func game_over() -> void:
	hero_visual.stop()
	active = false
	phase = "dead"
	reset_attack()
	cartoon_motion(hero,"die")
	status.text = "GAME OVER — Cleared %d encounters" % (wave-1)
	clear_rewards()
	var b = Button.new()
	b.text = "New Run"
	b.custom_minimum_size.y = 60
	b.pressed.connect(start_run)
	rewards.add_child(b)

func fantasy_theme() -> Theme:
	var theme = Theme.new()
	theme.default_font = CartoonSkin.FONT
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = CartoonSkin.PANEL if state == "normal" else Color("#514a78")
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

func reset_attack() -> void:
	hero_visual.stride(0.)
	if attack_tween and attack_tween.is_running():
		attack_tween.kill()
	attack_queue.clear()
	attack_busy = false
	hero.position = home
	hero.rotation.y = PI

func queue_attack(i: int, damage: float, effect: int = -1) -> void:
	if not active or i >= foes.size() or foes[i].hp <= 0:
		return
	if whirlwind_hits>0:
		apply_hit(i,damage)
		return
	if wrath_left>0:
		damage *= 1.0+.3*ability_multiplier(4)
	attack_queue.append({"index":i,"damage":damage,"effect":effect})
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
		hero.call("run")
		hero_visual.aim_at(target.get_node("CartoonLayer"))
		attack_tween = create_tween()
		attack_tween.tween_method(hero_visual.stride,0.,1.,.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		attack_tween.parallel().tween_property(hero,"position",contact,0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		attack_tween.tween_callback(func():
			hero_visual.prepare_swing(request.effect)
			hero.call("idle")
			hero.call("attack")
			cartoon_motion(hero,"attack"))
		attack_tween.tween_interval(0.20)
		attack_tween.tween_callback(resolve_contact.bind(i,float(request.damage),int(request.effect)))
		attack_tween.tween_interval(0.06)
		attack_tween.tween_callback(func(): hero.call("run"))
		attack_tween.tween_method(hero_visual.stride,1.,0.,.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		attack_tween.parallel().tween_property(hero,"position",home,0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		attack_tween.tween_callback(end_attack)
		return

func resolve_contact(i: int, damage: float, effect: int = -1) -> void:
	if not active or i >= foes.size() or foes[i].hp<=0:
		return
	camera_impact = maxf(camera_impact,0.12 if effect==4 else (0.075 if effect>=0 else 0.025))
	audio.play_sound(["cleave","block","pummel","execute","wrath","slam"][effect] if effect>=0 else "hit")
	apply_hit(i,damage)

func end_attack() -> void:
	hero.call("idle")
	attack_busy = false
	hero.rotation.y = PI
	play_next_attack()

func interrupt_target() -> void:
	if selected >= foes.size():
		return
	var f: Dictionary = foes[selected]
	if f.hp > 0 and f.magic and f.timer <= warning_window(f):
		cancel_enemy_cast(f)
		if has_legendary("tempo"):
			wrath_cooldown = maxf(0.,wrath_cooldown-1.)
		cartoon_motion(f.node,"hit")
		status.text = "Interrupted: " + f.name
		audio.play_sound("interrupt")
		if has_legendary("spellbreaker"):
			cooldowns[4] = maxf(0.,cooldowns[4]-2.)

func update_enemy_attacks(delta: float) -> void:
	for f in foes:
		if f.hp <= 0:
			continue
		if f.get("boss",false) and not f.enraged and f.hp/f.max<=.25:
			f.enraged = true
			status.text = "ENRAGE — the boss grows desperate!"
		f.timer -= delta
		if f.timer <= warning_window(f) and not f.warned:
			f.warned = true
			audio.play_sound("cast" if f.magic else "warning")
		if f.timer > 0:
			continue
		var boss_attack: bool = f.get("boss",false)
		var attack_name: String = f.get("attack_name",f.name)
		f.node.attack()
		cartoon_motion(f.node,"cast" if f.magic else "attack")
		var blocked: bool = not f.magic and shield > 0
		var magic_hit: bool = f.magic
		var damage: float = Loot.hit_for(room_kind,loot.row,act)*(1.55 if f.magic else 1.0)
		if boss_attack:
			damage = max_hp*float(f.damage_fraction)*(1.12 if f.enraged else 1.0)
			camera_impact = .16 if not blocked else .06
		if blocked:
			damage *= .2
			reprisal = has_legendary("riposte")
			if owns_relic("warding_rune"):
				rage = minf(100,rage+5.0)
		if has_legendary("bulwark") and hp<max_hp*.3:
			damage *= .85
		if owns_relic("iron_heart"):
			damage *= .9
		hp = maxf(0,hp-damage*(1.0-armor_bonus/100.0))
		hero.call("hit")
		cartoon_motion(hero,"block" if blocked else "hit")
		audio.play_sound("block" if blocked else "magic" if f.magic else "hit")
		status.text = ("BLOCKED: " if blocked else "")+attack_name+" — %d damage" % roundi(damage*(1.0-armor_bonus/100.0))
		if boss_attack:
			f.attack_index += 1
			configure_boss_attack(f,false)
		else:
			f.timer = f.period + randf_range(-.25,.25)
			f.warned = false
		if hp <= 0:
			if owns_relic("phoenix_feather") and not phoenix_used:
				phoenix_used = true
				hp = max_hp*.25
				status.text = "Phoenix Feather — revived!"
				continue
			game_over()
			return

func update_telegraphs() -> void:
	for i in foes.size():
		var f := foes[i]
		var imminent: bool = f.timer <= warning_window(f)
		cartoon_hud.refresh_target(i,f,i==selected,active,imminent)
		if active and f.hp>0 and f.get("boss",false) and imminent:
			var interrupt := "Pummel / Slam" if unlocked.has(5) else "Pummel"
			status.text = "%s  •  %s" % [f.attack_name,interrupt if f.magic else "Shield Block"]

func on_path_selected(side: int) -> void:
	if phase != "path":
		return
	pending_side = side
	pending_destination = room.get("biome")
	if randf() < 0.10:
		phase = "chest"
		status.text = "You found treasure — tap the chest"
		room.call("show_chest")
	else:
		begin_travel(side,pending_destination)

func begin_travel(side: int, destination: StringName) -> void:
	phase = "travel"
	status.text = "Descending into the darkness..."
	for f in foes:
		if is_instance_valid(f.node):
			f.node.hide()
	hero.call("walk")
	if not room.call("transition_to",hero,side,destination):
		hero.call("idle")
		phase = "path"
		room.call("show_paths")

func show_gear_rewards() -> void:
	if phase != "chest":
		return
	show_item_choices("treasure",false)

func on_enemy_death_finished() -> void:
	deaths_pending = maxi(0,deaths_pending-1)

func show_start_screen() -> void:
	if chapters:
		chapters.clear()
		chapters.set_world_audio("",false)
	rewards.hide()
	active = false
	phase = "menu"
	start_layer = CanvasLayer.new()
	start_layer.layer = 20
	add_child(start_layer)
	var background = ColorRect.new()
	start_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = CartoonSkin.INK
	CartoonSkin.pic(background,"cover",Rect2(0,0,480,800),true).modulate = Color(.55,.55,.65)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	var center = CenterContainer.new()
	background.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = VBoxContainer.new()
	panel.custom_minimum_size.x = 340
	panel.add_theme_constant_override("separation",18)
	panel.theme = fantasy_theme()
	center.add_child(panel)
	for entry in [["DUNGEON GAUNTLET",28],["INTO THE DARKNESS",19],["VERSION v"+version,24],["Personal best: "+str(best),16]]:
		var label = Label.new()
		label.text = entry[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",entry[1])
		panel.add_child(label)
	var play = Button.new()
	play.text = "START NEW RUN"
	play.custom_minimum_size.y = 64
	play.pressed.connect(start_run)
	panel.add_child(play)

func update_camera_impact(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	if not active:
		camera_impact = 0.0
	camera_impact = move_toward(camera_impact,0.0,delta*.55)
	camera.h_offset = sin(elapsed*72.0)*camera_impact
	camera.v_offset = cos(elapsed*57.0)*camera_impact*.45

func show_map() -> void:
	active = false
	phase = "map"
	rewards.hide()
	if is_instance_valid(map_layer):
		map_layer.queue_free()
	map_layer = CanvasLayer.new()
	map_layer.layer = 15
	add_child(map_layer)
	var background := ColorRect.new()
	map_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = CartoonSkin.INK
	if chapters:
		chapters.get_script().backdrop(background,Worlds.world(act).id)
	else:
		CartoonSkin.pic(background,"valley",Rect2(0,0,480,800),true).modulate = Color(.33,.33,.43)
	var title_label := Label.new()
	background.add_child(title_label)
	title_label.position = Vector2(12,12)
	title_label.size = Vector2(456,65)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.text = "ACT %d — %s\nHP %d/%d   •   Gold %d" % [act,Worlds.world(act).name,int(hp),int(max_hp),gold]
	title_label.add_theme_font_size_override("font_size",19)
	var graph := VisualMap.new()
	background.add_child(graph)
	graph.position = Vector2(0,85)
	graph.size = Vector2(480,650)
	graph.display(dungeon.snapshot())
	graph.destination_requested.connect(choose_node)
	var hint := Label.new()
	background.add_child(hint)
	hint.position = Vector2(10,745)
	hint.size = Vector2(460,45)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.text = "Choose a connected room"
	var bag_button := Button.new()
	background.add_child(bag_button)
	bag_button.position = Vector2(365,52)
	bag_button.size = Vector2(106,42)
	bag_button.text = "Bag %d/%d" % [backpack.size(),BAG_CAPACITY]
	bag_button.pressed.connect(open_inventory)

func map_position(node: Dictionary) -> Vector2:
	return Vector2(240 if node.type=="boss" else 83+157*int(node.lane),610-64*int(node.row))

func choose_node(id: int) -> void:
	if phase!="map" or (chapters and chapters.active!="") or not dungeon.enter(id):
		return
	map_layer.queue_free()
	map_layer = null
	room_kind = dungeon.current_type()
	loot.act = act
	loot.row = dungeon.nodes[id].row
	phase = "room"
	for f in foes:
		if is_instance_valid(f.node):
			f.node.hide()
	match room_kind:
		"combat","elite": next_wave()
		"boss":
			if chapters:
				phase = "boss_intro"
				var world_id: String = Worlds.world(act).id
				chapters.set_world_audio(world_id,true)
				chapters.show_boss_intro(world_id,Worlds.enemy(act,loot.row,"boss",0,-1).name)
			else:
				next_wave()
		"treasure": show_item_choices("treasure",false)
		"shop": show_item_choices("shop",true)
		"campfire": show_camp()
		"event":
			clear_rewards()
			status.text = "A mysterious shrine"
			add_choice("Risk 10 HP for 18–45 gold",event_choice.bind(true))
			rewards.get_child(0).disabled = hp<=10
			add_choice("Leave safely",event_choice.bind(false))

func add_choice(label: String,callback: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size.y = 55
	b.pressed.connect(callback)
	rewards.add_child(b)

func show_camp() -> void:
	rewards.hide()
	status.text = ""
	camp = Control.new()
	rewards.get_parent().add_child(camp)
	camp.size = Vector2(480,800)
	CartoonSkin.panel(camp,Rect2(0,0,480,800),CartoonSkin.INK)
	if chapters:
		chapters.get_script().room_header(camp,Worlds.world(act).id,"campfire")
	else:
		CartoonSkin.pic(camp,"rest",Rect2(0,0,480,480))
		CartoonSkin.label(camp,"Crystal Hollow",Rect2(0,379,480,61),42)
	CartoonSkin.panel(camp,Rect2(9,414,462,325),CartoonSkin.PANEL,Color("746189"),22)
	var after := minf(max_hp,hp+max_hp*.3)
	CartoonSkin.label(camp,"HP %.1f / %d    •    Choose one" % [hp,max_hp],Rect2(0,443,480,32),21,CartoonSkin.GOLD)
	for i in 2:
		var x := 60+207*i
		CartoonSkin.pic(camp,["heal","damage"][i],Rect2(x+16,482,124,124))
		var benefit := "+%.1f HP → %.1f" % [after-hp,after] if i==0 else "+1 damage this run"
		CartoonSkin.label(camp,benefit,Rect2(x-24,608,204,36),18)
		CartoonSkin.button(camp,["Rest","Train"][i],Rect2(x,655,156,56),campfire_choice.bind(i==0),i==0)

func campfire_choice(rest: bool) -> void:
	if phase!="room" or room_kind!="campfire":
		return
	if rest:
		hp = minf(max_hp,hp+max_hp*.3)
	else:
		power += 1
	camp.queue_free()
	finish_node()

func event_choice(accept: bool) -> void:
	if phase!="room" or room_kind!="event":
		return
	if accept:
		if hp<=10: return
		hp -= 10
		gold += randi_range(18,45)
	finish_node()

func show_item_choices(source: String,shop: bool) -> void:
	phase = "item_offer"
	shop_mode = shop
	clear_rewards()
	status.text = "Merchant — choose one item" if shop else "Choose equipment"
	item_offers.clear()
	var bases: Array = GEAR.duplicate()
	bases.shuffle()
	for base in bases.slice(0,3):
		var item: Dictionary = loot.item(base,source,act)
		item.price = 20+int(item.rarity)*15
		item_offers.append(item)
		var b := Button.new()
		var details := ""
		for key in item.affixes:
			details += "\n+%d%% %s" % [item.affixes[key],key]
		if item.has("legendary"):
			details += "\n"+legendary_description(str(item.legendary))
		b.text = "%s %s\n+%d DMG / +%d HP%s%s" % [Loot.NAMES[item.rarity],item.name,item.damage,item.health,details,"\n%d gold"%item.price if shop else ""]
		b.add_theme_font_size_override("font_size",14)
		b.custom_minimum_size.y = 75
		style_rarity(b,item.rarity)
		b.disabled = shop and gold<int(item.price)
		b.pressed.connect(inspect_offer.bind(item))
		rewards.add_child(b)
	if shop:
		add_choice("Inventory / Sell",open_inventory)
	add_choice("Continue",finish_node)

func take_item(item: Dictionary, equip_now: bool = true) -> void:
	if phase!="item_offer" or not item_offers.has(item) or (shop_mode and gold<int(item.price)):
		return
	if equip_now:
		if gear.has(item.slot) and backpack.size()>=BAG_CAPACITY:
			status.text = "Backpack full — make space first"
			return
		if not equip_item(item):
			return
	else:
		if backpack.size()>=BAG_CAPACITY:
			status.text = "Backpack full"
			return
		backpack.append(item)
	if shop_mode:
		gold -= int(item.price)
	close_inventory_layer()
	finish_node()

func equip_item(item: Dictionary) -> bool:
	if item.has("visual_id") and not Loot.Designs.valid(item):
		return false
	if not hero.call("equip_visual",item.slot,item.id,Forge.TIERS[int(item.rarity)]):
		status.text = "Equipment unavailable"
		return false
	var previous: Dictionary = gear.get(item.slot,{})
	var damage_delta: float = float(item.damage)-float(previous.get("damage",0))
	var health_delta: float = float(item.health)-float(previous.get("health",0))
	gear[item.slot] = item
	hero_visual.suppress_original()
	cartoon_canvas.dress(gear)
	power += damage_delta
	max_hp += health_delta
	# Equipment swapping must never produce repeatable free healing.
	hp = minf(hp,max_hp)
	gear_power += damage_delta
	gear_hp += health_delta
	if not previous.is_empty():
		backpack.append(previous)
	return true

func finish_node() -> void:
	if phase in ["map","combat","dead","menu","victory","boss_intro","boss_defeated","ability_choice","ultimate_choice","relic_choice"]:
		return
	rewards.hide()
	if room_kind=="elite" or (room_kind=="boss" and act>1):
		var locked: Array[int] = []
		for i in [0,3,5]:
			if not unlocked.has(i):
				locked.append(i)
		if not locked.is_empty():
			phase = "ability_choice"
			clear_rewards()
			status.text = "Learn a new ability"
			for i in locked:
				add_choice(ABILITY_NAMES[i],learn_ability.bind(i))
			return
	after_skill_reward()

func learn_ability(i: int) -> void:
	if phase!="ability_choice" or unlocked.has(i):
		return
	unlocked.append(i)
	rebuild_cartoon_loadout()
	after_skill_reward()

func after_skill_reward() -> void:
	if not relic_reward_resolved and room_kind=="boss" and act>1:
		relic_reward_resolved = true
		relic_offers = Relics.offers(owned_relics)
		if not relic_offers.is_empty():
			show_relic_choices()
			return
	if room_kind=="boss" and act==1 and ultimate=="":
		phase = "ultimate_choice"
		clear_rewards()
		status.text = "Choose your ultimate"
		add_choice("Wrath\n+30% damage / +20% speed for 8s",choose_ultimate.bind("Wrath"))
		add_choice("Whirlwind\n4 area hits over 3s",choose_ultimate.bind("Whirlwind"))
		return
	advance_map()

func choose_ultimate(choice: String) -> void:
	if phase!="ultimate_choice" or choice not in ["Wrath","Whirlwind"]:
		return
	ultimate = choice
	unlocked.append(4)
	refresh_ultimate_button()
	advance_map()

func enter_world() -> void:
	var definition := Worlds.world(act)
	loot.act = act
	dungeon.generate(act,run_seed)
	room.load_biome(definition.presentation)
	world_changed.emit(definition)

func advance_map() -> void:
	if completed:
		return
	rewards.hide()
	if room_kind!="boss":
		show_map()
	elif chapters:
		phase = "boss_defeated"
		chapters.show_boss_defeated(Worlds.world(act).id,foes[0].name)
	else:
		resolve_world()

func resolve_world() -> void:
	if act==Worlds.ACTS.size():
		completed = true
		active = false
		phase = "victory"
		final_stats = {"act":act,"encounters":wave,"hp":hp,"gold":gold}
		status.text = "VICTORY — The Abyssal King has fallen!\nAct %d • %d encounters cleared" % [act,wave]
		if chapters:
			chapters.show_victory({"acts":act,"encounters":wave,"gear":gear,"relics":owned_relics.size()})
			return
		clear_rewards()
		add_choice("New Run",start_run)
		add_choice("Main Menu",show_start_screen)
		return
	act += 1
	enter_world()
	show_map()

func ability_multiplier(i: int) -> float:
	var bonus := 0.
	var key: String = ultimate if i==4 and ultimate!="" else ABILITY_NAMES[i]
	for item in gear.values():
		bonus += float(item.get("affixes",{}).get(key,0))
	return 1.+minf(25.,bonus)/100.

func has_legendary(id: String) -> bool:
	for item in gear.values():
		if item.get("legendary","")==id:
			return true
	return false

func legendary_description(id: String) -> String:
	match id:
		"bloodrage": return "Wrath kills extend duration"
		"worldbreaker": return "Whirlwind: extra fire damage"
		"storm": return "Whirlwind interrupts casts"
		"spellbreaker": return "Interrupt cuts Slam cooldown by 2s"
		"endless_rage": return "Ultimate cuts skill cooldowns by 3s"
		"bulwark": return "15% less damage below 30% HP"
		"riposte": return "Block empowers next auto by 40%"
		"tempo": return "Interrupt cuts ultimate cooldown by 1s"
	return ""

func refresh_ultimate_button() -> void:
	rebuild_cartoon_loadout()

func whirlwind_pulse() -> void:
	cartoon_canvas.swing(hero_visual.fighter.rig,1.)
	cartoon_canvas.swing(hero_visual.fighter.rig,-1.)
	audio.play_sound("cleave")
	for i in range(foes.size()):
		if foes[i].hp<=0:
			continue
		var amount := power*ability_multiplier(4)
		if has_legendary("worldbreaker"):
			amount += power*.2
		apply_hit(i,amount)

func close_inventory_layer() -> void:
	if is_instance_valid(inventory_layer):
		inventory_layer.queue_free()
	inventory_layer = null

func inventory_panel(heading: String) -> VBoxContainer:
	close_inventory_layer()
	inventory_layer = CanvasLayer.new()
	inventory_layer.layer = 18
	add_child(inventory_layer)
	var background := ColorRect.new()
	inventory_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color("#17151e")
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	background.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+edge,12)
	var panel := VBoxContainer.new()
	panel.theme = fantasy_theme()
	panel.add_theme_constant_override("separation",8)
	margin.add_child(panel)
	var title_label := Label.new()
	title_label.text = heading
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size",22)
	panel.add_child(title_label)
	return panel

func inventory_button(parent: Container,label: String,callback: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size.y = 44
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func inventory_label(parent: Container,value: String,color: Color = Color("#f3deb7")) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func item_title(item: Dictionary) -> String:
	return str(item.get("name","Empty")) + (" · "+str(item.family) if item.has("family") else "")

func item_summary(item: Dictionary) -> String:
	if item.is_empty():
		return "No item equipped"
	var value := "%s\n+%d DMG   +%d HP" % [item_title(item),item.damage,item.health]
	if item.has("speed"):
		value += "\nAttack interval %.2fs" % float(item.speed)
		value += "  |  %.1f weapon DPS" % (float(item.damage)/float(item.speed))
	for key in item.get("affixes",{}):
		value += "\n+%d%% %s" % [item.affixes[key],key]
	if item.has("legendary"):
		value += "\n"+legendary_description(str(item.legendary))
	return value

func comparison(parent: Container,item: Dictionary) -> void:
	var previous: Dictionary = gear.get(item.slot,{})
	var visual := VisualEquipment.new()
	parent.add_child(visual)
	visual.size = Vector2(440,400)
	var affix_lines: Array = []
	for key in item.get("affixes",{}):
		affix_lines.append("+%d%% %s" % [item.affixes[key],key])
	var info := {"id":item.id,"name":item.name,"type":item.get("family",item.slot),"rarity":Forge.TIERS[int(item.rarity)],"stats":{"Damage":item.damage,"HP":item.health},"affixes":affix_lines,"legendary":legendary_description(str(item.get("legendary","")))}
	var old: Dictionary = {} if previous.is_empty() else {"name":previous.name,"stats":{"Damage":previous.damage,"HP":previous.health}}
	visual.configure(info,old)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	parent.add_child(row)
	for entry in [previous,item]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.custom_minimum_size.x = 0
		row.add_child(col)
		inventory_label(col,"EQUIPPED" if entry==previous else "NEW ITEM")
		inventory_label(col,item_summary(entry),Color(Loot.COLORS[int(entry.get("rarity",0))]))
	var damage_delta := int(item.damage)-int(previous.get("damage",0))
	var health_delta := int(item.health)-int(previous.get("health",0))
	inventory_label(parent,"Change: %+d DMG   %+d Max HP" % [damage_delta,health_delta])
	var old_affixes: Dictionary = previous.get("affixes",{})
	var new_affixes: Dictionary = item.get("affixes",{})
	var keys: Array = old_affixes.keys()
	for key in new_affixes:
		if not keys.has(key):
			keys.append(key)
	for key in keys:
		var difference := int(new_affixes.get(key,0))-int(old_affixes.get(key,0))
		if difference!=0:
			inventory_label(parent,"%s: %+d%%" % [key,difference],Color("#6bdc85") if difference>0 else Color("#ff8181"))

func inspect_offer(item: Dictionary) -> void:
	if phase!="item_offer":
		return
	show_cartoon_comparison(item,true,-1)

func show_cartoon_comparison(item: Dictionary,offer: bool,index: int) -> void:
	close_inventory_layer()
	inventory_layer = CanvasLayer.new()
	inventory_layer.layer = 18
	add_child(inventory_layer)
	var background := ColorRect.new()
	inventory_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = CartoonSkin.INK
	var view := CartoonInventory.new()
	background.add_child(view)
	view.size = Vector2(480,800)
	var effects: Dictionary = {}
	for id in ["bloodrage","worldbreaker","storm","spellbreaker","endless_rage","bulwark","riposte","tempo"]:
		effects[id] = legendary_description(id)
	view.compare(item,gear.get(item.slot,{}),effects)
	# Replace the preview's generic actions with context-sensitive live actions.
	for child in view.get_children():
		if child is Button and child.position.y>=649:
			child.hide()
	CartoonSkin.label(background,"COMPARE EQUIPMENT",Rect2(0,8,480,42),26)
	if offer:
		CartoonSkin.label(background,("%d gold" % item.price) if shop_mode else "Choose equipment",Rect2(0,48,480,30),18)
		var equip_button := CartoonSkin.button(background,"Buy & equip" if shop_mode else "Equip",Rect2(16,649,218,54),take_item.bind(item,true),true)
		equip_button.disabled = (shop_mode and gold<int(item.price)) or (gear.has(item.slot) and backpack.size()>=BAG_CAPACITY)
		var keep_button := CartoonSkin.button(background,"Buy & keep" if shop_mode else "Keep in bag",Rect2(246,649,218,54),take_item.bind(item,false))
		keep_button.disabled = backpack.size()>=BAG_CAPACITY or (shop_mode and gold<int(item.price))
		CartoonSkin.button(background,"Back",Rect2(150,737,180,49),close_inventory_layer)
	else:
		CartoonSkin.button(background,"Equip",Rect2(16,649,144,54),equip_from_bag.bind(index),true)
		if phase=="item_offer" and shop_mode:
			CartoonSkin.button(background,"Sell %d" % resale_price(item),Rect2(168,649,144,54),sell_from_bag.bind(index))
		CartoonSkin.button(background,"Discard",Rect2(320,649,144,54),confirm_discard.bind(index))
		CartoonSkin.button(background,"Back",Rect2(150,737,180,49),open_inventory)

func open_inventory() -> void:
	if phase!="map" and not (phase=="item_offer" and shop_mode):
		return
	close_inventory_layer()
	inventory_layer = CanvasLayer.new()
	inventory_layer.layer = 18
	add_child(inventory_layer)
	var background := ColorRect.new()
	inventory_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = CartoonSkin.INK
	var view := CartoonInventory.new()
	background.add_child(view)
	view.size = Vector2(480,800)
	view.display(gear,backpack,owned_relics,gold)
	view.inspected.connect(cartoon_inspect_item)
	view.relic_requested.connect(cartoon_inspect_relic)
	CartoonSkin.label(background,"INVENTORY",Rect2(12,14,330,48),28)
	CartoonSkin.button(background,"Close",Rect2(150,737,180,49),close_inventory_layer)

func cartoon_inspect_item(item: Dictionary) -> void:
	for i in range(backpack.size()):
		if is_same(backpack[i],item):
			inspect_backpack.call_deferred(i)
			return
	for slot in gear:
		if is_same(gear[slot],item):
			inspect_equipped.call_deferred(slot)
			return

func cartoon_inspect_relic(id: String) -> void:
	var relic: Dictionary = Relics.find_relic(id)
	var panel := inventory_panel(str(relic.name))
	var art := TextureRect.new()
	art.texture = CartoonSkin.art(id)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(220,220)
	panel.add_child(art)
	inventory_label(panel,"Consumed this run" if id=="phoenix_feather" and phoenix_used else str(relic.description))
	inventory_button(panel,"Back",open_inventory)

func inspect_equipped(slot: String) -> void:
	var panel := inventory_panel("EQUIPPED")
	var item: Dictionary = gear.get(slot,{})
	inventory_label(panel,item_summary(item),Color(Loot.COLORS[int(item.get("rarity",0))]))
	if backpack.size()<BAG_CAPACITY:
		inventory_button(panel,"Unequip",unequip_item.bind(slot))
	inventory_button(panel,"Back",open_inventory)

func unequip_item(slot:String) -> void:
	if phase!="map" and not (phase=="item_offer" and shop_mode): return
	if not gear.has(slot) or backpack.size()>=BAG_CAPACITY: return
	var old:Dictionary = gear[slot]
	if not hero.call("equip_visual",slot,"",Forge.TIERS[0]): return
	gear.erase(slot)
	backpack.append(old)
	power -= old.damage
	gear_power -= old.damage
	max_hp -= old.health
	gear_hp -= old.health
	hp = minf(hp,max_hp)
	hero_visual.suppress_original()
	cartoon_canvas.dress(gear)
	open_inventory()

func inspect_backpack(index: int) -> void:
	if index<0 or index>=backpack.size():
		return
	show_cartoon_comparison(backpack[index],false,index)

func equip_from_bag(index: int) -> void:
	if phase!="map" and not (phase=="item_offer" and shop_mode):
		return
	if index<0 or index>=backpack.size():
		return
	var item: Dictionary = backpack[index]
	backpack.remove_at(index)
	if not equip_item(item):
		backpack.insert(index,item)
	open_inventory()

func resale_price(item: Dictionary) -> int:
	return maxi(5, floori(float(item.get("price",20))/2.0))

func sell_from_bag(index: int) -> void:
	if phase!="item_offer" or not shop_mode or index<0 or index>=backpack.size():
		return
	gold += resale_price(backpack[index])
	backpack.remove_at(index)
	refresh_shop_buttons()
	open_inventory()

func refresh_shop_buttons() -> void:
	# Keep the original offers; selling must not reroll the merchant.
	for i in range(item_offers.size()):
		var b = rewards.get_child(i)
		if b is Button:
			b.disabled = gold<int(item_offers[i].price)

func confirm_discard(index: int) -> void:
	if index<0 or index>=backpack.size():
		return
	var panel := inventory_panel("DISCARD ITEM?")
	inventory_label(panel,item_title(backpack[index]))
	inventory_button(panel,"Discard permanently",discard_from_bag.bind(index))
	inventory_button(panel,"Cancel",inspect_backpack.bind(index))

func discard_from_bag(index: int) -> void:
	if index>=0 and index<backpack.size():
		backpack.remove_at(index)
	open_inventory()

func owns_relic(id: String) -> bool:
	return owned_relics.has(id)

func show_relic_choices() -> void:
	phase = "relic_choice"
	clear_rewards()
	status.text = "Choose a relic"
	for relic in relic_offers:
		var row := HBoxContainer.new()
		rewards.add_child(row)
		var art := TextureRect.new()
		art.texture = CartoonSkin.art(str(relic.id))
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(76,76)
		row.add_child(art)
		var b := Button.new()
		b.text = "%s\n%s" % [relic.name,relic.description]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 88
		b.add_theme_font_size_override("font_size",15)
		style_rarity(b,int(relic.rarity))
		b.pressed.connect(take_relic.bind(str(relic.id)))
		row.add_child(b)

func take_relic(id: String) -> void:
	if phase!="relic_choice" or owns_relic(id):
		return
	var valid := false
	for relic in relic_offers:
		if relic.id==id:
			valid = true
			break
	if not valid:
		return
	owned_relics.append(id)
	if id=="dragon_eye":
		loot.rarity_bonus = .15
	relic_offers.clear()
	phase = "resolved"
	after_skill_reward()

func warning_window(f: Dictionary) -> float:
	return float(f.get("windup",1.8))

func configure_boss_attack(f: Dictionary, first: bool) -> void:
	# Alternation keeps both starting counters viable without requiring new skills.
	var magic: bool = int(f.attack_index)%2==1
	f.magic = magic
	f.attack_name = Worlds.ACTS[act-1].attacks[int(magic)]
	f.damage_fraction = .44 if magic else .52
	f.windup = BOSS_FINAL_WINDUP if f.enraged else BOSS_WINDUP
	# Each attack family repeats no sooner than 9 seconds, even in enrage.
	f.period = 4.8 if f.enraged else 6.0
	f.timer = 4.5 if first else f.period
	f.warned = false

func cancel_enemy_cast(f: Dictionary) -> void:
	cartoon_canvas.flare_design("helmet","helmet_spellbreaker")
	if f.get("boss",false):
		var remaining: float = maxf(0,float(f.timer))
		f.attack_index += 1
		configure_boss_attack(f,false)
		f.timer += remaining
	else:
		f.timer = f.period+.8
		f.warned = false

func on_visual_boon_selected(id: String) -> void:
	for offer in boon_offers:
		if offer.id==id:
			take_boon.call_deferred(offer)
			return

func cartoon_command(action: String) -> void:
	for i in range(6):
		if action==ability_key(i):
			use_ability(i)
			return
	if action=="inventory":
		open_inventory()
	elif action=="pause" and phase=="combat" and active and not is_instance_valid(pause_layer):
		pause_layer = CanvasLayer.new()
		pause_layer.layer = 25
		pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(pause_layer)
		var bg := ColorRect.new()
		pause_layer.add_child(bg)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(0.06,0.05,0.12,.94)
		CartoonSkin.label(bg,"PAUSED",Rect2(0,280,480,70),38)
		CartoonSkin.button(bg,"Resume",Rect2(120,380,240,64),resume_combat,true)
		get_tree().paused = true

func resume_combat() -> void:
	get_tree().paused = false
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
	pause_layer = null

func cartoon_motion(actor: Node3D,move: String) -> void:
	var visual: Node = actor.get_node_or_null("CartoonLayer")
	if is_instance_valid(visual):
		visual.call("animate",move)
