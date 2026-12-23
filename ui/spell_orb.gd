extends Button

var tint := Color("#d9ad65")
var ability_name := ""
var remaining := 0.0
var duration := 1.0
var charge := 1.0
var is_ultimate := false
var art: Texture2D

func configure(title: String, color: Color, texture: Texture2D, ultimate: bool) -> void:
	ability_name = title
	tint = color
	art = texture
	is_ultimate = ultimate
	flat = true
	custom_minimum_size = Vector2(68,94)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func update_state(left: float, total: float, rage_ratio: float, unavailable: bool) -> void:
	remaining = left
	duration = maxf(total,.01)
	charge = clampf(rage_ratio,0,1)
	disabled = unavailable
	queue_redraw()

func _draw() -> void:
	var center := Vector2(size.x*.5,34)
	var radius := minf(30.0,size.x*.46)
	var ready := not disabled
	var pressed_now := button_pressed
	var r := radius * (.94 if pressed_now else 1.0)
	draw_circle(center+Vector2(0,3),r+3,Color("#090911"))
	if ready:
		for i in range(4):
			draw_arc(center,r+float(i),0,TAU,64,Color(tint.r,tint.g,tint.b,.13-float(i)*.025),2,true)
	draw_circle(center,r+1,Color("#b79a65") if ready else Color("#5b5550"))
	draw_circle(center,r-2,Color("#1a1722"))
	if art:
		var half := Vector2.ONE*(r-5)
		draw_texture_rect(art,Rect2(center-half,half*2),false,Color.WHITE if ready else Color(.65,.65,.7,.9))
	if remaining > 0.0:
		var angle := TAU*clampf(remaining/duration,0,1)
		var points := PackedVector2Array([center])
		for i in range(49):
			var a := -PI/2+angle*float(i)/48.0
			points.append(center+Vector2(cos(a),sin(a))*(r-3))
		draw_colored_polygon(points,Color(0,0,0,.68))
	elif is_ultimate and charge < 1:
		draw_circle(center,r-3,Color(0,0,0,.35))
	if is_ultimate:
		draw_arc(center,r+2,-PI/2,-PI/2+TAU*charge,64,Color("#ffd36a"),3,true)
	draw_arc(center,r-1,PI*1.12,PI*1.86,32,Color("#f9e3b4") if ready else Color("#81776a"),1.5,true)
	var font := get_theme_default_font()
	var value := "%.1f" % remaining if remaining > 0 else ("%d%%" % int(charge*100) if is_ultimate and charge<1 else "")
	if value != "":
		var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		draw_string_outline(font,center+Vector2(-w*.5,6),value,HORIZONTAL_ALIGNMENT_LEFT,-1,18,5,Color("#101019"))
		draw_string(font,center+Vector2(-w*.5,6),value,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	var label_width := font.get_string_size(ability_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
	draw_string(font,Vector2((size.x-label_width)*.5,80),ability_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#f4dfbd") if ready else Color("#aaa0a0"))
