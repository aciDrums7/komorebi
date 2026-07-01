class_name Koi
extends Node3D
## Ambient life — a few koi gliding in slow circles just beneath the shallows near spawn.
## The touch of movement that makes the lake feel alive (the Phase-5a "one animated
## element"). Pure procedural: elongated bodies on circular paths with a gentle tail
## sway, no assets. Sits in shallow water so the shapes read through the surface.

const COUNT := 6
const COLORS := [Color(0.95, 0.45, 0.15), Color(0.96, 0.72, 0.20), Color(0.92, 0.92, 0.90)]

var _fish: Array[Dictionary] = [] # {node, center, radius, speed, phase}
var _t := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x0C01
	var center := _shallow_near_spawn()

	for i in range(COUNT):
		var body := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		body.mesh = sm
		body.scale = Vector3(0.5, 0.32, 1.35) # elongated fish body
		var mat := StandardMaterial3D.new()
		var c: Color = COLORS[i % COLORS.size()]
		mat.albedo_color = c
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_energy_multiplier = 0.4
		mat.roughness = 0.5
		body.material_override = mat
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(body)

		_fish.append({
			"node": body,
			"center": center + Vector3(rng.randf_range(-4.0, 4.0), 0.0, rng.randf_range(-4.0, 4.0)),
			"radius": rng.randf_range(1.5, 4.0),
			"speed": rng.randf_range(0.3, 0.6) * (1.0 if rng.randf() > 0.5 else -1.0),
			"phase": rng.randf() * TAU,
		})


func _process(delta: float) -> void:
	_t += delta
	for f in _fish:
		var a: float = f["phase"] + _t * f["speed"]
		var c: Vector3 = f["center"]
		var r: float = f["radius"]
		var pos := c + Vector3(cos(a) * r, 0.0, sin(a) * r)
		pos.y = HeightField.WATER_LEVEL - 0.3 + sin(_t * 2.0 + f["phase"]) * 0.05
		var node: Node3D = f["node"]
		node.position = pos
		# Face travel direction (tangent to the circle) + a little tail waggle.
		var tangent := Vector3(-sin(a) * f["speed"], 0.0, cos(a) * f["speed"])
		if tangent.length() > 0.001:
			node.look_at(pos + tangent, Vector3.UP)
			node.rotate_object_local(Vector3.UP, sin(_t * 6.0 + f["phase"]) * 0.25)


# A shallow spot (wadeable, not dry, not deep) close to spawn to host the koi.
func _shallow_near_spawn() -> Vector3:
	var spawn: Vector2 = HeightField.get_spawn()
	var best := Vector3(spawn.x, HeightField.WATER_LEVEL, spawn.y)
	var best_score := -INF
	for ring in range(6, 40, 3):
		for k in range(16):
			var ang := k * TAU / 16.0
			var x := spawn.x + cos(ang) * ring
			var z := spawn.y + sin(ang) * ring
			var sub := HeightField.submersion(x, z)
			if sub > 0.4 and sub < 2.0:
				var score := -absf(sub - 1.2) - float(ring) * 0.02
				if score > best_score:
					best_score = score
					best = Vector3(x, HeightField.WATER_LEVEL, z)
	return best
