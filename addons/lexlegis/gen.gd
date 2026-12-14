class_name LexlegisGen extends RefCounted
## The generators (specification: Input generation).
## `Gen.int` and `Gen.bool` keep their names: a GDScript static method can be called `int`.


## An integer from min_value to max_value. The bounds and zero (if in range) come up more often than chance gives.
static func int(min_value: int, max_value: int) -> LexlegisGenerator:
	var g := LexlegisGenerator.new("int")
	if min_value > max_value:
		g.problem = "Gen.int(%d, %d): the minimum is greater than the maximum. Pass the smaller bound first." % [min_value, max_value]
	g.min_value = min_value
	g.max_value = max_value
	return g


static func bool() -> LexlegisGenerator:
	return LexlegisGenerator.new("bool")


## A string of printable ASCII, 0 to 32 characters. The empty string comes up more often than chance gives.
static func string() -> LexlegisGenerator:
	return LexlegisGenerator.new("string")


## One value of an Array, or of the Array that a Callable returns during the run. While that Array is empty, the action is not available.
static func choice(values: Variant) -> LexlegisGenerator:
	var g := LexlegisGenerator.new("choice")
	if values is Array:
		if values.is_empty():
			g.problem = "Gen.choice([]): the list is empty. Pass one value or more, or a Callable that returns the list."
		g.values = values.duplicate()
	elif values is Callable and values.is_valid():
		g.values = values
	else:
		g.problem = "Gen.choice(): pass an Array, or a Callable that returns an Array."
	return g
