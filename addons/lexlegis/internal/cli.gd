extends SceneTree
## Entry point: godot --headless --path <project> -s addons/lexlegis/internal/cli.gd -- [--json=<file>] [--law=<name>]
## Prints a last line "lexlegis-exit:<code>", which bin/lexlegis reads. Without it the run ended early and the exit code is 2.

const Command := preload("command.gd")


func _initialize() -> void:
	var code := Command.new().run(OS.get_cmdline_user_args())
	print("lexlegis-exit:%d" % code)
	quit(code)
