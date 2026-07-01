extends Node
## Music director (autoload `Audio`). Plays the provided OST as a looping playlist.
## ONE track at a time is a hard requirement, so this owns a SINGLE AudioStreamPlayer —
## overlap is physically impossible. Each track's `finished` advances to the next; the
## playlist wraps. Streams are forced non-looping so `finished` actually fires.

const TRACKS: Array[String] = [
	"res://audio/music/atmos.ogg",
	"res://audio/music/mc1_2.ogg",
	"res://audio/music/oleoleole_seconda.ogg",
	"res://audio/music/taratatata.ogg",
]

var _player: AudioStreamPlayer
var _idx := 0


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -7.0
	add_child(_player)
	_player.finished.connect(_advance)
	_play(0)


func _play(i: int) -> void:
	if TRACKS.is_empty():
		return
	_idx = (i % TRACKS.size() + TRACKS.size()) % TRACKS.size()
	var stream := load(TRACKS[_idx]) as AudioStream
	if stream == null:
		push_warning("Audio: missing track %s" % TRACKS[_idx])
		return
	# Don't loop a single track — let it end so the playlist advances.
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_player.stream = stream
	_player.play()


func _advance() -> void:
	_play(_idx + 1)


# Skip to the next track on demand (e.g. a future "next track" key).
func skip() -> void:
	_advance()


# Set the music player gain in dB (driven by Settings' music volume).
func set_gain(db: float) -> void:
	if _player:
		_player.volume_db = db
