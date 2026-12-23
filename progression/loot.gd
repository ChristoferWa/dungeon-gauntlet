extends RefCounted

const NAMES := ["Common","Uncommon","Rare","Epic","Legendary"]
const COLORS := ["#aaaaaa","#4bd05a","#509dff","#bc72ef","#ff9c36"]
# Columns follow NAMES. Shops and chests use the normal row.
const EARLY = [75,25,0,0,0]
const TABLES = [
	{"combat":[45,40,15,0,0],"elite":[25,45,27,3,0],"boss":[0,25,60,15,0]},
	{"combat":[25,45,27,3,0],"elite":[10,35,45,9,1],"boss":[0,10,55,32,3]},
	{"combat":[15,40,36,9,0],"elite":[6,25,49,17,3],"boss":[0,6,46,42,6]},
	{"combat":[10,30,44,16,0],"elite":[4,18,47,26,5],"boss":[0,4,36,51,9]}
]
const GEAR = [
	{"slot":"weapon","id":"dawn","name":"Sword","damage":1,"health":0},
	{"slot":"helmet","id":"barbute","name":"Iron Helm","damage":0,"health":5},
	{"slot":"shoulders","id":"spikes","name":"Vanguard","damage":1,"health":0},
	{"slot":"chest","id":"cuirass","name":"Breastplate","damage":0,"health":9},
	{"slot":"shield","id":"kite","name":"Oak Guard","damage":0,"health":4},
	{"slot":"cape","id":"crimson","name":"Windcloak","damage":0,"health":3}
]
const TRAITS = {"helmet":"Pummel","shoulders":"Cleave","shield":"Block","cape":"Slam","chest":"Execute"}
var act := 1
var row := 0

static func count_for(kind:String, depth:int, chapter:int) -> int:
	if kind=="boss": return 1
	if kind=="elite": return 3
	return 1 if chapter==1 and depth<2 else 2

static func enemy_index(i:int, depth:int, chapter:int, kind:String) -> int:
	if kind=="elite": return i
	if chapter==1 and depth==1: return 2
	if chapter%2==0: return i
	return 0 if i==0 else (1 if depth<4 else 2)

static func life_for(kind:String, depth:int, chapter:int) -> float:
	var scale := 1.+.17*(chapter-1)
	if kind=="boss": return 360.*scale
	return (50.+depth*4.)*scale*(1.08 if kind=="elite" else 1.)

static func hit_for(kind:String, depth:int, chapter:int) -> float:
	return (5.+depth*.48+(chapter-1)*1.25)*(1.12 if kind=="elite" else 1.)

const BOONS := [
	{"id":"damage","name":"Battle Strength","base":1.0},
	{"id":"health","name":"Vitality","base":6.0},
	{"id":"heal","name":"Restoration","base":10.0},
	{"id":"rage","name":"Fury","base":1.0},
	{"id":"cooldown","name":"Quick Reflexes","base":2.0},
	{"id":"armor","name":"Iron Skin","base":2.0}
]
const MULTIPLIERS := [1.0,1.3,1.7,2.2,2.2]
const FAMILIES := ["Sword","Axe","Polearm"]
const AFFIXES := ["Cleave","Execute","Pummel","Slam","Wrath","Whirlwind","Block"]
var rng := RandomNumberGenerator.new()
var rarity_bonus := 0.0

func _init() -> void:
	rng.randomize()

func rarity(source:String, chapter:int = act, boon:bool = false) -> int:
	var table: Dictionary = TABLES[clampi(chapter-1,0,TABLES.size()-1)]
	var weights: Array = table.get(source,table.combat)
	if chapter==1 and row<3 and source not in ["elite","boss"]:
		weights = EARLY
	if boon:
		weights = EARLY if chapter==1 else [45,40,15,0,0]
	var roll := rng.randi_range(1,100)
	for i in weights.size():
		roll -= weights[i]
		if roll<=0:
			if i<3 and weights[i+1]>0 and rng.randf()<rarity_bonus:
				return i+1
			return i
	return 0

func boons(source: String) -> Array[Dictionary]:
	var pool: Array = BOONS.duplicate()
	var result: Array[Dictionary] = []
	for i in range(3):
		var base: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
		var tier := rarity(source,act,true)
		var value := maxi(1,roundi(float(base.base)*float(MULTIPLIERS[tier])*rng.randf_range(.85,1.15)))
		result.append({"id":base.id,"name":base.name,"rarity":tier,"value":value})
	return result

func item(base: Dictionary, source: String, chapter: int) -> Dictionary:
	var result := base.duplicate(true)
	var tier := rarity(source,chapter)
	result.rarity = tier
	var scale_factor := float(MULTIPLIERS[tier])
	result.damage = roundi(float(base.damage)*scale_factor*rng.randf_range(.85,1.15))
	result.health = roundi(float(base.health)*scale_factor*rng.randf_range(.85,1.15))
	result.affixes = {}
	if result.slot!="weapon":
		result.affixes[TRAITS[result.slot]] = 4+2*tier
		if result.slot=="shoulders": result.damage = 1
	if result.slot == "weapon":
		result.family = FAMILIES[rng.randi_range(0,FAMILIES.size()-1)]
		var family_index: int = FAMILIES.find(result.family)
		var models: Array = [["dawn","eclipse","flamefang"],["cleaver","deathbringer","worldbreaker"],["spear","glaive","eye_of_the_storm"]][family_index]
		result.id = models[rng.randi_range(0,models.size()-1)]
		result.name = str(result.id).replace("_"," ").capitalize()
		result.speed = [0.9,1.02,.96][family_index]
		result.damage = [1,1,2,3,3][tier]+[0,2,1][family_index]
		var pool: Array = AFFIXES.duplicate()
		for i in range(mini(tier+1,2)):
			var key: String = pool.pop_at(rng.randi_range(0,pool.size()-1))
			result.affixes[key] = rng.randi_range(3+tier,6+2*tier)
	if tier==4:
		if result.slot=="weapon":
			match result.family:
				"Sword":
					result.name = "Bloodrage"
					result.id = "bloodrage"
					result.legendary = "bloodrage"
					result.affixes["Wrath"] = 12
				"Axe":
					result.name = "Worldbreaker"
					result.id = "worldbreaker"
					result.legendary = "worldbreaker"
					result.affixes["Whirlwind"] = 12
				"Polearm":
					result.name = "Eye of the Storm"
					result.id = "eye_of_the_storm"
					result.legendary = "storm"
					result.affixes["Whirlwind"] = 12
		elif result.slot=="helmet":
			result.name = "Spellbreaker's Crown"
			result.legendary = "spellbreaker"
		elif result.slot=="shoulders":
			result.name = "Pauldrons of Endless Rage"
			result.legendary = "endless_rage"
		else:
			result.legendary = {"chest":"bulwark","shield":"riposte","cape":"tempo"}[result.slot]
			result.name = {"chest":"Last Stand","shield":"Reprisal","cape":"Quickstep"}[result.slot]
	return result
