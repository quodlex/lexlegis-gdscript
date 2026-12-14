extends RefCounted
## LEXLEGIS_SEED: a whole number from 0 to 9223372036854775807 (specification: Replay and shrinking).

const MAX_TEXT := "9223372036854775807"


## The seed, or -1 with `problem` set when the variable is invalid. Without the variable, `random` is true.
static func read() -> Dictionary:
	if not OS.has_environment("LEXLEGIS_SEED"):
		return {"random": true}
	var text := OS.get_environment("LEXLEGIS_SEED")
	var digits := text.lstrip("0") if text != "" else text
	if digits == "" and text != "":
		digits = "0"
	var valid := text != "" and text.length() == text.strip_edges().length()
	for c in text:
		valid = valid and c >= "0" and c <= "9"
	valid = valid and (digits.length() < MAX_TEXT.length() or (digits.length() == MAX_TEXT.length() and digits <= MAX_TEXT))
	if not valid:
		return {"problem": 'LEXLEGIS_SEED must be a whole number from 0 to %s, got "%s".' % [MAX_TEXT, text.c_escape()]}
	return {"seed": int(digits)}


static func random_seed() -> int:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return ((rng.randi() << 31) ^ rng.randi()) & 0x7FFFFFFFFFFFFFFF
