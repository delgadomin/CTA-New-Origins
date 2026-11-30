extends Node
## Headless test suite for Phase 7 (inventory, containers, weight, spoilage).
##
## Run with:
##   godot --headless --path src res://tests/test_runner.tscn
##
## Exits with code 0 on success and 1 on failure, so it can be wired into CI.

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_database()
	_test_stack_limits()
	_test_weight_capacity()
	_test_slot_capacity()
	_test_transfer_between_inventories()
	_test_partial_transfer_by_weight()
	_test_nested_container_weight()
	_test_spoilage()
	_test_serialization_round_trip()
	_test_loot_determinism()
	_test_self_nesting_guard()
	_test_procedural_icons()
	_test_inventory_ui_smoke()
	await _test_ui_binds_player()
	_test_tileset_collision_and_occlusion()

	print("[TESTS] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_database() -> void:
	_check(ItemDatabase.load_items(true), "ItemDatabase carga res://data/items.json")
	_check(ItemDatabase.get_item_count() >= 40, "Hay al menos 40 objetos definidos")

	var problems: PackedStringArray = ItemDatabase.validate()
	for problem: String in problems:
		printerr("  validate: " + problem)
	_check(problems.is_empty(), "El dataset de objetos no tiene problemas de validación")
	_check(ItemDatabase.get_item("water_bottle") != null, "water_bottle existe")
	_check(ItemDatabase.get_item("does_not_exist") == null, "Un id inexistente devuelve null")


func _test_stack_limits() -> void:
	var inventory: Inventory = Inventory.new("Test", 20, 100.0)
	var leftover: int = inventory.add_item("water_bottle", 10, 0)
	_check(leftover == 0, "10 aguas caben en 20 huecos / 100 kg")
	_check(inventory.get_used_slots() == 2, "10 aguas se reparten en 2 pilas (stack_max 6)")
	_check(inventory.count_item("water_bottle") == 10, "Se cuentan 10 aguas")


func _test_weight_capacity() -> void:
	var inventory: Inventory = Inventory.new("Ligero", 20, 1.0)
	var leftover: int = inventory.add_item("water_bottle", 5, 0)
	_check(leftover == 3, "Con 1 kg de capacidad solo entran 2 aguas (sobran 3)")
	_check(_approx(inventory.get_total_weight(), 1.0), "El peso total respeta el límite (1.0 kg)")


func _test_slot_capacity() -> void:
	var inventory: Inventory = Inventory.new("DosHuecos", 2, 100.0)
	var leftover: int = inventory.add_item("water_bottle", 15, 0)
	_check(leftover == 3, "Dos huecos admiten 12 aguas (6 + 6)")
	_check(inventory.get_used_slots() == 2, "Los dos huecos están ocupados")


func _test_transfer_between_inventories() -> void:
	var source: Inventory = Inventory.new("Origen", 10, 50.0)
	var target: Inventory = Inventory.new("Destino", 10, 50.0)
	source.add_item("canned_beans", 4, 0)

	var moved: bool = source.transfer_to(target, 0, 0)
	_check(moved, "La transferencia entre inventarios devuelve true")
	_check(source.count_item("canned_beans") == 0, "El origen queda vacío")
	_check(target.count_item("canned_beans") == 4, "El destino recibe las 4 unidades")


func _test_partial_transfer_by_weight() -> void:
	var source: Inventory = Inventory.new("Origen", 10, 50.0)
	var target: Inventory = Inventory.new("Destino", 10, 1.0)
	source.add_item("water_bottle", 6, 0)

	var moved: bool = source.transfer_to(target, 0, 0)
	_check(moved, "La transferencia parcial se considera correcta")
	_check(target.count_item("water_bottle") == 2, "El destino limitado por peso recibe 2 aguas")
	_check(source.count_item("water_bottle") == 4, "El origen conserva 4 aguas")


func _test_nested_container_weight() -> void:
	var inventory: Inventory = Inventory.new("Anidado", 10, 50.0)
	var backpack: ItemStack = ItemStack.create("backpack_small", 1, 0)
	backpack.ensure_container()
	_check(backpack.inventory != null, "La mochila crea su inventario interno")
	if backpack.inventory == null:
		return

	backpack.inventory.add_item("water_bottle", 2, 0)
	var expected: float = 0.7 + 1.0 # mochila + 2 aguas de 0.5 kg
	_check(_approx(backpack.get_total_weight(), expected), "El peso de la mochila incluye su contenido")

	inventory.add_stack(backpack)
	_check(_approx(inventory.get_total_weight(), expected), "El peso del inventario incluye contenedores anidados")


func _test_spoilage() -> void:
	var bread: ItemStack = ItemStack.create("bread", 1, 0)
	_check(_approx(bread.get_freshness(0), 1.0), "El pan está fresco al crearse")
	_check(_approx(bread.get_freshness(1440), 2.0 / 3.0, 0.01), "El pan está al ~66% tras un día")
	_check(bread.get_freshness(3 * 1440) <= 0.0, "El pan caduca a los 3 días")
	_check(bread.is_spoiled(3 * 1440 + 1), "is_spoiled detecta la caducidad")

	var hammer: ItemStack = ItemStack.create("hammer", 1, 0)
	_check(_approx(hammer.get_freshness(999999), 1.0), "Los objetos no perecederos no caducan")


func _test_serialization_round_trip() -> void:
	var inventory: Inventory = Inventory.new("Guardado", 12, 40.0)
	var backpack: ItemStack = ItemStack.create("backpack_small", 1, 100)
	backpack.ensure_container()
	if backpack.inventory != null:
		backpack.inventory.add_item("bandage", 2, 100)
	inventory.add_stack(backpack)
	inventory.add_item("apple", 3, 100)

	var json_text: String = JSON.stringify(inventory.serialize())
	var parsed: Variant = JSON.parse_string(json_text)
	_check(parsed is Dictionary, "La serialización produce JSON válido")

	if not parsed is Dictionary:
		return

	var restored: Inventory = Inventory.new()
	restored.deserialize(parsed)
	_check(restored.max_slots == 12, "max_slots se restaura")
	_check(restored.count_item("apple") == 3, "Las manzanas se restauran")
	_check(restored.count_item("backpack_small") == 1, "La mochila se restaura")

	var restored_backpack: ItemStack = restored.get_slot(0)
	_check(restored_backpack != null and restored_backpack.inventory != null, "El contenedor anidado se restaura")
	if restored_backpack != null and restored_backpack.inventory != null:
		_check(restored_backpack.inventory.count_item("bandage") == 2, "El contenido anidado se restaura")
	_check(_approx(restored.get_total_weight(), inventory.get_total_weight()), "El peso se conserva tras el guardado")


func _test_loot_determinism() -> void:
	var first: Array[ItemStack] = LootTable.generate("fridge", 12345, 0)
	var second: Array[ItemStack] = LootTable.generate("fridge", 12345, 0)
	_check(first.size() == second.size(), "El loot determinista genera el mismo número de pilas")

	var identical: bool = true
	var limit: int = mini(first.size(), second.size())
	for i: int in range(limit):
		if first[i].item_id != second[i].item_id or first[i].quantity != second[i].quantity:
			identical = false
			break
	_check(identical, "El loot determinista genera los mismos objetos y cantidades")

	var different: Array[ItemStack] = LootTable.generate("fridge", 999, 0)
	var differs: bool = different.size() != first.size()
	if not differs:
		for i: int in range(mini(different.size(), first.size())):
			if different[i].item_id != first[i].item_id or different[i].quantity != first[i].quantity:
				differs = true
				break
	_check(differs, "Semillas distintas producen loot distinto")


func _test_self_nesting_guard() -> void:
	var inventory: Inventory = Inventory.new("Ciclo", 10, 50.0)
	var backpack: ItemStack = ItemStack.create("backpack_small", 1, 0)
	backpack.ensure_container()
	backpack.inventory = inventory
	var leftover: int = inventory.add_stack(backpack)
	_check(leftover == 1, "No se permite meter un contenedor dentro de sí mismo")


func _test_procedural_icons() -> void:
	var icon: Texture2D = ItemIconFactory.get_icon(ItemDatabase.get_item("water_bottle"))
	_check(icon != null, "ItemIconFactory genera un icono procedural")


func _test_inventory_ui_smoke() -> void:
	var ui_scene: PackedScene = load("res://scenes/ui/inventory_ui.tscn") as PackedScene
	_check(ui_scene != null, "La escena InventoryUI se carga")
	if ui_scene == null:
		return

	var ui: InventoryUI = ui_scene.instantiate() as InventoryUI
	_check(ui != null, "InventoryUI se instancia con su script")
	if ui == null:
		return
	add_child(ui)

	var player_inventory: Inventory = Inventory.new("Jugador", 10, 20.0)
	player_inventory.add_item("water_bottle", 2, 0)
	ui._player_inventory = player_inventory
	ui.open_player()

	var player_grid: GridContainer = ui.get_node("%PlayerGrid") as GridContainer
	_check(player_grid != null and player_grid.get_child_count() == 10, "La rejilla del jugador crea 10 huecos")
	_check(GameState.ui_modal_open, "Abrir el inventario marca el modo modal")

	var first_slot: ItemSlot = player_grid.get_child(0) as ItemSlot
	_check(first_slot != null and first_slot.get_stack() != null, "El primer hueco contiene la pila de agua")

	var container: Inventory = Inventory.new("Nevera de prueba", 6, 25.0)
	container.add_item("bread", 1, 0)
	ui.open_container(container, "Nevera de prueba")
	var container_panel: PanelContainer = ui.get_node("%ContainerPanel") as PanelContainer
	_check(container_panel != null and container_panel.visible, "El panel de contenedor se muestra")

	player_grid = ui.get_node("%PlayerGrid") as GridContainer
	var container_grid: GridContainer = ui.get_node("%ContainerGrid") as GridContainer
	var from_slot: ItemSlot = player_grid.get_child(0) as ItemSlot
	var to_slot: ItemSlot = container_grid.get_child(1) as ItemSlot
	ui._on_slots_dropped(from_slot, to_slot)
	_check(player_inventory.count_item("water_bottle") == 0, "Arrastrar al contenedor vacía el hueco de origen")
	_check(container.count_item("water_bottle") == 2, "El contenedor recibe las dos aguas")

	ui.close()
	_check(not GameState.ui_modal_open, "Cerrar el inventario desactiva el modo modal")
	ui.queue_free()


func _test_ui_binds_player() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	var ui_scene: PackedScene = load("res://scenes/ui/inventory_ui.tscn") as PackedScene
	_check(player_scene != null and ui_scene != null, "Las escenas de jugador e inventario se cargan")
	if player_scene == null or ui_scene == null:
		return

	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	var ui: InventoryUI = ui_scene.instantiate() as InventoryUI
	add_child(ui)

	await get_tree().process_frame
	await get_tree().process_frame

	var player_inventory: Inventory = player.get_inventory()
	_check(player_inventory != null, "El jugador crea su inventario al entrar en escena")
	_check(player_inventory != null and not player_inventory.is_empty(), "El kit inicial no está vacío")
	_check(ui._player_inventory == player_inventory, "InventoryUI se enlaza al inventario del jugador")

	ui.queue_free()
	player.queue_free()
	await get_tree().process_frame


func _test_tileset_collision_and_occlusion() -> void:
	var tileset: TileSet = IsoTileSetFactory.create_placeholder_tileset()
	var source: TileSetAtlasSource = tileset.get_source(IsoTileSetFactory.SOURCE_EXTERIOR) as TileSetAtlasSource
	_check(source != null, "La fuente de tiles exterior se crea")
	if source == null:
		return

	var wall: TileData = source.get_tile_data(IsoTileSetFactory.TILE_WALL, 0)
	_check(wall != null, "El tile de muro existe")
	if wall == null:
		return
	_check(wall.get_collision_polygons_count(0) == 1, "El muro tiene polígono de colisión (regresión corregida)")
	_check(wall.get_occluder_polygons_count(0) == 1, "El muro tiene oclusor de luz para el cono de visión")
