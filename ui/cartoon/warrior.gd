extends RefCounted
const Designs = preload("res://equipment/designs.gd")
const ATLAS = preload("art/warrior.png")
const TILE = 224
const START = {"weapon":"sword_worn_iron","shield":"shield_buckler"}
const ICON_RECTS = {
	"helmet":Rect2(18,0,140,83),"shoulders":Rect2(1,28,88,78),
	"cape":Rect2(0,4,94,152),"chest":Rect2(48,58,82,76)
}
static var textures := {}

static func tile(index:int, crop:=Rect2(0,0,160,160)) -> Texture2D:
	var key := Vector2i(index,int(crop.size.x))
	if not textures.has(key):
		var slice := AtlasTexture.new()
		slice.atlas = ATLAS
		slice.filter_clip = true
		var cell := Vector2(index%9,index/9)*TILE
		slice.region = Rect2(cell+crop.position*TILE/160.,crop.size*TILE/160.)
		textures[key] = slice
	return textures[key]

static func icon(id:String) -> Texture2D:
	var data:Dictionary = Designs.catalog()[id]
	return tile(data.tile,ICON_RECTS.get(data.group,Rect2(0,0,160,160)))

static func resolve(item:Dictionary) -> String:
	if item.has("visual_id"): return item.visual_id
	# Compatibility with old preview dictionaries without modifying the inspected item.
	var copy := item.duplicate()
	Designs.assign_design(copy,0)
	return copy.visual_id

static func layer(id:String, far_side:bool) -> Texture2D:
	var index:int = Designs.catalog()[id].tile
	return tile(index+22 if far_side else index)

static func width(id:String) -> float:
	var data:Dictionary = Designs.catalog()[id]
	match data.group:
		"sword": return 95.+data.rarity*5.
		"axe": return 105.+data.rarity*4.
		"polearm": return 126.+data.rarity*2.
		"shield": return [54.,62.,66.,70.,78.,73.,72.,76.,74.,80.][data.tile-26]
	return 160.
