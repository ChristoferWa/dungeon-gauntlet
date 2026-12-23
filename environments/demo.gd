extends Node3D

var hero := preload("../character_actor.gd").new()

func _ready() -> void:
	add_child(hero)
	hero.setup("Warrior")
	$Dungeon.add_shadow(hero)
	hero.position = $Dungeon.hero_spawn()
	$Dungeon.path_selected.connect(_travel)
	$Dungeon.encounter_ready.connect(hero.idle)
	$Dungeon.encounter_ready.connect($Dungeon.show_chest)
	$Dungeon.chest_opened.connect($Dungeon.show_paths)
	$Dungeon.show_paths()

func _travel(side: int) -> void:
	hero.walk()
	var other := &"crypt" if $Dungeon.biome == &"cave" else &"cave"
	$Dungeon.transition_to(hero,side,other if side == 1 else $Dungeon.biome)
