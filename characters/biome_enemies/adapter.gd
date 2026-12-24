extends RefCounted
const Catalog = preload("catalog.gd")

static func overlay(parent:Node3D, key:String, width:float, at:Vector3, tint:Color) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = Catalog.art(key)
	sprite.pixel_size = width / sprite.texture.get_width()
	sprite.position = at
	sprite.render_priority = int(at.z)
	sprite.modulate = tint
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	parent.add_child(sprite)
	return sprite

static func attach(stage, key:String, feet:Vector2, width := 0.0) -> Dictionary:
	var p := Catalog.lookup(key)
	if p.is_empty():
		return {}
	# Stage kind 4 supplies a bare torso with no legacy hand item.
	var kind:int = p.kind if p.kind>=0 else 4
	var f:Dictionary = stage.fighter(kind,feet.x,feet.y,width if width>0 else p.width)
	f.profile = p
	var body:Sprite3D = f.sprite
	body.texture = p.body
	body.pixel_size = 160.0/body.texture.get_width()
	var height := body.texture.get_height()*body.pixel_size
	body.position.y = height*.49
	if "crown" in p.attachments:
		overlay(f.torso,"crown",62,Vector3(-6,height*.94,4),Color.WHITE)
	if p.boss_fx!="" or "rune" in p.attachments:
		var halo := overlay(f.torso,"rune",168 if p.boss_fx!="" else 132,Vector3(0,height*.66,-1),Color(p.color,.48))
		f.halo = halo
		var spin := halo.create_tween().set_loops()
		spin.tween_property(halo,"rotation:z",TAU,12.).from(0.)
	if p.motion=="hover":
		f.kind = 3
	f.cue = overlay(f.rig,"rune",42,Vector3(-82,78,7),p.color)
	f.cue.hide()
	f.fx = overlay(f.anchor,Catalog.SHAPES[p.effect],100,Vector3(-85,64,6),p.color)
	f.fx.hide()
	return f

# Called instead of stage.animate for catalog fighters only.
static func play(stage, f:Dictionary, move:String, duration := .6, target := Vector2(-190,64)) -> void:
	if f.dead:
		return
	if move=="hit" and f.action and f.action.is_running():
		f.sprite.modulate = Color(2,.42,.44)
		f.sprite.create_tween().tween_property(f.sprite,"modulate",Color.WHITE,.18)
		return
	for node in [f.fx,f.cue]:
		node.hide()
	if move not in ["attack","cast"]:
		stage.animate(stage.fighters.find(f),move)
		if f.has("halo"):
			f.halo.modulate.a = .48
		return
	if f.action:
		f.action.kill()
	var rig:Node3D = f.rig
	var cue:Sprite3D = f.cue
	var fx:Sprite3D = f.fx
	var p:Dictionary = f.profile
	var magic := move=="cast"
	var heavy:bool = p.motion=="heavy"
	var wind := duration*(.55 if magic else (.44 if heavy else .28))
	var strike := duration*.2
	var rest := duration-wind-strike
	rig.position = Vector3.ZERO
	rig.rotation.z = 0
	f.sprite.modulate = Color.WHITE
	cue.texture = Catalog.art("rune" if magic else "slash")
	cue.pixel_size = 44./cue.texture.get_width()
	cue.scale = Vector3.ONE*.35
	cue.rotation.z = 0
	cue.show()
	var ground:bool = p.effect in ["impact","ice","venom"]
	var size:float = rig.scale.x
	var shape:String = "slash" if not magic and p.id=="abyssal_king" else Catalog.SHAPES[p.effect]
	fx.texture = Catalog.art(shape)
	fx.pixel_size = 92.*size/fx.texture.get_width()
	fx.position = Vector3(-85*size,(18 if ground else 64)*size,6)
	fx.scale = Vector3.ONE*.35
	fx.modulate.a = 1.
	var t := rig.create_tween().set_trans(Tween.TRANS_SINE)
	f.action = t
	t.tween_property(rig,"position",Vector3(14,12 if magic else 0,0),wind)
	t.parallel().tween_property(rig,"rotation:z",-.14,wind)
	t.parallel().tween_property(f.hand,"rotation:z",-.85,wind)
	t.parallel().tween_property(cue,"scale",Vector3.ONE,wind)
	t.parallel().tween_property(cue,"rotation:z",PI if magic else -.45,wind)
	t.tween_callback(cue.hide)
	t.tween_callback(fx.show)
	t.tween_property(rig,"position:x",-8 if magic else (-24 if heavy else -42),strike)
	t.parallel().tween_property(rig,"rotation:z",.14,strike)
	t.parallel().tween_property(f.hand,"rotation:z",1.,strike)
	t.parallel().tween_property(fx,"scale",Vector3.ONE*(1.25 if p.boss_fx!="" else .88),strike)
	if magic and not ground:
		t.parallel().tween_property(fx,"position",Vector3(target.x,target.y,6),strike)
	t.tween_property(fx,"modulate:a",0.,rest)
	t.parallel().tween_property(rig,"position",Vector3.ZERO,rest)
	t.parallel().tween_property(rig,"rotation:z",0.,rest)
	t.parallel().tween_property(f.hand,"rotation:z",0.,rest)
	t.tween_callback(fx.hide)
