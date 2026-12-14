class_name LexlegisLaw extends RefCounted
## A law: a rule that must always hold, with the setup and the actions that test it.
## Name the class `BalanceNeverNegativeLaw` in a file under laws/, and the law is `balance_never_negative`.
##
## GDScript has no exceptions, so errors travel as values (see the README):
## - given(), before_run(), after_run() and each action call return null or OK on success. Any other value is an error.
## - rejections() lists the returned values that are not errors but correct behaviour of the application.
## - check() calls verify() and verify_eq(). A failed verification fails the law.
## An error that the engine logs inside any of these calls (a script error, push_error) is an error too.

var _verifications := 0
var _failed := ""


## The setup. Runs on a new object for each run, so fields set here belong to that run.
func given() -> Variant:
	return null


## Runs before and after each run. After runs also when the run or before_run() failed.
func before_run() -> Variant:
	return null


func after_run() -> Variant:
	return null


## Returns the actions, built with action().
func actions() -> Array:
	return []


## All checks of the law. Runs after the setup and after each action.
func check() -> void:
	pass


## The returned values of an action that mean "rejected", for example [ERR_INVALID_PARAMETER].
func rejections() -> Array:
	return []


func runs() -> int:
	return 500


func max_actions() -> int:
	return 20


## inputs maps each input name to a generator. call gets one argument per input, in order.
func action(name: String, inputs: Dictionary, call: Callable) -> LexlegisAction:
	return LexlegisAction.new(name, inputs, call)


## A verification: the unit that the vacuity rule counts. A false condition fails the law.
func verify(condition: bool, message := "") -> void:
	_verifications += 1
	if not condition and _failed == "":
		_failed = message if message != "" else "verification failed"


func verify_eq(actual: Variant, expected: Variant, message := "") -> void:
	verify(actual == expected, message if message != "" else "expected %s, got %s" % [str(expected), str(actual)])
