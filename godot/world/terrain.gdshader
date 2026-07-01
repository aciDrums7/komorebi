shader_type spatial;
// Triplanar 4-way terrain splat: sand → grass → rock → snow, blended by world height
// and slope (mirrors the old vertex-colour bands). Triplanar avoids UV stretch on
// steep faces. The art-directed vertex COLOUR tints the result so the emerald/gold
// direction survives. Terrain meshes sit at identity transform, so model space =
// world space and NORMAL is already the world normal.

render_mode world_vertex_coords;

uniform sampler2D grass_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grass_r : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_r : repeat_enable, filter_linear_mipmap;
uniform sampler2D sand_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D sand_r : repeat_enable, filter_linear_mipmap;
uniform sampler2D snow_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D snow_r : repeat_enable, filter_linear_mipmap;

uniform float tex_scale = 0.18;   // world units → uv (tile ≈ 5.5 m)
uniform float water_level = 0.0;
uniform float tint_amount = 0.35; // how much the art-directed vertex colour tints

varying vec3 w_pos;
varying vec3 w_norm;
varying vec3 v_col;

void vertex() {
	w_pos = VERTEX;   // world (world_vertex_coords)
	w_norm = NORMAL;  // world normal (identity transform)
	v_col = COLOR.rgb;
}

// Triplanar sample: project along the three world planes, blend by the squared normal.
vec3 tri(sampler2D t, vec3 p, vec3 bw) {
	vec3 x = texture(t, p.zy * tex_scale).rgb;
	vec3 y = texture(t, p.xz * tex_scale).rgb;
	vec3 z = texture(t, p.xy * tex_scale).rgb;
	return x * bw.x + y * bw.y + z * bw.z;
}

void fragment() {
	vec3 n = normalize(w_norm);
	vec3 bw = pow(abs(n), vec3(4.0));
	bw /= (bw.x + bw.y + bw.z + 1e-5);

	float y = w_pos.y;
	float slope = 1.0 - clamp(n.y, 0.0, 1.0); // 0 flat .. 1 vertical

	// Layer weights (mirror the old colour bands).
	float w_sand = smoothstep(water_level + 1.7, water_level + 0.1, y);
	float w_snow = smoothstep(34.0, 46.0, y);
	float w_rock = clamp(smoothstep(0.5, 0.72, slope) + smoothstep(20.0, 40.0, y) * 0.4, 0.0, 1.0);
	float w_grass = clamp(1.0 - w_sand - w_snow - w_rock, 0.0, 1.0);
	float inv = 1.0 / (w_sand + w_snow + w_rock + w_grass + 1e-5);
	w_sand *= inv; w_snow *= inv; w_rock *= inv; w_grass *= inv;

	vec3 albedo = tri(grass_a, w_pos, bw) * w_grass
		+ tri(rock_a, w_pos, bw) * w_rock
		+ tri(sand_a, w_pos, bw) * w_sand
		+ tri(snow_a, w_pos, bw) * w_snow;
	float rough = (tri(grass_r, w_pos, bw) * w_grass
		+ tri(rock_r, w_pos, bw) * w_rock
		+ tri(sand_r, w_pos, bw) * w_sand
		+ tri(snow_r, w_pos, bw) * w_snow).r;

	// Keep the art-directed emerald/gold tint over the photographic detail.
	albedo = mix(albedo, albedo * v_col * 1.6, tint_amount);

	ALBEDO = albedo;
	ROUGHNESS = clamp(rough, 0.35, 1.0);
	SPECULAR = 0.2;
}
