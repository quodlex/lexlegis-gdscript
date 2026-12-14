class_name UnexpectedErrorLaw extends LexlegisLaw


func actions() -> Array:
	return [action("explode", {}, func(): return ERR_BUG)]


func check() -> void:
	verify(true)
