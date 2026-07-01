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

	# Walkability: spawn is dry (walkable, no submersion); a deep lake point is not
	# walkable and is submerged. Scan for the deepest point in the play area.
	failures += _check("spawn walkable", hf.walkable(s.x, s.y, 1.1))
	failures += _check("spawn not submerged", hf.submersion(s.x, s.y) == 0.0)
	var deep := _deepest(hf)
	failures += _check("a deep lake point exists", hf.height(deep.x, deep.y) < hf.WATER_LEVEL - 2.0)
	failures += _check("deep water not walkable", not hf.walkable(deep.x, deep.y, 1.1))
	failures += _check("deep water is submerged", hf.submersion(deep.x, deep.y) > 1.1)

	print("TEST test_height_field: ", "PASS" if failures == 0 else "FAIL (%d)" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> int:
	if not ok:
		push_error("  ✗ %s" % name)
		return 1
	return 0


# Coarsely scan the play area for the deepest (most submerged) point — a lake basin.
func _deepest(hf) -> Vector2:
	var best := Vector2(0.0, 0.0)
	var best_y: float = hf.height(0.0, 0.0)
	var r := -240.0
	while r <= 240.0:
		var c := -240.0
		while c <= 240.0:
			var y: float = hf.height(c, r)
			if y < best_y:
				best_y = y
				best = Vector2(c, r)
			c += 12.0
		r += 12.0
	return best
