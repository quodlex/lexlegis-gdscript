# lexlegis for GDScript

lexlegis is a library for Godot 4 that searches for a sequence of calls that breaks a rule of your application. You write a law: a rule that must always hold, with the setup and the actions that test it. The library runs many random sequences of the actions and checks the rule after each step. If the rule breaks, it makes the sequence smaller and shows it with a seed that repeats it.

**A pass is not proof.** It means only that the search found no failure.

It follows [the lexlegis specification](../lexlegis-spec/doc/spec/lexlegis.md), version 0.1 (draft). It needs Godot 4.5 or later (it uses `Logger`). The code is not released yet.

## Installation

Copy `addons/lexlegis/` into your project. Put `bin/lexlegis` on your path, or call it by its path. The command needs `bash` and `godot` (set `GODOT` if the binary has another name).

## Example: a wallet

A wallet must never have a balance below zero. This one has a fault. Save the file as `laws/balance_never_negative_law.gd` in your project:

```gdscript
class_name BalanceNeverNegativeLaw extends LexlegisLaw

class Wallet:
	var balance := 100

	func deposit(amount: int) -> Error:
		if amount <= 0:
			return ERR_INVALID_PARAMETER
		balance += amount
		return OK

	func withdraw(amount: int) -> Error:
		if amount <= 0 or amount > balance + 1:  # the fault
			return ERR_INVALID_PARAMETER
		balance -= amount
		return OK

var wallet: Wallet

func given():
	wallet = Wallet.new()

func actions() -> Array:
	return [
		action("deposit", {"amount": LexlegisGen.int(-10, 200)}, func(amount): return wallet.deposit(amount)),
		action("withdraw", {"amount": LexlegisGen.int(-10, 200)}, func(amount): return wallet.withdraw(amount)),
	]

func rejections() -> Array:
	return [ERR_INVALID_PARAMETER]

func check() -> void:
	verify(wallet.balance >= 0, "balance is %d" % wallet.balance)
```

Run `lexlegis` in the project root:

```
FAILED balance_never_negative: check
  balance is -1
  1. withdraw(amount=101)
  seed: 3359118679133352508 (50 runs)
  replay: LEXLEGIS_SEED=3359118679133352508 lexlegis --law=balance_never_negative
```

## How a law differs from the other languages

GDScript has no exceptions and no namespaces, so three parts of the [shape](../lexlegis-spec/doc/spec/lexlegis.md#shape) change. They are the only differences.

| Specification | GDScript | Why |
|---|---|---|
| `Law`, `Gen`, `Action` | `LexlegisLaw`, `LexlegisGen`, `LexlegisAction` | No namespaces: a global class name must not clash with yours |
| `maxActions`, `beforeRun`, `afterRun` | `max_actions`, `before_run`, `after_run` | Snake case |
| An action "raises" a rejection or an error | It **returns** a value | A script cannot catch an error |

How errors travel:

- `given()`, `before_run()`, `after_run()` and each action call return `null` or `OK` on success. Any other returned value is an error, and its name is the error type.
- `rejections()` lists the returned values that are rejections: correct behaviour of the application, for example `[ERR_INVALID_PARAMETER]`.
- An error that the engine logs during any of those calls is an error too: a script error such as a call on `null`, or `push_error()`. The library reads these with a `Logger`. `push_warning()` is not an error.
- A returned `String` or `StringName` is an error value too. Wrap the call in a lambda that returns `null` if it returns data.

The rest is the specification: `action(name, inputs, call)` with `.when(condition)`, `check()`, `runs()` and `max_actions()` (default 500 and 20), `LexlegisGen.int`, `bool`, `string` and `choice`. The inputs are passed to `call` in order, and the number of parameters of `call` must equal the number of inputs. `LexlegisGen.choice` takes an Array, or a Callable that returns the Array during the run. A law is a class under `laws/` that extends `LexlegisLaw`. Its name comes from its `class_name` (or, without one, from its file name).

**What counts as a verification.** The specification asks a library without a test-runner definition to define one. Here a verification is a call to `verify()` or `verify_eq()` in `check()`. A law whose `check()` never calls them in any run is vacuous. The library uses no test runner (not GUT), so a `check()` can fail only through `verify()`, or by logging an error (reason `error`).

## Command

```
lexlegis [--json=<file>] [--law=<name>]
```

Exit codes: 0 all laws passed, 1 a law failed, 2 the laws did not run. `LEXLEGIS_SEED` replays a failure. See the specification for the rest.

`bin/lexlegis` runs `godot --headless --import` when a script changed, then runs the laws in a Godot process and reads the last line it prints, `lexlegis-exit:<code>`. It exits with 2 when that line is missing.

## Reset

`before_run()` and `after_run()` are the hooks. Each run uses a new object of your law class, so its fields start fresh. **The library undoes nothing else**: not a file or `user://` data, an autoload, a `ConfigFile`, a database, an HTTP request or anything outside the law object. Reset or replace those yourself in the hooks. If a hook fails, the library stops and exits with 2.

## Limits (specification: Language limits)

- If the Godot process ends before the command reports (a crash, a forced exit, a timeout), `bin/lexlegis` exits with 2. A script error in your own `given()` or `check()` aborts only that call, and the library reports it as an error.
- A run that never returns (an infinite loop in your code) hangs: there is no timeout. Use `timeout lexlegis`, which exits with 124. Treat any code but 0 as red.
- `godot -s res://addons/lexlegis/internal/cli.gd` without `bin/lexlegis` gives the exit codes, but does not read `LEXLEGIS_CWD` for a relative `--json` path, and it ends with 0 if Godot itself fails to start the script. Use the wrapper.
- Project code that prints a line `lexlegis-exit:0` can make a run that ended early look finished. The exit code can then be wrong.
- The sequence for a seed depends on the library version and on Godot's `RandomNumberGenerator`. Replay it with the same Godot version.
- The `--law` filter and the unique-name check read every file under `laws/`.

## Reports hold your data

The text report and the JSON report print the values that the generators drew and the messages of your checks. If your law uses personal data or secrets, the report holds them. Do not publish a report without reading it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). To report a security problem, read [SECURITY.md](SECURITY.md). The [MIT license](LICENSE) applies.

## Development

`tests/e2e.sh [case ...]` runs the wallet case and the behavior cases of the specification, and a few more, through `bin/lexlegis` (needs `godot` and `jq`). Each case is a folder in `tests/cases/` with the laws and a `check.sh`.
