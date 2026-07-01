extends Node
## Collectible "fuochi fatui" (will-o'-wisps) registry (autoload `Wisps`). Closes the
## traversal loop: drifting motes scattered across the island — some tucked on high
## ledges the chained jump must reach. The spawner registers each wisp's id + position
## and collects on proximity; this singleton owns the set and the pure proximity query,
## so the collection logic is testable without physics. Mirrors the Pois pattern.

signal collected(id: String, count: int, total: int)

var _wisps: Array[Dictionary] = []
var _got: Dictionary = {} # id -> true


func clear() -> void:
	_wisps.clear()
	_got.clear()


func register(id: String, pos: Vector3) -> void:
	_wisps.append({"id": id, "pos": pos})


func total() -> int:
	return _wisps.size()


func collected_count() -> int:
	return _got.size()


func is_collected(id: String) -> bool:
	return _got.has(id)


# Collect a wisp. Returns true if newly collected (so the spawner/HUD react once).
func collect(id: String) -> bool:
	if id == "" or _got.has(id) or not _is_registered(id):
		return false
	_got[id] = true
	collected.emit(id, _got.size(), _wisps.size())
	return true


func _is_registered(id: String) -> bool:
	for w in _wisps:
		if w["id"] == id:
			return true
	return false


# Pure proximity query: the nearest UNCOLLECTED wisp within `radius` of `pos`, or "".
# Testable without a live player.
func nearest_within(pos: Vector3, radius: float) -> String:
	var best := ""
	var best_d := radius
	for w in _wisps:
		if _got.has(w["id"]):
			continue
		var d: float = (w["pos"] as Vector3).distance_to(pos)
		if d < best_d:
			best_d = d
			best = w["id"]
	return best


# --- Save/load ---

func collected_list() -> Array:
	return _got.keys()


func restore_collected(ids: Array) -> void:
	for id in ids:
		if _is_registered(id):
			_got[id] = true
	collected.emit("", _got.size(), _wisps.size()) # nudge the HUD counter
