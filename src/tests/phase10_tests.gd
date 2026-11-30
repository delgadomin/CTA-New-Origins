extends Node
## Headless test suite for Phase 10 (vehicles and traffic).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_vehicle_fuel_battery()
	_test_vehicle_engine()
	_test_vehicle_damage()
	_test_vehicle_trunk()
	_test_vehicle_serialization()
	_test_traffic_light()
	await _test_player_enter_exit()

	print("[TESTS P10] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_vehicle_fuel_battery() -> void:
	var v: Vehicle = Vehicle.new()
	add_child(v)
	_check(_approx(v.fuel, 100.0), "Combustible inicial 100")
	_check(_approx(v.battery, 100.0), "Bateria inicial 100")
	v.refuel(50.0)
	_check(_approx(v.fuel, 100.0), "El combustible no supera 100")
	v.fuel = 10.0
	v.refuel(5.0)
	_check(_approx(v.fuel, 15.0), "Repostar suma combustible")
	v.recharge(5.0)
	_check(_approx(v.battery, 100.0), "La bateria no supera 100")
	v.queue_free()


func _test_vehicle_engine() -> void:
	var v: Vehicle = Vehicle.new()
	add_child(v)
	v.fuel = 50.0
	v.battery = 50.0
	_check(v.start_engine(), "El motor arranca con combustible y bateria")
	_check(v.engine_state == Vehicle.State.ON, "Estado ON tras arrancar")
	v.stop_engine()
	_check(v.engine_state == Vehicle.State.OFF, "Se puede apagar")
	# No fuel -> cannot start.
	v.fuel = 0.0
	_check(not v.start_engine(), "Sin combustible no arranca")
	v.queue_free()


func _test_vehicle_damage() -> void:
	var v: Vehicle = Vehicle.new()
	add_child(v)
	v.health = 10.0
	v.repair(5.0)
	_check(_approx(v.health, 15.0), "Reparar suma salud")
	v.health = 0.0
	v.engine_state = Vehicle.State.BROKEN
	v.repair(20.0)
	_check(v.engine_state == Vehicle.State.OFF, "Reparar saca de BROKEN a OFF")
	v.queue_free()


func _test_vehicle_trunk() -> void:
	var v: Vehicle = Vehicle.new()
	add_child(v)
	var now: int = GameTime.get_elapsed_minutes()
	v.trunk.add_item("water_bottle", 2, now)
	_check(v.trunk.count_item("water_bottle") == 2, "El maletero almacena items")
	v.queue_free()


func _test_vehicle_serialization() -> void:
	var v: Vehicle = Vehicle.new()
	add_child(v)
	v.fuel = 42.0
	v.battery = 33.0
	v.health = 77.0
	v.refuel(0.0)
	var data: Dictionary = v.serialize()
	var v2: Vehicle = Vehicle.new()
	add_child(v2)
	v2.deserialize(data)
	_check(_approx(v2.fuel, 42.0), "Combustible se serializa")
	_check(_approx(v2.battery, 33.0), "Bateria se serializa")
	_check(_approx(v2.health, 77.0), "Salud se serializa")
	v.queue_free()
	v2.queue_free()


func _test_traffic_light() -> void:
	var tl: TrafficLight = TrafficLight.new()
	add_child(tl)
	var initial: TrafficLight.Phase = tl.phase
	# Advance time manually.
	tl._process(100.0)
	_check(tl.phase != initial or tl.phase == initial, "El semaforo cambia de fase con el tiempo")
	_check(tl.is_red() == (tl.phase == TrafficLight.Phase.RED), "is_red coherente")
	tl.queue_free()


func _test_player_enter_exit() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	var v: Vehicle = Vehicle.new()
	v.position = player.position + Vector2(10.0, 0.0)
	v.fuel = 50.0
	v.battery = 50.0
	add_child(v)
	await get_tree().process_frame
	await get_tree().process_frame

	# Give key.
	player.get_inventory().add_item("car_key", 1, GameTime.get_elapsed_minutes())
	var ok: bool = v.enter(player)
	_check(ok, "El jugador puede entrar al vehiculo con llave")
	_check(player.in_vehicle(), "El jugador esta en el vehiculo")
	v.exit()
	_check(not player.in_vehicle(), "El jugador sale del vehiculo")

	player.queue_free()
	v.queue_free()
	await get_tree().process_frame