extends Node
## Hostile-spirit registry (autoload `Spirits`). Spirits register on spawn; the player's
## ki pulse asks this for the ones in a frontal cone and damages them. Decoupled: the
## player never holds enemy references. The cone test is a pure static so it's unit-
## testable without a scene.

signal count_changed(remaining: int)
signal spirit_cleansed() # one spirit dissolved (death only)

var _active: Array = []


func add(spirit: Node3D) -> void:
	_active.append(spirit)
	count_changed.emit(_active.size())


# Called from a spirit's death. Fires `spirit_cleansed` so quests can score it.
func remove(spirit: Node3D) -> void:
	_active.erase(spirit)
	spirit_cleansed.emit()
	count_changed.emit(_active.size())


func remaining() -> int:
	return _active.size()


# Pure geometry: is `target` within `rng` of `origin` and inside the cone of half-angle
# acos(cos_min) around unit `fwd`?
static func in_cone(target: Vector3, origin: Vector3, fwd: Vector3, rng: float, cos_min: float) -> bool:
	var to := target - origin
	var d := to.length()
	if d < 0.001 or d > rng:
		return false
	return fwd.dot(to / d) >= cos_min


# Damage every registered spirit inside the ki cone. Returns how many were hit.
func damage_in_cone(origin: Vector3, fwd: Vector3, rng: float, cos_min: float, dmg: float) -> int:
	var hits := 0
	for s in _active.duplicate(): # duplicate: hurt() may free + unregister mid-loop
		if not is_instance_valid(s):
			continue
		if in_cone(s.global_position, origin, fwd, rng, cos_min):
			s.hurt(dmg)
			hits += 1
	return hits
