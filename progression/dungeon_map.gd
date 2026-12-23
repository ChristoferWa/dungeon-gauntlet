extends RefCounted

const ROWS := 10
const ROUTES = [
	["combat","combat","combat"],
	["combat","event","combat"],
	["shop","combat","treasure"],
	["elite","combat","shop"],
	["combat","event","campfire"],
	["treasure","combat","elite"],
	["shop","elite","combat"],
	["combat","event","shop"],
	["elite","combat","campfire"],
	["boss"]
]
var nodes: Array[Dictionary] = []
var current_id := -1
var visited: Array[int] = []
var act := 1
var rng := RandomNumberGenerator.new()

func generate(act_number: int, run_seed: int) -> void:
	act = act_number
	rng.seed = hash([run_seed,act])
	nodes.clear()
	visited.clear()
	current_id = -1
	var rows: Array = []
	# Mirror linked groups together to preserve the price of reaching a
	# shop before an elite or choosing recovery over the final elite.
	var routes := ROUTES.duplicate(true)
	for group in [[2,3,4,5,6],[7,8]]:
		if rng.randf()<.5:
			for row in group:
				routes[row].reverse()
	# Occasionally move a mystery event off the central path.
	if rng.randf()<.5:
		var side := 0 if routes[7][0]=="combat" else 2
		routes[7][side] = "event"
		routes[7][1] = "combat"
	if rng.randf()<.25:
		routes[2].reverse()
	for row in range(ROWS):
		var ids: Array[int] = []
		var width := 1 if row == ROWS-1 else 3
		for lane in range(width):
			var kind: String = routes[row][lane]
			var id := nodes.size()
			nodes.append({"id":id,"row":row,"lane":lane,"type":kind,"next":[]})
			ids.append(id)
		rows.append(ids)
	for row in range(ROWS-1):
		var previous: Array = rows[row]
		var following: Array = rows[row+1]
		for lane in range(previous.size()):
			var links: Array = nodes[previous[lane]].next
			links.append(following[mini(lane,following.size()-1)])
			if following.size()>1:
				var adjacent := lane+(-1 if lane==2 else 1)
				if lane==1:
					# Usually keep a safe side branch beside the middle lane.
					var left: bool = nodes[following[0]].type=="elite"
					var right: bool = nodes[following[2]].type=="elite"
					if left==right or rng.randf()<.10:
						adjacent = 0 if rng.randf()<.5 else 2
					elif right:
						adjacent = 0
				links.append(following[adjacent])

func available() -> Array:
	if current_id < 0:
		return [0,1,2]
	return nodes[current_id].next.duplicate()

func enter(id: int) -> bool:
	if not available().has(id):
		return false
	current_id = id
	visited.append(id)
	return true

func current_type() -> String:
	return "entrance" if current_id<0 else str(nodes[current_id].type)

func snapshot() -> Dictionary:
	return {"act":act,"nodes":nodes.duplicate(true),"current_id":current_id,"visited":visited.duplicate(),"available":available()}
