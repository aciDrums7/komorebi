class_name Hud
extends CanvasLayer
## Discovery label. Shows the name of whatever POI the player is looking at (BotW /
## No Man's Sky style), fading in when focused and out when the gaze leaves. Reads the
## current camera + the Pois singleton each frame; owns no game state.

const FADE := 6.0

var _label: Label
var _shown := ""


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
