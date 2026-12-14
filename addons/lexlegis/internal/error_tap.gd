extends Logger
## Collects the errors that the engine logs while a call runs. GDScript cannot catch them, and the call returns null.

var _active := false
var _errors: Array[String] = []


func begin() -> void:
	_errors = []
	_active = true


func end() -> Array[String]:
	_active = false
	var found := _errors
	_errors = []
	return found


func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	if _active and error_type != Logger.ERROR_TYPE_WARNING:
		_errors.append(rationale if rationale != "" else code)
