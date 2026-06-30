class_name Motes
extends GPUParticles3D
## Drifting glowing spores — the "komorebi" light-dust that gives the world its touch
## of fantasy-zen magic. A box of slow, turbulent, additively-blended motes that the
## emitter keeps centred on the camera so they always surround the player. Pre-warmed
## so they're already adrift the instant the scene opens (and in screenshots).

const COUNT := 320
const BOX := Vector3(34.0, 16.0, 34.0)
const MOTE_COLOR := Color(1.0, 0.86, 0.55)


func _ready() -> void:
	amount = COUNT
	lifetime = 9.0
	preprocess = 7.0
	explosiveness = 0.0
	randomness = 1.0
	fixed_fps = 30
	local_coords = false

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = BOX * 0.5
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 35.0
	pm.gravity = Vector3(0.0, 0.12, 0.0) # barely floats upward
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.35
	pm.damping_min = 0.1
	pm.damping_max = 0.4
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.45
	pm.turbulence_noise_scale = 1.2
	pm.scale_min = 0.5
	pm.scale_max = 1.6
	# Fade in then out over each mote's life so none pop.
	var ramp := Gradient.new()
	ramp.set_color(0, Color(MOTE_COLOR, 0.0))
	ramp.add_point(0.2, MOTE_COLOR)
	ramp.set_color(ramp.get_point_count() - 1, Color(MOTE_COLOR, 0.0))
	var tex := GradientTexture1D.new()
	tex.gradient = ramp
	pm.color_ramp = tex
	process_material = pm

	var quad := QuadMesh.new()
	quad.size = Vector2(0.07, 0.07)
	draw_pass_1 = quad

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = MOTE_COLOR
	mat.emission_enabled = true
	mat.emission = MOTE_COLOR
	mat.emission_energy_multiplier = 2.0
	mat.disable_receive_shadows = true
	quad.material = mat

	visibility_aabb = AABB(-BOX, BOX * 2.0)

	# Start over the spawn so the pre-warm settles where the camera opens.
	var spawn: Vector2 = HeightField.get_spawn()
	global_position = Vector3(spawn.x, HeightField.height(spawn.x, spawn.y) + 6.0, spawn.y)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam:
		global_position = cam.global_position
