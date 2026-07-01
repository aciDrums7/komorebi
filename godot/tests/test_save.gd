extends SceneTree
## Headless tests for save/load serialisation: the Save IO round-trip, POI discovery
## restore, and the quest journal snapshot/restore. All pure (no live tree needed).

func _initialize() -> void:
	var failures := 0

	# --- Save IO round-trip (user:// works headless) ---
	var S = load("res://core/save.gd").new()
	S.clear()
	failures += _check("no save initially", not S.has_save())
	var payload := {"discovered": ["Torii del Lago", "Monte Pelatos"], "n": 3}
	S.write(payload)
	failures += _check("save exists after write", S.has_save())
	var back: Dictionary = S.read()
	failures += _check("discovered round-trips", back.get("discovered", []) == payload["discovered"])
	failures += _check("scalar round-trips", int(back.get("n", 0)) == 3)
	S.clear()
	failures += _check("cleared", not S.has_save())

	# --- POI discovery restore ---
	var P = load("res://world/pois.gd").new()
	P.register("A", Vector3.ZERO)
	P.register("B", Vector3.ONE)
	P.register("C", Vector3(2, 2, 2))
	P.discover("A")
	P.discover("C")
	var P2 = load("res://world/pois.gd").new()
	P2.register("A", Vector3.ZERO)
	P2.register("B", Vector3.ONE)
	P2.register("C", Vector3(2, 2, 2))
	P2.restore_discovered(P.discovered_list())
	failures += _check("restored discovery count", P2.discovered_count() == 2)
	failures += _check("restored A", P2.is_discovered("A"))
	failures += _check("restored C", P2.is_discovered("C"))
	failures += _check("B still hidden", not P2.is_discovered("B"))

	# --- Quest journal snapshot/restore ---
	var Q = load("res://core/quests.gd").new()
	Q.add("q1", "T1", "obj1", 3)
	Q.advance("q1", 2)
	Q.add("q2", "T2", "obj2", 1)
	Q.advance("q2", 1) # completes q2
	var snap: Array = Q.snapshot()
	var Q2 = load("res://core/quests.gd").new()
	Q2.restore(snap)
	failures += _check("restored q1 progress", Q2.active["q1"]["progress"] == 2)
	failures += _check("restored q1 not done", not Q2.is_done("q1"))
	failures += _check("restored q2 done", Q2.is_done("q2"))
	failures += _check("restored order (tracked = q1)", Q2.tracked().get("id", "") == "q1")

	print("TEST test_save: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
