extends HFlowContainer
const Icon = preload("ability_button.gd")
signal requested(ability_id: String)
var slots := {}

func set_loadout(entries: Array,extent := 68) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	slots.clear()
	alignment = FlowContainer.ALIGNMENT_CENTER
	for entry in entries:
		var b := Icon.new()
		b.custom_minimum_size = Vector2.ONE*extent
		add_child(b)
		b.configure(entry.id,entry.get("locked",false),entry.get("ultimate",false))
		b.requested.connect(requested.emit)
		slots[entry.id] = b
