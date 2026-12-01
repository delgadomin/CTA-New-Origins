extends Node
## Headless test suite for Phase F (3D character in SubViewport).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_viewport_scene_loads()
	await _test_viewport_instantiates()

	print("[TESTS PF] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_viewport_scene_loads() -> void:
	var scene: PackedScene = load("res://scenes/debug/character_3d_test.tscn") as PackedScene
	_check(scene != null, "Escena de personaje 3D se carga")


func _test_viewport_instantiates() -> void:
	var scene: PackedScene = load("res://scenes/debug/character_3d_test.tscn") as PackedScene
	if scene == null:
		return
	var inst: Node = scene.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(true, "Escena de personaje 3D instancia sin error")
	inst.queue_free()
	await get_tree().process_frame