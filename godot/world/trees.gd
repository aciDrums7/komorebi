class_name Trees
extends MultiMeshInstance3D
## Stylised conifer forest on the wooded slope band. One vertex-coloured mesh (brown
## trunk + three stacked green cones) instanced via MultiMesh, scattered across the
## terrain on moderate slopes between the meadow and the rock line. Per-instance yaw +
## scale variance breaks up repetition; distance fade keeps the far field cheap.

const COUNT := 9000
const SCATTER_RADIUS := 240.0
const MIN_Y := 4.0
const MAX_Y := 32.0
const MAX_SLOPE := 0.62

const CLEARING := 22.0 # keep the spawn meadow open so trees don't clip the camera

const C_TRUNK := Color(0.30, 0.21, 0.13)
const C_FOLIAGE_LOW := Color(0.13, 0.36, 0.21)
const C_FOLIAGE_HIGH := Color(0.22, 0.50, 0.27)


func _ready() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _conifer_mesh()
	mm.instance_count = COUNT

	var rng := RandomNumberGenerator.new()
	rng.seed = 0xF02E57

	var spawn: Vector2 = HeightField.get_spawn()
	var placed := 0
	for i in range(COUNT):
		var xf := Transform3D.IDENTITY
		var ok := false
		for _a in range(5):
			var ang := rng.randf() * TAU
			var rad := sqrt(rng.randf()) * SCATTER_RADIUS
			var x := cos(ang) * rad
			var z := sin(ang) * rad
			if Vector2(x - spawn.x, z - spawn.y).length() < CLEARING:
				continue
			var y: float = HeightField.height(x, z)
			if y < MIN_Y or y > MAX_Y:
				continue
			if HeightField.slope(x, z) > MAX_SLOPE:
				continue
			var s := rng.randf_range(0.8, 1.5)
			xf = Transform3D(
				Basis().rotated(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.3), s)),
				Vector3(x, y - 0.2, z))
			ok = true
			placed += 1
			break
		if not ok:
			xf = Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0.0, -1000.0, 0.0))
		mm.set_instance_transform(i, xf)

	multimesh = mm

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	material_override = mat

	print("trees: placed ", placed, "/", COUNT)


func _conifer_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Trunk.
	_cone(st, 0.0, 0.13, 0.7, C_TRUNK, C_TRUNK, 6)
	# Three foliage skirts, darker at the base, brighter toward the crown.
	_cone(st, 0.45, 1.05, 1.7, C_FOLIAGE_LOW, C_FOLIAGE_LOW.lerp(C_FOLIAGE_HIGH, 0.4), 8)
	_cone(st, 1.35, 0.80, 1.6, C_FOLIAGE_LOW.lerp(C_FOLIAGE_HIGH, 0.4), C_FOLIAGE_LOW.lerp(C_FOLIAGE_HIGH, 0.7), 8)
	_cone(st, 2.25, 0.52, 1.5, C_FOLIAGE_LOW.lerp(C_FOLIAGE_HIGH, 0.7), C_FOLIAGE_HIGH, 8)
	st.generate_normals()
	return st.commit()


# Append a cone (base ring at base_y, apex at base_y+height) to the surface.
func _cone(st: SurfaceTool, base_y: float, radius: float, height: float,
		base_col: Color, apex_col: Color, seg: int) -> void:
	var apex := Vector3(0.0, base_y + height, 0.0)
	for k in range(seg):
		var a0 := float(k) / float(seg) * TAU
		var a1 := float(k + 1) / float(seg) * TAU
		var p0 := Vector3(cos(a0) * radius, base_y, sin(a0) * radius)
		var p1 := Vector3(cos(a1) * radius, base_y, sin(a1) * radius)
		st.set_color(apex_col)
		st.add_vertex(apex)
		st.set_color(base_col)
		st.add_vertex(p1)
		st.set_color(base_col)
		st.add_vertex(p0)
