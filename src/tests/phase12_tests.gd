extends Node
## Headless test suite for Phase 12 (police, crimes, wanted levels).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_crime_manager_report()
	_test_crime_manager_decay()
	_test_pay_fine()
	_test_police_npc()
	_test_restricted_zone()
	await _test_player_crime_integration()

	print("[TESTS P12] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_crime_manager_report() -> void:
	CrimeManager.wanted_level = 0
	CrimeManager.report_crime(CrimeManager.CrimeType.THEFT, 2)
	_check(CrimeManager.get_wanted_level() == 2, "Reportar robo sube el nivel de busqueda")
	_check(CrimeManager.is_wanted(), "is_wanted true tras delito")


func _test_crime_manager_decay() -> void:
	CrimeManager.wanted_level = 3
	CrimeManager._decay_timer = 0.0
	# Simulate 60 minute ticks.
	for i in range(60):
		CrimeManager._on_minute_changed(0, 0)
	_check(CrimeManager.get_wanted_level() == 2, "El nivel de busqueda decae con el tiempo")


func _test_pay_fine() -> void:
	CrimeManager.wanted_level = 3
	GameState.money = 200.0
	var ok: bool = CrimeManager.pay_fine(100.0)
	_check(ok, "Pagar multa funciona con dinero suficiente")
	_check(CrimeManager.get_wanted_level() < 3, "La multa reduce el nivel de busqueda")
	# Insufficient money.
	GameState.money = 0.0
	CrimeManager.wanted_level = 2
	var ok2: bool = CrimeManager.pay_fine(100.0)
	_check(not ok2, "Sin dinero no se puede pagar la multa")


func _test_police_npc() -> void:
	var p: PoliceNPC = PoliceNPC.new()
	add_child(p)
	_check(p.npc_name == "Policía", "El policia tiene nombre")
	_check(p.is_in_group(&"police"), "El policia esta en el grupo police")
	p.queue_free()


func _test_restricted_zone() -> void:
	var zone: RestrictedZone = RestrictedZone.new()
	add_child(zone)
	var col: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(32.0, 32.0)
	col.shape = rect
	zone.add_child(col)
	_check(zone.zone_name == "Zona restringida", "La zona tiene nombre")
	zone.queue_free()


func _test_player_crime_integration() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	await get_tree().process_frame
	await get_tree().process_frame

	CrimeManager.wanted_level = 0
	CrimeManager.report_crime(CrimeManager.CrimeType.THEFT, 1)
	_check(CrimeManager.is_wanted(), "El jugador puede tener nivel de busqueda")

	player.queue_free()
	await get_tree().process_frame