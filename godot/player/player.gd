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

# Combat: a frontal "ki pulse" that dissipates spirits in a short cone.
const MAX_HP := 100.0
const KI_RANGE := 15.0
const KI_COS := 0.78        # ~39° half-angle cone
const KI_DMG := 55.0
const KI_COOLDOWN := 0.45
const HEAL_PER_SEC := 3.0   # slow regen when not being touched
const INTERACT_RANGE := 5.0
const INTERACT_COS := 0.9   # must look fairly straight at the NPC
const WADE_DEPTH := 1.1     # can wade this deep; deeper water blocks on-foot movement
const STEP_STRIDE := 2.4    # metres of ground travel between footstep sounds

signal health_changed(hp: float, max_hp: float)
signal died

var yaw := 0.0
var pitch := 0.0
var hvel := Vector2.ZERO # (x, z) horizontal velocity
var vel_y := 0.0
var on_ground := false

var hp := MAX_HP
var _ki_cd := 0.0
var _hurt_this_frame := false

var _space_was := false
var _e_was := false
var _jump_buffer := 0.0
var _land_timer := 0.0
var jump_combo := 0
var _step_dist := STEP_STRIDE

var _head: Node3D
var _camera: Camera3D


func _ready() -> void:
	add_to_group("player")
	var spot: Vector2 = HeightField.get_spawn()
	var gy: float = HeightField.height(spot.x, spot.y)
	position = Vector3(spot.x, gy + EYE, spot.y)

	_head = Node3D.new()
	add_child(_head)
	_camera = Camera3D.new()
	_head.add_child(_camera)
	_camera.make_current()

	_apply_rig()
	health_changed.emit(hp, MAX_HP)


func take_damage(d: float) -> void:
	if hp <= 0.0:
		return
	hp = maxf(0.0, hp - d)
	_hurt_this_frame = true
	health_changed.emit(hp, MAX_HP)
	if hp <= 0.0:
		died.emit()


func _ki_pulse() -> void:
	if _ki_cd > 0.0 or _camera == null:
		return
	_ki_cd = KI_COOLDOWN
	var origin := _camera.global_position
	var fwd := -_camera.global_transform.basis.z
	Spirits.damage_in_cone(origin, fwd.normalized(), KI_RANGE, KI_COS, KI_DMG)
	_spawn_ki_fx(origin, fwd.normalized())
	Sfx.play("ki")


# Expanding translucent ring that fades — the visible ki burst.
func _spawn_ki_fx(origin: Vector3, fwd: Vector3) -> void:
	var fx := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	fx.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(0.75, 0.9, 1.0, 0.6)
	fx.material_override = mat
	get_tree().current_scene.add_child(fx)
	fx.global_position = origin + fwd * 1.5
	var t := fx.create_tween()
	t.set_parallel(true)
	t.tween_property(fx, "scale", Vector3.ONE * 9.0, 0.3)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.3)
	t.chain().tween_callback(fx.queue_free)


# Face a world XZ point (used at spawn to look toward Monte Pelatos).
func face_xz(x: float, z: float) -> void:
	yaw = atan2(x - position.x, z - position.z) + PI


func _input(event: InputEvent) -> void:
	# Esc is owned by the pause menu (Menus). Left-click captures the mouse, then fires ki.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# First click grabs the mouse; once captured, left-click fires the ki pulse.
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			_ki_pulse()
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := LOOK_SENS * Settings.sensitivity
		yaw -= event.relative.x * sens
		pitch = clampf(pitch - event.relative.y * sens, -PI / 2.0 + 0.05, PI / 2.0 - 0.05)


func _physics_process(delta: float) -> void:
	# Combat cooldown + slow regen when not being touched this frame.
	if _ki_cd > 0.0:
		_ki_cd -= delta
	if not _hurt_this_frame and hp > 0.0 and hp < MAX_HP:
		hp = minf(MAX_HP, hp + HEAL_PER_SEC * delta)
		health_changed.emit(hp, MAX_HP)
	_hurt_this_frame = false

	# Interact (E): advance an open dialogue, else talk to the NPC in view.
	var e := _key(KEY_E)
	if e and not _e_was:
		if Dialogue.open:
			Dialogue.next()
		else:
			_try_interact()
	_e_was = e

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

	# Move — but while grounded, don't walk into deep water (walk_resolve). Airborne
	# moves are free, so chained jumps can still leap across the lake.
	var mv := Vector2(hvel.x * delta, hvel.y * delta)
	if on_ground:
		var here := Vector2(position.x, position.z)
		var res := walk_resolve(here, mv)
		if not res.is_equal_approx(here + mv):
			hvel *= 0.4 # blocked by the shoreline — damp
		position.x = res.x
		position.z = res.y
	else:
		position.x += mv.x
		position.z += mv.y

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

	# Footsteps: play every stride of ground travel; reset in air so the next stride
	# after landing plays promptly.
	if on_ground and hvel.length() > 1.5:
		_step_dist += hvel.length() * delta
		if _step_dist >= STEP_STRIDE:
			_step_dist = 0.0
			Sfx.play("step", randf_range(0.9, 1.12), -4.0)
	elif not on_ground:
		_step_dist = STEP_STRIDE

	_apply_rig()


# Resolve a grounded horizontal move against deep water: take the full move if the
# target is walkable, else slide along whichever axis stays out of the lake. Pure
# (only reads HeightField) so it's directly testable.
func walk_resolve(cur: Vector2, mv: Vector2) -> Vector2:
	var nx := cur.x + mv.x
	var nz := cur.y + mv.y
	if HeightField.walkable(nx, nz, WADE_DEPTH):
		return Vector2(nx, nz)
	var rx := cur.x
	var rz := cur.y
	if HeightField.walkable(nx, cur.y, WADE_DEPTH):
		rx = nx
	if HeightField.walkable(cur.x, nz, WADE_DEPTH):
		rz = nz
	return Vector2(rx, rz)


func _try_interact() -> void:
	if _camera == null:
		return
	var origin := _camera.global_position
	var fwd := (-_camera.global_transform.basis.z).normalized()
	var best: Node = null
	var best_dot := INTERACT_COS
	for n in get_tree().get_nodes_in_group("npc"):
		var to: Vector3 = (n as Node3D).global_position - origin
		var dist := to.length()
		if dist < 0.01 or dist > INTERACT_RANGE:
			continue
		var d := fwd.dot(to / dist)
		if d > best_dot:
			best_dot = d
			best = n
	if best and best.has_method("interact"):
		best.interact()


func _apply_rig() -> void:
	rotation.y = yaw
	if _head:
		_head.position.y = EYE
		_head.rotation.x = pitch


func _key(code: int) -> bool:
	return Input.is_physical_key_pressed(code)
