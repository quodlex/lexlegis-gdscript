class_name ChangedDeclarationLaw extends LexlegisLaw

static var calls := 0


func actions() -> Array:
	calls += 1
	return [action("go", {"n": LexlegisGen.int(0, calls)}, func(_n): return OK)]


func check() -> void:
	verify(true)
