extends Node
## Headless test suite for Phase 14 (save/load, menus).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_save_manager_round_trip()
	_test_menus_load()
	await _test_main_scene()

	print("[TESTS P14] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_save_manager_round_trip() -> void:
	# Set some state.
	GameState.money = 123.0
	GameTime.year = 2027
	var ok: bool = SaveManager.save_slot("test_slot")
	_check(ok, "Guardar partida funciona")
	_check(SaveManager.has_save("test_slot"), "El archivo de guardado existe")
	# Mutate state.
	GameState.money = 0.0
	GameTime.year = 2026
	var ok2: bool = SaveManager.load_slot("test_slot")
	_check(ok2, "Cargar partida funciona")
	_check(_approx(GameState.money, 123.0), "El dinero se restaura al cargar")
	_check(GameTime.year == 2027, "El año se restaura al cargar")
	SaveManager.delete_slot("test_slot")


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_menus_load() -> void:
	var mm: PackedScene = load("res://scenes/ui/main_menu.tscn") as PackedScene
	_check(mm != null, "MainMenu se carga")
	var credits: PackedScene = load("res://scenes/ui/credits_screen.tscn") as PackedScene
	_check(credits != null, "CreditsScreen se carga")
	var pause: PackedScene = load("res://scenes/ui/pause_menu.tscn") as PackedScene
	_check(pause != null, "PauseMenu se carga")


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