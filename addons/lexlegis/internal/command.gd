extends RefCounted
## The `lexlegis` command: options, discovery, the run, the report and the exit code (specification: Exit codes, Command).

const Engine_ := preload("engine.gd")
const ErrorTap := preload("error_tap.gd")
const Report := preload("report.gd")
const Scan := preload("scan.gd")
const Seed := preload("seed.gd")


## Returns the exit code: 0 all laws passed, 1 a law failed, 2 the laws did not run.
func run(args: PackedStringArray) -> int:
	var options := _options(args)
	if options.has("problem"):
		return _refuse(options.problem)
	var seed_env := Seed.read()
	if seed_env.has("problem"):
		return _refuse(seed_env.problem)
	var json_path: String = options.get("json", "")
	if json_path != "":
		var problem := _clear_old_report(json_path)
		if problem != "":
			return _refuse(problem)

	var scan := Scan.laws()
	if not scan.problems.is_empty():
		return _refuse("\n".join(scan.problems))
	var selected: Array = scan.laws
	if options.has("law"):
		selected = selected.filter(func(l): return l.name == options.law)
		if selected.is_empty():
			return _refuse("No law has the name %s." % options.law)
	if selected.is_empty():
		return _refuse("No law found in res://laws/. A law is a class that extends LexlegisLaw.")

	var tap := ErrorTap.new()
	OS.add_logger(tap)
	var results := []
	var problems := []
	for law in selected:
		var seed: int = seed_env.get("seed", Seed.random_seed())
		var result := Engine_.new(law.script, law.name, seed, tap).investigate()
		if result.has("problem"):
			problems.append(result.problem)
		elif result.has("stopped"):
			problems.append(result.stopped)
			break  # the state was not reset, so no later result can be trusted
		else:
			results.append(result)
	OS.remove_logger(tap)

	print(Report.text(results, problems, seed_env.has("seed")))
	if not problems.is_empty():
		return 2
	if json_path != "":
		var file := FileAccess.open(_absolute(json_path), FileAccess.WRITE)
		if file == null:
			return _refuse("Cannot write %s." % json_path)
		file.store_string(Report.json(results) + "\n")
	return 1 if results.any(func(r): return r.status == "failed") else 0


func _refuse(message: String) -> int:
	print("lexlegis: " + message)
	return 2


func _options(args: PackedStringArray) -> Dictionary:
	var out := {}
	for arg in args:
		var key := ""
		for known in ["--json=", "--law="]:
			if arg.begins_with(known):
				key = known.trim_prefix("--").trim_suffix("=")
		if key == "":
			return {"problem": "Unknown option %s. The options are --json=<file> and --law=<name>." % arg}
		if out.has(key):
			return {"problem": "The option --%s is repeated." % key}
		out[key] = arg.substr(arg.find("=") + 1)
		if out[key] == "":
			return {"problem": "The option --%s needs a value." % key}
	return out


## Relative paths are relative to where the user started the command (the wrapper passes it), not to the project.
func _absolute(path: String) -> String:
	var base := OS.get_environment("LEXLEGIS_CWD")
	return path if path.is_absolute_path() or base == "" else base.path_join(path)


## Removes an earlier lexlegis report. Any other file stays, and then no law runs.
func _clear_old_report(path: String) -> String:
	var absolute := _absolute(path)
	if DirAccess.dir_exists_absolute(absolute):
		return "%s is a directory, not a lexlegis report." % path
	if not FileAccess.file_exists(absolute):
		return ""
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(absolute))
	if not parsed is Dictionary or not parsed.has("spec") or not parsed.get("laws") is Array:
		return "%s exists and is not a lexlegis report. Choose another path, or remove it." % path
	DirAccess.remove_absolute(absolute)
	return ""
