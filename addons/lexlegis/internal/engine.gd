extends RefCounted
## The search, one run, shrinking and the vacuity check for one law (specification: Execution, Replay and shrinking).
## Results are Dictionaries: {"name","status","seed","runs", ...}, or {"problem": text} for a configuration error,
## or {"stopped": text} when a reset hook failed and no later result can be trusted.

const SHRINK_RUNS := 1000
const MAX_INT := 0x7FFFFFFFFFFFFFFF

var _script: Script
var _name: String
var _seed: int
var _tap: Logger
var _runs := 0  ## runs started in the search and in shrinking, not the one that reads the declarations
var _available := {}
var _accepted := {}
var _rejected := {}  ## action -> the value that rejected it
var _verified := false
var _rejections: Array = []
var _declared := {}  ## the actions of the first declaration, which the steps are built from
var _shape: Array = []
var _problem := ""  ## set by a helper that found a configuration error; the caller returns it


func _init(script: Script, name: String, seed: int, tap: Logger) -> void:
	_script = script
	_name = name
	_seed = seed
	_tap = tap


func investigate() -> Dictionary:
	var law = _script.new()
	var runs_limit: Variant = law.runs()
	var length: Variant = law.max_actions()
	for limit in [["runs", runs_limit], ["max_actions", length]]:
		if typeof(limit[1]) != TYPE_INT or limit[1] < 1:
			return _config("%s() must return an int of 1 or more, got %s." % [limit[0], str(limit[1])])
	var declared_rejections: Variant = law.rejections()
	if not declared_rejections is Array:
		return _config("rejections() must return an Array.")
	_rejections = declared_rejections

	var first := _one_run([], true)
	if first.has("problem") or first.has("stopped"):
		return first
	if first.failure != null:
		return _failed(first.failure, first.trace)

	var found := _search(runs_limit, length)
	if found.has("problem") or found.has("stopped"):
		return found
	if found.failure == null:
		var vacuity := _vacuity()
		if vacuity != "":
			return _failed({"reason": "vacuous", "message": vacuity, "kind": ""}, [])
		return {"name": _name, "status": "passed", "seed": _seed, "runs": _runs}

	# The failed sequence runs once more. If it does not fail again, report it as it was and say so.
	var again := _one_run(found.ran, false)
	if again.has("problem") or again.has("stopped"):
		return again
	if not _same_failure(found.failure, again.failure):
		var note := " (the failure did not repeat when the steps ran again, so they were not shrunk)"
		return _failed(found.failure, found.trace, note)
	var best := _shrink(again)
	if best.has("problem") or best.has("stopped"):
		return best
	return _failed(best.failure, best.trace)


func _config(message: String) -> Dictionary:
	return {"problem": "Law %s: %s" % [_name, message]}


func _failed(failure: Dictionary, trace: Array, note := "") -> Dictionary:
	return {"name": _name, "status": "failed", "reason": failure.reason, "message": failure.message + note, "seed": _seed, "runs": _runs, "steps": trace}


func _same_failure(a: Dictionary, b: Variant) -> bool:
	return b != null and a.reason == b.reason and (a.reason != "error" or a.kind == b.kind)


# --- search --------------------------------------------------------------------------------------------------------


func _search(runs_limit: int, length: int) -> Dictionary:
	for i in range(1, runs_limit + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = (_seed * 6364136223846793005 + i * 1442695040888963407) & MAX_INT
		var r := _one_run(_generate(rng, length), false)
		if r.has("problem") or r.has("stopped") or r.failure != null:
			return r
	return {"failure": null}


## A step carries a shuffled order of the action names and a drawn value for every input of every action,
## so which action runs can depend on what is available during the run. A pinned step fixes the action and the choices.
func _generate(rng: RandomNumberGenerator, length: int) -> Array:
	var steps := []
	for _i in length:
		var order: Array = _declared.keys()
		for j in range(order.size() - 1, 0, -1):  # plain draws, so the bias toward special values cannot skew the choice
			var k := rng.randi() % (j + 1)
			var swap: Variant = order[j]
			order[j] = order[k]
			order[k] = swap
		var drawn := {}
		for name in _declared:
			drawn[name] = {}
			for input in _declared[name].inputs:
				drawn[name][input] = _draw(_declared[name].inputs[input], rng)
		steps.append({"order": order, "drawn": drawn, "action": "", "positions": {}, "pinned": false})
	return steps


func _draw(g: LexlegisGenerator, rng: RandomNumberGenerator) -> Variant:
	match g.kind:
		"int":
			var specials := [g.min_value, g.max_value]
			if g.min_value <= 0 and g.max_value >= 0:
				specials.append(0)
			if rng.randf() < 0.25:
				return specials[rng.randi() % specials.size()]
			var span := g.max_value - g.min_value + 1
			var bits := (rng.randi() << 32 | rng.randi())
			return bits if span <= 0 else g.min_value + (bits & MAX_INT) % span
		"bool":
			return rng.randi() % 2 == 0
		"string":
			if rng.randf() < 0.1:
				return ""
			var text := ""
			for _i in rng.randi() % 33:
				text += char(32 + rng.randi() % 95)
			return text
		_:
			# A position. A static list is drawn within its size, a Callable's list is wrapped to its size during the run.
			return rng.randi() % g.values.size() if g.values is Array else rng.randi()


# --- one run -------------------------------------------------------------------------------------------------------


func _one_run(steps: Array, declare: bool) -> Dictionary:
	if not declare:
		_runs += 1
	var law = _script.new()
	var out := {"failure": null, "ran": [], "trace": []}
	var errors := {}
	var before := _hook(law, "before_run")
	if before != "":
		errors["before_run()"] = before
	else:
		out = _execute(law, steps, declare)
	var after := _hook(law, "after_run")
	if after != "":
		errors["after_run()"] = after
	if not errors.is_empty():
		var lines := []
		for hook in errors:
			lines.append("%s failed: %s" % [hook, errors[hook]])
		return {"stopped": "Law %s stopped, because a hook failed and the state was not reset, so no later result can be trusted.\n%s" % [_name, "\n".join(lines)]}
	return out


func _hook(law: Object, method: String) -> String:
	var failure: Variant = _error_of(_invoke(Callable(law, method), []))
	return "" if failure == null else failure.message


func _execute(law: Object, steps: Array, declare: bool) -> Dictionary:
	var out := {"failure": null, "ran": [], "trace": []}
	var setup: Variant = _error_of(_invoke(Callable(law, "given"), []))
	if setup != null:
		out.failure = setup
		return out
	var actions := _declare(law)
	if _problem != "":
		return _config(_problem)
	if declare:
		_declared = actions
		_shape = _shape_of(actions)
		return out
	if actions.keys() != _declared.keys() or _shape_of(actions) != _shape:
		return _config("actions() returned other names or inputs than in the first run. Return the same ones in each run, and use when() to make an action unavailable.")
	var checked: Variant = _check(law)
	if checked != null:
		out.failure = checked
		return out
	return _walk(law, actions, steps, out)


func _declare(law: Object) -> Dictionary:
	_problem = ""
	var r := _invoke(Callable(law, "actions"), [])
	if not r.errors.is_empty() or not r.value is Array:
		_problem = "actions() must return an Array of actions built with action()." + ("" if r.errors.is_empty() else " It raised: " + r.errors[0])
		return {}
	var actions := {}
	for a in r.value:
		if not a is LexlegisAction:
			_problem = "actions() must return only LexlegisAction values. Build each one with action()."
			return {}
		if a.problem != "":
			_problem = a.problem
			return {}
		if actions.has(a.name):
			_problem = "Two actions have the name %s. Give each action its own name." % a.name
			return {}
		actions[a.name] = a
	if actions.is_empty():
		_problem = "actions() returned no action. Return one action() or more."
	return actions


## What the generated values depend on: names, input names, kinds, bounds and fixed list sizes.
func _shape_of(actions: Dictionary) -> Array:
	var shape := []
	for name in actions:
		var inputs := []
		for input in actions[name].inputs:
			var g: LexlegisGenerator = actions[name].inputs[input]
			inputs.append([input, g.kind, g.min_value, g.max_value, g.values.size() if g.values is Array else -1])
		shape.append([name, inputs])
	return shape


func _walk(law: Object, actions: Dictionary, steps: Array, out: Dictionary) -> Dictionary:
	for step in steps:
		var selected := _select(step, actions)
		if _problem != "":
			return _config(_problem)
		if selected.is_empty():
			if step.pinned:
				continue  # a pinned step that cannot run is skipped
			break  # a new step that finds nothing ends the run
		var action: LexlegisAction = selected.action
		var ran: Dictionary = step.duplicate(true)
		ran.action = action.name
		ran.positions = selected.positions
		ran.pinned = true
		out.ran.append(ran)
		var record := {"action": action.name, "input": selected.values.duplicate(), "rejected": false}
		out.trace.append(record)
		_note_available(actions)
		var result := _invoke(action.call, selected.values.values())
		var error: Variant = _error_of(result)
		if error != null and error.kind != "engine_error" and _rejections.has(result.value):
			record.rejected = true
			_rejected[action.name] = result.value
			error = null
		elif error == null:
			_accepted[action.name] = true
		if error != null:
			out.failure = error
			return out
		var checked: Variant = _check(law)
		if checked != null:
			out.failure = checked
			return out
	return out


## The first candidate that is available now and has something to pick, with its values. Empty if there is none.
func _select(step: Dictionary, actions: Dictionary) -> Dictionary:
	var candidates: Array = [step.action] if step.pinned else step.order
	for name in candidates:
		var action: LexlegisAction = actions[name]
		if not _holds(action):
			continue
		var values := {}
		var positions := {}
		var complete := true
		for input in action.inputs:
			var g: LexlegisGenerator = action.inputs[input]
			var raw: Variant = step.drawn[name][input]
			if g.kind != "choice":
				values[input] = raw
				continue
			var list: Variant = _options(g, name)
			if list == null or list.is_empty():
				complete = false
				break
			var position: int = step.positions.get(input, raw % list.size() if g.values is Callable else raw)
			if position >= list.size():
				complete = false
				break
			values[input] = list[position]
			positions[input] = position
		if _problem != "":
			return {}
		if complete:
			_available[name] = true
			return {"action": action, "values": values, "positions": positions}
	return {}


func _holds(action: LexlegisAction) -> bool:
	if not action.condition.is_valid():
		return true
	var r := _invoke(action.condition, [])
	if not r.errors.is_empty() or not r.value is bool:
		_problem = "when() of action %s must return a bool." % action.name + ("" if r.errors.is_empty() else " It raised: " + r.errors[0])
		return false
	return r.value


func _options(g: LexlegisGenerator, action_name: String) -> Variant:
	if g.values is Array:
		return g.values
	var r := _invoke(g.values, [])
	if not r.errors.is_empty() or not r.value is Array:
		_problem = "The choice Callable of action %s must return an Array." % action_name
		return null
	return r.value


## Tells "never selected" from "never available" for actions that the selection did not reach.
func _note_available(actions: Dictionary) -> void:
	for name in actions:
		var action: LexlegisAction = actions[name]
		if not _holds(action):
			continue
		var empty := false
		for input in action.inputs:
			var g: LexlegisGenerator = action.inputs[input]
			if g.kind == "choice":
				var list: Variant = _options(g, name)
				empty = empty or list == null or list.is_empty()
		if not empty:
			_available[name] = true


func _check(law: Object) -> Variant:
	var before: int = law._verifications
	var r := _invoke(Callable(law, "check"), [])
	_verified = _verified or law._verifications > before
	if not r.errors.is_empty():
		return {"reason": "error", "message": "check() raised an error: " + r.errors[0], "kind": "engine_error"}
	if law._failed != "":
		return {"reason": "check", "message": law._failed, "kind": ""}
	return null


# --- calls ---------------------------------------------------------------------------------------------------------


## Calls the Callable and returns {"value", "errors"}: what it returned and what the engine logged during the call.
func _invoke(callable: Callable, args: Array) -> Dictionary:
	_tap.begin()
	var value: Variant = callable.callv(args)
	return {"value": value, "errors": _tap.end()}


## null if the call succeeded: it logged no error and returned null or OK. Otherwise the failure.
func _error_of(r: Dictionary) -> Variant:
	if not r.errors.is_empty():
		return {"reason": "error", "message": r.errors[0], "kind": "engine_error"}
	if r.value == null or (r.value is int and r.value == OK):
		return null
	if r.value is int:
		return {"reason": "error", "message": "%s (error code %d)" % [error_string(r.value), r.value], "kind": error_string(r.value)}
	return {"reason": "error", "message": str(r.value), "kind": str(r.value)}


# --- vacuity -------------------------------------------------------------------------------------------------------


func _vacuity() -> String:
	var causes := []
	for name in _declared:
		if not _accepted.has(name):
			if _rejected.has(name):
				causes.append("%s was always rejected, for example by %s" % [name, str(_rejected[name])])
			elif _available.has(name):
				causes.append("%s was never selected" % name)
			else:
				causes.append("%s was never available" % name)
	var vacuous := []
	if not causes.is_empty():
		vacuous.append("no call was accepted: " + "; ".join(causes))
	if not _verified:
		vacuous.append("check() verified nothing in any run, so it checked no rule. Call verify() or verify_eq() in check().")
	return "\n".join(vacuous)


# --- shrinking -----------------------------------------------------------------------------------------------------


func _shrink(found: Dictionary) -> Dictionary:
	var best := found
	var budget := SHRINK_RUNS
	var progress := true
	while progress and budget > 0:
		progress = false
		var chunk := maxi(best.ran.size() / 2, 1)
		while chunk >= 1 and budget > 0:
			var i := 0
			while i < best.ran.size() and budget > 0:
				var candidate: Array = best.ran.slice(0, i) + best.ran.slice(i + chunk)
				budget -= 1
				var r := _one_run(candidate, false)
				if r.has("problem") or r.has("stopped"):
					return r
				if _same_failure(found.failure, r.failure):
					best = r
					progress = true
				else:
					i += chunk
			chunk /= 2
		for i in best.ran.size():
			for input in _declared[best.ran[i].action].inputs:
				for value in _simpler(best.ran[i], input):
					if budget <= 0:
						break
					var candidate: Array = best.ran.duplicate(true)
					if _declared[best.ran[i].action].inputs[input].kind == "choice":
						candidate[i].positions[input] = value
					else:
						candidate[i].drawn[candidate[i].action][input] = value
					budget -= 1
					var r := _one_run(candidate, false)
					if r.has("problem") or r.has("stopped"):
						return r
					if _same_failure(found.failure, r.failure):
						best = r
						progress = true
						break
	return best


## Smaller values for one input of a pinned step, simplest first.
func _simpler(step: Dictionary, input: String) -> Array:
	var g: LexlegisGenerator = _declared[step.action].inputs[input]
	var out := []
	match g.kind:
		"int":
			var v: int = step.drawn[step.action][input]
			var target := clampi(0, g.min_value, g.max_value)
			if v != target:
				out = [target, target + (v - target) / 2, v - signi(v - target)]
		"bool":
			if step.drawn[step.action][input]:
				out = [false]
		"string":
			var s: String = step.drawn[step.action][input]
			if s != "":
				out = ["", s.substr(0, s.length() / 2), s.substr(0, s.length() - 1)]
		"choice":
			var p: int = step.positions[input]
			if p > 0:
				out = [0, p / 2, p - 1]
	var unique := []
	for v in out:
		if not unique.has(v) and v != (step.positions[input] if g.kind == "choice" else step.drawn[step.action][input]):
			unique.append(v)
	return unique
