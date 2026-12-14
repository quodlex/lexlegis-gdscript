class_name ConditionLaw extends LexlegisLaw

var is_open := false


func actions() -> Array:
	return [
		action("open", {}, func():
			if is_open:
				return ERR_BUG
			is_open = true).when(func(): return not is_open),
		action("close", {}, func():
			if not is_open:
				return ERR_BUG
			is_open = false).when(func(): return is_open),
	]


func check() -> void:
	verify(true)
