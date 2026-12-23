extends SceneTree
# Contact sheet uses the game's real inventory icon resolver and typeface.
const Art = preload("res://ui/cartoon/warrior.gd")
const S = preload("res://ui/cartoon/skin.gd")

func _initialize():
	call_deferred("draw_sheet")

func draw_sheet():
	var canvas := SubViewport.new()
	canvas.size = Vector2i(1900,1700)
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(canvas)
	var page := ColorRect.new()
	page.size = canvas.size
	page.color = Color("101127")
	canvas.add_child(page)
	S.label(page,"DUNGEON GAUNTLET    /    THE ARMORY",Rect2(40,20,1100,70),49,S.GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	S.label(page,"66 DESIGNS     •     6 SLOTS     •     5 TIERS",Rect2(1190,25,660,58),27,S.MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var edges := [194,560,926,1292,1674,1870]
	for rank in 5:
		S.label(page,S.TIERS[rank].to_upper(),Rect2(edges[rank],97,edges[rank+1]-edges[rank],40),27,S.HUES[rank])
	var y := 153
	for group in Art.Designs.GROUPS:
		S.label(page,group.capitalize(),Rect2(0,y,194,182),27)
		for rank in 5:
			var choices:Array = Art.Designs.GROUPS[group][rank]
			var width:int = edges[rank+1]-edges[rank]-6
			S.panel(page,Rect2(edges[rank],y,width,181),S.INK.lerp(S.HUES[rank],.105),S.HUES[rank].darkened(.48),15,2)
			for i in choices.size():
				var id:String = group+"_"+choices[i]
				var title:String = Art.Designs.catalog()[id].name
				var w := float(width)/choices.size()
				var center:float = edges[rank]+(i+.5)*w
				S.pic(page,id,Rect2(center-56,y+10,112,112))
				S.label(page,title,Rect2(center-w*.5+3,y+122,w-6,50),18 if w<140 else 20)
		y += 190
	await process_frame
	await RenderingServer.frame_post_draw
	var image := canvas.get_texture().get_image()
	quit(image.save_png("res://tests/armory/collection.png"))
