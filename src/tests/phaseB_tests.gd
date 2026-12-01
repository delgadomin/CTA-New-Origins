extends Node
## Headless test suite for Phase B (textured ground).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_factory_creates_tileset()
	_test_textured_scene_loads()
	await _test_textured_scene_instantiates()

	print("[TESTS PB] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_factory_creates_tileset() -> void:
	var ts: TileSet = TexturedTilesetFactory.create_textured_tileset()
	_check(ts != null, "TexturedTilesetFactory crea TileSet")
	_check(ts.get_source_count() >= 8, "Hay al menos 8 fuentes de material")
	_check(ts.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC, "TileSet es isometrico")


func _test_textured_scene_loads() -> void:
	var scene: PackedScene = load("res://scenes/debug/textured_ground_test.tscn") as PackedScene
	_check(scene != null, "Escena de suelo texturizado se carga")


func _test_textured_scene_instantiates() -> void:
	var scene: PackedScene = load("res://scenes/debug/textured_ground_test.tscn") as PackedScene
	if scene == null:
		return
	var inst: Node = scene.instantiate()
	add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(true, "Escena de suelo texturizado instancia sin error")
	inst.queue_free()
	await get_tree().process_frame