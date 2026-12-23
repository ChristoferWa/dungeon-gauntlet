extends RefCounted
const PARTS = ["base","helmet","shoulders","chest","cape","shield","sword","axe","polearm"]
static var textures := {}

static func texture(part:String, rank:int) -> Texture2D:
	var key := PARTS.find(part)*6+rank+1
	if not textures.has(key):
		var tile := AtlasTexture.new()
		tile.atlas = preload("art/warrior.png")
		tile.filter_clip = true
		tile.region = Rect2(key%6*256,key/6*256,256,256)
		textures[key] = tile
	return textures[key]
