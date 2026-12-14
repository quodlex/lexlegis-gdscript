# Contributing

## Before you start

For a large change, open an issue first. To report a security problem, read [SECURITY.md](SECURITY.md) and do not open an issue.

This library follows the [lexlegis specification](https://github.com/quodlex/lexlegis-spec). A change that the specification does not allow needs a change to the specification first.

You need `godot` (4.5 or later), `jq` and `bash`.

## Run the tests

```sh
tests/e2e.sh            # all cases
tests/e2e.sh wallet     # one case
GODOT=/path/to/godot tests/e2e.sh
```

Each case is a folder in `tests/cases/` with the laws (`laws/`) and a `check.sh` that states the expected exit code and report.

## Rules for a change

- For a bug fix, add a case that fails first.
- A change to the public API (the `Lexlegis*` classes and the command) needs an ADR in `doc/adr/`, and a note on how it differs from the specification.
- Add a line to [CHANGELOG.md](CHANGELOG.md) for each change that a user can see.
- Use tabs in `.gd` files, as Godot does. Keep static types where the file already has them.
- Start the commit message with a type, such as `feat:`, `fix:`, `docs:` or `test:`.

When you contribute, you agree that your work has the [MIT license](LICENSE).
