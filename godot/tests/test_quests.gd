extends SceneTree
## Headless tests for the Quests journal. Instantiates quests.gd directly (plain Node).

func _initialize() -> void:
	var Q = load("res://core/quests.gd").new()
	var failures := 0

	Q.add("q1", "Title", "do a thing", 3)
	failures += _check("added not done", not Q.is_done("q1"))
	failures += _check("tracked is q1", Q.tracked().get("id", "") == "q1")

	Q.advance("q1", 1)
	failures += _check("progress 1", Q.active["q1"]["progress"] == 1)
	failures += _check("still not done", not Q.is_done("q1"))

	# Overshoot clamps to target and completes.
	Q.advance("q1", 10)
	failures += _check("progress clamped to 3", Q.active["q1"]["progress"] == 3)
	failures += _check("now done", Q.is_done("q1"))
	failures += _check("tracked empty when all done", Q.tracked().is_empty())

	# Advancing a done quest is a no-op; unknown id is ignored.
	Q.advance("q1", 1)
	failures += _check("done stays at target", Q.active["q1"]["progress"] == 3)
	Q.advance("nope", 1) # must not crash

	print("TEST test_quests: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
