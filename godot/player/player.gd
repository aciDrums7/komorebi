class_name Player
extends Node3D
## First-person walker with chained-jump momentum, ported from the web prototype.
## Terrain-follow is kinematic (samples HeightField), so no collision meshes are
## needed. Camera rig: this node = yaw, Head child = pitch (spring-arm-ready for a
## future BG3 third-person zoom).

const EYE := 1.7
const WALK := 7.5
const SPRINT := 13.5
const GRAVITY := -24.0
const JUMP := 8.5

const GROUND_ACCEL := 13.0
const AIR_ACCEL := 9.0
const AIR_DRAG := 0.18
const COMBO_WINDOW := 0.22
const JUMP_BUFFER := 0.12
const COMBO_VBOOST := 0.16
const COMBO_HBOOST := 0.22
const COMBO_FWD_ADD := 2.4
const MAX_COMBO := 8
const MAX_HSPEED := 62.0
const LOOK_SENS := 0.0022

var yaw := 0.0
var pitch := 0.0
var hvel := Vector2.ZERO # (x, z) horizontal velocity
var vel_y := 0.0
var on_ground := false

var _space_was := false
var _jump_buffer := 0.0
var _land_timer := 0.0
var jump_combo := 0

var _head: Node3D
var _camera: Camera3D


func _ready() -> void:
	var spot: Vector2 = HeightField.get_spawn()
	var gy: float = HeightField.height(spot.x, spot.y)
	position = Vector3(spot.x, gy + EYE, spot.y)

	_head = Node3D.new()
	add_child(_head)
	_camera = Camera3D.new()
	_head.add_child(_camera)
	_camera.make_current()

	_apply_rig()


# Face a world XZ point (used at spawn to look toward Monte Pelatos).
func face_xz(x: float, z: float) -> void:
	yaw = atan2(x - position.x, z - position.z) + PI


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * LOOK_SENS
		pitch = clampf(pitch - event.relative.y * LOOK_SENS, -PI / 2.0 + 0.05, PI / 2.0 - 0.05)


func _physics_process(delta: float) -> void:
	# Input direction in world space (yaw-relative).
	var fwd_in := (1.0 if _key(KEY_W) else 0.0) - (1.0 if _key(KEY_S) else 0.0)
	var strafe := (1.0 if _key(KEY_D) else 0.0) - (1.0 if _key(KEY_A) else 0.0)
	var sin_y := sin(yaw)
	var cos_y := cos(yaw)
	var ix := -sin_y * fwd_in + cos_y * strafe
	var iz := -cos_y * fwd_in - sin_y * strafe
	var ilen := sqrt(ix * ix + iz * iz)
	if ilen > 0.0:
		ix /= ilen
		iz /= ilen
	var speed := SPRINT if (_key(KEY_SHIFT)) else WALK

	# Jump: edge-detect + small buffer so a press just before landing still chains.
	var space := _key(KEY_SPACE)
	var jump_pressed := space and not _space_was
	_space_was = space
	if jump_pressed:
		_jump_buffer = JUMP_BUFFER
	if _jump_buffer > 0.0:
		_jump_buffer -= delta

	# Horizontal velocity: snappy on ground, momentum-preserving in air.
	if on_ground:
		var k := 1.0 - exp(-GROUND_ACCEL * delta)
		hvel.x += (ix * speed - hvel.x) * k
		hvel.y += (iz * speed - hvel.y) * k
	else:
		hvel.x += ix * AIR_ACCEL * delta
		hvel.y += iz * AIR_ACCEL * delta
		var drag := maxf(0.0, 1.0 - AIR_DRAG * delta)
		hvel *= drag
	if hvel.length() > MAX_HSPEED:
		hvel = hvel.normalized() * MAX_HSPEED

	position.x += hvel.x * delta
	position.z += hvel.y * delta

	# Gravity + terrain follow; landing opens the chain window.
	var ground: float = HeightField.height(position.x, position.z) + EYE
	vel_y += GRAVITY * delta
	position.y += vel_y * delta
	var was_air := not on_ground
	if position.y <= ground:
		position.y = ground
		if vel_y < 0.0:
			vel_y = 0.0
		if was_air:
			on_ground = true
			_land_timer = COMBO_WINDOW
	else:
		on_ground = false
	if _land_timer > 0.0:
		_land_timer -= delta

	# Execute a (possibly chained) jump.
	if on_ground and _jump_buffer > 0.0:
		var chained := _land_timer > 0.0
		jump_combo = mini(jump_combo + 1, MAX_COMBO) if chained else 0
		vel_y = JUMP * (1.0 + jump_combo * COMBO_VBOOST)
		var boost := 1.0 + jump_combo * COMBO_HBOOST
		hvel.x = hvel.x * boost - sin_y * jump_combo * COMBO_FWD_ADD
		hvel.y = hvel.y * boost - cos_y * jump_combo * COMBO_FWD_ADD
		on_ground = false
		_land_timer = 0.0
		_jump_buffer = 0.0

	_apply_rig()


func _apply_rig() -> void:
	rotation.y = yaw
	if _head:
		_head.position.y = EYE
		_head.rotation.x = pitch


func _key(code: int) -> bool:
	return Input.is_physical_key_pressed(code)
