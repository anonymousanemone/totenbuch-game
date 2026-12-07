## Local JSON Lines capture for observed playtests: a desktop debug launch, or a session the player
## records from the title page (Record session) and downloads (Download trace).
extends Node

const POSITION_INTERVAL := 10.0
const MESSAGE_CHARS := 160           ## a shown line is recorded up to this many characters
const DESCRIPTION_ECHO_MS := 100     ## a line said this soon after a `description` row is that description
const OPTIONS := ["--playtest-trace", "--playtest-run-id", "--playtest-commit", "--playtest-tree", "--playtest-open-all"]
static var _file: FileAccess
static var _run_id := ""
static var _sequence := 0
static var _written := 0
static var _started_at := 0
static var _level := ""
static var _viewing := false
static var _visit := 0
static var _next_visit := 0
static var _attempt := {}
static var _next_attempt := 0
static var _first_debug := 0
static var _quit_reason := "quit"
static var _scene: WeakRef
static var _exploration_seconds := 0.0
static var _debug_menu_visible := false
static var _drag := {}
static var _hint_enabled = null     ## the Hint button as last recorded: true, false, or null before the first row
static var _description_at := -1000000


static func enabled(is_debug: bool, args: PackedStringArray, is_script_launch: bool) -> bool:
	return is_debug and "--playtest-trace" in args and not is_script_launch


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not enabled(OS.is_debug_build(), args, get_tree().get_script() != null) or OS.has_feature("web"):
		return
	var run := _run(args)
	start("user://playtrace/%s.jsonl" % run.id, run.id, run.details)


## The run ID and header fields for a run: the build it came from (the launcher's or the export's
## `--playtest-commit` and `--playtest-tree`), the option names, and how far progress was opened.
static func _run(args: PackedStringArray) -> Dictionary:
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
	var progress = (Engine.get_main_loop() as SceneTree).root.get_node("Scroll")
	var dangers: Script = load("res://scripts/dangers/dangers.gd")
	return {"id": run_id, "details": {
		"commit": commit if from_launcher else "unknown",
		"tree": tree if tree in ["clean", "dirty"] else "unknown",
		"launch": "web" if OS.has_feature("web") else ("launcher" if from_launcher else "direct"),
		"options": options,
		"dev_args": args.size() != options.size() or options.any(func(option): return option not in OPTIONS),
		"restored": progress.restored.duplicate(),
		"unlock_all": progress.unlock_all,
		"open_road": dangers.get_script_constant_map().DEBUG_OPEN_ROAD,
	}}


static func recording() -> bool:
	return _file != null


## Record session: start a trace from the title page, in a web or release build. The file stays in
## `user://playtrace/` until `download` hands it over.
static func start_session() -> bool:
	if _file != null:
		return true
	var run := _run(OS.get_cmdline_user_args())
	return start("user://playtrace/%s.jsonl" % run.id, run.id, run.details)


## Download trace: end the session and hand the file over, as a browser download on the web and
## otherwise as a copy in `directory` (the Downloads folder by default). Returns the file's name on the
## web, its path elsewhere, and "" when nothing was recording or the copy failed.
static func download(directory := "") -> String:
	if _file == null:
		return ""
	var path := _file.get_path()
	var name := "totenbuch-trace-%s.jsonl" % _run_id
	close_visit("download")
	event("terminal", {"reason": "download"})
	_file = null
	var bytes := FileAccess.get_file_as_bytes(path)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes, name, "application/x-ndjson")
		return name
	var target := directory if directory != "" else OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	var copy := FileAccess.open(target.path_join(name), FileAccess.WRITE)
	if copy == null:
		return ""
	copy.store_buffer(bytes)
	return target.path_join(name)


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
	_run_id = run_id
	_sequence = 0
	_written = 0
	_started_at = Time.get_ticks_msec()
	_level = ""
	_viewing = false
	_visit = 0
	_next_visit = 0
	_attempt.clear()
	_next_attempt = 0
	_first_debug = 0
	_quit_reason = "quit"
	_scene = null
	_exploration_seconds = 0.0
	_drag.clear()
	_hint_enabled = null
	_description_at = -1000000
	var header := details.duplicate()
	header.merge({
		"format_version": 2,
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
	var bytes := (JSON.stringify(row) + "\n").to_utf8_buffer()
	var stored := _file.store_buffer(bytes)
	_file.flush()
	# A buffered write can reach disk only during flush, which has no error result.
	if stored and _file.get_error() == OK and FileAccess.get_size(_file.get_path()) == _written + bytes.size():
		_written += bytes.size()
		return true
	_file.resize(_written)
	return _stopped("cannot write and flush trace")


static func open_visit(level: String, viewing: bool, scene: Node = null) -> void:
	if _file == null:
		return
	close_visit("progression")
	_level = level
	_viewing = viewing
	_scene = weakref(scene) if scene != null else null
	_next_visit += 1
	_visit = _next_visit
	event("visit_open")


static func close_visit(reason: String) -> void:
	if not _drag.is_empty():
		var scene = _scene.get_ref() if _scene != null else null
		var point: Vector2 = scene.get_global_mouse_position() if scene is Node2D and scene.is_inside_tree() else Vector2.INF
		drag_finish(_drag.piece, point, "", reason, true)
	_exploration_seconds = 0.0
	attempt_end("quit", {"reason": reason})
	if _visit == 0:
		return
	event("visit_end", {"reason": reason})
	_visit = 0
	_level = ""
	_viewing = false
	_scene = null


static func click(target: String, target_class: String, puzzle_action := false) -> void:
	Sound.play("ui.click")    # every click that is not only a walk is recorded here, so it taps
	_exploration_seconds = 0.0
	if not _attempt.is_empty():
		_attempt.clicks += 1
	var row := {"target": target, "class": target_class, "puzzle_action": puzzle_action}
	row.merge(_pointer())
	event("click", row)


## Where the pointer is: `screen` in window pixels and, with a scene open, `at` on the scroll (as drags give
## their ends), whole numbers.
static func _pointer() -> Dictionary:
	var root = (Engine.get_main_loop() as SceneTree).root
	var where: Vector2 = root.get_mouse_position()
	var found := {"screen": {"x": roundi(where.x), "y": roundi(where.y)}}
	var scene = _scene.get_ref() if _scene != null else null
	if scene is Node2D and scene.is_inside_tree():
		var local: Vector2 = scene.get_local_mouse_position()
		found["at"] = {"x": roundi(local.x), "y": roundi(local.y)}
	return found


static func reset_exploration() -> void:
	_exploration_seconds = 0.0


static func set_debug_menu_visible(visible: bool) -> void:
	_debug_menu_visible = visible
	reset_exploration()


static func explore(delta: float, position: Vector2, active: bool) -> void:
	if _file == null or _visit == 0:
		return
	if not active or _debug_menu_visible:
		reset_exploration()
		return
	_exploration_seconds += delta
	if _exploration_seconds >= POSITION_INTERVAL:
		_exploration_seconds -= POSITION_INTERVAL
		event("position_sample", {"position": {"x": position.x, "y": position.y}})


static func drag_start(piece: String, point: Vector2) -> void:
	if _file == null or _visit == 0 or not _drag.is_empty():
		return
	_drag = {"piece": piece, "drag_id": _sequence + 1, "start": _position(point)}
	event("drag_start", _drag)


static func drag_finish(piece: String, point: Vector2, target: String, result: String, canceled := false) -> void:
	if _drag.get("piece") != piece:
		return
	var fields := _drag.duplicate()
	fields.end = _position(point) if point.is_finite() else fields.start
	fields.target = target
	fields.result = result
	_drag.clear()
	event("drag_cancel" if canceled else "drag_release", fields)


static func _position(point: Vector2) -> Dictionary:
	var scene = _scene.get_ref() if _scene != null else null
	var local: Vector2 = scene.to_local(point) if scene is Node2D else point
	return {"x": local.x, "y": local.y}


static func action(target: String, control: String) -> void:
	if not _attempt.is_empty():
		_attempt.actions += 1
	event("puzzle_action", {"target": target, "control": control})


## What the game made of an input, once it is known: a creature struck, the bearer bitten, a pull on or off
## the beat. `what` is a short word; `fields` carries its detail.
static func result(target: String, what: String, fields := {}) -> void:
	var row := fields.duplicate()
	row.merge({"target": target, "result": what}, true)
	event("puzzle_result", row)


## A line the player is shown in the message box (instructions, feedback, hints, speech). Descriptions are
## already `description` rows, so a line said right after one is left out.
static func message(who: String, category: String, text: String) -> void:
	if _file == null or text == "" or Time.get_ticks_msec() - _description_at <= DESCRIPTION_ECHO_MS:
		return
	if not _attempt.is_empty():
		_attempt.messages += 1
	event("message", {"who": who, "category": category, "chars": text.length(), "text": text.left(MESSAGE_CHARS)})


## The Hint button was pressed (it can be pressed only while enabled); `puzzle` is the open attempt, if any.
static func hint_request() -> void:
	if not _attempt.is_empty():
		_attempt.hints += 1
	event("hint_request", {"puzzle_action": true, "puzzle": current_attempt()})


## The Hint button went enabled or greyed out; a row only when that changes.
static func hint_button(enabled: bool) -> void:
	if _file == null or _hint_enabled == enabled:
		return
	_hint_enabled = enabled
	event("hint_button", {"enabled": enabled, "puzzle": current_attempt()})


static func description(id: String) -> void:
	_description_at = Time.get_ticks_msec()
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
	_attempt = {"puzzle": puzzle, "attempt_id": _next_attempt, "live_at": -1,
		"actions": 0, "clicks": 0, "hints": 0, "messages": 0}
	event("attempt_open", {"puzzle": puzzle, "attempt_id": _next_attempt})


static func attempt_live(puzzle: String) -> void:
	if _attempt.get("puzzle") != puzzle or _attempt.live_at >= 0:
		return
	_attempt.live_at = Time.get_ticks_msec()
	event("attempt_live", {"puzzle": puzzle, "attempt_id": _attempt.attempt_id}, _attempt.live_at)


## The puzzle whose attempt is open, or "".
static func current_attempt() -> String:
	return _attempt.get("puzzle", "")


## A key pressed while the open attempt waits to go live (a minigame view waiting for [enter]): what the
## player tried before the game began. [enter] itself is recorded too, just before `attempt_live`.
static func waiting_input(input: InputEvent) -> void:
	if _attempt.is_empty() or _attempt.live_at >= 0:
		return
	if not (input is InputEventKey and input.pressed and not input.echo):
		return
	var code: Key = input.keycode if input.keycode != KEY_NONE else input.physical_keycode
	event("waiting_input", {"puzzle": _attempt.puzzle, "attempt_id": _attempt.attempt_id, "key": OS.get_keycode_string(code)})


static func attempt_end(outcome: String, fields := {}, puzzle := "") -> void:
	if _attempt.is_empty() or (puzzle != "" and _attempt.puzzle != puzzle):
		return
	var live_at: int = _attempt.live_at
	var ticks := Time.get_ticks_msec()
	var row := fields.duplicate()
	var shown: String = outcome if live_at >= 0 else "canceled"
	if not row.has("reason"):
		row.reason = {"win": "solved", "failure": "lost", "quit": "left", "canceled": "left_before_start"}.get(shown, shown)
	row.merge({
		"puzzle": _attempt.puzzle,
		"attempt_id": _attempt.attempt_id,
		"outcome": shown,
		"duration_ms": ticks - live_at if live_at >= 0 else 0,
		"actions": _attempt.actions,
		"clicks": _attempt.clicks,
		"hints": _attempt.hints,
		"messages": _attempt.messages,
	}, true)
	_attempt.clear()
	event("attempt_end", row, ticks)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_reason = "window_close"


func _exit_tree() -> void:
	if _file == null:
		return
	close_visit(_quit_reason)
	event("terminal", {"reason": _quit_reason})
	_file = null
