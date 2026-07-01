extends Node
## HeightField — the single source of terrain truth (autoload singleton).
## Ported from the Three.js prototype: seeded fbm hills + ridged foothills + a
## dominant "Monte Pelatos" stratovolcano cone, with lake basins below water.
## Pure functions sampled by terrain, scatter, player, landmarks — no other module
## computes elevation.

const WORLD_SEED := 1374
const WATER_LEVEL := 0.0

# Monte Pelatos (the sacred peak) — dominant cone south of spawn.
const PEAK_X := 0.0
const PEAK_Z := -180.0
const PEAK_RADIUS := 155.0
const PEAK_HEIGHT := 132.0

const SPAWN_CLEARING_RADIUS := 14.0

var _base := FastNoiseLite.new()
var _ridge := FastNoiseLite.new()
var _detail := FastNoiseLite.new()
var _spawn := Vector2(INF, INF)

func _init() -> void:
	_base.seed = WORLD_SEED
	_base.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_base.frequency = 0.0045
	_base.fractal_type = FastNoiseLite.FRACTAL_FBM
	_base.fractal_octaves = 4

	_ridge.seed = WORLD_SEED + 1
	_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_ridge.frequency = 0.006

	_detail.seed = WORLD_SEED + 2
	_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_detail.frequency = 0.05


# add = elevation contribution, mask = 0 at base .. 1 at axis.
func _peak(x: float, z: float) -> Vector2:
	var dx := x - PEAK_X
	var dz := z - PEAK_Z
	var d := sqrt(dx * dx + dz * dz)
	var t := maxf(0.0, 1.0 - d / PEAK_RADIUS)
	if t <= 0.0:
		return Vector2.ZERO
	var profile := pow(t, 1.55)
	if t > 0.93:
		profile -= (t - 0.93) * 2.2 # crater dimple
	return Vector2(profile * PEAK_HEIGHT, t)


func height(x: float, z: float) -> float:
	var h := _base.get_noise_2d(x, z) # fbm, ~-1..1
	var r := 1.0 - absf(_ridge.get_noise_2d(x, z))
	var ridge := pow(r, 3.0)
	var base := h * 20.0 + ridge * ridge * 30.0 * maxf(0.0, h)
	if base < 2.0:
		base -= (2.0 - base) * 0.6 # carve lake basins deeper
	var cone := _peak(x, z)
	var detail := _detail.get_noise_2d(x, z) * 1.4 * (1.0 - 0.75 * cone.y)
	return base + cone.x + detail


func slope(x: float, z: float) -> float:
	var e := 1.5
	var hx := height(x + e, z) - height(x - e, z)
	var hz := height(x, z + e) - height(x, z - e)
	return minf(1.0, sqrt(hx * hx + hz * hz) / (e * 2.0) * 0.5)


# How far the ground at (x,z) sits below the waterline (0 on dry land).
func submersion(x: float, z: float) -> float:
	return maxf(0.0, WATER_LEVEL - height(x, z))


# Walkable = dry land or shallow enough to wade (ground no deeper than `wade` below
# water). Used to stop the player walking into the deep lake.
func walkable(x: float, z: float, wade: float) -> bool:
	return height(x, z) >= WATER_LEVEL - wade


# Analytic surface normal from the height gradient. Shared by terrain across chunk
# boundaries, so adjacent chunks shade identically — no per-chunk normal seams.
func normal_at(x: float, z: float) -> Vector3:
	var e := 1.0
	var hl := height(x - e, z)
	var hr := height(x + e, z)
	var hd := height(x, z - e)
	var hu := height(x, z + e)
	return Vector3(hl - hr, 2.0 * e, hd - hu).normalized()


# Gentle, dry, open spot biased north so looking south frames Monte Pelatos.
func get_spawn() -> Vector2:
	if _spawn.x != INF:
		return _spawn
	var best := Vector2(0.0, 30.0)
	var best_score := -INF
	var r := 12.0
	while r <= 110.0:
		var a := 0.0
		while a < TAU:
			var x := cos(a) * r
			var z := sin(a) * r
			var y := height(x, z)
			if y > WATER_LEVEL + 2.5 and y <= 16.0:
				var score := -slope(x, z) * 6.0 - absf(y - 6.0) * 0.2 + z * 0.03
				if score > best_score:
					best_score = score
					best = Vector2(x, z)
			a += PI / 12.0
		r += 8.0
	_spawn = best
	return _spawn
