extends BaseButton
const S = preload("style.gd")
signal requested(ability_id: String)
var ability_id := ""
var ultimate := false
var locked := false
var remaining := 0.0
var duration := 0.0
var rage := 0.0
var unavailable := false
var icon: Texture2D
var counter: Label
var glow: Panel

func _init() -> void:
	custom_minimum_size = Vector2(58,58)
	glow = Panel.new()
	add_child(glow)
	glow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	glow.mouse_filter = MOUSE_FILTER_IGNORE
	glow.show_behind_parent = true
	counter = S.label(self,"",Rect2(),21)
	counter.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pressed.connect(func(): requested.emit(ability_id))
	button_down.connect(S.press.bind(self))

func _ready() -> void:
	var t := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	t.tween_property(glow,"modulate:a",.43,.93)
	t.tween_property(glow,"modulate:a",1.0,.93)

func configure(id: String,is_locked := false,is_ultimate := false) -> void:
	ability_id = id
	ultimate = is_ultimate or id in ["wrath","whirlwind"]
	icon = S.art(id)
	tooltip_text = id.capitalize()
	var b := S.box(Color.TRANSPARENT,S.GOLD if not ultimate else Color("ff742e"),1,5,9)
	glow.add_theme_stylebox_override("panel",b)
	locked = is_locked
	update_state(0,0,0,false)

func set_locked(value: bool) -> void:
	locked = value
	update_state(remaining,duration,rage,unavailable)

# Presentation only. The caller supplies authoritative time and availability.
func update_state(left: float,total: float,rage_fraction: float,blocked: bool) -> void:
	remaining = maxf(0,left)
	duration = maxf(.001,total)
	rage = clampf(rage_fraction,0,1)
	unavailable = blocked
	disabled = locked or blocked or remaining>0
	glow.visible = not disabled
	counter.text = str(ceili(remaining)) if remaining>0 and not locked else ""
	queue_redraw()

func _draw() -> void:
	if not icon:
		return
	var rect := Rect2(Vector2.ONE*3,size-Vector2.ONE*6)
	draw_texture_rect(icon,rect,false,Color("69677a") if disabled else Color.WHITE)
	if locked:
		draw_texture_rect(S.art("lock"),rect.grow(-size.x*.16),false)
	elif remaining>=duration:
		draw_rect(rect,Color("050512bc"))
	elif remaining>0:
		var points := PackedVector2Array([size*.5])
		for i in 97:
			var dir := Vector2.UP.rotated(TAU*clampf(remaining/duration,0,1)*i/96)
			points.append(size*.5+dir*(size-Vector2.ONE*6)*.5/maxf(absf(dir.x),absf(dir.y)))
		draw_colored_polygon(points,Color("050512bc"))
	S.frame(self,rect,S.GOLD if not disabled else Color("908489"),3 if ultimate else 1)
	if ultimate:
		draw_rect(Rect2(5,size.y-10,size.x-10,6),Color("2a0916"))
		if rage>0:
			draw_rect(Rect2(5,size.y-10,(size.x-10)*rage,6),Color("ff5930"))
