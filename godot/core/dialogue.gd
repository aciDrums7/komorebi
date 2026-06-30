extends Node
## Dialogue runner (autoload `Dialogue`). A producer (NPC) starts a sequence of lines;
## the HUD renders the current one; the player advances it. Decoupled: NPC and HUD never
## touch each other, only this singleton.

signal opened(speaker: String)
signal advanced(line: String)
signal closed()

var open := false
var _speaker := ""
var _lines: PackedStringArray = []
var _i := 0


func start(speaker: String, lines: PackedStringArray) -> void:
	if open or lines.is_empty():
		return
	_speaker = speaker
	_lines = lines
	_i = 0
	open = true
	opened.emit(_speaker)
	advanced.emit(_lines[0])


func next() -> void:
	if not open:
		return
	_i += 1
	if _i >= _lines.size():
		_close()
	else:
		advanced.emit(_lines[_i])


func current() -> String:
	return _lines[_i] if open else ""


func speaker() -> String:
	return _speaker if open else ""


func _close() -> void:
	open = false
	closed.emit()
