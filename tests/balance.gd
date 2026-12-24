extends SceneTree
# Fixed-step proxy. Use the same seed range and act count on the baseline.
const Game = preload("res://main.gd")
const N = 1000
var legacy = "legacy" in OS.get_cmdline_user_args()
var stats
var tiers
var earliest
var hp
var maximum
var damage
var armor
var interval
var gear
var money
var loot
var skill
var rows

func _initialize():
	for policy in ["rest","combat","elite","shop","skilled","average"]:
		stats = {"boss1":0,"boss2":0,"boss3":0,"boss4":0,"boss5":0,"elite":0,"won":0,"camp":0,"rest":0,"income":0,"healed":0}
		rows = {}
		tiers = [0,0,0,0,0]
		earliest = 99
		for i in N:
			run(policy,101+i)
		print(policy," ",stats," offers ",tiers," earliest act ",earliest)
		for key in rows:
			var r = rows[key]
			print(key," %d/%d HP %.1f DMG %.2f MAX %.1f gold %.1f" % [r[1],r[0],r[2]/r[0],r[3]/r[0],r[4]/r[0],r[5]/r[0]])
	quit()

func heal(value):
	stats.healed += min(maximum-hp,value)
	hp = min(maximum,hp+value)

func run(policy,s):
	seed(s)
	var map = Game.DungeonMap.new()
	loot = Game.Loot.new()
	loot.rng.seed = s
	hp = 100.
	maximum = 100.
	damage = 12.
	armor = 0.
	interval = .9
	gear = {}
	money = 0
	skill = false
	var wave = 0
	for act in range(1,6):
		map.generate(act,s*10+act)
		for row in 10:
			var options = map.available()
			var pick = options.pick_random()
			for id in options:
				var t = map.nodes[id].type
				if t==policy or (policy=="rest" and t=="campfire") or (policy=="shop" and t=="combat" and money<20):
					pick = id
					break
				if t=="treasure" or (t=="campfire" and hp<70):
					pick = id
			map.enter(pick)
			var kind = map.current_type()
			if not legacy:
				loot.row = row
				loot.act = act
			if kind=="campfire":
				stats.camp += 1
				if hp<maximum*(.55 if policy=="combat" else .85):
					stats.rest += 1
					heal(maximum*.3)
				else:
					damage += 3 if legacy else 1
			elif kind in ["treasure","shop"]:
				equipment(kind,act)
			elif kind!="event":
				wave += 1
				var elite = kind=="elite"
				var boss = kind=="boss"
				if elite: stats.elite += 1
				fight(wave,act,row,kind,.96 if policy=="skilled" else .77)
				var key = str(act)+"."+str(row)
				if not rows.has(key): rows[key] = [0,0,0.,0.,0.,0.]
				var r = rows[key]
				r[0]+=1
				r[1]+=int(hp>0)
				r[2]+=max(0,hp)
				r[3]+=damage
				r[4]+=maximum
				r[5]+=money
				if hp<=0: return
				if elite: stats.won += 1
				if boss: stats["boss"+str(act)] += 1
				var gold = 60 if boss else (35 if elite else 15)
				money += gold
				stats.income += gold
				var drop = boss or elite or randf()<.25
				if legacy or not drop:
					var offers = loot.boons(kind)
					var choice = offers[0]
					for b in offers:
						if b.id=="damage": choice = b
						if b.id=="heal" and hp<55:
							choice = b
							break
					match choice.id:
						"damage": damage += choice.value
						"health":
							maximum += choice.value
							heal(choice.value)
						"heal": heal(choice.value)
						"armor": armor = min(45 if legacy else 25,armor+choice.value)
				if drop: equipment(kind,act)
				if elite or (boss and (legacy or act>1)): skill = true

func equipment(kind,act):
	var bases = Game.GEAR.duplicate()
	bases.shuffle()
	var best = null
	var score = 0
	for base in bases.slice(0,3):
		var item = loot.item(base,kind,act)
		tiers[item.rarity]+=1
		var cost = 20+15*item.rarity if kind=="shop" else 0
		var old = gear.get(item.slot,{"damage":0,"health":0})
		var gain = (item.damage-old.damage)*5+item.health-old.health
		if gain>score and money>=cost:
			score = gain
			best = item
	if best:
		if best.rarity==4: earliest = min(earliest,act)
		if kind=="shop": money -= 20+15*best.rarity
		var old = gear.get(best.slot,{"damage":0,"health":0})
		damage += best.damage-old.damage
		maximum += best.health-old.health
		gear[best.slot] = best
		interval = best.get("speed",interval)

func fight(wave,act,row,kind,accuracy):
	var boss = kind=="boss"
	var elite = kind=="elite"
	var count = 1 if boss else (3 if elite else 1+wave%3)
	var life = (65.+wave*11)*(3 if boss else (1.35 if elite else 1.))
	var hit = 5+wave*1.3
	if not legacy:
		count = loot.count_for(kind,row,act)
		life = loot.life_for(kind,row,act)
		hit = loot.hit_for(kind,row,act)
	var enemies = []
	for i in count:
		var actor = Game.Worlds.enemy(act,row,kind,i,0)
		var magic = actor.magic
		var period = actor.period
		if legacy:
			var index = (i+wave-1)%3
			var profile = Game.Worlds.ACTS[act-1].profiles[index]
			magic = not boss and profile=="magic"
			period = 4.8 if magic else (2.9 if profile=="fast" else 3.8)
		enemies.append([life,4.5 if boss else (randf_range(1.9,3.8)+i*.45 if legacy else 3.+i*1.6),magic,period])
	var block = 0.
	var interrupt = 0.
	var attack = 1.09
	for tick in range(1,1500):
		var time = tick*.1
		if time>=attack:
			attack += interval
			enemies[0][0] -= damage*(1.18 if skill else 1.)*(1.35 if act>1 and time<8 else 1.)
		for e in enemies:
			if e[0]<=0 or time<e[1]: continue
			var magic = e[2]
			var loss = maximum*(.44 if magic else .52) if boss else hit*(1.55 if magic else 1.)
			if magic and time>=interrupt and randf()<accuracy:
				interrupt = time+7
				loss = 0
				e[0] -= damage
			elif not magic and time>=block and randf()<accuracy:
				block = time+9
			if not magic and block>time+5: loss *= .2
			hp -= loss*(1-armor*.01)
			if hp<=0: return
			if boss: e[2] = not magic
			e[1] += (4.8 if e[0]<life*.25 else 6.) if boss else e[3]
		enemies = enemies.filter(func(e): return e[0]>0)
		if enemies.is_empty(): return
