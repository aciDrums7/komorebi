extends SceneTree
## Headless tests for the wisp collectible registry: collection tracking, the pure
## proximity query, and save-list restore. Instantiates wisps.gd directly (plain Node).

func _initialize() -> void:
	var W = load("res://world/wisps.gd").new()
	var failures := 0

	W.register("a", Vector3(0, 0, 0))
	W.register("b", Vector3(10, 0, 0))
	W.register("c", Vector3(0, 0, 100))
	failures += _check("total counts registered", W.total() == 3)
	failures += _check("none collected yet", W.collected_count() == 0)

	# Proximity: nearest uncollected within radius.
	failures += _check("nearest within radius", W.nearest_within(Vector3(1, 0, 0), 3.0) == "a")
	failures += _check("nothing in tiny radius far away", W.nearest_within(Vector3(50, 0, 0), 3.0) == "")
	failures += _check("picks closer of two", W.nearest_within(Vector3(9, 0, 0), 5.0) == "b")

	# Collect + idempotency.
	failures += _check("first collect is new", W.collect("a") == true)
	failures += _check("collected count rises", W.collected_count() == 1)
	failures += _check("a is collected", W.is_collected("a"))
	failures += _check("re-collect is not new", W.collect("a") == false)
	failures += _check("empty id ignored", W.collect("") == false)
	failures += _check("unregistered id ignored", W.collect("zzz") == false)

	# A collected wisp drops out of the proximity query.
	failures += _check("collected wisp skipped by proximity", W.nearest_within(Vector3(1, 0, 0), 3.0) == "")

	# Save-list restore.
	var ids: Array = W.collected_list()
	var W2 = load("res://world/wisps.gd").new()
	W2.register("a", Vector3.ZERO)
	W2.register("b", Vector3(10, 0, 0))
	W2.register("c", Vector3(0, 0, 100))
	W2.restore_collected(ids)
	failures += _check("restored collected count", W2.collected_count() == 1)
	failures += _check("restored a", W2.is_collected("a"))
	failures += _check("b still uncollected", not W2.is_collected("b"))

	print("TEST test_wisps: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
