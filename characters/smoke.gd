extends SceneTree

const Actor = preload("../character_actor.gd")
var contacts := 0
var deaths := 0
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true

func _contact(actor) -> void:
	contacts += 1
	if actor.hero:
		var base: Vector3 = actor.to_local(actor.weapon.global_position)
		var axis: Vector3 = actor.global_basis.inverse()*actor.weapon.global_basis.y
		_check(absf(base.y-1.25)<.16,"hilt alignment")
		for distance in [1.1,1.6]:
			_check(absf(base.x+axis.x*(distance-base.z)/axis.z)<.25,"blade lateral reach")
			var scaled: float = distance/actor.scale.z
			var x: float = (base.x+axis.x*(scaled-base.z)/axis.z)*actor.scale.x
			_check(absf(x)<.245,"scaled blade alignment")
		var length := 1.26 if actor.grip=="cleaver" else 1.46
		_check((base.z+axis.z*length)*actor.scale.z>1.55,"boss surface reach")
		_check(axis.z>.90 and base.z<1.1 and base.z+axis.z*(1.26 if actor.grip=="cleaver" else 1.46)>1.6,"contact range")

func _run() -> void:
	var actors := []
	for id in ["Warrior","Skeleton","Guard","Necromancer","Flesh Hound","Bone King","Broodmother"]:
		var actor := Actor.new()
		root.add_child(actor)
		actor.setup(id)
		actors.append(actor)
		_check(actor.kind==Actor.KINDS[actors.size()-1],"legacy mapping")
		actor.position.z = 2 if actor.hero else -2.1
		actor.contact.connect(_contact.bind(actor))
		actor.death_finished.connect(func(): deaths+=1)
		actor.walk()
	await create_timer(.14).timeout
	for actor in actors:
		actor.run()
	await create_timer(.14).timeout
	_check(actors[0].pace>.65 and actors[0].cloth.lift>.12,"locomotion and cape follow")
	_check(actors[0].gear.cape[0].skin.get_bind_count()==4,"cape weights")
	_check(actors[0].sleeves[0].get_bone_count()==2,"elbow rig")
	for actor in actors:
		actor.idle()
		actor.attack()
	await create_timer(.15).timeout
	_check(contacts==0,"early contact")
	await create_timer(.10).timeout
	_check(contacts==6,"melee contacts")
	await create_timer(.55).timeout
	var knight = actors[0]
	knight.scale = Vector3(.84,1.14,.87)
	for slot in Actor.Gear.ITEMS:
		for id in Actor.Gear.ITEMS[slot]:
			_check(knight.equip(slot,id) and knight.gear[slot][0].mesh.get_surface_count()==1,"equip "+id)
			if slot=="weapon":
				knight.attack()
				await create_timer(.51).timeout
		_check(knight.equip(slot,""),"unequip")
	_check(contacts==9,"weapon variants")
	_check(not knight.equip("weapon","invalid"),"invalid gear")
	for actor in actors:
		_check(actor.rig.position.is_zero_approx(),"returned to origin")
		actor.cast()
	await create_timer(.79).timeout
	for actor in actors:
		actor.hit()
	await create_timer(.12).timeout
	for actor in actors:
		actor.die()
		actor.die()
	await create_timer(3.2).timeout
	_check(deaths==7,"death count")
	for actor in actors:
		_check(not actor.visible,"hidden after death")
	print("FAIL" if failed else "PASS character smoke")
	quit(1 if failed else 0)
