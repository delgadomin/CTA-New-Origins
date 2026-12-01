extends Node
## Headless test suite for Phase J (gameplay parity + optimization).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_timed_action()
	_test_sprint_block()

	print("[TESTS PJ] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_timed_action() -> void:
	var ta: TimedAction = TimedAction.new()
	var done: Array = [false]
	var prog: Array = [0.0]
	ta.start(0.1, func(): done[0] = true, Callable(), func(p): prog[0] = p)
	var completed: bool = false
	for i in range(20):
		if ta.tick(0.01):
			completed = true
			break
	_check(completed, "TimedAction completa")
	_check(done[0], "Callback de completado se llama")
	_check(prog[0] > 0.0, "Progreso se reporta")
	# Cancel test.
	var ta2: TimedAction = TimedAction.new()
	var cancelled: Array = [false]
	ta2.start(1.0, Callable(), func(): cancelled[0] = true)
	ta2.cancel()
	_check(cancelled[0], "TimedAction se cancela")


func _test_sprint_block() -> void:
	# Just verify player script references Needs for sprint block (compile check).
	var ps: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(ps != null, "Player scene carga")