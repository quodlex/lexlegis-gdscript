class_name HooksLaw extends LexlegisLaw


func _log(line: String) -> void:
	var file := FileAccess.open(OS.get_environment("HOOK_LOG"), FileAccess.READ_WRITE)
	file.seek_end()
	file.store_line(line)


func before_run():
	_log("before")


func after_run():
	_log("after")


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	verify(true)
