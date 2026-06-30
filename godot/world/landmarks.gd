class_name Landmarks
extends Node3D
## Hand-placed focal structures that give the world its zen identity. For now: a
## vermilion torii gate at the lake's edge, framed between the spawn and Monte Pelatos
## so the player walks through it toward the peak. Each landmark registers a POI so the
## discovery HUD can name it.

const VERMILION := Color(0.74, 0.13, 0.09)
const TORII_BLACK := Color(0.08, 0.07, 0.07)


func _ready() -> void:
	var spawn: Vector2 = HeightField.get_spawn()
	var dir := Vector2(HeightField.PEAK_X - spawn.x, HeightField.PEAK_Z - spawn.y).normalized()
	var spot := spawn + dir * 30.0
	var gy: float = HeightField.height(spot.x, spot.y)
	# A floating torii: if the spot is underwater, let it stand in the shallows rather
	# than sink to the lakebed.
	var base_y: float = maxf(gy, HeightField.WATER_LEVEL - 1.4)

	var torii := _build_torii()
	torii.position = Vector3(spot.x, base_y, spot.y)
	torii.rotation.y = atan2(dir.x, dir.y) # gate opening faces the peak
	add_child(torii)

	Pois.register("Torii del Lago", torii.position + Vector3(0.0, 3.5, 0.0))
	Pois.register("Monte Pelatos", Vector3(
		HeightField.PEAK_X, HeightField.height(HeightField.PEAK_X, HeightField.PEAK_Z), HeightField.PEAK_Z))


# Myōjin-style torii from a handful of boxes. Pillars span local X; you pass through
# along local Z.
func _build_torii() -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(0.5, 6.0, 0.5), Vector3(-2.5, 3.0, 0.0), VERMILION))
	root.add_child(_box(Vector3(0.5, 6.0, 0.5), Vector3(2.5, 3.0, 0.0), VERMILION))
	root.add_child(_box(Vector3(6.2, 0.45, 0.5), Vector3(0.0, 4.7, 0.0), VERMILION)) # nuki
	root.add_child(_box(Vector3(0.5, 0.8, 0.32), Vector3(0.0, 5.4, 0.0), VERMILION)) # gakuzuka
	root.add_child(_box(Vector3(7.0, 0.55, 0.7), Vector3(0.0, 6.1, 0.0), VERMILION)) # kasagi
	root.add_child(_box(Vector3(7.4, 0.26, 0.85), Vector3(0.0, 6.5, 0.0), TORII_BLACK)) # cap
	return root


func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.7
	mi.material_override = mat
	return mi
