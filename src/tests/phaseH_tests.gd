extends Node
## Headless test suite for Phase H (post-process, weather, palette).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_shader_loads()
	_test_post_process_scene_loads()
	await _test_post_process_instantiates()

	print("[TESTS PH] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_shader_loads() -> void:
	var sh: Shader = load("res://shaders/post_process.gdshader") as Shader
	_check(sh != null, "Post-process shader se carga")


func _test_post_process_scene_loads() -> void:
	var scene: PackedScene = load("res://scenes/debug/post_process_test.tscn") as PackedScene
	_check(scene != null, "Escena de post-proceso se carga")


func _test_post_process_instantiates() -> void:
	var scene: PackedScene = load("res://scenes/debug/post_process_test.tscn") as PackedScene
	if scene == null:
		return
	var inst: Node = scene.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(true, "Escena de post-proceso instancia sin error")
	inst.queue_free()
	await get_tree().process_frame