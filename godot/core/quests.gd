extends Node
## Quest journal (autoload `Quests`). Generic and decoupled — it tracks objectives with
## a progress count toward a target and emits as they change. It knows nothing about
## spirits, POIs, or positions; whoever owns a loop calls `advance()`. This keeps one
## journal serving all three core loops (discovery, traversal, NPC quests).

signal quest_added(q: Dictionary)
signal quest_updated(q: Dictionary)
signal quest_completed(q: Dictionary)

var active: Dictionary = {} # id -> {id, title, objective, target, progress, done}
var _order: Array[String] = []


func add(id: String, title: String, objective: String, target: int) -> void:
	if active.has(id):
		return
	var q := {"id": id, "title": title, "objective": objective, "target": target, "progress": 0, "done": false}
	active[id] = q
	_order.append(id)
	quest_added.emit(q)


func advance(id: String, n: int = 1) -> void:
	if not active.has(id):
		return
	var q: Dictionary = active[id]
	if q["done"]:
		return
	q["progress"] = mini(q["target"], q["progress"] + n)
	quest_updated.emit(q)
	if q["progress"] >= q["target"]:
		q["done"] = true
		quest_completed.emit(q)


func is_done(id: String) -> bool:
	return active.has(id) and active[id]["done"]


# --- Save/load ---

# Serialisable list of the quest journal (order preserved).
func snapshot() -> Array:
	var out: Array = []
	for id in _order:
		var q: Dictionary = active[id]
		out.append({"id": q["id"], "title": q["title"], "objective": q["objective"],
			"target": q["target"], "progress": q["progress"], "done": q["done"]})
	return out


func restore(list: Array) -> void:
	active.clear()
	_order.clear()
	for q in list:
		var d := {"id": q["id"], "title": q["title"], "objective": q["objective"],
			"target": int(q["target"]), "progress": int(q["progress"]), "done": bool(q["done"])}
		active[d["id"]] = d
		_order.append(d["id"])
		quest_added.emit(d)


# The most recently added not-yet-done quest, for a single-line HUD tracker.
func tracked() -> Dictionary:
	for i in range(_order.size() - 1, -1, -1):
		var q: Dictionary = active[_order[i]]
		if not q["done"]:
			return q
	return {}
