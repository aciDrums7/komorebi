class_name NpcMonk
extends Node3D
## A wandering monk near the shore who sets the traversal goal: climb Monte Pelatos.
## Gives the summit quest on first talk, then watches the player's position and
## completes it when they stand near the peak. The reach test is a pure static so it's
## unit-testable without a live climb. Mirrors the hermit NPC's build/dialogue pattern.

const QUEST_ID := "summit"
const SPEAKER := "Monaco"
const ROBE := Color(0.72, 0.44, 0.16) # saffron

const SUMMIT_RADIUS := 38.0 # horizontal metres from the peak axis
const SUMMIT_MIN_Y := 95.0  # high on the cone (peak is ~132m)

const INTRO := [
	"La vetta di Monte Pelatos tocca il cielo dell'alba.",
	"Pochi salgono fin lassù. Il sentiero premia chi salta con cuore.",
	"Raggiungi la cima, e vedrai il lago come lo vede la montagna.",
]

var _given := false
var _greeted := false
var _done := false
var _player: Node3D


func _ready() -> void:
	add_to_group("npc")
	_build()
	var spawn: Vector2 = HeightField.get_spawn()
	var hx := spawn.x - 7.0
	var hz := spawn.y + 5.0
	position = Vector3(hx, HeightField.height(hx, hz), hz)
	Pois.register(SPEAKER, position + Vector3(0.0, 1.9, 0.0))
	call_deferred("_bind_player")


func _bind_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D


func interact() -> void:
	if Dialogue.open:
		return
	var lines: PackedStringArray
	if not _greeted:
		lines = PackedStringArray(INTRO)
	elif not Quests.is_done(QUEST_ID):
		lines = PackedStringArray(["La cima ti aspetta. Salta di roccia in roccia."])
	else:
		lines = PackedStringArray(["Hai toccato il cielo. La montagna ti conosce, ora."])
	_greeted = true
	Dialogue.start(SPEAKER, lines)
	if not _given:
		Dialogue.closed.connect(_grant, CONNECT_ONE_SHOT)


func _grant() -> void:
	if _given:
		return
	_given = true
	Quests.add(QUEST_ID, "Il Sentiero della Vetta", "Raggiungi la cima di Monte Pelatos", 1)


func _process(_dt: float) -> void:
	if not _given or _done or _player == null:
		return
	if at_summit(_player.global_position, HeightField.PEAK_X, HeightField.PEAK_Z):
		_done = true
		Quests.advance(QUEST_ID)


# Pure reach test: near the peak axis AND high on the cone. Peak coords passed in so the
# static carries no autoload reference and stays unit-testable.
static func at_summit(pos: Vector3, peak_x: float, peak_z: float) -> bool:
	var dx := pos.x - peak_x
	var dz := pos.z - peak_z
	return sqrt(dx * dx + dz * dz) < SUMMIT_RADIUS and pos.y > SUMMIT_MIN_Y


func _build() -> void:
	var robe := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.16
	cone.bottom_radius = 0.55
	cone.height = 1.4
	robe.mesh = cone
	robe.position = Vector3(0.0, 0.7, 0.0)
	robe.material_override = _mat(ROBE)
	add_child(robe)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.19
	sph.height = 0.38
	head.mesh = sph
	head.position = Vector3(0.0, 1.55, 0.0)
	head.material_override = _mat(Color(0.86, 0.74, 0.62))
	add_child(head)

	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.8, 0.5)
	glow.light_energy = 1.1
	glow.omni_range = 4.5
	glow.position = Vector3(0.0, 1.3, 0.0)
	add_child(glow)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m
