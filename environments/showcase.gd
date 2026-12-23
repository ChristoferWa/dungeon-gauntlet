extends "res://environments/demo.gd"
## Preview-only controls. Selecting a route retains the demo's chest loop.
func _ready() -> void:
	super()
	var panel := HBoxContainer.new()
	$Dungeon/Overlay.add_child(panel)
	panel.position = Vector2(12,711)
	panel.size = Vector2(456,58)
	for label in ["Left","Fork","Right","Biome"]:
		var button := Button.new()
		button.text = label
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.add_child(button)
		button.pressed.connect(_choose_layout.bind(label))
	$Dungeon.transition_started.connect(func(_side): panel.hide())
	$Dungeon.chest_opened.connect(panel.show)

func _choose_layout(label: String) -> void:
	if label=="Biome":
		$Dungeon.load_biome(&"crypt" if $Dungeon.biome==&"cave" else &"cave")
	$Dungeon.show_paths(["Left","Fork","Right"].find(label)-1 if label!="Biome" else 0)
