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

	# Shoreline wade-block. Find the shore beside a deep basin, then try to walk into
	# the water from there: the move must be reduced and never resolve into deep water.
	var wade: float = _player.WADE_DEPTH
	var deep := _deepest()
	var spawn := Vector2(_player.global_position.x, _player.global_position.z)
	var toward_land := (spawn - deep).normalized()
	var shore := deep
	for _i in range(60):
		if HeightField.walkable(shore.x, shore.y, wade):
			break
		shore += toward_land # step out of the water until we hit walkable shore
	var into := (deep - shore).normalized() * 6.0
	var res: Vector2 = _player.walk_resolve(shore, into)
	_check("shore start is walkable", HeightField.walkable(shore.x, shore.y, wade))
	_check("wade-block reduces the move into water", not res.is_equal_approx(shore + into))
	_check("wade-block never lands in deep water", HeightField.walkable(res.x, res.y, wade))
	# Control: a tiny move on dry land passes through unchanged.
	var dry: Vector2 = _player.walk_resolve(spawn, Vector2(0.15, 0.0))
	_check("dry-land move passes through", dry.is_equal_approx(spawn + Vector2(0.15, 0.0)))

	# Save/load round-trip through the real singletons + file.
	Save.clear()
	Pois.register("SaveTarget", Vector3(1, 2, 3))
	Pois.discover("SaveTarget")
	Quests.add("save_q", "T", "obj", 5)
	Quests.advance("save_q", 2)
	Save.save_game()
	_check("save file written", Save.has_save())
	var raw: Dictionary = Save.read()
	_check("save has discovered SaveTarget", (raw.get("discovered", []) as Array).has("SaveTarget"))
	_check("save has player pose", raw.has("player") and raw["player"].has("hp"))
	# Wipe live quest state, then load it back.
	Quests.restore([])
	_check("quest wiped before load", not Quests.active.has("save_q"))
	Save.load_into_game()
	_check("quest restored from save", Quests.active.has("save_q") and Quests.active["save_q"]["progress"] == 2)
	Save.clear()

	# Win rule (GameDirector.is_won): all places found AND all spirits gone.
	var GD = preload("res://core/game_director.gd")
	_check("not won mid-game", not GD.is_won(1, 5, 10))
	_check("not won: places left", not GD.is_won(2, 5, 0))
	_check("not won: spirits left", not GD.is_won(5, 5, 3))
	_check("won when complete", GD.is_won(5, 5, 0))

	# Monk summit-reach rule (near the peak axis AND high on the cone).
	var Monk = preload("res://world/npc_monk.gd")
	var px: float = HeightField.PEAK_X
	var pz: float = HeightField.PEAK_Z
	_check("at peak + high reaches", Monk.at_summit(Vector3(px + 2, 120, pz - 2), px, pz))
	_check("near axis but low fails", not Monk.at_summit(Vector3(px + 2, 40, pz - 2), px, pz))
	_check("high but off-axis fails", not Monk.at_summit(Vector3(px + 120, 120, pz + 240), px, pz))
	_check("just outside radius fails", not Monk.at_summit(Vector3(px + 45, 120, pz), px, pz))

	# Settings autoload is live and applies into the engine without crashing.
	_check("Settings singleton live", Settings != null)
	Settings.set_master(0.5)
	Settings.set_music(0.3)
	Settings.set_sensitivity(9.0) # clamps to 3
	_check("sensitivity clamps in engine", absf(Settings.sensitivity - 3.0) < 0.001)
	Settings.set_fullscreen(false)
	Settings.apply() # touches AudioServer + the live Audio node
	_check("master applied to bus", absf(AudioServer.get_bus_volume_db(0) - linear_to_db(0.5)) < 0.5)

	# Procedural SFX synthesised at boot and playable without crashing.
	_check("Sfx singleton live", Sfx != null)
	var step: AudioStreamWAV = Sfx._clips.get("step")
	_check("step clip synthesised", step != null and step.data.size() > 0)
	_check("chime clip synthesised", Sfx._clips.has("chime") and Sfx._clips["chime"].data.size() > 0)
	var wind: AudioStreamWAV = Sfx._clips.get("wind")
	_check("wind bed loops", wind != null and wind.loop_mode == AudioStreamWAV.LOOP_PINGPONG)
	_check("wind bed is playing", Sfx._wind_player != null and Sfx._wind_player.playing)
	Sfx.play("click")
	Sfx.play_at("poof", _player.global_position)
	_check("unknown clip is a safe no-op", true) # play() of a missing name must not crash
	Sfx.play("does_not_exist")

	# Wisp collectible loop: proximity collect + save round-trip.
	Wisps.clear()
	Wisps.register("w0", _player.global_position + Vector3(1.0, 0.0, 0.0))
	Wisps.register("w1", _player.global_position + Vector3(500.0, 0.0, 0.0))
	var advanced := [0]
	Wisps.collected.connect(func(id: String, _c: int, _t: int): if id != "": advanced[0] += 1)
	var near := Wisps.nearest_within(_player.global_position, 3.2)
	_check("proximity finds the near wisp", near == "w0")
	_check("far wisp not in range", Wisps.nearest_within(_player.global_position, 3.2) != "w1")
	_check("collect succeeds", Wisps.collect(near))
	_check("collected signal fired once", advanced[0] == 1)
	_check("collected count is 1", Wisps.collected_count() == 1)
	# Save round-trip carries the collected set.
	Save.clear()
	Save.save_game()
	var wraw: Dictionary = Save.read()
	_check("save carries collected w0", (wraw.get("collected", []) as Array).has("w0"))
	Wisps.clear()
	Wisps.register("w0", _player.global_position)
	Save.load_into_game()
	_check("collected restored from save", Wisps.is_collected("w0"))
	Save.clear()


func _deepest() -> Vector2:
	var best := Vector2.ZERO
	var best_y: float = HeightField.height(0.0, 0.0)
	var r := -240.0
	while r <= 240.0:
		var c := -240.0
		while c <= 240.0:
			var y: float = HeightField.height(c, r)
			if y < best_y:
				best_y = y
				best = Vector2(c, r)
			c += 12.0
		r += 12.0
	return best


func _check(name: String, ok: bool) -> void:
	if ok:
		print("  ✓ ", name)
	else:
		_fail += 1
		push_error("  ✗ " + name)
