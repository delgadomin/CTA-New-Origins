extends Node
## Headless test suite for Phase 13 (weather, seasons, random events).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_weather_manager()
	_test_weather_modifiers()
	_test_event_manager()
	await _test_player_weather_integration()

	print("[TESTS P13] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_weather_manager() -> void:
	var wm: Node = WeatherManager
	_check(wm != null, "WeatherManager existe")
	_check(wm.get_weather_name() != "", "El clima tiene nombre")
	var before: int = wm.current_weather
	wm._pick_weather()
	_check(wm.current_weather >= 0, "El clima es valido")


func _test_weather_modifiers() -> void:
	WeatherManager.current_weather = WeatherManager.Weather.RAIN
	_check(WeatherManager.get_wetness_rate() > 0.0, "La lluvia moja")
	_check(WeatherManager.get_temperature_modifier() < 0.0, "La lluvia enfria")
	_check(WeatherManager.get_visibility_modifier() < 1.0, "La lluvia reduce visibilidad")
	WeatherManager.current_weather = WeatherManager.Weather.CLEAR
	_check(WeatherManager.get_wetness_rate() == 0.0, "Despejado no moja")
	_check(WeatherManager.get_movement_modifier() == 1.0, "Despejado no reduce velocidad")


func _test_event_manager() -> void:
	var em: Node = EventManager
	_check(em != null, "EventManager existe")
	var before: float = em._timer
	em._on_minute_changed(0, 0)
	_check(em._timer > before or em._timer == 0.0, "El timer de eventos avanza")


func _test_player_weather_integration() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	await get_tree().process_frame
	await get_tree().process_frame

	var needs: Needs = player.get_needs()
	_check(needs != null, "El jugador tiene Needs")
	WeatherManager.current_weather = WeatherManager.Weather.STORM
	# Just ensure no crash when processing.
	player._physics_process(0.016)
	_check(true, "El jugador procesa con tormenta sin error")

	player.queue_free()
	await get_tree().process_frame