class_name APassesLaw extends LexlegisLaw


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	verify(true)
