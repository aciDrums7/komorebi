extends Node3D
## Scatters the collectible wisps across the island and collects them on player
## proximity. Visuals only — the registry/collection state lives in the `Wisps`
## singleton (so it's testable). Each wisp is a soft emissive orb with its own light,
## bobbing in place; walking within COLLECT_RADIUS collects it (Wisps.collect →
## HUD toast + chime via the `collected` signal). Some sit on high ground so the
## chained jump has a reason to exist.

const COUNT := 14
const COLLECT_RADIUS := 3.2
const SCATTER := 210.0
const BOB_AMP := 0.35
const FLOAT_H := 1.4 # hover height above the ground

var _orbs: Dictionary = {}   # id -> MeshInstance3D
var _player: Node3D
var _t := 0.0


func _ready() -> void:
	Wisps.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xF17E
	var mesh := _orb_mesh()
	var placed := 0
	var tries := 0
	while placed < COUNT and tries < COUNT * 40:
		tries += 1
		var ang := rng.randf() * TAU
		# Bias radius outward so wisps spread across the island, not just the cove.
		var rad := sqrt(rng.randf()) * SCATTER
		var x := cos(ang) * rad
		var z := sin(ang) * rad
		var y: float = HeightField.height(x, z)
		# Reachable ground: out of the water, not on a sheer cliff.
		if y < HeightField.WATER_LEVEL + 1.0 or y > 90.0:
			continue
		if HeightField.slope(x, z) > 0.85:
			continue
		var id := "wisp_%d" % placed
		var pos := Vector3(x, y + FLOAT_H, z)
		Wisps.register(id, pos)
		_spawn_orb(id, pos, mesh)
		placed += 1
	print("wisps: placed ", placed, "/", COUNT)
	call_deferred("_bind_player")


func _bind_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D


func _spawn_orb(id: String, pos: Vector3, mesh: Mesh) -> void:
	var orb := MeshInstance3D.new()
	orb.mesh = mesh
	# Unique material per orb so a single dissolve tween doesn't fade them all.
	orb.material_override = _orb_material()
	orb.position = pos
	orb.set_meta("base_y", pos.y)
	orb.set_meta("phase", float(id.hash() % 628) / 100.0)
	var light := OmniLight3D.new()
	light.light_color = Color(0.55, 0.85, 1.0)
	light.light_energy = 2.2
	light.omni_range = 6.0
	orb.add_child(light)
	add_child(orb)
	_orbs[id] = orb


func _process(delta: float) -> void:
	_t += delta
	for id in _orbs:
		var orb: MeshInstance3D = _orbs[id]
		var base: float = orb.get_meta("base_y")
		var ph: float = orb.get_meta("phase")
		orb.position.y = base + sin(_t * 1.6 + ph) * BOB_AMP
	if _player == null:
		return
	var id := Wisps.nearest_within(_player.global_position, COLLECT_RADIUS)
	if id != "" and Wisps.collect(id):
		var orb: MeshInstance3D = _orbs.get(id)
		if orb:
			_orbs.erase(id)
			_dissolve(orb)


# Quick sparkle-out so collection reads clearly, then free.
func _dissolve(orb: MeshInstance3D) -> void:
	var t := orb.create_tween()
	t.set_parallel(true)
	t.tween_property(orb, "scale", Vector3.ONE * 2.2, 0.25)
	var mat := orb.get_active_material(0)
	if mat is StandardMaterial3D:
		t.tween_property(mat, "emission_energy_multiplier", 0.0, 0.25)
	t.chain().tween_callback(orb.queue_free)


func _orb_mesh() -> Mesh:
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	sm.radial_segments = 12
	sm.rings = 6
	return sm


func _orb_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.75, 0.92, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.55, 0.85, 1.0)
	mat.emission_energy_multiplier = 3.0
	return mat
