extends Node3D
## Phase 1: walkable procedural world — environment + chunk terrain + first-person
## chained-jump controller, spawned facing Monte Pelatos.
##
## Screenshot harness (visual verify; runs windowed, --headless has no rendering):
##   godot --path godot -- --screenshot /abs/out.png

func _ready() -> void:
	_build_environment()

	# preload (not class_name) so it works headless without the editor's class cache.
	var terrain: Node3D = preload("res://world/terrain.gd").new()
	add_child(terrain)

	var player: Node3D = preload("res://player/player.gd").new()
	add_child(player) # _ready places it at the spawn + makes its camera current
	player.face_xz(HeightField.PEAK_X, HeightField.PEAK_Z)

	var args := OS.get_cmdline_user_args()
	var i := args.find("--screenshot")
	if i != -1 and i + 1 < args.size():
		_shoot(args[i + 1])


func _build_environment() -> void:
	# Low golden sun + shadows.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -125.0, 0.0)
	sun.light_energy = 1.3
	sun.light_color = Color(1.0, 0.9, 0.78)
	sun.shadow_enabled = true
	add_child(sun)

	# Forward+ environment: warm procedural sky, ACES, glow, SSAO, soft warm fog.
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.55, 0.65, 0.78)
	sky_mat.sky_horizon_color = Color(0.91, 0.84, 0.66)
	sky_mat.ground_horizon_color = Color(0.85, 0.8, 0.64)
	sky_mat.ground_bottom_color = Color(0.55, 0.55, 0.5)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.ssao_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color(0.91, 0.85, 0.7)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.2
	we.environment = env
	add_child(we)


func _shoot(path: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(path)
	print("screenshot ", path, " err=", err)
	get_tree().quit()
