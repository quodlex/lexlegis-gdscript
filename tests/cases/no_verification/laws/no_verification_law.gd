class_name NoVerificationLaw extends LexlegisLaw


func actions() -> Array:
	return [action("go", {}, func(): return OK)]


func check() -> void:
	pass
