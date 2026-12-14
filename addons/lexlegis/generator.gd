class_name LexlegisGenerator extends RefCounted
## What an action input is drawn from. Build one with LexlegisGen, never directly.

var kind: String  ## "int", "bool", "string" or "choice"
var min_value := 0
var max_value := 0
var values: Variant = null  ## choice only: an Array, or a Callable that returns one during a run
var problem := ""  ## a configuration error found while building it, reported by the command


func _init(p_kind: String, p_problem := "") -> void:
	kind = p_kind
	problem = p_problem
