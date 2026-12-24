extends RefCounted
## Room selection belongs to gameplay. Invalid IDs or indices return null (count zero).
const Effects = preload("effects.gd")
const WORLDS := {
	&"cave": ["Crystal Chamber", "Underground River", "Abandoned Mine", "Mushroom Grotto", "Broodmother's Nest"],
	&"crypt": ["Ancient Catacombs", "Hall of Forgotten Kings", "Haunted Burial Chamber", "Ruined Chapel", "Bone King's Throne"],
	&"forge": ["Lava Crossing", "Abandoned Smithy", "Chain Chamber", "Furnace Hall", "Infernal Forge"],
	&"frost": ["Frozen Courtyard", "Icebound Armory", "Glacial Bridge", "Abandoned Royal Hall", "Frozen Throne"],
	&"abyss": ["Shattered Reality", "Portal Chamber", "Floating Ruins", "Chamber of Shadows", "Abyssal Throne"],
}
const PATH := "res://ui/cartoon/art/biomes/%s_%s.webp"

static func arena_count(biome_id: StringName) -> int:
	return 4 if WORLDS.has(biome_id) else 0

## Loads just one ordinary painting, zero-based.
static func arena_texture(biome_id: StringName, variant: int) -> Texture2D:
	if variant < 0 or variant >= arena_count(biome_id):
		return null
	return load(PATH % [biome_id, variant])

static func boss_texture(biome_id: StringName) -> Texture2D:
	return load(PATH % [biome_id, "boss"]) if WORLDS.has(biome_id) else null

## Caller owns this fresh 480x800 overlay. Place behind the transparent fighter viewport.
static func environment_effects(biome_id: StringName) -> Node2D:
	return Effects.new(biome_id) if WORLDS.has(biome_id) else null

## Apply after the existing room layout. Does not change encounter state.
static func present(room, stage, biome_id: StringName, variant: int, boss: bool) -> bool:
	var art := boss_texture(biome_id) if boss else arena_texture(biome_id, variant)
	if art == null:
		return false
	if room.dissolve:
		room.dissolve.kill()
	room.previous.hide()
	room.previous.texture = null
	room.backdrop.texture = art
	room.backdrop.pixel_size = room.HEIGHT / float(art.get_height())
	room.backdrop.flip_h = false
	room.dust.emitting = false
	room.dust.hide()
	var parent: Node = stage.get_parent()
	var old := parent.get_node_or_null("BiomeEffects")
	if old:
		parent.remove_child(old)
		old.queue_free()
	var fx := environment_effects(biome_id)
	fx.name = "BiomeEffects"
	parent.add_child(fx)
	parent.move_child(fx, stage.get_index())
	return true
