class_name Terrain
extends Node3D
## Chunk-grid terrain built from HeightField. Smooth-shaded, vertex-coloured by
## elevation/slope (shore gold → emerald → slate → snow). Fixed grid in Phase 1;
## the per-chunk build is the seam for future streaming.

const CHUNK := 64.0
const SEG := 32
const RADIUS := 3

const C_SHORE := Color(0.847, 0.718, 0.467)
const C_GRASS_LOW := Color(0.184, 0.561, 0.420)
const C_GRASS_HIGH := Color(0.122, 0.420, 0.290)
const C_ROCK := Color(0.416, 0.435, 0.388)
const C_SNOW := Color(0.910, 0.937, 0.914)

var _hf: Node


func _ready() -> void:
	_hf = HeightField
	for cz in range(-RADIUS, RADIUS + 1):
		for cx in range(-RADIUS, RADIUS + 1):
			add_child(_build_chunk(cx, cz))


func _color_at(x: float, z: float, y: float) -> Color:
	var s: float = _hf.slope(x, z)
	var c: Color
	if y < HeightField.WATER_LEVEL + 1.4:
		c = C_SHORE
	elif y < 16.0:
		c = C_GRASS_LOW.lerp(C_GRASS_HIGH, clampf((y - 1.4) / 18.0, 0.0, 1.0))
	elif y < 38.0:
		c = C_GRASS_HIGH.lerp(C_ROCK, (y - 16.0) / 22.0)
	elif y < 52.0:
		c = C_ROCK.lerp(C_SNOW, (y - 38.0) / 14.0)
	else:
		c = C_SNOW
	if s > 0.55 and y > HeightField.WATER_LEVEL + 1.4:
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

	st.generate_normals()

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	st.set_material(mat)

	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	return mi
