class_name FailedHookLaw extends LexlegisLaw


func before_run():
	return ERR_BUG


func after_run():
	var file := FileAccess.open(OS.get_environment("HOOK_LOG"), FileAccess.WRITE)
	file.store_line("after ran")


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	verify(true)
