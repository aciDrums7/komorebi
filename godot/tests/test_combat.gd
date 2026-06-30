extends SceneTree
## Headless tests for the ki-cone targeting math (Spirits.in_cone) — the core of
## combat. Pure static, no scene needed.

const S = preload("res://world/spirits.gd")

func _initialize() -> void:
	var failures := 0
	var origin := Vector3.ZERO
	var fwd := Vector3(0.0, 0.0, -1.0)
	var rng := 15.0
	var cos_min := 0.78

	# Dead ahead, in range → hit.
	failures += _check("ahead in range", S.in_cone(Vector3(0, 0, -8), origin, fwd, rng, cos_min))

	# Behind → miss.
	failures += _check("behind misses", not S.in_cone(Vector3(0, 0, 8), origin, fwd, rng, cos_min))

	# In front but too far → miss.
	failures += _check("too far misses", not S.in_cone(Vector3(0, 0, -40), origin, fwd, rng, cos_min))

	# In range but ~60° off-axis (outside ~39° cone) → miss.
	var side := Vector3(-7.0, 0.0, -4.0) # ~60° from -Z
	failures += _check("wide off-axis misses", not S.in_cone(side, origin, fwd, rng, cos_min))

	# Slightly off-axis (~20°) within range → hit.
	var near_axis := Vector3(-2.0, 0.0, -8.0)
	failures += _check("slight off-axis hits", S.in_cone(near_axis, origin, fwd, rng, cos_min))

	print("TEST test_combat: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
