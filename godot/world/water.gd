class_name Water
extends MeshInstance3D
## A single broad water plane at the waterline. Near-mirror (low roughness) so the
## environment's screen-space reflections paint Monte Pelatos onto the lake — the
## zen money shot. A gentle vertex swell + fresnel sky-tint + slight transparency
## keep it alive without busy ripples. Reflection itself comes from SSR (enabled in
## Main's environment), not this shader.

const SIZE := 1400.0
const SUBDIV := 120

const SHADER := "
shader_type spatial;
render_mode cull_back, depth_draw_always, world_vertex_coords;
uniform vec3 deep_color : source_color = vec3(0.06, 0.20, 0.26);
uniform vec3 sky_tint : source_color = vec3(0.62, 0.74, 0.86);
uniform float swell_speed = 0.5;
uniform float swell_height = 0.10;

void vertex() {
	float w = sin(VERTEX.x * 0.045 + TIME * swell_speed)
		+ cos(VERTEX.z * 0.04 - TIME * swell_speed * 0.8);
	VERTEX.y += w * swell_height;
}

void fragment() {
	// Grazing angles toward the horizon pick up the bright sky; looking straight
	// down shows the deep lake colour. Keeps the surface luminous, not murky.
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = mix(deep_color, sky_tint, fres);
	ROUGHNESS = 0.03;
	METALLIC = 0.2;
	SPECULAR = 0.9;
	ALPHA = 0.92;
}
"


func _ready() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(SIZE, SIZE)
	pm.subdivide_width = SUBDIV
	pm.subdivide_depth = SUBDIV
	mesh = pm
	position = Vector3(0.0, HeightField.WATER_LEVEL - 0.05, 0.0)

	var shader := Shader.new()
	shader.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = 0
	material_override = mat
	# Transparent surfaces don't cast meaningful shadows here.
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
