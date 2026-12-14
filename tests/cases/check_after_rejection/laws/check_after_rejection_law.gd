class_name CheckAfterRejectionLaw extends LexlegisLaw

var flag := false


func actions() -> Array:
	return [action("break", {}, func():
		flag = true
		return ERR_UNAUTHORIZED)]


func rejections() -> Array:
	return [ERR_UNAUTHORIZED]


func check() -> void:
	verify(not flag, "the flag is set")
