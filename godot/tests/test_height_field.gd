extends SceneTree
## Headless tests for the HeightField oracle. Instantiates the script directly
## (it inits in _init, no tree needed) so it runs without autoload wiring.

func _initialize() -> void:
	var HF := load("res://world/height_field.gd")
	var hf = HF.new()
	var failures := 0

	# Deterministic: same input → same output.
	failures += _check("determinism", is_equal_approx(hf.height(12.3, -4.5), hf.height(12.3, -4.5)))

	# Monte Pelatos cone dominates near its axis.
	var summit: float = hf.height(hf.PEAK_X, hf.PEAK_Z)
	failures += _check("peak is tall (>100)", summit > 100.0)

	# Far from the peak, terrain is modest (no runaway).
	var flat: float = hf.height(300.0, 300.0)
	failures += _check("away from peak is modest (<40)", absf(flat) < 40.0)

	# Spawn is dry, gentle land.
	var s: Vector2 = hf.get_spawn()
	var sy: float = hf.height(s.x, s.y)
	failures += _check("spawn above water", sy > hf.WATER_LEVEL + 2.0)
	failures += _check("spawn below treeline", sy <= 16.0)

	# Analytic normals: unit length, point generally upward, deterministic (so chunk
	# edges shade identically — the seam fix).
	var n: Vector3 = hf.normal_at(40.0, -20.0)
	failures += _check("normal is unit length", absf(n.length() - 1.0) < 0.001)
	failures += _check("normal points up", n.y > 0.0)
	failures += _check("normal deterministic", hf.normal_at(40.0, -20.0).is_equal_approx(n))

	print("TEST test_height_field: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0
