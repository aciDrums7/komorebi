class_name SpiritSpawner
extends Node3D
## Scatters a handful of hostile spirits across the island, on land and away from the
## spawn so the player isn't ambushed at start. Each gets a home point to wander around.

const COUNT := 10
const RADIUS := 200.0
const MIN_FROM_SPAWN := 45.0
const MIN_Y := 2.0
const MAX_Y := 30.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x5917
	var spawn: Vector2 = HeightField.get_spawn()
	var SpiritScript := preload("res://world/spirit.gd")

	var made := 0
	var attempts := 0
	while made < COUNT and attempts < COUNT * 30:
		attempts += 1
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * RADIUS
		var x := cos(ang) * rad
		var z := sin(ang) * rad
		if Vector2(x - spawn.x, z - spawn.y).length() < MIN_FROM_SPAWN:
			continue
		var y: float = HeightField.height(x, z)
		if y < MIN_Y or y > MAX_Y:
			continue
		var s: Node3D = SpiritScript.new()
		add_child(s)
		s.setup(Vector3(x, y, z), int(rng.randi()))
		made += 1
	print("spirits: spawned ", made)
