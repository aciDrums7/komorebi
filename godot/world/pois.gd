extends Node
## Points-of-interest registry (autoload `Pois`). Landmarks register a name + world
## position; the HUD asks which one the player is looking at. Decoupled: producers
## (landmarks) and the consumer (HUD) never reference each other, only this singleton.

const MAX_DIST := 600.0
const FOCUS_MIN_DOT := 0.985 # ~10° cone — must look almost straight at it

signal discovered(poi_name: String, count: int, total: int)

var _pois: Array[Dictionary] = []
var _found: Dictionary = {} # name -> true (a discovery set)


func clear() -> void:
	_pois.clear()
	_found.clear()


func register(poi_name: String, pos: Vector3) -> void:
	_pois.append({"name": poi_name, "pos": pos})


func total() -> int:
	return _pois.size()


func discovered_count() -> int:
	return _found.size()


func is_discovered(poi_name: String) -> bool:
	return _found.has(poi_name)


# Mark a POI discovered the first time the player looks at it. Returns true if newly
# discovered (so the HUD can toast it once).
func discover(poi_name: String) -> bool:
	if poi_name == "" or _found.has(poi_name) or not _is_registered(poi_name):
		return false
	_found[poi_name] = true
	discovered.emit(poi_name, _found.size(), _pois.size())
	return true


func _is_registered(poi_name: String) -> bool:
	for p in _pois:
		if p["name"] == poi_name:
			return true
	return false


# --- Save/load ---

func discovered_list() -> Array:
	return _found.keys()


func restore_discovered(names: Array) -> void:
	for n in names:
		if _is_registered(n):
			_found[n] = true
	discovered.emit("", _found.size(), _pois.size()) # nudge the HUD counter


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
