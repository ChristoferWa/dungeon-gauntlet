extends "res://ui/weapon_trail.gd"

func configure(anchor: Node3D,id: String,effect: int) -> void:
	super.configure(anchor,id,effect)
	samples.clear()
	var start := anchor.get_node_or_null("BladeRoot") as Marker3D
	var end := anchor.get_node_or_null("BladeTip") as Marker3D
	if start and end:
		blade_root = start.position
		blade_tip = end.position
