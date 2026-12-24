extends RefCounted

const ART := "res://ui/cartoon/art/enemies/"
const CartoonSkin = preload("res://ui/cartoon/skin.gd")
const ACTS := [
	["bonecrawler","flesh_hound","grave_hexer","venom_spider","broodmother"],
	["crypt_guard","grave_hexer","restless_specter","skeletal_reaper","bone_king"],
	["flame_imp","molten_golem","forge_guardian","fire_elemental","infernal_smith"],
	["frost_wolf","frozen_guard","ice_elemental","frost_mage","frozen_warlord"],
	["void_stalker","corrupted_knight","abyssal_caster","shadow_beast","abyssal_king"]
]
# Width in stage units, motion, effect, tint, legacy stage kind if applicable.
const ROWS := {
	"bonecrawler":[119,"quick","slash","ffbf68",1],
	"flesh_hound":[135,"quick","slash","ff6866",4],
	"grave_hexer":[116,"hover","ghost","71ffa8",3],
	"venom_spider":[112,"quick","venom","c1ff38"],
	"broodmother":[187,"heavy","venom","afff21",5],
	"crypt_guard":[130,"heavy","slash","95fcde",2],
	"restless_specter":[116,"hover","ghost","48ffdd"],
	"skeletal_reaper":[130,"quick","shadow","dc9aff"],
	"bone_king":[183,"heavy","ghost","55ffcf",2],
	"flame_imp":[103,"quick","fire","ff863a"],
	"molten_golem":[145,"heavy","impact","ff6831"],
	"forge_guardian":[137,"heavy","fire","ffb741"],
	"fire_elemental":[114,"hover","fire","ff962d"],
	"infernal_smith":[202,"heavy","impact","ff7628"],
	"frost_wolf":[135,"quick","slash","87efff"],
	"frozen_guard":[133,"heavy","ice","77e7ff"],
	"ice_elemental":[122,"hover","ice","57cfff"],
	"frost_mage":[121,"hover","frost","99faff"],
	"frozen_warlord":[199,"heavy","ice","74efff"],
	"void_stalker":[125,"quick","shadow","e17aff"],
	"corrupted_knight":[141,"heavy","shadow","ce68ff"],
	"abyssal_caster":[123,"hover","void","e751ff"],
	"shadow_beast":[140,"quick","shadow","c585ff"],
	"abyssal_king":[211,"heavy","void","ee6cff"]
}
const SHAPES := {"slash":"slash","shadow":"slash","ghost":"comet","fire":"comet",
	"venom":"splash","ice":"shards","impact":"shards","void":"rune","frost":"comet"}
static var textures := {}

static func art(key:String) -> Texture2D:
	if not textures.has(key):
		textures[key] = load(ART+key+(".webp" if ROWS.has(key) else ".svg"))
	return textures[key]

static func lookup(key:String) -> Dictionary:
	var id := key.to_lower().trim_prefix("the ").replace(" ","_")
	if not ROWS.has(id):
		return {}
	var row:Array = ROWS[id]
	var kind:int = row[4] if row.size()>4 else -1
	var boss := id in ["broodmother","bone_king","infernal_smith","frozen_warlord","abyssal_king"]
	var parts:Array = {1:["axe"],2:["axe"],3:["ember_core"]}.get(kind,[]).duplicate()
	if id=="bone_king":
		parts.append("crown")
	if row[1]=="hover":
		parts.append("rune")
	return {"id":id,"name":("The " if boss and kind<0 else "")+id.capitalize(),
		"body":CartoonSkin.art("actor"+str(kind)) if kind>=0 else art(id),
		"kind":kind,"attachments":parts,"width":row[0],"motion":row[1],
		"effect":row[2],"color":Color(row[3]),"boss_fx":"rune" if boss else ""}
