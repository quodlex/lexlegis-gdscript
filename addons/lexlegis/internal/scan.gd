extends RefCounted
## Finds the laws in res://laws/ (specification: Protection of laws).

const LAW_SCRIPT := preload("../law.gd")
const LawName := preload("law_name.gd")
const DIRECTORY := "res://laws"


## {"laws": [{name, script, path}] in name order, "problems": [text]}.
static func laws() -> Dictionary:
	var found := []
	var problems := []
	for path in _files(DIRECTORY):
		var script: Variant = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if not script is GDScript:
			continue
		if not script.can_instantiate():
			if _extends_law_text(path):
				problems.append("%s did not load. Read the script errors above." % path)
			continue
		if not _is_law(script):
			continue
		var global_name := String(script.get_global_name())
		var name := LawName.of(global_name if global_name != "" else path.get_file().get_basename())
		found.append({"name": name, "script": script, "path": path})
	found.sort_custom(func(a, b): return a.name < b.name)
	for i in range(1, found.size()):
		if found[i].name == found[i - 1].name:
			problems.append("Two laws have the name %s: %s and %s. Rename one." % [found[i].name, found[i - 1].path, found[i].path])
	return {"laws": found, "problems": problems}


static func _is_law(script: Script) -> bool:
	var base := script.get_base_script()
	while base != null:
		if base == LAW_SCRIPT:
			return true
		base = base.get_base_script()
	return false


static func _extends_law_text(path: String) -> bool:
	return FileAccess.get_file_as_string(path).contains("LexlegisLaw") or FileAccess.get_file_as_string(path).contains("lexlegis/law.gd")


static func _files(dir: String) -> Array:
	var out := []
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(sub)))
	out.sort()
	return out
