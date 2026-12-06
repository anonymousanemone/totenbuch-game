## Shared puzzle instructions, success, feedback and Hint-button hints.
## Each scene owns hint progress; ordinary clues and instructions never advance it.
extends RefCounted

const TRACE := preload("res://scripts/playtest_trace.gd")
const MORE_HINTS := " (click hint again if you're still confused)"
static var _catalog: Dictionary = _load_catalog()
var data: Dictionary = _catalog
var _steps := {}


static func _load_catalog() -> Dictionary:
	var catalog := {"messages": JSON.parse_string(FileAccess.get_file_as_string("res://assets/messages.json")), "puzzles": {}}
	for level in ["procession", "dangers", "cosmos", "survival", "gates", "field", "prologue"]:
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/%s/puzzles.json" % level))
		catalog.messages.merge(content.messages)
		catalog.puzzles.merge(content.puzzles)
	return catalog


func reset() -> void:
	_steps.clear()


## A puzzle with no Find line, or a phase with no hints, gives "": the Hint button says nothing.
func find(puzzle: String, destination := "default") -> String:
	var entries: Dictionary = data.puzzles[puzzle].hints.get("find", {})
	if entries.is_empty():
		return ""
	var resolved := destination if entries.has(destination) else "default"
	TRACE.event("hint_delivery", {"puzzle": puzzle, "destination": resolved})
	return entries[resolved] + (MORE_HINTS if _has_ladder(puzzle) else "")     # no reminder when no further hint will come


func _has_ladder(puzzle: String) -> bool:
	var phases: Dictionary = data.puzzles[puzzle].hints.get("phases", {})
	return phases.values().any(func(lines: Array) -> bool: return not lines.is_empty())


## Whether the phase has a ladder: a minigame whose phase has none greys out the Hint button.
func has_hints(puzzle: String, phase: String) -> bool:
	return not data.puzzles[puzzle].hints.get("phases", {}).get(phase, []).is_empty()


func advance(puzzle: String, phase: String) -> String:
	var entries: Array = data.puzzles[puzzle].hints.get("phases", {}).get(phase, [])
	if entries.is_empty():
		return ""
	var key := puzzle + "/" + phase
	var step: int = _steps.get(key, 0)
	_steps[key] = mini(step + 1, entries.size() - 1)
	TRACE.event("hint_delivery", {"puzzle": puzzle, "phase": phase, "step": step})
	return entries[step].text + (MORE_HINTS if step < entries.size() - 1 else "")


static func hint_message(id: String) -> String:
	TRACE.event("hint_delivery", {"message": id})
	return message(id)


static func message(id: String) -> String:
	return _catalog.messages[id]


## Instructions/success are plain strings; feedback is selected by event name.
static func text(puzzle: String, field: String, variant := "default") -> String:
	var entry = _catalog.puzzles[puzzle][field]
	if entry is String:
		return entry
	return entry[variant]
