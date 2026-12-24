extends RefCounted

# Slots 0 and 3 share a budget. Alternating them adds variety without
# changing the physical/magic sequence of the original encounters.
const FRONT := ["standard","fast","magic","standard"]
const GUARD := ["heavy","magic","standard","heavy"]
const ACTS := [
	{"id":"cave","name":"Hollow Caverns","boss":"broodmother",
	"roster":["bonecrawler","flesh_hound","grave_hexer","venom_spider"],"profiles":FRONT,
	"attacks":["Crushing Mandibles","Venom Eruption"]},
	{"id":"crypt","name":"Forgotten Crypt","boss":"bone_king",
	"roster":["crypt_guard","grave_hexer","restless_specter","skeletal_reaper"],"profiles":GUARD,
	"attacks":["King's Judgment","Soul Drain"]},
	{"id":"forge","name":"The Molten Forge","boss":"infernal_smith",
	"roster":["molten_golem","flame_imp","fire_elemental","forge_guardian"],"profiles":FRONT,
	"attacks":["Anvil Strike","Furnace Blast"]},
	{"id":"frost","name":"Frostbound Citadel","boss":"frozen_warlord",
	"roster":["frozen_guard","frost_mage","ice_elemental","frost_wolf"],"profiles":GUARD,
	"attacks":["Glacial Cleave","Whiteout"]},
	{"id":"abyss","name":"The Abyss","boss":"abyssal_king",
	"roster":["corrupted_knight","void_stalker","abyssal_caster","shadow_beast"],"profiles":FRONT,
	"attacks":["Rift Blade","Void Collapse"]}
]

static func world(act: int) -> Dictionary:
	assert(act >= 1 and act <= ACTS.size())
	var data: Dictionary = ACTS[act-1].duplicate(true)
	data.act = act
	data.presentation = data.id
	data.music = data.id
	data.variants = [0,1,2,3]
	data.boss_arena = data.id + "_boss"
	return data

static func enemy_index(i:int, depth:int, act:int, kind:String) -> int:
	if kind=="elite": return i
	if act==1 and depth==1: return 2
	if ACTS[act-1].profiles == GUARD: return i
	return 0 if i==0 else (1 if depth<4 else 2)

static func enemy(act:int, depth:int, kind:String, i:int, variant:int) -> Dictionary:
	var data: Dictionary = ACTS[act-1]
	var slot := enemy_index(i,depth,act,kind)
	if slot==0 and depth>=2 and variant>=2:
		slot = 3
	var boss := kind=="boss"
	var id: String = data.boss if boss else data.roster[slot]
	var profile: String = "boss" if boss else data.profiles[slot]
	return {"id":id,"name":"The Abyssal King" if id=="abyssal_king" else id.capitalize(),
		"profile":profile,"magic":profile=="magic",
		"period":4.8 if profile=="magic" else (2.9 if profile=="fast" else 3.8)}

static func arena(run_seed:int, act:int, node:Dictionary) -> int:
	if node.type=="boss": return -1
	# Disjoint pairs on consecutive rows, with a seed-dependent rotation.
	var offset := hash([run_seed,act]) % 4
	return (offset + 2*int(node.row) + hash([run_seed,node.id])%2) % 4
