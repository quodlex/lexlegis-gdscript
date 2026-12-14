extends RefCounted
## BalanceNeverNegativeLaw -> balance_never_negative (specification: Law).


static func of(class_or_file_name: String) -> String:
	var s := class_or_file_name
	if s.ends_with("Law"):
		s = s.trim_suffix("Law")
	elif s.ends_with("_law"):
		s = s.trim_suffix("_law")
	var out := ""
	for i in s.length():
		var c := s[i]
		if i > 0 and _is_upper(c) and s[i - 1] != "_":
			var prev := s[i - 1]
			var ends_group := _is_upper(prev) and i + 1 < s.length() and _is_lower(s[i + 1])
			if _is_lower(prev) or prev.is_valid_int() or ends_group:
				out += "_"
		out += c.to_lower()
	return out


static func _is_upper(c: String) -> bool:
	return c != c.to_lower()


static func _is_lower(c: String) -> bool:
	return c != c.to_upper()
