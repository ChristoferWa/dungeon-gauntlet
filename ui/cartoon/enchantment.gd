extends Node3D
# Small sprites in the same space as the equipment. No emitters or per-frame allocations.
const Art = preload("warrior.gd")
const CENTERS = {
	"helmet":Vector2(105,25),"shield":Vector2(80,77),"chest":Vector2(95,85),
	"shoulders":Vector2(49,70),"cape":Vector2(23,52),"weapon":Vector2(106,54)
}
var id:String
var tint:Color
var phase := 0.
var flash := 0.
var legendary:bool
var marks:Array[Sprite3D] = []

func attach(parent:Sprite3D,slot:String,design:String,width:float) -> void:
	parent.add_child(self)
	id = design
	tint = Color(Art.Designs.COLORS[id])
	legendary = Art.Designs.catalog()[id].rarity==4
	var center:Vector2 = CENTERS[slot]
	if id=="sword_bloodrage": center = Vector2(82,78)
	if id=="polearm_storm": center = Vector2(108,52)
	if id=="shoulders_royal": center = Vector2(51,72)
	if id=="shield_dragonhide": center = Vector2(80,61)
	if id=="helmet_skull": center = Vector2(93,24)
	if id=="cape_shadow": center = Vector2(23,60)
	if id=="sword_soulreaver": center = Vector2(53,107)
	if id=="sword_dawnbringer": center = Vector2(57,103)
	position = Vector3(center.x-80.,80.-center.y,1.)*width/160.
	for i in (4 if legendary else 1):
		var star := Sprite3D.new()
		add_child(star)
		star.texture = Art.tile(76 if legendary and i==0 else 75)
		star.pixel_size = (20. if i==0 else 6.)/Art.TILE
		star.render_priority = 7
		star.modulate = tint
		marks.append(star)
	phase = float(Art.Designs.catalog()[id].tile)

func _process(dt:float) -> void:
	if not is_visible_in_tree(): return
	phase += dt
	flash = maxf(0.,flash-dt)
	var pulse := .5+.5*sin(phase*4.)
	var strength:float = get_parent().modulate.a
	marks[0].modulate.a = strength*minf(1.,.22+.48*pulse+flash)
	marks[0].scale = Vector3.ONE*(.64+.34*pulse+flash)
	marks[0].rotation.z = .3*sin(phase*3.)
	for i in range(1,marks.size()):
		var t := fposmod(phase*.8+i/3.,1.)
		var x := sin(i*14.+phase*2.)*12.
		var y := 27.*t-5.
		if id=="polearm_storm":
			x = sin(floor(phase*13.)+i)*11.
			marks[i].scale = Vector3(.6,2.,1.)
		elif id in ["helmet_spellbreaker","shield_reprisal","chest_celestial"]:
			x = cos(TAU*t)*17.
			y = sin(TAU*t)*13.
		marks[i].position = Vector3(x,y,0.)
		marks[i].modulate.a = strength*sin(t*PI)*(.76+flash)
