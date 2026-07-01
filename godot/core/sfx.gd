extends Node
## Procedural sound effects (autoload `Sfx`). Synthesises small AudioStreamWAV clips at
## boot — no asset files needed — so the zen palette (a soft footstep, the ki whoosh, a
## spirit's poof, a discovery chime, a UI tick) ships in code and stays CC0-free. Plays
## through a small pool of non-positional players; `play_at` spawns a one-shot 3D player
## for world sounds. Volume rides the master bus, so Settings' master slider governs it.

const RATE := 22050
const POOL := 6

var _clips: Dictionary = {}   # name -> AudioStreamWAV
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	_clips["step"] = _noise(0.09, 90.0, 900.0, -12.0)     # soft damped thud
	_clips["ki"] = _sweep(220.0, 660.0, 0.28, -6.0)       # rising whoosh
	_clips["poof"] = _noise(0.45, 30.0, 400.0, -8.0)      # airy dissipation
	_clips["chime"] = _chime([0.0, 3.0, 7.0, 10.0], 1.1)  # pentatonic bell
	_clips["click"] = _sweep(880.0, 1320.0, 0.05, -14.0)  # short UI tick
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(name: String, pitch := 1.0, vol_db := 0.0) -> void:
	var clip: AudioStreamWAV = _clips.get(name)
	if clip == null or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = clip
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()


# One-shot positional sound (e.g. a spirit poof out in the world).
func play_at(name: String, pos: Vector3, pitch := 1.0) -> void:
	var clip: AudioStreamWAV = _clips.get(name)
	if clip == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = clip
	p.pitch_scale = pitch
	p.unit_size = 8.0
	p.max_distance = 60.0
	add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()


# --- synthesis helpers -------------------------------------------------------

# White noise shaped by a one-pole low-pass, with an exponential decay envelope.
func _noise(dur: float, cutoff_hz: float, _hp: float, gain_db: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var a := clampf(cutoff_hz / RATE, 0.0, 1.0)
	var lp := 0.0
	var seed := 1234567
	var g := db_to_linear(gain_db)
	for i in n:
		seed = (seed * 1103515245 + 12345) & 0x7fffffff
		var white := float(seed) / 1073741823.0 - 1.0
		lp += a * (white - lp)
		var env := exp(-float(i) / n * 5.0)
		buf[i] = lp * env * g
	return _make_wav(buf)


# A sine that glides from f0 to f1 over the clip, exponential decay.
func _sweep(f0: float, f1: float, dur: float, gain_db: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	var g := db_to_linear(gain_db)
	for i in n:
		var t := float(i) / n
		var f := lerpf(f0, f1, t)
		phase += TAU * f / RATE
		var env := exp(-t * 4.0)
		buf[i] = sin(phase) * env * g
	return _make_wav(buf)


# Stacked pentatonic sines (semitone offsets over a base A) — a soft bell.
func _chime(semis: Array, dur: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var base := 440.0
	for s in semis:
		var f: float = base * pow(2.0, float(s) / 12.0)
		for i in n:
			var t := float(i) / n
			var env := exp(-t * 3.0)
			buf[i] += sin(TAU * f * float(i) / RATE) * env * 0.18
	return _make_wav(buf)


# Pack float samples (-1..1) into a 16-bit mono AudioStreamWAV.
func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
