extends Node3D
## Phase 0 smoke scene: a Forward+ environment (procedural sky, sun, glow, SSAO)
## lighting a green ground + a shadow-casting box. Proves the renderer + the
## agent screenshot harness work end to end.
##
## Screenshot harness: run windowed with
##   godot --path godot -- --screenshot /abs/out.png
## and Main captures the rendered viewport to PNG, then quits. (`--headless`
## disables rendering, so visual verification must run windowed.)

func _ready() -> void:
	_build_world()
	var args := OS.get_cmdline_user_args()
	var i := args.find("--screenshot")
	if i != -1 and i + 1 < args.size():
		_shoot(args[i + 1])


func _build_world() -> void:
	# Camera.
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 2.2, 7.0)
	cam.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	add_child(cam)
	cam.make_current()

	# Low golden sun.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -125.0, 0.0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.shadow_enabled = true
	add_child(sun)

	# Forward+ environment: procedural sky, ACES, glow, SSAO, soft fog.
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.ssao_enabled = true
	env.fog_enabled = true
	env.fog_density = 0.004
	we.environment = env
	add_child(we)

	# Green ground.
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60.0, 60.0)
	ground.mesh = plane
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.26, 0.5, 0.28)
	gmat.roughness = 1.0
	ground.material_override = gmat
	add_child(ground)

	# A box to prove lighting + shadows.
	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	box.position = Vector3(0.0, 1.0, 0.0)
	add_child(box)


func _shoot(path: String) -> void:
	# Let a couple of frames render, then capture the framebuffer.
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(path)
	print("screenshot ", path, " err=", err)
	get_tree().quit()
