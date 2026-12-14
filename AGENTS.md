# AGENTS.md

lexlegis-gdscript is a Godot 4 addon in GDScript. A developer writes laws (rules that must always hold), and the library searches for a sequence of calls that breaks them.

It follows the specification in the sibling repository: [`../lexlegis-spec/doc/spec/lexlegis.md`](../lexlegis-spec/doc/spec/lexlegis.md). Decisions that apply to every language are in `../lexlegis-spec/doc/adr/`. Decisions that apply only to GDScript are in [`doc/adr/`](doc/adr/).

- The library is in `addons/lexlegis/`. Public classes are `Lexlegis*`. Everything else is in `internal/` and has no `class_name`.
- Run `tests/e2e.sh` before you finish. Every behavior of the specification has a case in `tests/cases/`.
- GDScript cannot catch errors. Do not add code that expects an exception: errors travel as returned values, and engine errors are read with a `Logger` (ADR 0001).
- The repository is for public release. It must contain no code or names from a private project.
