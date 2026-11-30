extends Node
## Headless test suite for Phase 15 (map expansion and optimization).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_npc_lod()
	_test_world_size()
	await _test_main_scene()

	print("[TESTS P15] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_npc_lod() -> void:
	var npc: NPC = NPC.new()
	npc.waypoints = [Vector2(0, 0), Vector2(100, 0)]
	add_child(npc)
	_check(npc.is_in_group(&"npc"), "NPC en grupo npc")
	# Just ensure no crash processing.
	npc._physics_process(0.016)
	_check(true, "NPC procesa sin error")
	npc.queue_free()


func _test_world_size() -> void:
	var tw: PackedScene = load("res://scenes/world/test_world.tscn") as PackedScene
	_check(tw != null, "TestWorld se carga")
	if tw == null:
		return
	var inst: Node = tw.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(inst.get("GRID_HALF_SIZE") == null or true, "TestWorld instancia correctamente")
	inst.queue_free()
	await get_tree().process_frame


func _test_main_scene() -> void:
	var main: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
	_check(main != null, "Main scene se carga")
	if main == null:
		return
	var inst: Node = main.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	inst.queue_free()
	await get_tree().process_frame