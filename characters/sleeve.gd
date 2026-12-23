extends Skeleton3D
## Upper arm and vambrace share one surface. Blend only the soft elbow section.
const ELBOW := Vector3(0,-.36,-.019)
var hinge := Node3D.new()
var bend: float = 0.0:
	set(value):
		bend = value
		hinge.rotation.x = value
		set_bone_pose_rotation(1,hinge.quaternion)

func _init() -> void:
	add_bone("Upper")
	add_bone("Forearm")
	set_bone_parent(1,0)
	set_bone_rest(1,Transform3D(Basis.IDENTITY,ELBOW))
	reset_bone_poses()
	add_child(hinge)
	hinge.position = ELBOW

func bind_mesh(piece: MeshInstance3D) -> void:
	piece.skeleton = piece.get_path_to(self)
	piece.skin = create_skin_from_rest_transforms()
