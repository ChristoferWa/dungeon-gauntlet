extends RefCounted

const CATALOG := [
	{"id":"bloodstone","name":"Bloodstone","description":"Heal 2 HP after every defeated enemy.","rarity":1},
	{"id":"hourglass","name":"Hourglass of War","description":"Start combat with at least 25 Rage.","rarity":1},
	{"id":"fortune","name":"Fortune's Coin","description":"Gain 25% more gold from victories.","rarity":1},
	{"id":"dragon_eye","name":"Dragon's Eye","description":"15% chance to upgrade the rarity of eligible rolls through Epic.","rarity":2},
	{"id":"iron_heart","name":"Iron Heart","description":"Reduce all incoming damage by 10%.","rarity":2},
	{"id":"execution_seal","name":"Executioner's Seal","description":"Deal 20% more damage to enemies below 30% HP.","rarity":2},
	{"id":"warding_rune","name":"Warding Rune","description":"Gain 5 Rage whenever you block an attack.","rarity":1},
	{"id":"broken_crown","name":"Broken Crown","description":"Heal 15% of maximum HP after defeating a boss.","rarity":2},
	{"id":"ember_core","name":"Ember Core","description":"Generate 2 extra Rage per automatic attack.","rarity":2},
	{"id":"war_banner","name":"War Banner","description":"Deal 10% more damage against elites and bosses.","rarity":2},
	{"id":"phoenix_feather","name":"Phoenix Feather","description":"Once per run, survive fatal damage with 25% HP.","rarity":3},
	{"id":"ancient_fang","name":"Ancient Fang","description":"Heal for 2% of damage dealt, up to 5 HP per fight.","rarity":3}
]

static func offers(owned: Array[String], count: int = 3) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for relic in CATALOG:
		if not owned.has(relic.id):
			pool.append(relic.duplicate(true))
	pool.shuffle()
	return pool.slice(0,mini(count,pool.size()))

static func find_relic(id: String) -> Dictionary:
	for relic in CATALOG:
		if relic.id==id:
			return relic.duplicate(true)
	return {}
