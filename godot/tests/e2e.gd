extends Node
## In-engine integration + e2e test. Unlike the unit `test_*.gd` (run via --script, no
## autoloads), this boots the real project (Main detects `--test`, adds this node) so all
## autoload singletons — HeightField, Spirits, Quests, Dialogue, Audio — are live. It
## spawns a real player + spirit, simulates physics frames, and asserts the systems work
## together: spawn placement, spirit AI, the combat→registry→quest chain, player death,
## dialogue flow, and audio playlist wrap. Quits with exit code = failure count.

var _f := 0
var _fail := 0
var _player: Node3D
var _spirit: Node3D
var _init_dist := 0.0


func _ready() -> void:
	print("E2E: in-engine integration test (autoloads live)")
	_player = preload("res://player/player.gd").new()
	add_child(_player) # _ready places it at the spawn
	_spirit = preload("res://world/spirit.gd").new()
	add_child(_spirit)
	_spirit.setup(_player.global_position + Vector3(6.0, 0.0, 6.0), 7)
	_init_dist = _player.global_position.distance_to(_spirit.global_position)


func _physics_process(_dt: float) -> void:
	_f += 1
	if _f == 5:
		_stage_spawn()
	elif _f == 30:
		_stage_ai()
	elif _f == 40:
		_stage_systems()
		print("TEST e2e: ", "PASS" if _fail == 0 else "FAIL (%d)" % _fail)
		get_tree().quit(_fail)


func _stage_spawn() -> void:
	var gx: float = _player.global_position.x
	var gz: float = _player.global_position.z
	var expect: float = HeightField.height(gx, gz) + _player.EYE
	_check("player rests on the ground", absf(_player.global_position.y - expect) < 1.6)
	_check("player is in the 'player' group", _player.is_in_group("player"))
	_check("spirit registered with Spirits", Spirits.remaining() >= 1)
	var sg: float = HeightField.height(_spirit.global_position.x, _spirit.global_position.z)
	_check("spirit hovers above terrain", _spirit.global_position.y > sg)


func _stage_ai() -> void:
	var d: float = _player.global_position.distance_to(_spirit.global_position)
	_check("spirit chases the player (closes distance)", d < _init_dist)


func _stage_systems() -> void:
	# Combat → registry → quest chain.
	Quests.add("e2e", "Test", "obj", 2)
	Spirits.spirit_cleansed.connect(func(): Quests.advance("e2e"))
	var before: int = Spirits.remaining()
	_spirit.hurt(99999.0)
	_check("ki kill unregisters the spirit", Spirits.remaining() == before - 1)
	_check("a cleanse advances the quest", Quests.active["e2e"]["progress"] == 1)

	# Player damage → death.
	var died := [false]
	_player.died.connect(func(): died[0] = true)
	_player.take_damage(99999.0)
	_check("player dies at 0 hp", _player.hp == 0.0 and died[0])

	# Dialogue flow.
	Dialogue.start("NPC", PackedStringArray(["one", "two"]))
	_check("dialogue opens on first line", Dialogue.open and Dialogue.current() == "one")
	Dialogue.next()
	_check("dialogue advances", Dialogue.current() == "two")
	Dialogue.next()
	_check("dialogue closes after last line", not Dialogue.open)

	# Audio playlist wraps.
	Audio._idx = Audio.TRACKS.size() - 1
	Audio._advance()
	_check("audio playlist wraps to first track", Audio._idx == 0)


func _check(name: String, ok: bool) -> void:
	if ok:
		print("  ✓ ", name)
	else:
		_fail += 1
		push_error("  ✗ " + name)
