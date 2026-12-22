extends Button

var side := 1

func _ready() -> void:
	flat = true
	size = Vector2(96,96)
	pivot_offset = size / 2
	var pulse := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(self, "scale", Vector2.ONE * 1.07, .7)
	pulse.tween_property(self, "scale", Vector2.ONE, .7)

func _draw() -> void:
	var center := size / 2
	draw_circle(center, 39, Color("130f20da"))
	draw_arc(center, 38, 0, TAU, 48, Color("ffbc50"), 3, true)
	draw_set_transform(center, side * PI / 5)
	var points := PackedVector2Array([Vector2(0,-26), Vector2(22,-3), Vector2(9,-5),
		Vector2(9,20), Vector2(-9,20), Vector2(-9,-5), Vector2(-22,-3)])
	draw_colored_polygon(points, Color("ffdf80"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-26),Vector2(-22,-3),
		Vector2(-9,-5), Vector2(-9,20), Vector2(0,20)]), Color("fff8ce"))
