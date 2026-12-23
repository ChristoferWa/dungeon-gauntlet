extends SubViewportContainer
const S = preload("skin.gd")
const Actor = preload("../../character_actor.gd")
var world := SubViewport.new()
var fighters := []
var live := false
var trail_color := Color("78dcff")
var model
var clock := 0.
var weapon := "sword"
var hero_blade:Sprite3D
var shield:Sprite3D
const Warrior = preload("warrior.gd")
var pieces := {}
var enchanted := {}
var blade_trail := Color.TRANSPARENT

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	world.size = Vector2i(480,800)
	world.transparent_bg = true
	world.own_world_3d = true
	add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 800
	camera.position = Vector3(240,-400,500)
	camera.far = 1500

func layer(parent,id:String,x:float,y:float,z:float,width:float) -> Sprite3D:
	var c := Sprite3D.new()
	parent.add_child(c)
	c.texture = S.art(id)
	c.pixel_size = width/c.texture.get_width()
	c.position = Vector3(x,y,z)
	c.render_priority = int(z)
	c.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return c

func fighter(kind:int,x:float,floor_y:float,width:float,art:Texture2D=null,title:String="") -> Dictionary:
	var anchor := Node3D.new()
	world.add_child(anchor)
	anchor.position = Vector3(x,-floor_y,0)
	var shadow := preload("../../environments/radial.gd").new(Color("090521bb"),width*.92)
	anchor.add_child(shadow)
	shadow.rotation = Vector3.ZERO
	shadow.scale.y = .2
	shadow.render_priority = -4
	var rig := Node3D.new()
	anchor.add_child(rig)
	rig.scale = Vector3.ONE*width/160.
	var torso := Node3D.new()
	rig.add_child(torso)
	var c: Sprite3D
	if kind<6:
		c = layer(torso,"actor"+str(kind),0,80,1,160)
	else:
		c = Sprite3D.new()
		torso.add_child(c)
		c.texture = art
		if art:
			c.pixel_size = 160.0/art.get_width()
		else:
			push_warning("Missing illustration for "+title)
			var label := Label3D.new()
			c.add_child(label)
			label.text = title+"\nArt pending"
			label.position.y = 56
			label.pixel_size = .45
	if c.texture:
		c.position.y = c.texture.get_height()*c.pixel_size*.49
	var hand := Node3D.new()
	torso.add_child(hand)
	hand.position = Vector3(64,68,0) if kind==0 else Vector3(-62,66,0)
	var held: Sprite3D
	if kind < 4:
		held = layer(hand,weapon if kind==0 else ["","axe","axe","ember_core"][kind],29,29,2,114)
	if kind==0:
		hero_blade = held
		shield = layer(torso,"shield",-32,52,5,77)
		hand.rotation.z = .24
		c.texture = Warrior.tile(74)
		c.pixel_size = 160./c.texture.get_width()
		c.position.y = 80
		pieces = {"shield":shield,"weapon":held}
		for slot in ["cape","chest","helmet","shoulders","far_shoulder"]:
			var piece := layer(torso,"shoulders",0,80,0,160)
			piece.render_priority = {"cape":0,"chest":2,"helmet":3,"shoulders":4,"far_shoulder":2}[slot]
			if slot=="cape":
				piece.scale.x = 1.12
				piece.position.x = -8.
			pieces[slot] = piece
		shield.render_priority = 5
		held.render_priority = 6
		dress({})
	elif kind==3:
		held.position = Vector3(-4,37,2)
		held.pixel_size *= .29
		held.modulate = Color("7cff88")
	elif held:
		held.flip_h = true
		held.position.x *= -1
		held.pixel_size *= .73
	fighters.append({"anchor":anchor,"kind":kind,"rig":rig,"torso":torso,"hand":hand,"sprite":c,"dead":false,"action":null})
	return fighters.back()

func dress(gear:Dictionary) -> void:
	blade_trail = Color.TRANSPARENT
	for key in pieces:
		var far_side:bool = key=="far_shoulder"
		var slot:String = "shoulders" if far_side else key
		var sprite:Sprite3D = pieces[key]
		var item:Dictionary = gear.get(slot,{})
		var id:String = Warrior.START.get(slot,"") if item.is_empty() else Warrior.resolve(item)
		if enchanted.has(key) and enchanted[key].id!=id:
			enchanted[key].free()
			enchanted.erase(key)
		sprite.visible = id!=""
		if not sprite.visible:
			sprite.texture = null
			continue
		var width := Warrior.width(id)
		sprite.texture = Warrior.layer(id,far_side)
		sprite.pixel_size = width/Warrior.TILE
		if slot=="weapon":
			weapon = Warrior.Designs.catalog()[id].group
			# The grip is at (18,142) on a 160-unit canvas.
			sprite.position = Vector3(62.,62.,0.)*width/160.+Vector3(0,0,6)
			if Warrior.Designs.COLORS.has(id):
				blade_trail = Color(Warrior.Designs.COLORS[id])
		if not far_side and item.get("effect_id",id)==id and Warrior.Designs.COLORS.has(id) and not enchanted.has(key):
			var fx := preload("enchantment.gd").new()
			fx.attach(sprite,slot,id,width)
			enchanted[key] = fx

func flare_design(slot:String,id:String) -> void:
	if enchanted.has(slot) and enchanted[slot].id==id:
		enchanted[slot].flash = .85

func equip(id:String) -> void:
	weapon = id
	hero_blade.texture = S.art(id)
	hero_blade.pixel_size = (132. if id in ["polearm","storm"] else 114.)/hero_blade.texture.get_width()

func _process(dt:float) -> void:
	clock += dt
	for f in fighters:
		if f.dead:
			continue
		var wave := sin(3.2*clock+f.kind)
		f.torso.scale.y = 1.+wave*.022
		f.torso.position.y = (5.+wave*6.) if f.kind==3 else 0.
		f.hand.position.y = 68.+wave*3.

func animate(i:int,move:String) -> void:
	if model:
		if model.dying:
			model.free()
			toon()
		if move!="idle":
			model.call(move)
		return
	var f:Dictionary = fighters[i]
	if f.action:
		f.action.kill()
	var rig:Node3D = f.rig
	var hand:Node3D = f.hand
	var sign_x := 1. if f.kind==0 else -1.
	f.dead = false
	rig.rotation.z = 0
	rig.position = Vector3.ZERO
	hand.rotation.z = .24 if f.kind==0 else 0.
	f.sprite.modulate = Color.WHITE
	rig.visible = true
	for item in f.torso.find_children("*","Sprite3D",true,false):
		item.modulate.a = 1.
	if not live and f.kind==0 and shield:
		shield.position = Vector3(-32,52,5)
	var t := rig.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	f.action = t
	match move:
		"attack":
			var heavy:bool = f.kind==0 and weapon=="axe"
			var thrust:bool = f.kind==0 and weapon=="polearm"
			t.tween_property(hand,"rotation:z",-.45 if thrust else sign_x*(1.24 if heavy else .96),.08)
			t.parallel().tween_property(rig,"position:x",-sign_x*(15 if fighters.size()>1 else 62),.08)
			t.tween_callback(swing.bind(rig,sign_x))
			t.tween_property(hand,"rotation:z",-sign_x*(.8 if thrust else (1.24 if heavy else 1.05)),.12)
			var reach := 43 if fighters.size()>1 else -46
			if live and f.kind==0:
				reach = 28 if thrust else 18
			t.parallel().tween_property(rig,"position:x",sign_x*reach,.12)
			t.parallel().tween_property(rig,"rotation:z",-sign_x*.13,.12)
			if not live and fighters.size()>1:
				var target := 1 if i==0 else 0
				t.tween_callback(animate.bind(target,"hit"))
		"block":
			t.tween_property(shield,"position",Vector3(54,73,4),.15)
			t.tween_interval(.41)
			t.tween_property(shield,"position",Vector3(-32,52,5),.24)
		"cast":
			t.tween_property(hand,"rotation:z",sign_x*.66,.23)
			t.parallel().tween_property(rig,"position:y",14.,.23)
			t.tween_callback(flare.bind(rig,sign_x))
		"hit":
			f.sprite.modulate = Color(2,.42,.44)
			t.tween_property(rig,"rotation:z",sign_x*.19,.085)
			t.parallel().tween_property(rig,"position:x",-sign_x*12,.085)
		"die":
			f.dead = true
			t.tween_property(rig,"position:y",14.,.16)
			t.tween_property(rig,"rotation:z",sign_x*1.48,.46).set_trans(Tween.TRANS_QUAD)
			t.parallel().tween_property(rig,"position:y",-12.,.46)
			t.tween_property(f.sprite,"modulate:a",0.,.42)
			for item in f.torso.find_children("*","Sprite3D",true,false):
				if item!=f.sprite:
					t.parallel().tween_property(item,"modulate:a",0.,.42)
			t.tween_callback(f.anchor.hide if live else rig.hide)
			return
	t.tween_property(rig,"position",Vector3.ZERO,.29)
	t.parallel().tween_property(rig,"rotation:z",0.,.29)
	t.parallel().tween_property(hand,"rotation:z",.24 if f.kind==0 else 0.,.29)
	t.parallel().tween_property(f.sprite,"modulate",Color.WHITE,.2)

func flare(rig:Node3D,direction:float) -> void:
	var bolt := layer(rig,"ember_core",direction*72,110,5,50)
	var t := bolt.create_tween()
	t.tween_property(bolt,"position:x",direction*230,.4)
	t.parallel().tween_property(bolt,"rotation:z",TAU,.4)
	t.parallel().tween_property(bolt,"modulate:a",0.,.4)
	t.tween_callback(bolt.queue_free)

func toon() -> void:
	model = Actor.new()
	world.add_child(model)
	model.setup("Warrior")
	model.rotation.y = .32
	model.position = Vector3(240,-520,0)
	model.scale = Vector3.ONE*125.
	model.paint.shader = preload("toon.gdshader")
	var outline := ShaderMaterial.new()
	outline.shader = preload("outline.gdshader")
	model.paint.next_pass = outline

# A tapered double ribbon follows the angular sweep of the weapon.
func swing(rig:Node3D,side:float) -> void:
	var stroke := MeshInstance3D.new()
	rig.add_child(stroke)
	var mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.render_priority = 6
	for band in 2:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,mat)
		for j in 33:
			var u := float(j)/32.
			var a := lerpf(1.82,-.63,u)
			var dir := Vector3(side*cos(a),sin(a),0)
			for edge in 2:
				var ink := blade_trail if blade_trail.a>0 and hero_blade and rig.is_ancestor_of(hero_blade) else trail_color
				var tint := ink if edge==0 else ink.lightened(.55)
				tint.a = sin(PI*u)*(.16 if edge==0 else .9)
				mesh.surface_set_color(tint)
				mesh.surface_add_vertex(Vector3(61*side,68,6)+dir*(101.-band*14.+edge*(14.-band*9.)*sin(u*PI)))
		mesh.surface_end()
	stroke.mesh = mesh
	var t := stroke.create_tween()
	t.tween_property(mat,"albedo_color:a",0.,.3)
	t.tween_callback(stroke.queue_free)

# Project the illustrated arena onto a back wall and a receding floor.
# Both meet on the stair edge in the orthographic view.
func arena() -> void:
	var image := S.art("hall")
	var seam := 226.
	for i in 2:
		var y0 := 0. if i==0 else seam
		var y1 := seam if i==0 else 800.
		var mesh := ImmediateMesh.new()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_texture = image
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,mat)
		for y in [y0,y1]:
			for x in [0.,480.]:
				mesh.surface_set_uv(Vector2(x/480.,y/800.))
				mesh.surface_add_vertex(Vector3(x,-y,-345.+maxf(y-seam,0.)*.55))
		mesh.surface_end()
		var plane := MeshInstance3D.new()
		world.add_child(plane)
		plane.mesh = mesh
	var motes := CPUParticles3D.new()
	world.add_child(motes)
	motes.amount = 32
	motes.position = Vector3(240,-462,-95)
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(235,153,16)
	motes.lifetime = 3.2
	motes.direction = Vector3.UP
	motes.gravity = Vector3(0,5,0)
	motes.initial_velocity_min = 20
	motes.initial_velocity_max = 43
	motes.scale_amount_min = .32
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0,.42,1])
	ramp.colors = PackedColorArray([Color.TRANSPARENT,S.GOLD,Color.TRANSPARENT])
	motes.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2(3,5)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = paint
	motes.mesh = quad
