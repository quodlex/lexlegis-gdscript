class_name NeverAvailableLaw extends LexlegisLaw


func actions() -> Array:
	return [
		action("go", {}, func(): return OK),
		action("never", {}, func(): return OK).when(func(): return false),
	]


func check() -> void:
	verify(true)
