extends "res://characters/actor.gd"
const BaseActor = preload("res://characters/actor.gd")
## Compatibility entry point. The legacy enemy call has no target parameter.
## Find only the living hero sharing this encounter root.
func attack() -> void:
	if not hero and kind != "Grave Hexer" and get_parent():
		for sibling in get_parent().get_children():
			if sibling is BaseActor and sibling.hero and not sibling.dying:
				attack_toward(sibling)
				return
	super.attack()

# Legacy construction helpers retained for external callers only.
func part(parent: Node3D, mesh: Mesh, p: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	if glow:
		mat.emission_enabled = true
		mat.emission = color
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = p
	return n

func block(parent: Node3D, p: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	return part(parent,mesh,p,color)

func orb(parent: Node3D, p: Vector3, size: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var mesh = SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 8
	var n = part(parent,mesh,p,color,glow)
	n.scale = size
	return n

func taper(parent: Node3D,p: Vector3,top: float,bottom: float,height: float,color: Color) -> MeshInstance3D:
	var mesh = CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 6
	return part(parent,mesh,p,color)
