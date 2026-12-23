extends RefCounted

const NAMES := ["Common","Uncommon","Rare","Epic","Legendary"]
const COLORS := ["#aaaaaa","#4bd05a","#509dff","#bc72ef","#ff9c36"]
const WEIGHTS := {
	"combat":[50,30,14,5,1],
	"elite":[20,35,30,12,3],
	"boss":[0,15,45,32,8],
	"treasure":[35,35,22,7,1],
	"shop":[40,35,18,6,1]
}
const BOONS := [
	{"id":"damage","name":"Battle Strength","base":2.0},
	{"id":"health","name":"Vitality","base":6.0},
	{"id":"heal","name":"Restoration","base":10.0},
	{"id":"rage","name":"Fury","base":1.0},
	{"id":"cooldown","name":"Quick Reflexes","base":2.0},
	{"id":"armor","name":"Iron Skin","base":2.0}
]
const MULTIPLIERS := [1.0,1.7,2.5,3.8,5.5]
const FAMILIES := ["Sword","Axe","Polearm"]
const AFFIXES := ["Cleave","Execute","Pummel","Slam","Wrath","Whirlwind","Block"]
var rng := RandomNumberGenerator.new()
var rarity_bonus := 0.0

func _init() -> void:
	rng.randomize()

func rarity(source: String) -> int:
	var weights: Array = WEIGHTS.get(source,WEIGHTS.combat)
	var roll := rng.randi_range(1,100)
	for i in range(weights.size()):
		roll -= int(weights[i])
		if roll <= 0:
			return mini(4,i+1) if i<4 and rng.randf()<rarity_bonus else i
	return 0

func boons(source: String) -> Array[Dictionary]:
	var pool: Array = BOONS.duplicate()
	var result: Array[Dictionary] = []
	for i in range(3):
		var base: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
		var tier := rarity(source)
		var value := maxi(1,roundi(float(base.base)*float(MULTIPLIERS[tier])*rng.randf_range(.85,1.15)))
		result.append({"id":base.id,"name":base.name,"rarity":tier,"value":value})
	return result

func item(base: Dictionary, source: String, act: int) -> Dictionary:
	var result := base.duplicate(true)
	var tier := rarity(source)
	result.rarity = tier
	var scale_factor := float(MULTIPLIERS[tier])*pow(1.22,maxi(0,act-1))
	result.damage = roundi(float(base.damage)*scale_factor*rng.randf_range(.85,1.15))
	result.health = roundi(float(base.health)*scale_factor*rng.randf_range(.85,1.15))
	result.affixes = {}
	if result.slot == "weapon":
		result.family = FAMILIES[rng.randi_range(0,FAMILIES.size()-1)]
		var family_index: int = FAMILIES.find(result.family)
		var models: Array = [["dawn","eclipse","flamefang"],["cleaver","deathbringer","worldbreaker"],["spear","glaive","eye_of_the_storm"]][family_index]
		result.id = models[rng.randi_range(0,models.size()-1)]
		result.name = str(result.id).replace("_"," ").capitalize()
		result.speed = [0.9,1.25,1.1][family_index]
		result.damage = roundi(float(result.damage)*[1.0,1.35,1.15][family_index])
		var pool: Array = AFFIXES.duplicate()
		for i in range(mini(tier,3)):
			var key: String = pool.pop_at(rng.randi_range(0,pool.size()-1))
			result.affixes[key] = rng.randi_range(4+3*tier,8+5*tier)
	if tier==4:
		if result.slot=="weapon":
			match result.family:
				"Sword":
					result.name = "Bloodrage"
					result.id = "bloodrage"
					result.legendary = "bloodrage"
					result.affixes["Wrath"] = 25
				"Axe":
					result.name = "Worldbreaker"
					result.id = "worldbreaker"
					result.legendary = "worldbreaker"
					result.affixes["Whirlwind"] = 30
				"Polearm":
					result.name = "Eye of the Storm"
					result.id = "eye_of_the_storm"
					result.legendary = "storm"
					result.affixes["Whirlwind"] = 30
		elif result.slot=="helmet":
			result.name = "Spellbreaker's Crown"
			result.legendary = "spellbreaker"
		elif result.slot=="shoulders":
			result.name = "Pauldrons of Endless Rage"
			result.legendary = "endless_rage"
	return result
