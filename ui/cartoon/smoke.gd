extends SceneTree
var app
var errors := 0
var result := ""

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool,what:String) -> void:
	if not ok:
		push_error(what)
		errors += 1

func tap(target:Control) -> void:
	var point := target.get_global_rect().get_center()
	check(Rect2(0,0,480,800).has_point(point),target.name+" is offscreen")
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.pressed = down
		root.push_input(click,true)

func button(text:String) -> Button:
	for b in app.screen.find_children("*","Button",true,false):
		if b.text==text:
			return b
	push_error("Missing "+text)
	return null

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	app = preload("showcase.tscn").instantiate()
	root.add_child(app)
	await process_frame
	check(root.content_scale_size==Vector2i(480,800),"viewport")
	for page in app.PAGES:
		app.show_page(page)
		await process_frame
		await process_frame
		print("Testing ",page)
		for c in app.screen.find_children("*","Label",true,false):
			if c.text!="" and not c.get_parent() is ScrollContainer:
				check(c.get_global_rect().end.x<=481 and c.get_global_rect().end.y<=801,"overflow "+c.text)
		match page:
			"menu":
				tap(button("Enter dungeon"))
				await process_frame
				check(app.page=="combat","menu link")
			"combat":
				var bar = app.hud.loadout
				check(bar.slots.keys()==["block","pummel"],"start slots")
				tap(bar.slots.pummel)
				await process_frame
				check(bar.slots.pummel.disabled and bar.slots.pummel.counter.text=="4","cooldown")
				tap(bar.slots.block)
				await create_timer(.48).timeout
				app.cooldowns.clear()
				bar.set_loadout([{"id":"wrath"},{"id":"cleave","locked":true}])
				bar.slots.wrath.update_state(0,1,.75,false)
				check(bar.slots.cleave.disabled and bar.slots.wrath.disabled,"locked and rage")
				bar.slots.cleave.set_locked(false)
				bar.slots.wrath.update_state(0,1,1,false)
				check(not bar.slots.cleave.disabled and not bar.slots.wrath.disabled,"unlock")
				app.command("pause")
				tap(button("Resume"))
				check(not app.paused,"resume")
			"abilities":
				tap(button("Try cooldowns & locks"))
				await process_frame
			"upgrades","ultimate":
				var rewards = app.screen.find_children("*","BaseButton",true,false).filter(func(c):return c.has_signal("selected"))
				check(rewards.size()==(2 if page=="ultimate" else 3),"reward count")
				tap(rewards[0])
				await create_timer(.3).timeout
				check(app.toast.text!="" and rewards[1].disabled,"choose once")
			"inventory":
				check(app.inventory.cells.size()==24,"bag size")
				tap(app.inventory.cells[0])
				await process_frame
				check(app.page=="comparison","inspect")
			"comparison":
				for name in ["Equip","Keep","Sell","Discard"]:
					tap(button(name))
					check(app.toast.text.begins_with(name),name)
			"map":
				var prev:int = app.graph.current_id
				tap(app.route.controls[prev])
				check(app.graph.current_id==prev,"current node disabled")
				var next:int = app.graph.available()[0]
				tap(app.route.controls[next])
				check(app.graph.current_id==next,"route click")
				await process_frame
			"treasure":
				tap(button("Open chest"))
				check(button("View relics")!=null,"chest")
			"characters","toon":
				for n in (4 if page=="characters" else 1):
					app.unit = n
					app.show_page(page)
					if n==0 and page=="characters":
						for id in ["axe","polearm","sword"]:
							tap(button("Switch weapon"))
							check(app.stage.weapon==id,"swap "+id)
					for move in ["idle","attack","hit","cast","die"]:
						tap(button(move.capitalize()))
						await create_timer(1.35 if move=="die" else .45).timeout
					if page=="characters":
						check(not app.stage.fighters[0].rig.visible,"death "+str(n))
					app.play("idle")
	for relic in app.Relics.CATALOG:
		check(app.S.art(relic.id)!=null,"art "+relic.id)
	app.free()
	await process_frame
	print("Showcase failures = ",errors)
	quit(1 if errors else 0)
