extends RefCounted
# Rows group the five tiers in order. Entry names are display labels, keys are permanent.
const GROUPS = {
	"sword":[["worn_iron","longsword"],["knight","crescent"],["runic","frostbite"],["emberblade","soulreaver","dawnbringer"],["bloodrage"]],
	"axe":[["hatchet","battleaxe"],["twins","executioner"],["frostcleaver","skullsplitter"],["infernal"],["worldbreaker"]],
	"polearm":[["wood","pike"],["halberd","glaive"],["partisan","soulpiercer"],["dragonfang"],["storm"]],
	"shield":[["buckler","planks"],["round","kite"],["tower","lion"],["bone","runic","dragonhide"],["reprisal"]],
	"helmet":[["hood","iron"],["open","knight"],["horns","wings"],["skull"],["spellbreaker"]],
	"shoulders":[["hide","iron"],["steel","layered"],["spikes","bone"],["royal"],["rage"]],
	"chest":[["vest","reinforced"],["mail","iron"],["knight","royal"],["runic"],["celestial"]],
	"cape":[["torn","cloth"],["battle"],["royal"],["shadow"],["quickstep"]]
}
const TITLES = [
	"Worn Iron Sword","Steel Longsword","Knight's Broadsword","Crescent Blade","Runic Greatsword","Frostbite","Emberblade","Soulreaver","Dawnbringer","Bloodrage",
	"Rusted Hatchet","Iron Battleaxe","Twin Moon Axe","Executioner's Axe","Frostcleaver","Skullsplitter","Infernal Reaver","Worldbreaker",
	"Wooden Spear","Iron Pike","Halberd","Crescent Glaive","Royal Partisan","Soulpiercer","Dragonfang","Eye of the Storm",
	"Wooden Buckler","Plank Shield","Rivet Roundshield","Iron Kite","Knight's Tower","Lioncrest","Boneguard","Runic Bulwark","Dragonhide","Reprisal",
	"Leather Hood","Iron Cap","Sentry Helm","Knight's Helm","Horned Helm","Winged Helm","Dreadskull","Spellbreaker's Crown",
	"Leather Guards","Iron Plates","Steel Pauldrons","Layered Guards","Spineguards","Bone Mantle","Royal Pauldrons","Pauldrons of Endless Rage",
	"Leather Vest","Brigandine","Chainmail","Iron Breastplate","Knight's Plate","Royal Harness","Runic Cuirass","Last Stand",
	"Traveler's Rags","Trail Cape","Battle Cloak","Royal Embroidery","Shadowweave","Quickstep"
]
const COLORS = {
	"sword_emberblade":"ff691d","sword_soulreaver":"be60ff","sword_dawnbringer":"ffde62","sword_bloodrage":"ff1641",
	"axe_infernal":"ff4821","axe_worldbreaker":"ff8a15","polearm_dragonfang":"93ff3c","polearm_storm":"47deff",
	"shield_bone":"7bffb5","shield_runic":"59cfff","shield_dragonhide":"9dff53","shield_reprisal":"ffbe41",
	"helmet_skull":"8affca","helmet_spellbreaker":"69edff","shoulders_royal":"ffcd4a","shoulders_rage":"ff571a",
	"chest_runic":"d969ff","chest_celestial":"fff38d","cape_shadow":"ab61ff","cape_quickstep":"38fffa"
}
static var entries := {}

static func catalog() -> Dictionary:
	if entries.is_empty():
		for group in GROUPS:
			for rank in 5:
				for key in GROUPS[group][rank]:
					var id:String = group+"_"+key
					var index := entries.size()
					entries[id] = {"tile":index,"group":group,"rarity":rank,"name":TITLES[index]}
	return entries

static func group_of(item:Dictionary) -> String:
	return str(item.get("family",item.slot)).to_lower()

static func assign_design(item:Dictionary, roll:int) -> void:
	var group := group_of(item)
	var choices:Array = GROUPS[group][item.rarity]
	var id:String = group+"_"+choices[posmod(roll,choices.size())]
	item.visual_id = id
	item.icon_id = id
	item.effect_id = id if COLORS.has(id) else ""
	item.name = catalog()[id].name

static func valid(item:Dictionary) -> bool:
	var data:Dictionary = catalog().get(item.get("visual_id",""),{})
	return not data.is_empty() and data.group==group_of(item) and data.rarity==item.rarity
