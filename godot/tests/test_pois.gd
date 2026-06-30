extends SceneTree
## Headless tests for the POI look-cone math. Instantiates pois.gd directly (plain
## Node, no tree/autoload needed) and exercises focused_at.

func _initialize() -> void:
	var P = load("res://world/pois.gd").new()
	var failures := 0

	P.register("Ahead", Vector3(0.0, 0.0, -10.0))

	# Looking straight at it → focused.
	failures += _check("looks at ahead", P.focused_at(Vector3.ZERO, Vector3(0.0, 0.0, -1.0)) == "Ahead")

	# Looking away (behind) → nothing.
	failures += _check("ignores behind", P.focused_at(Vector3.ZERO, Vector3(0.0, 0.0, 1.0)) == "")

	# Looking ~30° off → outside the ~10° cone → nothing.
	var off := Vector3(0.5, 0.0, -0.866).normalized()
	failures += _check("ignores off-axis", P.focused_at(Vector3.ZERO, off) == "")

	# Beyond MAX_DIST → nothing even when centered.
	P.clear()
	P.register("Far", Vector3(0.0, 0.0, -(P.MAX_DIST + 50.0)))
	failures += _check("ignores too far", P.focused_at(Vector3.ZERO, Vector3(0.0, 0.0, -1.0)) == "")

	print("TEST test_pois: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
