extends SceneTree
## Headless logic test (Phase 0). Run with:
##   godot --headless --path godot --script res://tests/test_smoke.gd
## Exit code = number of failures (0 = green), so CI can gate on it.

func _initialize() -> void:
	var failures := 0
	failures += _check("math sanity", is_equal_approx(2.0 + 2.0, 4.0))
	failures += _check("vector length", is_equal_approx(Vector3(3, 0, 4).length(), 5.0))
	print("TEST test_smoke: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
