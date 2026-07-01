class_name Terrain
extends Node3D
## Chunk-grid terrain built from HeightField. Smooth-shaded, vertex-coloured by
## elevation/slope (shore gold → emerald → slate → snow). Fixed grid in Phase 1;
## the per-chunk build is the seam for future streaming.

const CHUNK := 64.0
const SEG := 32
const RADIUS := 3

const C_SHORE := Color(0.78, 0.64, 0.36)
const C_GRASS_LOW := Color(0.16, 0.52, 0.32)
const C_GRASS_HIGH := Color(0.07, 0.34, 0.20)
const C_ROCK := Color(0.34, 0.36, 0.31)
const C_SNOW := Color(0.93, 0.95, 0.96)

var _hf: Node
var _material: ShaderMaterial


func _ready() -> void:
	_hf = HeightField
	_material = _build_material()
	for cz in range(-RADIUS, RADIUS + 1):
		for cx in range(-RADIUS, RADIUS + 1):
			add_child(_build_chunk(cx, cz))


# One triplanar splat material shared by every chunk (sand/grass/rock/snow textures).
func _build_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://world/terrain.gdshader")
	for layer in ["grass", "rock", "sand", "snow"]:
		mat.set_shader_parameter("%s_a" % layer, load("res://assets/terrain/%s/albedo.jpg" % layer))
		mat.set_shader_parameter("%s_r" % layer, load("res://assets/terrain/%s/rough.jpg" % layer))
	mat.set_shader_parameter("water_level", HeightField.WATER_LEVEL)
	return mat


func _color_at(x: float, z: float, y: float) -> Color:
	var s: float = _hf.slope(x, z)
	var c: Color
	# Thin gold shore right at the waterline; everything above is meadow → forest →
	# rock → snow, so the low basin reads green rather than washed tan.
	if y < HeightField.WATER_LEVEL + 0.7:
		c = C_SHORE
	elif y < 3.0:
		c = C_SHORE.lerp(C_GRASS_LOW, clampf((y - 0.7) / 2.3, 0.0, 1.0))
	elif y < 18.0:
		c = C_GRASS_LOW.lerp(C_GRASS_HIGH, clampf((y - 3.0) / 15.0, 0.0, 1.0))
	elif y < 38.0:
		c = C_GRASS_HIGH.lerp(C_ROCK, (y - 18.0) / 20.0)
	elif y < 52.0:
		c = C_ROCK.lerp(C_SNOW, (y - 38.0) / 14.0)
	else:
		c = C_SNOW
	if s > 0.55 and y > HeightField.WATER_LEVEL + 0.7:
		c = c.lerp(C_ROCK, minf(0.85, (s - 0.55) * 1.6))
	return c


func _build_chunk(cx: int, cz: int) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ox := cx * CHUNK
	var oz := cz * CHUNK
	var step := CHUNK / float(SEG)

	for j in range(SEG + 1):
		for i in range(SEG + 1):
			var x := ox + i * step
			var z := oz + j * step
			var y: float = _hf.height(x, z)
			st.set_color(_color_at(x, z, y))
			# Analytic normal (not generate_normals) so chunk edges shade seamlessly.
			st.set_normal(_hf.normal_at(x, z))
			st.add_vertex(Vector3(x, y, z))

	var row := SEG + 1
	for j in range(SEG):
		for i in range(SEG):
			var a := j * row + i
			var b := a + 1
			var c := a + row
			var d := c + 1
			st.add_index(a)
			st.add_index(c)
			st.add_index(b)
			st.add_index(b)
			st.add_index(c)
			st.add_index(d)

	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _material
	return mi
