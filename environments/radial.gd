extends Sprite3D

# Shared procedural falloff for contact shadows and the treasure flare.
static var falloff: GradientTexture2D

func _init(tint: Color, width: float, glow := false) -> void:
	if not falloff:
		falloff = GradientTexture2D.new()
		falloff.gradient = Gradient.new()
		falloff.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0)])
		falloff.fill = GradientTexture2D.FILL_RADIAL
		falloff.fill_from = Vector2(.5,.5)
		falloff.fill_to = Vector2(1,.5)
	texture = falloff
	modulate = tint
	pixel_size = width / falloff.width
	if glow:
		billboard = BaseMaterial3D.BILLBOARD_ENABLED
	else:
		rotation.x = -PI/2
		scale.y = .76
