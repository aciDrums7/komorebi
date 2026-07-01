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

	# Chūreitō-style pagoda on an elevated shoulder overlooking the lake.
	var pag_spot := _scenic_hill(Vector2(-70.0, -40.0))
	var pagoda := _build_pagoda()
	pagoda.position = Vector3(pag_spot.x, HeightField.height(pag_spot.x, pag_spot.y), pag_spot.y)
	pagoda.rotation.y = atan2(spawn.x - pag_spot.x, spawn.y - pag_spot.y)
	add_child(pagoda)
	Pois.register("Pagoda Chūreitō", pagoda.position + Vector3(0.0, 7.0, 0.0))

	# A stone lantern (tōrō) on the near shore, a smaller discovery.
	var lan_spot := spawn + Vector2(-10.0, 8.0)
	var lantern := _build_lantern()
	lantern.position = Vector3(lan_spot.x, HeightField.height(lan_spot.x, lan_spot.y), lan_spot.y)
	add_child(lantern)
	Pois.register("Tōrō di Pietra", lantern.position + Vector3(0.0, 1.6, 0.0))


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


# Five-tier pagoda: each tier a vermilion body under a wider dark flared roof, shrinking
# upward, topped by a finial. Built from boxes.
func _build_pagoda() -> Node3D:
	var root := Node3D.new()
	var y := 0.0
	var body_w := 4.2
	for tier in range(5):
		var bh := 2.0
		root.add_child(_box(Vector3(body_w, bh, body_w), Vector3(0.0, y + bh * 0.5, 0.0), VERMILION))
		var roof_w := body_w + 1.6
		root.add_child(_box(Vector3(roof_w, 0.5, roof_w), Vector3(0.0, y + bh + 0.25, 0.0), TORII_BLACK))
		y += bh + 0.5
		body_w *= 0.82
	# Finial.
	root.add_child(_box(Vector3(0.35, 1.8, 0.35), Vector3(0.0, y + 0.9, 0.0), Color(0.85, 0.7, 0.3)))
	return root


# A stone lantern (kasuga-dōrō): base, post, light box, and cap.
func _build_lantern() -> Node3D:
	var stone := Color(0.55, 0.56, 0.52)
	var root := Node3D.new()
	root.add_child(_box(Vector3(0.9, 0.35, 0.9), Vector3(0.0, 0.18, 0.0), stone)) # base
	root.add_child(_box(Vector3(0.3, 1.2, 0.3), Vector3(0.0, 0.95, 0.0), stone))  # post
	root.add_child(_box(Vector3(0.85, 0.7, 0.85), Vector3(0.0, 1.9, 0.0), stone)) # light box
	# Warm glow inside the light box.
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.82, 0.5)
	glow.light_energy = 1.6
	glow.omni_range = 6.0
	glow.position = Vector3(0.0, 1.9, 0.0)
	root.add_child(glow)
	root.add_child(_box(Vector3(1.15, 0.3, 1.15), Vector3(0.0, 2.35, 0.0), stone)) # cap
	root.add_child(_box(Vector3(0.25, 0.5, 0.25), Vector3(0.0, 2.7, 0.0), stone))  # finial
	return root


# Find a raised, dry, gently-sloped spot near a hint XZ for a hilltop landmark.
func _scenic_hill(hint: Vector2) -> Vector2:
	var best := hint
	var best_score := -INF
	for ring in range(0, 60, 8):
		for k in range(12):
			var ang := k * TAU / 12.0
			var x := hint.x + cos(ang) * ring
			var z := hint.y + sin(ang) * ring
			var y: float = HeightField.height(x, z)
			if y < 10.0 or y > 34.0 or HeightField.slope(x, z) > 0.4:
				continue
			var score := y - HeightField.slope(x, z) * 20.0
			if score > best_score:
				best_score = score
				best = Vector2(x, z)
	return best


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
