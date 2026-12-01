extends Node
## End-to-end smoke test for the live main scene and the 1/0 debug keys.

const STATE_META: StringName = &"t0_key_test_state"
const READY_TIMEOUT_FRAMES: int = 900


func _ready() -> void:
	if get_tree().has_meta(STATE_META):
		var state: Dictionary = get_tree().get_meta(STATE_META)
		if String(state.get("phase", "")) == "awaiting_restart":
			await _verify_restarted_scene(state)
			return
		_fail("Estado inesperado del test: %s" % String(state.get("phase", "")))
		_finish()
		return

	var state: Dictionary = {"passes": 0, "failures": 0, "phase": "starting"}
	get_tree().set_meta(STATE_META, state)
	await _start_and_verify_world("inicio")
	var main: Node = get_node_or_null("Main")
	if main == null:
		_fail("La escena principal no se instanció")
		_finish()
		return

	var initial_macro: bool = VisualDebug.macro_enabled
	await _send_key(KEY_1)
	_check(VisualDebug.macro_enabled != initial_macro, "KEY_1 alterna el shader macro")
	_check(_camera_active(), "La cámara sigue activa tras KEY_1")
	_check(_ground_cell_count(main) > 0, "El suelo conserva celdas tras KEY_1")

	state = get_tree().get_meta(STATE_META)
	state["phase"] = "awaiting_restart"
	state["expected_macro"] = VisualDebug.macro_enabled
	state["runner_id"] = get_instance_id()
	state["main_id"] = main.get_instance_id()
	get_tree().set_meta(STATE_META, state)
	print("[T0] Enviando KEY_0; esperando un reinicio de escena")
	await _send_key(KEY_0)
	# A successful reload recreates this runner and resumes in _verify_restarted_scene.
	for frame in range(READY_TIMEOUT_FRAMES):
		if not is_inside_tree() or not get_tree().has_meta(STATE_META):
			return
		await get_tree().process_frame
	_fail("KEY_0 no reinició la escena dentro del límite")
	_finish()


func _verify_restarted_scene(state: Dictionary) -> void:
	_check(get_instance_id() != int(state.get("runner_id", -1)), "KEY_0 creó una nueva instancia de la escena raíz")
	await _start_and_verify_world("tras KEY_0")
	var main: Node = get_node_or_null("Main")
	_check(main != null, "La escena principal existe tras KEY_0")
	if main != null:
		_check(main.get_instance_id() != int(state.get("main_id", -1)), "KEY_0 sustituyó la instancia de la escena principal")
	_check(VisualDebug.macro_enabled == bool(state.get("expected_macro", false)), "El estado visual sobrevive al reinicio")
	_check(_camera_active(), "La cámara está activa tras KEY_0")
	_check(_ground_cell_count(main) > 0, "El suelo tiene celdas tras KEY_0")
	_finish()


func _start_and_verify_world(stage: String) -> void:
	var main_scene: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
	_check(main_scene != null, "main.tscn se carga (%s)" % stage)
	if main_scene == null:
		return
	var main: Node = main_scene.instantiate()
	main.name = "Main"
	add_child(main)
	var world: Node = main.get_node_or_null("TestWorld")
	var ready: bool = false
	for frame in range(READY_TIMEOUT_FRAMES):
		if world != null and world.has_method("get_player") and world.get_player() != null:
			ready = true
			break
		await get_tree().process_frame
	_check(ready, "TestWorld termina de cargar (%s)" % stage)
	_check(_camera_active(), "La cámara se activa (%s)" % stage)
	_check(_ground_cell_count(main) > 0, "El suelo tiene celdas (%s)" % stage)


func _send_key(key: Key) -> void:
	var pressed: InputEventKey = InputEventKey.new()
	pressed.physical_keycode = key
	pressed.pressed = true
	Input.parse_input_event(pressed)
	if key == KEY_0:
		return
	await get_tree().process_frame
	var released: InputEventKey = InputEventKey.new()
	released.physical_keycode = key
	released.pressed = false
	Input.parse_input_event(released)
	await get_tree().process_frame


func _camera_active() -> bool:
	return get_viewport().get_camera_2d() != null


func _ground_cell_count(node: Node) -> int:
	var total: int = 0
	if node is TileMapLayer:
		total += (node as TileMapLayer).get_used_cells().size()
	for child: Node in node.get_children():
		total += _ground_cell_count(child)
	return total


func _check(condition: bool, message: String) -> void:
	var state: Dictionary = get_tree().get_meta(STATE_META, {"passes": 0, "failures": 0})
	if condition:
		state["passes"] = int(state.get("passes", 0)) + 1
	else:
		state["failures"] = int(state.get("failures", 0)) + 1
		printerr("[FAIL] " + message)
	get_tree().set_meta(STATE_META, state)
	print("[T0] ", "PASS: " if condition else "FAIL: ", message)


func _fail(message: String) -> void:
	_check(false, message)


func _finish() -> void:
	var state: Dictionary = get_tree().get_meta(STATE_META, {"passes": 0, "failures": 1})
	var failures: int = int(state.get("failures", 0))
	print("[TESTS T0] %d passed, %d failed" % [int(state.get("passes", 0)), failures])
	get_tree().remove_meta(STATE_META)
	get_tree().quit(0 if failures == 0 else 1)
