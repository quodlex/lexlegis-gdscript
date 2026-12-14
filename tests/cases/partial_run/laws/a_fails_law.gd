class_name AFailsLaw extends LexlegisLaw


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	verify(false, "always false")
