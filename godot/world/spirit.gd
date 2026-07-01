class_name Spirit
extends Node3D
## A drifting hostile spirit — a glowing wisp that wanders near its home, chases the
## player when close, and saps health on contact. Dies to the ki pulse with a poof.
## Individual node (real AI), not instanced — there are only a handful at a time.

const MAX_HP := 100.0
const HOVER := 2.2          # float height above ground
const WANDER_RADIUS := 14.0
const AGGRO := 20.0
const CONTACT := 2.0
const WANDER_SPEED := 2.2
const CHASE_SPEED := 5.5
const TOUCH_DPS := 18.0     # health/sec drained while touching
const BODY_COLOR := Color(0.62, 0.78, 1.0)

var hp := MAX_HP
var _home := Vector3.ZERO
var _target := Vector3.ZERO
var _wander_t := 0.0
var _bob := 0.0
var _body: MeshInstance3D
var _rng := RandomNumberGenerator.new()


func setup(home: Vector3, seed_val: int) -> void:
	_home = home
	_rng.seed = seed_val
	position = home
	_pick_wander()


func _ready() -> void:
	add_to_group("spirit")
	Spirits.add(self)

	_body = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.55
	sm.height = 1.1
	_body.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(BODY_COLOR, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = BODY_COLOR
	mat.emission_energy_multiplier = 3.0
	mat.rim_enabled = true
	_body.material_override = mat
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_body)

	# Soft glowing halo via an OmniLight gives the wisp presence at dusk.
	var glow := OmniLight3D.new()
	glow.light_color = BODY_COLOR
	glow.light_energy = 2.0
	glow.omni_range = 7.0
	add_child(glow)


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var chasing := false
	if player != null:
		var pd := player.global_position.distance_to(global_position)
		if pd < AGGRO:
			chasing = true
			_target = player.global_position
			if pd < CONTACT and player.has_method("take_damage"):
				player.take_damage(TOUCH_DPS * delta)

	if not chasing:
		_wander_t -= delta
		if _wander_t <= 0.0 or global_position.distance_to(_target) < 1.5:
			_pick_wander()

	var speed := CHASE_SPEED if chasing else WANDER_SPEED
	var flat := Vector3(_target.x - global_position.x, 0.0, _target.z - global_position.z)
	if flat.length() > 0.05:
		var step: Vector3 = flat.normalized() * speed * delta
		position.x += step.x
		position.z += step.z

	# Float above the terrain with a gentle bob.
	_bob += delta
	var ground: float = HeightField.height(global_position.x, global_position.z)
	position.y = ground + HOVER + sin(_bob * 1.6) * 0.3

	# Face travel direction.
	if flat.length() > 0.05:
		look_at(global_position + flat, Vector3.UP)


func _pick_wander() -> void:
	var a := _rng.randf() * TAU
	var r := sqrt(_rng.randf()) * WANDER_RADIUS
	_target = _home + Vector3(cos(a) * r, 0.0, sin(a) * r)
	_wander_t = _rng.randf_range(2.5, 5.0)


func hurt(d: float) -> void:
	hp -= d
	if _body: # flash brighter when struck
		var m := _body.material_override as StandardMaterial3D
		if m:
			m.emission_energy_multiplier = 6.0
	if hp <= 0.0:
		_die()


func _die() -> void:
	Spirits.remove(self)
	_poof()
	queue_free()


func _poof() -> void:
	Sfx.play_at("poof", global_position, randf_range(0.9, 1.15))
	# Brief burst of fading motes where the spirit dissipated.
	var p := GPUParticles3D.new()
	p.amount = 24
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 0.9
	p.emitting = true
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.4
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 3.0
	pm.gravity = Vector3(0, -1.5, 0)
	pm.scale_min = 0.4
	pm.scale_max = 1.0
	var ramp := Gradient.new()
	ramp.set_color(0, BODY_COLOR)
	ramp.set_color(1, Color(BODY_COLOR, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = ramp
	pm.color_ramp = gt
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.18, 0.18)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	mat.emission_enabled = true
	mat.emission = BODY_COLOR
	q.material = mat
	p.draw_pass_1 = q
	p.global_position = global_position
	# Re-parent the burst to the scene so it outlives this freed node.
	get_parent().add_child(p)
	p.global_position = global_position
	var t := p.create_tween()
	t.tween_interval(1.2)
	t.tween_callback(p.queue_free)
