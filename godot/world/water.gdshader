shader_type spatial;
// Stylized lake: depth-graded colour (shallow turquoise → deep teal) from the scene
// depth texture, shoreline foam where the water is shallow, light refraction of the
// bed, and a fresnel sky rim. Reflections come from the environment's SSR. Renders in
// the transparent pass so it can read the opaque depth + screen behind it.

render_mode cull_back;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

uniform vec3 shallow_color : source_color = vec3(0.40, 0.63, 0.64);
uniform vec3 deep_color : source_color = vec3(0.10, 0.28, 0.36);
uniform vec3 foam_color : source_color = vec3(0.92, 0.96, 0.97);
uniform vec3 sky_tint : source_color = vec3(0.82, 0.80, 0.88);
uniform float depth_fade = 4.5;   // metres of water to reach full deep colour
uniform float foam_width = 1.4;   // metres of shallow water that shows foam
uniform float swell_speed = 0.5;
uniform float swell_height = 0.08;
uniform float refraction = 0.018;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(world_pos.x * 0.045 + TIME * swell_speed)
		+ cos(world_pos.z * 0.04 - TIME * swell_speed * 0.8);
	VERTEX.y += w * swell_height;
}

void fragment() {
	// Water column depth = distance to the bed (opaque depth) minus distance to this
	// water fragment, both linearised in view space.
	float raw = texture(depth_tex, SCREEN_UV).x;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw);
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float water_depth = max((-view.z) - (-VERTEX.z), 0.0);

	float t = clamp(water_depth / depth_fade, 0.0, 1.0);
	vec3 col = mix(shallow_color, deep_color, t);

	// Foam band at the shoreline, gently animated.
	float foam = smoothstep(foam_width, 0.0, water_depth);
	foam *= 0.55 + 0.45 * sin(world_pos.x * 3.0 + world_pos.z * 3.0 + TIME * 2.0);
	col = mix(col, foam_color, clamp(foam, 0.0, 1.0) * 0.8);

	// Refraction of the bed, strongest in shallow water.
	vec2 ruv = SCREEN_UV + vec2(
		sin(world_pos.z * 2.0 + TIME), cos(world_pos.x * 2.0 + TIME)) * refraction * (1.0 - t);
	vec3 refr = texture(screen_tex, ruv).rgb;
	col = mix(refr, col, clamp(0.4 + t * 0.55, 0.0, 1.0));

	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);

	ALBEDO = col;
	ROUGHNESS = 0.04;
	METALLIC = 0.1;
	SPECULAR = 0.8;
	EMISSION = sky_tint * fres * 0.28; // catch the bright dawn at grazing angles
	ALPHA = clamp(0.6 + t * 0.35 + foam, 0.0, 1.0); // shallows clearer, deeps opaque
}
