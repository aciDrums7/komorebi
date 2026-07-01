extends SceneTree
## Headless tests for Settings serialisation + clamping + the ConfigFile round-trip.
## Pure: the script is instantiated without entering the tree, so `_ready`/`apply`
## (which touch AudioServer + the Audio node) never fire.

func _initialize() -> void:
	var failures := 0
	var S = load("res://core/settings.gd").new()

	# --- Defaults + dict round-trip ---
	var d: Dictionary = S.to_dict()
	failures += _check("to_dict has all keys", d.has("master_volume") and d.has("music_volume")
		and d.has("sensitivity") and d.has("fullscreen"))

	# --- from_dict clamps out-of-range values ---
	S.from_dict({"master_volume": 5.0, "music_volume": -1.0, "sensitivity": 99.0, "fullscreen": true})
	failures += _check("master clamps to 1", is_equal_approx(S.master_volume, 1.0))
	failures += _check("music clamps to 0", is_equal_approx(S.music_volume, 0.0))
	failures += _check("sensitivity clamps to 3", is_equal_approx(S.sensitivity, 3.0))
	failures += _check("fullscreen set", S.fullscreen == true)

	# --- from_dict keeps current value for missing keys ---
	S.from_dict({})
	failures += _check("missing key keeps prior master", is_equal_approx(S.master_volume, 1.0))

	# --- ConfigFile save/load round-trip (user:// works headless) ---
	S.master_volume = 0.42
	S.music_volume = 0.31
	S.sensitivity = 1.75
	S.fullscreen = false
	S.save_settings()
	var S2 = load("res://core/settings.gd").new()
	# Perturb, then load over it.
	S2.master_volume = 0.0
	S2.load_settings()
	failures += _check("master round-trips", is_equal_approx(S2.master_volume, 0.42))
	failures += _check("music round-trips", is_equal_approx(S2.music_volume, 0.31))
	failures += _check("sensitivity round-trips", is_equal_approx(S2.sensitivity, 1.75))
	failures += _check("fullscreen round-trips", S2.fullscreen == false)

	# clean up the settings file so it can't leak into other runs
	DirAccess.remove_absolute(ProjectSettings.globalize_path(S.PATH))

	print("TEST test_settings: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
