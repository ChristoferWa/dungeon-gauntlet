extends SceneTree
var failures := 0
var events := []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,what: String) -> void:
	if not ok:
		failures += 1
		push_error(what)

func click(target: Control) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = target.get_global_rect().get_center()
		event.pressed = down
		root.push_input(event,true)

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	var p := preload("preview.tscn").instantiate()
	root.add_child(p)
	for id in p.PAGES:
		p.show_page(id)
		await process_frame
		await process_frame
		match id:
			"abilities":
				var bar
				for node in p.content.get_children():
					if node is HFlowContainer:
						bar = node
				check(bar.slots.keys()==["block","pummel"],"start loadout")
				bar.requested.connect(events.append)
				bar.set_loadout([{"id":"execute","locked":true},{"id":"wrath"}])
				await process_frame
				await process_frame
				var b = bar.slots.execute
				click(b)
				b.set_locked(false)
				b.update_state(5,5,0,false)
				click(b)
				check(events.is_empty() and b.counter.text=="5","cooldown or lock")
				b.update_state(0,5,0,false)
				click(b)
				check(events==["execute"],"dynamic ability click")
			"map":
				for node in p.content.get_children():
					if node is ScrollContainer:
						node.destination_requested.connect(events.append)
						click(node.nodes["3"])
						click(node.nodes["5"])
						check(events==["execute","5"],"map availability")
			"armory":
				var hero = p.effects.actor
				for item in p.S.Forge.IDS:
					for tier in p.S.Forge.TIERS:
						check(hero.equip_visual("weapon",item,tier),"equip "+item)
						check(hero.blade_tip.position.y>hero.blade_root.position.y,"blade")
				check(not hero.equip_visual("weapon","invalid","common"),"invalid id")
			"wrath","whirlwind":
				var fx = p.effects
				fx.impact.connect(events.append)
				fx.ended.connect(events.append)
				await create_timer(.8).timeout
				if id=="whirlwind":
					check(events.slice(-2)==[1,2],"spin impacts")
				fx.stop()
				check(events.back()==id and is_zero_approx(fx.actor.rig.rotation.y),"restore "+id)
	p.free()
	await process_frame
	print("Visual smoke failures = ",failures)
	quit(1 if failures else 0)
