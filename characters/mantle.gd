extends Skeleton3D
## Four linked bones with continuous weights along a pleated, scalloped cloth.
var time := 0.0
var lift := 0.0

func _init() -> void:
	for i in 4:
		add_bone("Fold%d" % i)
		if i:
			set_bone_parent(i,i-1)
			set_bone_rest(i,Transform3D(Basis.IDENTITY,Vector3.DOWN*.48))
	reset_bone_poses()

func ripple(delta: float,speed: float) -> void:
	time += delta*(3.3+speed*3.0)
	lift = lerpf(lift,speed,1.0-exp(-6.0*delta))
	for i in 4:
		var lag := time-i*1.14
		var sway := .045+.067*lift
		var bend := (.09+lift*.48 if i==0 else .024)+cos(lag)*sway
		set_bone_pose_rotation(i,Quaternion.from_euler(Vector3(bend,.054*sin(lag),sway*sin(lag*.8))))

static func point(x: int,y: int) -> Vector3:
	var t := y/16.0
	var u := x/12.0-1.0
	var fold := cos(u*PI*4.0+.45*t)
	return Vector3(u*(.29+.24*t),-1.38*t+t*t*(.139*u*u+.035*fold),
		-.13*t-.084*sin(t*PI)+(.025+.038*t)*fold+.076*u*u)

static func weave(m,royal: bool) -> void:
	m.drape = true
	m.smooth = true
	for x in 24:
		for y in 16:
			var col := Color("512052" if royal else "9c172c")
			var border := y==15 or x==0 or x==23
			if border:
				col = Color("c49c71")
			col = col.darkened(.19*y/16.0)
			var a := point(x,y)
			var b := point(x+1,y)
			var c := point(x+1,y+1)
			var d := point(x,y+1)
			m.face(a,d,c,col)
			m.face(a,c,b,col)
