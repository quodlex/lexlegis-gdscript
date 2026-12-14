class_name EngineErrorLaw extends LexlegisLaw
## A script error inside an action is an error of the application, not a rejection.


func actions() -> Array:
	return [action("crash", {}, func():
		var nothing = null
		nothing.missing())]


func check() -> void:
	verify(true)
