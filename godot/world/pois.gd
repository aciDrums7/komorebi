extends Node
## Points-of-interest registry (autoload `Pois`). Landmarks register a name + world
## position; the HUD asks which one the player is looking at. Decoupled: producers
## (landmarks) and the consumer (HUD) never reference each other, only this singleton.

const MAX_DIST := 600.0
const FOCUS_MIN_DOT := 0.985 # ~10° cone — must look almost straight at it

var _pois: Array[Dictionary] = []


func clear() -> void:
	_pois.clear()


func register(poi_name: String, pos: Vector3) -> void:
	_pois.append({"name": poi_name, "pos": pos})


# Core, testable without a Camera3D: which POI sits inside the look cone from `pos`
# along unit `fwd`. Returns "" if none. Ties broken by most-centered.
func focused_at(pos: Vector3, fwd: Vector3) -> String:
	var best := ""
	var best_dot := FOCUS_MIN_DOT
	for p in _pois:
		var to: Vector3 = p["pos"] - pos
		var dist := to.length()
		if dist < 0.001 or dist > MAX_DIST:
			continue
		var d := fwd.dot(to / dist)
		if d > best_dot:
			best_dot = d
			best = p["name"]
	return best


func focused(cam: Camera3D) -> String:
	if cam == null:
		return ""
	var fwd := -cam.global_transform.basis.z
	return focused_at(cam.global_position, fwd.normalized())
