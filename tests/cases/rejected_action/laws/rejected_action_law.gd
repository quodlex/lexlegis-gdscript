class_name RejectedActionLaw extends LexlegisLaw


func actions() -> Array:
	return [
		action("open", {}, func(): return OK),
		action("close", {}, func(): return ERR_UNAUTHORIZED),
	]


func rejections() -> Array:
	return [ERR_UNAUTHORIZED]


func check() -> void:
	verify(true)
