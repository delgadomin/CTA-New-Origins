extends Node
## Headless test suite for Phase A (IsoConfig + projection).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_constants()
	_test_world_to_screen()
	_test_screen_to_world_roundtrip()
	_test_zoom_levels()
	_test_calibration_scene()

	print("[TESTS PA] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_constants() -> void:
	_check(_approx(IsoConfig.TILE_W, 128.0), "TILE_W = 128")
	_check(_approx(IsoConfig.TILE_H, 64.0), "TILE_H = 64")
	_check(_approx(IsoConfig.LEVEL_HEIGHT_PX, 192.0), "LEVEL_HEIGHT_PX = 192")
	_check(_approx(IsoConfig.CHARACTER_HEIGHT_PX, 137.0), "CHARACTER_HEIGHT_PX = 137")
	_check(IsoConfig.USE_LINEAR_FILTER, "Usa filtro LINEAR")
	_check(IsoConfig.ZOOM_LEVELS.size() >= 5, "Hay al menos 5 niveles de zoom")


func _test_world_to_screen() -> void:
	var s: Vector2 = IsoConfig.world_to_screen(Vector3(0, 0, 0))
	_check(_approx(s.x, 0.0) and _approx(s.y, 0.0), "Origen (0,0,0) -> (0,0)")
	var s2: Vector2 = IsoConfig.world_to_screen(Vector3(1, 0, 0))
	_check(_approx(s2.x, 64.0) and _approx(s2.y, 32.0), "Tile (1,0) -> (64,32)")
	var s3: Vector2 = IsoConfig.world_to_screen(Vector3(0, 0, 1.75))
	_check(s3.y < 0.0, "Altura positiva sube en pantalla")


func _test_screen_to_world_roundtrip() -> void:
	var original: Vector3 = Vector3(2.5, 1.3, 0.8)
	var screen: Vector2 = IsoConfig.world_to_screen(original)
	var back: Vector3 = IsoConfig.screen_to_world(screen, 0.8)
	_check(_approx(back.x, original.x, 0.01) and _approx(back.y, original.y, 0.01), "Roundtrip world->screen->world")


func _test_zoom_levels() -> void:
	_check(_approx(IsoConfig.nearest_zoom(1.1), 1.0), "nearest_zoom(1.1) = 1.0")
	_check(_approx(IsoConfig.nearest_zoom(2.3), 2.5), "nearest_zoom(2.3) = 2.5")
	_check(_approx(IsoConfig.meters_to_px(1.75), IsoConfig.CHARACTER_HEIGHT_PX, 1.0), "meters_to_px(1.75) ~ 137")


func _test_calibration_scene() -> void:
	var scene: PackedScene = load("res://scenes/debug/calibration.tscn") as PackedScene
	_check(scene != null, "Escena de calibracion se carga")
	if scene == null:
		return
	var inst: Node = scene.instantiate()
	add_child(inst)
	await get_tree().process_frame
	inst.queue_free()
	await get_tree().process_frame