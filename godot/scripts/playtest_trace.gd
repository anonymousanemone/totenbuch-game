## Local JSON Lines capture for observed desktop playtests.
extends Node

const OPTIONS := ["--playtest-trace", "--playtest-run-id", "--playtest-commit", "--playtest-tree"]
static var _file: FileAccess
static var _sequence := 0
static var _started_at := 0
static var _level := ""
static var _viewing := false
static var _visit := 0
static var _next_visit := 0
static var _attempt := {}
static var _next_attempt := 0
static var _first_debug := 0
static var _quit_reason := "quit"


static func enabled(is_debug: bool, args: PackedStringArray, is_script_launch: bool) -> bool:
	return is_debug and "--playtest-trace" in args and not is_script_launch


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not enabled(OS.is_debug_build(), args, get_tree().get_script() != null) or OS.has_feature("web"):
		return
	var options: Array[String] = []
	var provenance := {}
	for arg in args:
		var name := arg.get_slice("=", 0)
		# Non-option positional arguments are values too.
		if name.begins_with("--") and name.is_valid_filename():
			options.append(name)
		if name in OPTIONS:
			provenance[name] = arg.get_slice("=", 1)
	var run_id: String = provenance.get("--playtest-run-id", "")
	if run_id == "":
		run_id = Crypto.new().generate_random_bytes(12).hex_encode()
	var commit: String = provenance.get("--playtest-commit", "")
	var from_launcher := commit.length() in [40, 64] and commit.is_valid_hex_number() \
		and not commit.begins_with("+") and not commit.begins_with("-")
	var tree: String = provenance.get("--playtest-tree", "unknown") if from_launcher else "unknown"
	var progress = get_tree().root.get_node("Scroll")
	var dangers: Script = load("res://scripts/dangers/dangers.gd")
	start("user://playtrace/%s.jsonl" % run_id, run_id, {
		"commit": commit if from_launcher else "unknown",
		"tree": tree if tree in ["clean", "dirty"] else "unknown",
		"launch": "launcher" if from_launcher else "direct",
		"options": options,
		"dev_args": args.size() != options.size() or options.any(func(option): return option not in OPTIONS),
		"restored": progress.restored.duplicate(),
		"unlock_all": progress.unlock_all,
		"open_road": dangers.get_script_constant_map().DEBUG_OPEN_ROAD,
	})


static func start(path: String, run_id: String, details := {}) -> bool:
	if _file != null:
		return false
	if run_id.is_empty() or run_id.length() > 80 or not ("run_" + run_id.replace("-", "_")).is_valid_ascii_identifier():
		return _stopped("invalid run ID")
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return _stopped("cannot create trace directory")
	var lock := ProjectSettings.globalize_path(path + ".lock")
	if FileAccess.file_exists(path) or DirAccess.make_dir_absolute(lock) != OK:
		return _stopped("trace path already exists or cannot be reserved")
	if not FileAccess.file_exists(path):
		_file = FileAccess.open(path, FileAccess.WRITE)
	DirAccess.remove_absolute(lock)
	if _file == null:
		return _stopped("cannot open trace file")
	_sequence = 0
	_started_at = Time.get_ticks_msec()
	_level = ""
	_viewing = false
	_visit = 0
	_next_visit = 0
	_attempt.clear()
	_next_attempt = 0
	_first_debug = 0
	_quit_reason = "quit"
	var header := details.duplicate()
	header.merge({
		"format_version": 1,
		"engine_version": Engine.get_version_info().string,
		"run_id": run_id,
		"started_utc": Time.get_datetime_string_from_system(true) + "Z",
	}, true)
	if not event("header", header):
		return false
	print("PLAYTEST_TRACE started ", JSON.stringify({"run_id": run_id, "path": ProjectSettings.globalize_path(path)}))
	return true


static func _stopped(reason: String) -> bool:
	_file = null
	print("PLAYTEST_TRACE stopped: ", reason)
	return false


static func event(name: String, fields := {}, ticks := -1) -> bool:
	if _file == null:
		return false
	if not _file.is_open():
		return _stopped("trace file is closed")
	if ticks < 0:
		ticks = Time.get_ticks_msec()
	_sequence += 1
	var row := fields.duplicate()
	row.merge({
		"seq": _sequence,
		"elapsed_ms": ticks - _started_at,
		"level": _level,
		"visit_id": _visit,
		"mode": "view" if _viewing else "play",
		"event": name,
	}, true)
	if not _file.store_line(JSON.stringify(row)):
		return _stopped("cannot write trace")
	_file.flush()
	if _file.get_error() != OK:
		return _stopped("cannot flush trace")
	return true


static func open_visit(level: String, viewing: bool) -> void:
	if _file == null:
		return
	close_visit("progression")
	_level = level
	_viewing = viewing
	_next_visit += 1
	_visit = _next_visit
	event("visit_open")


static func close_visit(reason: String) -> void:
	attempt_end("quit", {"reason": reason})
	if _visit == 0:
		return
	event("visit_end", {"reason": reason})
	_visit = 0
	_level = ""
	_viewing = false


static func click(target: String, target_class: String, puzzle_action := false) -> void:
	event("click", {"target": target, "class": target_class, "puzzle_action": puzzle_action})


static func action(target: String, control: String) -> void:
	event("puzzle_action", {"target": target, "control": control})


static func description(id: String) -> void:
	event("description", {"entry": id})


static func debug_used(source: String) -> void:
	if _file == null:
		return
	if _first_debug == 0:
		_first_debug = _sequence + 1
	event("debug_used", {"source": source, "first_debug_seq": _first_debug})


static func attempt_open(puzzle: String) -> void:
	if _file == null:
		return
	attempt_end("quit")
	_next_attempt += 1
	_attempt = {"puzzle": puzzle, "attempt_id": _next_attempt, "live_at": -1}
	event("attempt_open", {"puzzle": puzzle, "attempt_id": _next_attempt})


static func attempt_live(puzzle: String) -> void:
	if _attempt.get("puzzle") != puzzle or _attempt.live_at >= 0:
		return
	_attempt.live_at = Time.get_ticks_msec()
	event("attempt_live", {"puzzle": puzzle, "attempt_id": _attempt.attempt_id}, _attempt.live_at)


static func attempt_end(outcome: String, fields := {}, puzzle := "") -> void:
	if _attempt.is_empty() or (puzzle != "" and _attempt.puzzle != puzzle):
		return
	var live_at: int = _attempt.live_at
	var ticks := Time.get_ticks_msec()
	var result := fields.duplicate()
	result.merge({
		"puzzle": _attempt.puzzle,
		"attempt_id": _attempt.attempt_id,
		"outcome": outcome if live_at >= 0 else "canceled",
		"duration_ms": ticks - live_at if live_at >= 0 else 0,
	}, true)
	_attempt.clear()
	event("attempt_end", result, ticks)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_reason = "window_close"


func _exit_tree() -> void:
	if _file == null:
		return
	close_visit(_quit_reason)
	event("terminal", {"reason": _quit_reason})
	_file = null
