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
var _quest: Label
var _dialogue: PanelContainer
var _dialogue_text: Label
var _prompt: Label
var _disc: Label
var _fuochi: Label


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

	# Quest tracker, top-left.
	_quest = Label.new()
	_quest.offset_left = 28
	_quest.offset_top = 24
	_quest.add_theme_font_size_override("font_size", 20)
	_quest.add_theme_color_override("font_color", Color(0.97, 0.93, 0.80))
	_quest.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.06, 0.9))
	_quest.add_theme_constant_override("outline_size", 5)
	add_child(_quest)

	# "Press E" interaction prompt, just under the crosshair.
	_prompt = Label.new()
	_prompt.anchor_left = 0.0
	_prompt.anchor_right = 1.0
	_prompt.anchor_top = 0.56
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 18)
	_prompt.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	_prompt.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.06, 0.9))
	_prompt.add_theme_constant_override("outline_size", 5)
	_prompt.modulate.a = 0.0
	add_child(_prompt)

	# Dialogue panel, bottom-centre.
	_dialogue = PanelContainer.new()
	_dialogue.anchor_left = 0.12
	_dialogue.anchor_right = 0.88
	_dialogue.anchor_top = 0.78
	_dialogue.anchor_bottom = 0.93
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.06, 0.07, 0.09, 0.82)
	ds.set_content_margin_all(18)
	ds.set_corner_radius_all(8)
	_dialogue.add_theme_stylebox_override("panel", ds)
	_dialogue.visible = false
	_dialogue_text = Label.new()
	_dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text.add_theme_font_size_override("font_size", 22)
	_dialogue_text.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86))
	_dialogue.add_child(_dialogue_text)
	add_child(_dialogue)

	# Discovery counter, top-right under the spirits line.
	_disc = Label.new()
	_disc.anchor_left = 1.0
	_disc.anchor_right = 1.0
	_disc.offset_left = -240
	_disc.offset_top = 50
	_disc.offset_right = -28
	_disc.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_disc.add_theme_font_size_override("font_size", 18)
	_disc.add_theme_color_override("font_color", Color(0.93, 0.86, 0.60))
	_disc.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.06, 0.9))
	_disc.add_theme_constant_override("outline_size", 5)
	add_child(_disc)

	# Wisp counter, top-right under the discovery line.
	_fuochi = Label.new()
	_fuochi.anchor_left = 1.0
	_fuochi.anchor_right = 1.0
	_fuochi.offset_left = -240
	_fuochi.offset_top = 74
	_fuochi.offset_right = -28
	_fuochi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fuochi.add_theme_font_size_override("font_size", 18)
	_fuochi.add_theme_color_override("font_color", Color(0.66, 0.86, 1.0))
	_fuochi.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.08, 0.9))
	_fuochi.add_theme_constant_override("outline_size", 5)
	add_child(_fuochi)

	Spirits.count_changed.connect(_on_spirits)
	_on_spirits(Spirits.remaining())

	Pois.discovered.connect(_on_discovered)
	call_deferred("_refresh_disc")

	Wisps.collected.connect(_on_collected)
	call_deferred("_refresh_fuochi")

	Quests.quest_added.connect(_refresh_quest)
	Quests.quest_updated.connect(_refresh_quest)
	Quests.quest_completed.connect(_refresh_quest)

	Dialogue.opened.connect(_on_dialogue_open)
	Dialogue.advanced.connect(_on_dialogue_line)
	Dialogue.closed.connect(_on_dialogue_close)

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


func _refresh_disc() -> void:
	_disc.text = "Luoghi  %d/%d" % [Pois.discovered_count(), Pois.total()]


func _on_discovered(poi_name: String, _count: int, _total: int) -> void:
	_refresh_disc()
	Sfx.play("chime")
	# Toast the discovery through the focus label with a star.
	_shown = poi_name
	_label.text = "✦  %s" % poi_name
	_label.modulate.a = 1.0


func _refresh_fuochi() -> void:
	if Wisps.total() == 0:
		_fuochi.text = ""
		return
	_fuochi.text = "Fuochi  %d/%d" % [Wisps.collected_count(), Wisps.total()]


func _on_collected(id: String, _count: int, _total: int) -> void:
	_refresh_fuochi()
	if id == "": # restore nudge, no toast
		return
	Sfx.play("chime", 1.25)
	_shown = id
	_label.text = "✦  Fuoco fatuo"
	_label.modulate.a = 1.0


func _refresh_quest(_q: Dictionary = {}) -> void:
	var q := Quests.tracked()
	if q.is_empty():
		# Show the most recent completed quest briefly, else nothing.
		_quest.text = ""
		return
	_quest.text = "✦ %s\n   %s  (%d/%d)" % [q["title"], q["objective"], q["progress"], q["target"]]


func _on_dialogue_open(speaker: String) -> void:
	_dialogue.visible = true
	_dialogue_text.text = "%s\n\n%s" % [speaker, Dialogue.current()]


func _on_dialogue_line(line: String) -> void:
	_dialogue_text.text = "%s\n\n%s" % [Dialogue.speaker(), line]


func _on_dialogue_close() -> void:
	_dialogue.visible = false


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var name := Pois.focused(cam)
	if name != "":
		Pois.discover(name) # first look reveals it (emits → toast + counter)
	if name != "" and name != _shown:
		_shown = name
		_label.text = name
	var target := 1.0 if (_shown != "" and name == _shown) else 0.0
	_label.modulate.a = move_toward(_label.modulate.a, target, FADE * delta)
	if _label.modulate.a <= 0.001:
		_shown = ""

	# Interaction prompt when looking at a nearby NPC and not already talking.
	var want_prompt := not Dialogue.open and _npc_in_view(cam)
	_prompt.text = "[E]  Parla"
	_prompt.modulate.a = move_toward(_prompt.modulate.a, 1.0 if want_prompt else 0.0, FADE * delta)


func _npc_in_view(cam: Camera3D) -> bool:
	if cam == null:
		return false
	var origin := cam.global_position
	var fwd := (-cam.global_transform.basis.z).normalized()
	for n in get_tree().get_nodes_in_group("npc"):
		var to: Vector3 = (n as Node3D).global_position - origin
		var dist := to.length()
		if dist < 0.01 or dist > 5.0:
			continue
		if fwd.dot(to / dist) > 0.9:
			return true
	return false
