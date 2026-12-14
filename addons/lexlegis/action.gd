class_name LexlegisAction extends RefCounted
## One action of a law. Build it with LexlegisLaw.action().

var name: String
var inputs: Dictionary  ## input name -> LexlegisGenerator
var call: Callable  ## takes one argument per input, in order
var condition := Callable()  ## when(): invalid means always available
var problem := ""


func _init(p_name: String, p_inputs: Dictionary, p_call: Callable) -> void:
	name = p_name
	inputs = p_inputs
	call = p_call
	for input in inputs:
		if not input is String or not inputs[input] is LexlegisGenerator:
			problem = "Action %s: inputs must map an input name to a Gen generator, for example {\"amount\": Gen.int(1, 9)}." % name
			return
		if inputs[input].problem != "":
			problem = "Action %s, input %s: %s" % [name, input, inputs[input].problem]
			return
	if not call.is_valid():
		problem = "Action %s: the call is not a valid Callable." % name
	elif call.get_argument_count() != inputs.size():
		problem = "Action %s: the call takes %d arguments, but there are %d inputs. Declare one parameter for each input." % [name, call.get_argument_count(), inputs.size()]


## The condition under which the action is available. It must return a bool.
func when(p_condition: Callable) -> LexlegisAction:
	if condition.is_valid():
		problem = "Action %s: when() was called twice. Join the conditions in one Callable." % name
	condition = p_condition
	return self
