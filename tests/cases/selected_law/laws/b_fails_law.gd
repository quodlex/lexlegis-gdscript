class_name BFailsLaw extends LexlegisLaw


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	verify(false)
