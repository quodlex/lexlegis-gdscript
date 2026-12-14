class_name LateVerificationLaw extends LexlegisLaw

var counter := 0


func actions() -> Array:
	return [action("add", {}, func(): counter += 1)]


func check() -> void:
	if counter > 0:
		verify(true)
