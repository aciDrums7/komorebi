class_name Npc
extends Node3D
## The lake hermit — a calm robed figure near spawn who greets the player and, after a
## few lines, entrusts the first quest: dissolve the wandering spirits. Built from simple
## shapes. Registers a POI so the discovery HUD names it; interaction runs through the
## Dialogue singleton; the quest is generic (Quests journal).

const QUEST_ID := "cleanse"
const QUEST_TARGET := 10
const SPEAKER := "Eremita"
const ROBE := Color(0.45, 0.30, 0.55) # muted twilight violet

const INTRO := [
	"Benvenuto al Lago di Monte Pelatos, viandante.",
	"Spiriti inquieti vagano tra i pini al crepuscolo.",
	"Dissolvili con un impulso di ki, e ridona la quiete.",
	"Vai. La montagna veglia su di te.",
]

var _given := false
var _greeted := false


func _ready() -> void:
	add_to_group("npc")
	_build()
	var spawn: Vector2 = HeightField.get_spawn()
	# Stand just off the spawn clearing edge, on dry ground.
	var hx := spawn.x + 6.0
	var hz := spawn.y + 4.0
	position = Vector3(hx, HeightField.height(hx, hz), hz)
	Pois.register(SPEAKER, position + Vector3(0.0, 1.9, 0.0))


func interact() -> void:
	if Dialogue.open:
		return
	var lines: PackedStringArray
	if not _greeted:
		lines = PackedStringArray(INTRO)
	elif not Quests.is_done(QUEST_ID):
		lines = PackedStringArray(["Gli spiriti attendono ancora la quiete."])
	else:
		lines = PackedStringArray(["Hai ridato pace al lago. Grazie, viandante."])
	_greeted = true
	Dialogue.start(SPEAKER, lines)
	if not _given:
		Dialogue.closed.connect(_grant, CONNECT_ONE_SHOT)


func _grant() -> void:
	if _given:
		return
	_given = true
	Quests.add(QUEST_ID, "La Quiete del Lago", "Dissolvi gli spiriti erranti", QUEST_TARGET)
	Spirits.spirit_cleansed.connect(func(): Quests.advance(QUEST_ID))


func _build() -> void:
	# Conical robe + head — a small standing figure.
	var robe := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.18
	cone.bottom_radius = 0.6
	cone.height = 1.5
	robe.mesh = cone
	robe.position = Vector3(0.0, 0.75, 0.0)
	robe.material_override = _mat(ROBE)
	add_child(robe)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.2
	sph.height = 0.4
	head.mesh = sph
	head.position = Vector3(0.0, 1.65, 0.0)
	head.material_override = _mat(Color(0.86, 0.74, 0.62))
	add_child(head)

	# A faint warm aura so the player notices a friendly presence.
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.85, 0.6)
	glow.light_energy = 1.2
	glow.omni_range = 5.0
	glow.position = Vector3(0.0, 1.4, 0.0)
	add_child(glow)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m
