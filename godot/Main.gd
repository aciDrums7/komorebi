extends Node3D
## Phase 1: walkable procedural world — environment + chunk terrain + first-person
## chained-jump controller, spawned facing Monte Pelatos.
##
## Screenshot harness (visual verify; runs windowed, --headless has no rendering):
##   godot --path godot -- --screenshot /abs/out.png

func _ready() -> void:
	# In-engine test entry: boot autoloads, run e2e, skip the heavy world build.
	if OS.get_cmdline_user_args().has("--test"):
		add_child(preload("res://tests/e2e.gd").new())
		return

	_build_environment()

	# preload (not class_name) so it works headless without the editor's class cache.
	var terrain: Node3D = preload("res://world/terrain.gd").new()
	add_child(terrain)

	var water: Node3D = preload("res://world/water.gd").new()
	add_child(water)

	var trees: Node3D = preload("res://world/trees.gd").new()
	add_child(trees)

	Pois.clear()
	var landmarks: Node3D = preload("res://world/landmarks.gd").new()
	add_child(landmarks)

	var npc: Node3D = preload("res://world/npc.gd").new()
	add_child(npc)

	var monk: Node3D = preload("res://world/npc_monk.gd").new()
	add_child(monk)

	var hud: CanvasLayer = preload("res://core/hud.gd").new()
	add_child(hud)

	var spirits: Node3D = preload("res://world/spirit_spawner.gd").new()
	add_child(spirits)

	var grass: Node3D = preload("res://world/grass.gd").new()
	add_child(grass)

	var motes: Node3D = preload("res://world/motes.gd").new()
	add_child(motes)

	var koi: Node3D = preload("res://world/koi.gd").new()
	add_child(koi)

	var wisps: Node3D = preload("res://world/wisps_spawner.gd").new()
	add_child(wisps)

	var player: Node3D = preload("res://player/player.gd").new()
	add_child(player) # _ready places it at the spawn + makes its camera current
	player.face_xz(HeightField.PEAK_X, HeightField.PEAK_Z)

	var args := OS.get_cmdline_user_args()

	# Game shell (title + pause). Auto-start when capturing a gameplay screenshot or
	# running tests; keep the title up for a menu screenshot (--menu).
	var menus: CanvasLayer = preload("res://core/menus.gd").new()
	add_child(menus)

	# Director ties the loops into a completable game (discovery quest + win state).
	var director: Node = preload("res://core/game_director.gd").new()
	director.menus = menus
	add_child(director)
	var i := args.find("--screenshot")
	var shooting := i != -1 and i + 1 < args.size()
	if (shooting and not args.has("--menu")) or args.has("--skip-menu"):
		menus.begin_immediately()

	if shooting:
		_shoot(args[i + 1])


func _build_environment() -> void:
	# Low golden sun: warm key light raking across the slopes for long shadows.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32.0, -125.0, 0.0)
	sun.light_energy = 2.0
	sun.light_color = Color(1.0, 0.86, 0.68)
	sun.light_angular_distance = 1.2 # soft penumbra
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 400.0
	sun.shadow_blur = 1.4
	add_child(sun)

	# Forward+ environment: SDFGI bounce, volumetric aerial depth, ACES + post.
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY

	# Painterly CC0 dawn HDRI panorama (Poly Haven kiara_1_dawn) — real sky + soft
	# clouds, and it drives ambient + reflections. The sun below still casts shadows.
	var sky := Sky.new()
	var sky_mat := PanoramaSkyMaterial.new()
	sky_mat.panorama = load("res://assets/sky/dawn.hdr")
	sky_mat.energy_multiplier = 1.35 # luminous dawn without blowing the scene to pale
	sky.sky_material = sky_mat
	env.sky = sky
	env.sky_custom_fov = 0.0

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6 # lower flat fill so the sun carves real contrast
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	# Global illumination: one real bounce of warm light into the shadows.
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.sdfgi_bounce_feedback = 0.6
	env.sdfgi_energy = 1.0

	# Screen-space reflections so the lake mirrors Monte Pelatos.
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 4.0
	env.ssr_depth_tolerance = 0.3

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 1.6
	env.tonemap_exposure = 1.0

	# Colour grade: a touch more saturation + contrast pulls the scene from pale/washed
	# toward the rich-stylized target.
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.07
	env.adjustment_brightness = 1.0

	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 1.2

	env.ssao_enabled = true
	env.ssao_intensity = 1.6
	env.ssil_enabled = true

	# Atmosphere: thin cool depth-haze that only bites on FAR ridges, so the
	# near vista and Monte Pelatos stay crisp and saturated. Aerial perspective
	# kept low — just enough to tint distant hills blue, never beige-out the scene.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color(0.70, 0.78, 0.92)
	env.fog_light_energy = 1.0
	env.fog_sun_scatter = 0.2
	env.fog_density = 0.0
	env.fog_aerial_perspective = 0.18
	env.fog_sky_affect = 0.0
	env.fog_depth_begin = 220.0
	env.fog_depth_end = 1600.0
	env.fog_depth_curve = 2.0

	# Thin volumetric layer for raked god-rays only — low density so it reads as
	# light shafts, not soup.
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0022
	env.volumetric_fog_albedo = Color(0.92, 0.90, 0.86)
	env.volumetric_fog_emission = Color(0.0, 0.0, 0.0)
	env.volumetric_fog_gi_inject = 0.8
	env.volumetric_fog_length = 256.0
	env.volumetric_fog_ambient_inject = 0.2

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
