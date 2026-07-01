class_name Menus
extends CanvasLayer
## Game shell: a title screen at startup and a pause menu on Esc. Runs while the tree is
## paused (process_mode ALWAYS) with the frozen world vista behind it. Owns the play/pause
## state and the mouse mode; the rest of the game stays unaware of menus.

enum State { MAIN, PLAYING, PAUSED }

var state: int = State.MAIN
var _panel: Control
var _title: Label
var _buttons: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build()
	show_main()


# Called by Main to skip the title (screenshots / tests / --skip-menu).
func begin_immediately() -> void:
	start_game()


func show_main() -> void:
	state = State.MAIN
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_title.text = "Komorebi"
	var items := []
	if Save.has_save():
		items.append(["Continua", _continue])
	items.append(["Esplora", start_game])
	items.append(["Esci", _quit])
	_render_buttons(items)
	_panel.visible = true


func start_game() -> void:
	state = State.PLAYING
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_panel.visible = false


func pause() -> void:
	state = State.PAUSED
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_title.text = "Pausa"
	_render_buttons([["Riprendi", start_game], ["Salva", _save],
		["Menu principale", show_main], ["Esci", _quit]])
	_panel.visible = true


func show_ending(text: String) -> void:
	state = State.MAIN
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_title.text = text
	_title.add_theme_font_size_override("font_size", 40)
	_render_buttons([["Continua a esplorare", start_game], ["Esci", _quit]])
	_panel.visible = true


func _continue() -> void:
	start_game()
	Save.load_into_game()


func _save() -> void:
	Save.save_game()
	# Brief confirmation on the title line.
	_title.text = "Salvato ✓"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if state == State.PLAYING:
			pause()
		elif state == State.PAUSED:
			start_game()
		get_viewport().set_input_as_handled()


func _quit() -> void:
	get_tree().quit()


func _build() -> void:
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.06, 0.07, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(dim)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	_panel.add_child(box)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 64)
	_title.add_theme_color_override("font_color", Color(0.97, 0.93, 0.80))
	_title.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.06, 0.9))
	_title.add_theme_constant_override("outline_size", 8)
	box.add_child(_title)

	var sub := Label.new()
	sub.text = "komorebi — la luce fra gli alberi"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.80, 0.78, 0.66))
	box.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 20)
	box.add_child(spacer)

	_buttons = VBoxContainer.new()
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override("separation", 10)
	box.add_child(_buttons)

	add_child(_panel)


func _render_buttons(items: Array) -> void:
	for c in _buttons.get_children():
		c.queue_free()
	for item in items:
		var b := Button.new()
		b.text = item[0]
		b.custom_minimum_size = Vector2(280, 46)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(item[1])
		_buttons.add_child(b)
