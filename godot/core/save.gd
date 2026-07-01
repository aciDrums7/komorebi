extends Node
## Save/load (autoload `Save`). Persists the zen-relevant progress — player pose + health,
## discovered POIs, quest journal — to a JSON file in user://. Wandering spirits are
## ambient and simply respawn each session, so they are not saved. IO is separated from
## the snapshot/apply so the JSON round-trip is unit-testable; the live snapshot/apply
## reach the player via the "player" group and the Pois/Quests singletons.

const PATH := "user://komorebi.save"


func has_save() -> bool:
	return FileAccess.file_exists(PATH)


func clear() -> void:
	if has_save():
		DirAccess.remove_absolute(PATH)


# --- IO (pure, testable) ---

func write(state: Dictionary) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))


func read() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


# --- Live snapshot / apply ---

func save_game() -> void:
	var p := _player()
	var state := {
		"discovered": Pois.discovered_list(),
		"collected": Wisps.collected_list(),
		"quests": Quests.snapshot(),
	}
	if p:
		state["player"] = {
			"x": p.global_position.x, "y": p.global_position.y, "z": p.global_position.z,
			"yaw": p.yaw, "hp": p.hp,
		}
	write(state)


func load_into_game() -> void:
	var state := read()
	if state.is_empty():
		return
	if state.has("discovered"):
		Pois.restore_discovered(state["discovered"])
	if state.has("collected"):
		Wisps.restore_collected(state["collected"])
	if state.has("quests"):
		Quests.restore(state["quests"])
	var p := _player()
	if p and state.has("player"):
		var ps: Dictionary = state["player"]
		p.global_position = Vector3(ps["x"], ps["y"], ps["z"])
		p.yaw = ps["yaw"]
		p.hp = ps["hp"]
		p.health_changed.emit(p.hp, p.MAX_HP)


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D
