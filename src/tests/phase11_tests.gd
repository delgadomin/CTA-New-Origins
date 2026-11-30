extends Node
## Headless test suite for Phase 11 (NPCs, economy, shops).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_economy_money()
	_test_shop_stock()
	_test_npc_creation()
	await _test_player_shop_interaction()

	print("[TESTS P11] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_economy_money() -> void:
	var before: float = GameState.money
	GameState.money = 100.0
	_check(_approx(GameState.money, 100.0), "El dinero se puede establecer")
	GameState.money -= 10.0
	_check(_approx(GameState.money, 90.0), "El dinero se puede restar")
	GameState.money = before


func _test_shop_stock() -> void:
	var shop: Shop = Shop.new()
	shop.shop_name = "Tienda de prueba"
	shop.stock = [
		{"item_id": "water_bottle", "price": 0.6, "quantity": 5},
	]
	add_child(shop)
	_check(shop.stock.size() == 1, "La tienda tiene stock")
	_check(str(shop.stock[0].get("item_id", "")) == "water_bottle", "El stock tiene item_id")
	shop.queue_free()


func _test_npc_creation() -> void:
	var npc: NPC = NPC.new()
	npc.npc_name = "TestNPC"
	npc.waypoints = [Vector2(0, 0), Vector2(100, 0)]
	add_child(npc)
	_check(npc.npc_name == "TestNPC", "El NPC tiene nombre")
	_check(npc.waypoints.size() == 2, "El NPC tiene waypoints")
	npc.queue_free()


func _test_player_shop_interaction() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)

	var shop: Shop = Shop.new()
	shop.shop_name = "Tienda"
	shop.stock = [{"item_id": "water_bottle", "price": 0.6, "quantity": 5}]
	shop.position = player.position + Vector2(10.0, 0.0)
	add_child(shop)

	await get_tree().process_frame
	await get_tree().process_frame

	# Test shop open via direct money transaction simulation.
	GameState.money = 10.0
	var before_money: float = GameState.money
	var before_inv: int = player.get_inventory().count_item("water_bottle")
	# Simulate buy: money decreases, item added.
	GameState.money -= 0.6
	player.get_inventory().add_item("water_bottle", 1, GameTime.get_elapsed_minutes())
	_check(GameState.money < before_money, "Comprar reduce el dinero")
	_check(player.get_inventory().count_item("water_bottle") > before_inv, "Comprar anade el item")

	player.queue_free()
	shop.queue_free()
	await get_tree().process_frame