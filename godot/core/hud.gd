class_name Hud
extends CanvasLayer
## Heads-up display. Owns no game state — reads the camera, the Pois singleton, the
## Spirits singleton, and the player's health signal each frame.
##   - discovery label (BotW / No Man's Sky style) for the focused POI
##   - centre crosshair
##   - health bar (bottom-left)
##   - spirits-remaining counter (top-right)

const FADE := 6.0

var _label: Label
var _shown := ""
var _crosshair: Panel
var _hp_bar: ProgressBar
var _spirits: Label


func _ready() -> void:
	_label = Label.new()
	_label.anchor_left = 0.0
	_label.anchor_right = 1.0
	_label.anchor_top = 0.74
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 34)
	_label.add_theme_color_override("font_color", Color(0.97, 0.93, 0.80))
	_label.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.06, 0.9))
	_label.add_theme_constant_override("outline_size", 6)
	_label.modulate.a = 0.0
	add_child(_label)

	# Crosshair: a small soft dot at screen centre.
	_crosshair = Panel.new()
	_crosshair.size = Vector2(6, 6)
	_crosshair.anchor_left = 0.5
	_crosshair.anchor_top = 0.5
	_crosshair.offset_left = -3
	_crosshair.offset_top = -3
	_crosshair.offset_right = 3
	_crosshair.offset_bottom = 3
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.95, 0.95, 0.9, 0.7)
	cs.corner_radius_top_left = 3
	cs.corner_radius_top_right = 3
	cs.corner_radius_bottom_left = 3
	cs.corner_radius_bottom_right = 3
	_crosshair.add_theme_stylebox_override("panel", cs)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_crosshair)

	# Health bar, bottom-left.
	_hp_bar = ProgressBar.new()
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = 100.0
	_hp_bar.value = 100.0
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(260, 18)
	_hp_bar.anchor_top = 1.0
	_hp_bar.anchor_bottom = 1.0
	_hp_bar.offset_left = 28
	_hp_bar.offset_top = -46
	_hp_bar.offset_right = 28 + 260
	_hp_bar.offset_bottom = -28
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.06, 0.06, 0.55)
	var fg := StyleBoxFlat.new()
	fg.bg_color = Color(0.55, 0.80, 0.50)
	_hp_bar.add_theme_stylebox_override("background", bg)
	_hp_bar.add_theme_stylebox_override("fill", fg)
	add_child(_hp_bar)

	# Spirits-remaining counter, top-right.
	_spirits = Label.new()
	_spirits.anchor_left = 1.0
	_spirits.anchor_right = 1.0
	_spirits.offset_left = -240
	_spirits.offset_top = 24
	_spirits.offset_right = -28
	_spirits.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_spirits.add_theme_font_size_override("font_size", 20)
	_spirits.add_theme_color_override("font_color", Color(0.80, 0.86, 1.0))
	_spirits.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.08, 0.9))
	_spirits.add_theme_constant_override("outline_size", 5)
	add_child(_spirits)

	Spirits.count_changed.connect(_on_spirits)
	_on_spirits(Spirits.remaining())

	# Bind to the player's health once it exists.
	call_deferred("_bind_player")


func _bind_player() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p and p.has_signal("health_changed"):
		p.health_changed.connect(_on_health)


func _on_health(hp: float, max_hp: float) -> void:
	_hp_bar.max_value = max_hp
	_hp_bar.value = hp


func _on_spirits(remaining: int) -> void:
	_spirits.text = "Spiriti  %d" % remaining if remaining > 0 else "Quiete"


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var name := Pois.focused(cam)
	if name != "" and name != _shown:
		_shown = name
		_label.text = name
	var target := 1.0 if (_shown != "" and name == _shown) else 0.0
	_label.modulate.a = move_toward(_label.modulate.a, target, FADE * delta)
	if _label.modulate.a <= 0.001:
		_shown = ""
