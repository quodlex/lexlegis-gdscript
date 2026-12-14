extends RefCounted
## The text report for people and the JSON report (specification: Report).


static func text(results: Array, problems: Array, seed_from_env: bool) -> String:
	var lines := []
	for r in results:
		if r.status == "passed":
			lines.append("PASSED %s (%d runs, seed %d)" % [r.name, r.runs, r.seed])
			continue
		lines.append("FAILED %s: %s" % [r.name, r.reason])
		lines.append("  %s" % r.message.replace("\n", "\n  "))
		for i in r.steps.size():
			var step: Dictionary = r.steps[i]
			var args := []
			for input in step.input:
				args.append("%s=%s" % [input, var_to_str(step.input[input])])
			lines.append("  %d. %s(%s)%s" % [i + 1, step.action, ", ".join(args), " -> rejected" if step.rejected else ""])
		lines.append("  seed: %d (%d runs)" % [r.seed, r.runs])
		lines.append("  replay: LEXLEGIS_SEED=%d lexlegis --law=%s" % [r.seed, r.name])
	for p in problems:
		lines.append("NOT RUN: %s" % p)
	return "\n".join(lines)


static func json(results: Array) -> String:
	var laws := []
	for r in results:
		var law := {"name": r.name, "status": r.status}
		if r.status == "failed":
			law.reason = r.reason
			law.message = r.message
		law.seed = r.seed
		law.runs = r.runs
		if r.status == "failed":
			var steps := []
			for s in r.steps:
				var input := {}
				for k in s.input:
					input[k] = _plain(s.input[k])
				steps.append({"action": s.action, "input": input, "rejected": s.rejected})
			law.steps = steps
		laws.append(law)
	return JSON.stringify({"spec": "0.1", "laws": laws}, "  ", false)


## Values that JSON has no type for are written as text.
static func _plain(v: Variant) -> Variant:
	return v if v is int or v is bool or v is String or v is float else str(v)
