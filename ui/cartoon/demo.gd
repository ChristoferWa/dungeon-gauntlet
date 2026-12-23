extends RefCounted
const EFFECTS := {"bloodrage":"Wrath kills extend duration","worldbreaker":"Whirlwind deals extra fire damage","storm":"Whirlwind interrupts casts","spellbreaker":"Interrupt resets Slam","endless_rage":"Ultimate resets other skills"}
const WORN := {
	"weapon":{"slot":"weapon","name":"Sunblade","family":"Sword","rarity":2,"damage":33,"speed":.9,"health":12,"affixes":{"Cleave":16}},
	"shoulders":{"slot":"shoulders","name":"Skyguard","rarity":1,"health":14},
	"helmet":{"slot":"helmet","name":"Winged helm","rarity":3,"health":22},
	"chest":{"slot":"chest","name":"Steel plate","rarity":2,"health":20},
	"shield":{"slot":"shield","name":"Sun ward","rarity":3,"health":25},
	"cape":{"slot":"cape","name":"Ember cloak","rarity":1,"health":13}}
const NEW := {"id":"worldbreaker","slot":"weapon","name":"Worldbreaker","family":"Axe","rarity":4,"damage":48,"health":6,"speed":1.25,"affixes":{"Cleave":11,"Whirlwind":30,"Pummel":8},"legendary":"worldbreaker"}
const OFFERS := [
	{"id":"damage","name":"Battle Strength","rarity":2,"value":4,"effect":"Attack damage"},
	{"id":"health","name":"Vitality","rarity":4,"value":32,"effect":"Maximum health"},
	{"id":"cooldown","name":"Quick Reflexes","rarity":3,"value":8,"effect":"Faster recovery"}]
const IDS := ["block","pummel","cleave","execute","slam","wrath","whirlwind","blood_strike","thunder_clap"]
const NAMES := ["Shield Block","Pummel","Cleave","Execute","Shield Slam","Wrath","Whirlwind","Blood Strike","Thunder Clap"]
const CAST := ["Sunward","Rattlejack","Iron Revenant","Gravecaller"]

static func backpack() -> Array:
	var bag := [NEW]
	var loot := preload("../../progression/loot.gd").new()
	loot.rng.seed = 129
	for i in 12:
		var base:Dictionary = WORN.values()[[0,2,4,5,0,1,3][i%7]].duplicate(true)
		base.damage = base.get("damage",0)
		bag.append(loot.item(base,"elite",1))
	return bag
