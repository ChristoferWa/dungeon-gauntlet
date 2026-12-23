extends ScrollContainer
const S = preload("style.gd")
signal destination_requested(id: String)
var points := {}
var links := []
var nodes := {}
var field := Control.new()

func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_deadzone = 9
	add_child(field)
	field.draw.connect(_paths)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL

# Coordinates are center points in scroll content space. The caller supplies
# graph topology, state and the desired initial scroll offset.
func set_graph(entries: Array,connections: Array,offset := 0) -> void:
	for child in field.get_children():
		field.remove_child(child)
		child.queue_free()
	points.clear()
	nodes.clear()
	links = connections.duplicate(true)
	var bottom := 0.0
	for entry in entries:
		points[entry.id] = entry.at
		bottom = maxf(bottom,entry.at.y+55)
		var b := TextureButton.new()
		field.add_child(b)
		b.size = Vector2.ONE*(74 if entry.kind=="boss" else 58)
		b.position = entry.at-b.size/2
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_SCALE
		b.texture_normal = S.art("merchant" if entry.kind=="shop" else entry.kind)
		b.tooltip_text = entry.kind.capitalize()
		b.pressed.connect(destination_requested.emit.bind(entry.id))
		b.button_down.connect(S.press.bind(b))
		nodes[entry.id] = b
		set_state(entry.id,entry.state)
	field.custom_minimum_size = Vector2(0,bottom)
	field.queue_redraw()
	set_deferred("scroll_vertical",offset)

func set_state(id: String,state: String) -> void:
	var b: TextureButton = nodes[id]
	b.disabled = state!="available"
	b.set_meta("state",state)
	b.modulate = {"visited":Color("88bfa9"),"unavailable":Color("838298")}.get(state,Color.WHITE)
	field.queue_redraw()

func _paths() -> void:
	for edge in links:
		var a: Vector2 = points[edge[0]]
		var b: Vector2 = points[edge[1]]
		var from: String = nodes[edge[0]].get_meta("state")
		var to: String = nodes[edge[1]].get_meta("state")
		var tint := Color("bdc1ce")
		if from=="current" and to=="available":
			tint = S.GOLD
		elif from=="visited" and to in ["visited","current"]:
			tint = Color("7cf1c2")
		field.draw_line(a,b,Color("110d16cf"),7,true)
		field.draw_dashed_line(a,b,tint,3,8,true,true)
	for id in points:
		var b: TextureButton = nodes[id]
		var state: String = b.get_meta("state")
		var tint: Color = {"current":Color("77ffe9"),"available":S.GOLD,"visited":Color("70b499")}.get(state,Color("70677e"))
		field.draw_style_box(S.box(S.INK,tint,3,7,10 if state in ["available","current"] else 0),b.get_rect().grow(4))
		if state=="current":
			field.draw_arc(points[id],48,0,TAU,48,tint,2,true)
			S.gem(field,points[id]+Vector2(0,49),8,tint)
