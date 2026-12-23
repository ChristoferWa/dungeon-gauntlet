extends ScrollContainer
const S = preload("skin.gd")
signal destination_requested(id:int)
var field := Control.new()
var controls := {}
var points := {}

func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_deadzone = 9
	add_child(field)

func display(snapshot:Dictionary) -> void:
	for child in field.get_children():
		child.free()
	points.clear()
	controls.clear()
	var last := 0
	for n in snapshot.nodes:
		last = maxi(last,n.row)
	field.custom_minimum_size = Vector2(456,134+last*117)
	for n in snapshot.nodes:
		points[n.id] = Vector2(228 if n.type=="boss" else 84+n.lane*144+sin(n.row*2.+n.lane)*17,67+(last-n.row)*117)
	var paths := Control.new()
	S.put(field,paths,Rect2(Vector2.ZERO,field.custom_minimum_size))
	paths.draw.connect(func():
		for n in snapshot.nodes:
			for to in n.next:
				var a:Vector2 = points[n.id]
				var b:Vector2 = points[to]
				var hue := S.GOLD if n.id==snapshot.current_id else (S.MINT if n.id in snapshot.visited and to in snapshot.visited else S.MUTED)
				paths.draw_line(a,b,S.INK,8,true)
				paths.draw_dashed_line(a,b,hue,4,9,true,true))
	for n in snapshot.nodes:
		var here:bool = n.id==snapshot.current_id
		var visited:bool = n.id in snapshot.visited
		var can:bool = n.id in snapshot.available
		var w := 82 if here or n.type=="boss" else 66
		var r := Rect2(points[n.id]-Vector2.ONE*w*.5,Vector2.ONE*w)
		var hue := S.MINT if visited else (S.GOLD if can else S.MUTED)
		S.panel(field,r.grow(3),S.INK,hue,48,3,11 if can or here else 0)
		var b := BaseButton.new()
		S.put(field,b,r)
		S.pic(b,n.type,Rect2(5,5,w-10,w-10))
		b.disabled = not can
		if not here and not can:
			b.modulate = Color("99dfc9") if visited else Color("78749a")
		b.pressed.connect(destination_requested.emit.bind(n.id))
		b.button_down.connect(S.press.bind(b))
		controls[n.id] = b
		if here:
			S.label(field,"YOU",Rect2(r.position+Vector2(0,w-10),Vector2(w,24)),18,S.MINT)
		elif visited:
			S.label(field,"Done",Rect2(r.position+Vector2(0,52),Vector2(66,24)),15,S.MINT)
	set_deferred("scroll_vertical",int(points[snapshot.current_id].y-size.y*.71) if snapshot.current_id>=0 else 2000)
