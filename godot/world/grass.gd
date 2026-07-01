class_name Grass
extends MultiMeshInstance3D
## GPU-instanced wind-swept grass for the near field. A single MultiMesh of tapered
## blade quads, scattered on the walkable grass band around the spawn and swayed in a
## vertex shader. Foreground-only (the distant vista reads via terrain colour + haze),
## so the instance budget stays cheap. Seeded RNG → screenshots are reproducible.

const COUNT := 70000
const SCATTER_RADIUS := 65.0
const BLADE_W := 0.06
const BLADE_H := 0.7
const MIN_Y := 1.4     # just above the shoreline
const MAX_Y := 34.0    # below the rocky band
const MAX_SLOPE := 0.55 # skip cliffs

const SHADER := "
shader_type spatial;
render_mode cull_disabled, world_vertex_coords, depth_prepass_alpha;
uniform vec3 root_color : source_color = vec3(0.20, 0.42, 0.20);
uniform vec3 tip_color : source_color = vec3(0.66, 0.82, 0.38);
uniform float wind_strength = 0.22;
uniform float wind_speed = 1.1;
varying float v_h;
varying float v_tint;
void vertex() {
	v_h = UV.y;
	v_tint = INSTANCE_CUSTOM.x;
	float phase = VERTEX.x * 0.16 + VERTEX.z * 0.16;
	float t = TIME * wind_speed;
	float sway = sin(t + phase) + 0.3 * sin(2.3 * t + phase * 1.7);
	float bend = sway * wind_strength * UV.y * UV.y;
	VERTEX.x += bend;
	VERTEX.z += bend * 0.6;
	// Light each blade as if it faced straight up, so it reads lush from the sky/sun
	// instead of going near-black when seen edge-on.
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}
void fragment() {
	vec3 col = mix(root_color, tip_color, v_h);
	col *= 0.85 + 0.3 * v_tint;          // per-blade brightness variance
	ALBEDO = col;
	ROUGHNESS = 0.9;
	// A soft emission floor so a blade never crushes to black in the dense AO/shadow
	// pockets — keeps the tuft reading as lush translucent grass.
	EMISSION = col * 0.18;
}
"


func _ready() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _blade_mesh()
	mm.instance_count = COUNT

	var rng := RandomNumberGenerator.new()
	rng.seed = 0xB1ADE

	var spawn: Vector2 = HeightField.get_spawn()
	var placed := 0
	for i in range(COUNT):
		var xf := Transform3D.IDENTITY
		var ok := false
		# A few attempts to land on valid grass; otherwise hide (zero scale).
		for _a in range(4):
			var ang := rng.randf() * TAU
			var rad := sqrt(rng.randf()) * SCATTER_RADIUS
			var x := spawn.x + cos(ang) * rad
			var z := spawn.y + sin(ang) * rad
			var y: float = HeightField.height(x, z)
			if y < MIN_Y or y > MAX_Y:
				continue
			if HeightField.slope(x, z) > MAX_SLOPE:
				continue
			var s := rng.randf_range(0.6, 1.25)
			xf = Transform3D(Basis().rotated(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, s, 1.0)), Vector3(x, y, z))
			ok = true
			placed += 1
			break
		if not ok:
			xf = Transform3D(Basis().scaled(Vector3.ZERO), Vector3(spawn.x, -1000.0, spawn.y))
		mm.set_instance_transform(i, xf)
		mm.set_instance_custom_data(i, Color(rng.randf(), 0.0, 0.0, 0.0))

	multimesh = mm

	# Near-field decoration: don't cast shadows. 70k dense blades self-shadowing turns
	# the tuft bases near-black; without it they read as clean, lush lit grass.
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var shader := Shader.new()
	shader.code = SHADER
	material_override = ShaderMaterial.new()
	(material_override as ShaderMaterial).shader = shader

	print("grass: placed ", placed, "/", COUNT)


# A tuft: two tapered blades crossed at 90° so grass reads full from every angle (not a
# flat spike). UV.y = 0 root .. 1 tip drives wind + colour.
func _blade_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_blade(st, false) # blade in the XY plane
	_append_blade(st, true)  # blade in the ZY plane (crossed)
	st.generate_normals()
	return st.commit()


func _append_blade(st: SurfaceTool, crossed: bool) -> void:
	var tip := BLADE_W * 0.25
	var pts := []
	if not crossed:
		pts = [
			[Vector3(-BLADE_W, 0.0, 0.0), Vector2(0.0, 0.0)],
			[Vector3(BLADE_W, 0.0, 0.0), Vector2(1.0, 0.0)],
			[Vector3(tip, BLADE_H, 0.0), Vector2(1.0, 1.0)],
			[Vector3(-tip, BLADE_H, 0.0), Vector2(0.0, 1.0)],
		]
	else:
		pts = [
			[Vector3(0.0, 0.0, -BLADE_W), Vector2(0.0, 0.0)],
			[Vector3(0.0, 0.0, BLADE_W), Vector2(1.0, 0.0)],
			[Vector3(0.0, BLADE_H, tip), Vector2(1.0, 1.0)],
			[Vector3(0.0, BLADE_H, -tip), Vector2(0.0, 1.0)],
		]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_uv(pts[idx][1])
		st.add_vertex(pts[idx][0])
