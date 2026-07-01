extends Node
## Player settings (autoload `Settings`): audio volumes, look sensitivity, fullscreen.
## Persisted to a small ConfigFile, separate from the save game so preferences survive
## a fresh start. `apply()` pushes the values into the engine (audio bus, window mode);
## the player reads `sensitivity` directly. Pure `to_dict`/`from_dict` keep it testable.

const PATH := "user://settings.cfg"
const MUSIC_BASE_DB := -7.0 # matches Audio's default player gain

var master_volume := 0.9 # 0..1
var music_volume := 0.7  # 0..1
var sensitivity := 1.0   # 0.2..3.0 multiplier on the base look speed
var fullscreen := false


func _ready() -> void:
	load_settings()
	apply()


func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	# Music rides on the single Audio player. Reach it by path so this script carries no
	# autoload-global reference and stays safe to preload in --script test contexts.
	var audio := get_node_or_null("/root/Audio")
	if audio and audio.has_method("set_gain"):
		audio.set_gain(MUSIC_BASE_DB + linear_to_db(maxf(music_volume, 0.0001)))
	var win := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(win)


func set_master(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	apply()


func set_music(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	apply()


func set_sensitivity(v: float) -> void:
	sensitivity = clampf(v, 0.2, 3.0)


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	apply()


func to_dict() -> Dictionary:
	return {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sensitivity": sensitivity,
		"fullscreen": fullscreen,
	}


func from_dict(d: Dictionary) -> void:
	master_volume = clampf(float(d.get("master_volume", master_volume)), 0.0, 1.0)
	music_volume = clampf(float(d.get("music_volume", music_volume)), 0.0, 1.0)
	sensitivity = clampf(float(d.get("sensitivity", sensitivity)), 0.2, 3.0)
	fullscreen = bool(d.get("fullscreen", fullscreen))


func save_settings() -> void:
	var cf := ConfigFile.new()
	for k in to_dict():
		cf.set_value("settings", k, to_dict()[k])
	cf.save(PATH)


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	var d := {}
	for k in cf.get_section_keys("settings") if cf.has_section("settings") else []:
		d[k] = cf.get_value("settings", k)
	from_dict(d)
