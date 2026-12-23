extends HFlowContainer
const Skill = preload("skill.gd")
signal requested(id:String)
var slots := {}

func set_loadout(entries:Array,extent:=68) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	slots.clear()
	alignment = FlowContainer.ALIGNMENT_CENTER
	add_theme_constant_override("h_separation",10)
	for entry in entries:
		var b := Skill.new()
		b.custom_minimum_size = Vector2.ONE*extent
		b.size = b.custom_minimum_size
		add_child(b)
		b.configure(entry.id,entry.get("locked",false),entry.get("ultimate",false))
		b.requested.connect(requested.emit)
		slots[entry.id] = b
