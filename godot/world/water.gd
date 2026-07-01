class_name Water
extends MeshInstance3D
## A single broad water plane at the waterline. Stylized depth-graded lake
## (world/water.gdshader): shallow turquoise → deep teal from the scene depth, shoreline
## foam, light refraction of the bed, fresnel sky rim. Reflections come from the
## environment's SSR. Renders transparent so it can read the opaque depth + screen behind.

const SIZE := 1400.0
const SUBDIV := 120


func _ready() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(SIZE, SIZE)
	pm.subdivide_width = SUBDIV
	pm.subdivide_depth = SUBDIV
	mesh = pm
	position = Vector3(0.0, HeightField.WATER_LEVEL - 0.05, 0.0)

	var mat := ShaderMaterial.new()
	mat.shader = load("res://world/water.gdshader")
	material_override = mat
	# Transparent surfaces don't cast meaningful shadows here.
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
