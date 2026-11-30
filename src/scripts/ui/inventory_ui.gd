class_name InventoryUI
extends CanvasLayer
## Full-screen inventory and container UI.
##
## The UI is intentionally decoupled from the world: it talks to Inventory
## objects (pure data) and to the EventBus. Dropping an item emits a request;
## the world decides where the pickup appears.

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/item_slot.tscn")

var _player_inventory: Inventory
var _container_inventory: Inventory
var _selected_inventory: Inventory
var _selected_index: int = -1
var _open: bool = false
var _refresh_queued: bool = false

@onready var _root: Control = $Root
@onready var _player_grid: GridContainer = %PlayerGrid
@onready var _container_grid: GridContainer = %ContainerGrid
@onready var _player_weight: Label = %PlayerWeight
@onready var _container_weight: Label = %ContainerWeight
@onready var _container_panel: PanelContainer = %ContainerPanel
@onready var _container_title: Label = %ContainerTitle
@onready var _item_name: Label = %ItemName
@onready var _item_info: Label = %ItemInfo
@onready var _item_desc: Label = %ItemDesc
@onready var _consume_button: Button = %ConsumeButton
@onready var _open_button: Button = %OpenButton
@onready var _drop_button: Button = %DropButton
@onready var _close_button: Button = %CloseButton
@onready var _close_container_button: Button = %CloseContainerButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.visible = false

	_consume_button.pressed.connect(_on_consume_pressed)
	_open_button.pressed.connect(_on_open_container_pressed)
	_drop_button.pressed.connect(_on_drop_pressed)
	_close_button.pressed.connect(close)
	_close_container_button.pressed.connect(_close_container_panel)

	EventBus.container_open_requested.connect(_on_container_open_requested)
	EventBus.ui_modal_close_requested.connect(_on_modal_close_requested)

	call_deferred("_bind_player")


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused:
		return
	if event.is_action_pressed(&"toggle_inventory"):
		if _open:
			close()
		else:
			open_player()
		get_viewport().set_input_as_handled()
	elif _open and event.is_action_pressed(&"drop_item"):
		_on_drop_pressed()
		get_viewport().set_input_as_handled()


func open_player() -> void:
	if _player_inventory == null:
		_bind_player()
	if _player_inventory == null:
		push_warning("[InventoryUI] No hay inventario de jugador.")
		return
	_open = true
	_root.visible = true
	GameState.ui_modal_open = true
	_clear_selection()
	_refresh()


func open_container(container: Inventory, title: String) -> void:
	if container == null:
		return
	open_player()
	_set_container(container, title)


func close() -> void:
	_open = false
	_root.visible = false
	GameState.ui_modal_open = false
	_clear_selection()
	_set_container(null, "")


func _bind_player() -> void:
	var player: Node = get_tree().get_first_node_in_group(&"player")
	if player == null:
		return
	if player.has_method("get_inventory"):
		_player_inventory = player.get_inventory()
		if _player_inventory != null and not _player_inventory.changed.is_connected(_on_inventory_changed):
			_player_inventory.changed.connect(_on_inventory_changed)


func _set_container(container: Inventory, title: String) -> void:
	if _container_inventory != null and _container_inventory.changed.is_connected(_on_inventory_changed):
		_container_inventory.changed.disconnect(_on_inventory_changed)
	_container_inventory = container
	_container_title.text = title if not title.is_empty() else "Contenedor"
	if _container_inventory != null and not _container_inventory.changed.is_connected(_on_inventory_changed):
		_container_inventory.changed.connect(_on_inventory_changed)
	_container_panel.visible = _container_inventory != null
	if _open:
		_refresh()


func _on_container_open_requested(container: Inventory, title: String) -> void:
	open_container(container, title)


func _on_modal_close_requested() -> void:
	if _container_inventory != null:
		_close_container_panel()
	else:
		close()


func _close_container_panel() -> void:
	_set_container(null, "")
	_clear_selection()
	if _open:
		_refresh()


func _on_inventory_changed() -> void:
	if not _open or _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_deferred_refresh")


func _deferred_refresh() -> void:
	_refresh_queued = false
	_refresh()


func _refresh() -> void:
	if not _open:
		return
	_rebuild_grid(_player_grid, _player_inventory)
	_player_weight.text = _format_weight(_player_inventory)
	if _container_inventory != null:
		_container_panel.visible = true
		_rebuild_grid(_container_grid, _container_inventory)
		_container_weight.text = _format_weight(_container_inventory)
	else:
		_container_panel.visible = false
		_clear_grid(_container_grid)
	_update_details()


func _format_weight(inventory: Inventory) -> String:
	if inventory == null:
		return "—"
	return "%.1f / %.1f kg · %d/%d huecos" % [
		inventory.get_total_weight(),
		inventory.max_weight_kg,
		inventory.get_used_slots(),
		inventory.max_slots,
	]


func _rebuild_grid(grid: GridContainer, inventory: Inventory) -> void:
	_clear_grid(grid)
	if inventory == null:
		return
	for i: int in range(inventory.max_slots):
		var slot: ItemSlot = SLOT_SCENE.instantiate() as ItemSlot
		slot.inventory = inventory
		slot.slot_index = i
		slot.click_handler = _on_slot_clicked
		slot.drop_handler = _on_slots_dropped
		slot.activate_handler = _on_slot_activated
		grid.add_child(slot)
		slot.refresh()
		if inventory == _selected_inventory and i == _selected_index:
			slot.set_selected(true)


func _clear_grid(grid: GridContainer) -> void:
	for child: Node in grid.get_children():
		grid.remove_child(child)
		child.queue_free()


func _on_slot_clicked(slot: ItemSlot) -> void:
	_selected_inventory = slot.inventory
	_selected_index = slot.slot_index
	_update_selection_visuals()
	_update_details()


func _on_slot_activated(slot: ItemSlot) -> void:
	_selected_inventory = slot.inventory
	_selected_index = slot.slot_index
	var stack: ItemStack = _get_selected_stack()
	if stack == null:
		return
	var item: ItemData = stack.get_item()
	if item == null:
		return
	if item.is_consumable():
		_consume_selected()
	elif item.is_container_item():
		_open_selected_container()


func _on_slots_dropped(from_slot: ItemSlot, to_slot: ItemSlot) -> void:
	if from_slot == null or to_slot == null:
		return
	if from_slot.inventory == null or to_slot.inventory == null:
		return
	if from_slot.inventory == to_slot.inventory and from_slot.slot_index == to_slot.slot_index:
		return

	var moved: bool = from_slot.inventory.transfer_to(
		to_slot.inventory, from_slot.slot_index, to_slot.slot_index
	)
	if not moved:
		EventBus.notification_pushed.emit("No hay espacio o peso suficiente.", &"warning")
		return

	_selected_inventory = to_slot.inventory
	_selected_index = to_slot.slot_index


func _get_selected_stack() -> ItemStack:
	if _selected_inventory == null or _selected_index < 0:
		return null
	return _selected_inventory.get_slot(_selected_index)


func _clear_selection() -> void:
	_selected_inventory = null
	_selected_index = -1
	if _open:
		_update_selection_visuals()
		_update_details()


func _update_selection_visuals() -> void:
	for grid: GridContainer in [_player_grid, _container_grid]:
		for child: Node in grid.get_children():
			if child is ItemSlot:
				var slot: ItemSlot = child
				slot.set_selected(slot.inventory == _selected_inventory and slot.slot_index == _selected_index)


func _update_details() -> void:
	var stack: ItemStack = _get_selected_stack()
	if stack == null:
		_item_name.text = "Selecciona un objeto"
		_item_info.text = "Arrastra objetos entre el inventario y los contenedores."
		_item_desc.text = ""
		_consume_button.visible = false
		_open_button.visible = false
		_drop_button.visible = false
		return

	var item: ItemData = stack.get_item()
	if item == null:
		return

	_item_name.text = item.display_name
	var lines: PackedStringArray = PackedStringArray()
	lines.append("%s · %.2f kg/u · total %.2f kg" % [
		item.get_category_name(), item.weight_kg, stack.get_total_weight()
	])
	if item.is_perishable():
		lines.append("Estado: %s" % stack.get_freshness_label(GameTime.get_elapsed_minutes()))
	if item.is_container_item() and stack.inventory != null:
		lines.append("Contenedor: %.1f / %.1f kg · %d / %d huecos" % [
			stack.inventory.get_total_weight(),
			stack.inventory.max_weight_kg,
			stack.inventory.get_used_slots(),
			stack.inventory.max_slots,
		])
	if item.weapon_damage > 0.0:
		lines.append("Daño de arma: %.0f" % item.weapon_damage)
	if item.insulation > 0.0 or item.waterproof > 0.0:
		lines.append("Abrigo: %d%% · Impermeable: %d%%" % [
			int(item.insulation * 100.0), int(item.waterproof * 100.0)
		])
	lines.append("Valor estimado: %.2f €" % (item.base_value * float(stack.quantity)))

	_item_info.text = "\n".join(lines)
	_item_desc.text = item.description
	_consume_button.visible = item.is_consumable()
	_open_button.visible = item.is_container_item()
	_drop_button.visible = true


func _on_consume_pressed() -> void:
	_consume_selected()


func _consume_selected() -> void:
	var stack: ItemStack = _get_selected_stack()
	if stack == null:
		return
	var item: ItemData = stack.get_item()
	if item == null or not item.is_consumable():
		return

	var now: int = GameTime.get_elapsed_minutes()
	if stack.is_spoiled(now):
		EventBus.notification_pushed.emit("Ese alimento está caducado. Te sentaría mal.", &"warning")
		return

	var removed: ItemStack = _selected_inventory.remove_at(_selected_index, 1)
	if removed == null:
		return

	EventBus.item_consumed.emit(item.id, item.nutrition, item.hydration)
	EventBus.notification_pushed.emit("Consumido: %s" % item.display_name, &"info")
	_clear_selection()


func _on_open_container_pressed() -> void:
	_open_selected_container()


func _open_selected_container() -> void:
	var stack: ItemStack = _get_selected_stack()
	if stack == null:
		return
	var item: ItemData = stack.get_item()
	if item == null or not item.is_container_item():
		return
	stack.ensure_container()
	if stack.inventory == null:
		return
	_set_container(stack.inventory, item.display_name)


func _on_drop_pressed() -> void:
	var stack: ItemStack = _get_selected_stack()
	if stack == null:
		return
	var removed: ItemStack = _selected_inventory.remove_at(_selected_index, stack.quantity)
	if removed == null:
		return
	EventBus.item_drop_requested.emit(removed)
	var item: ItemData = removed.get_item()
	if item != null:
		EventBus.notification_pushed.emit("Has soltado: %s" % item.display_name, &"info")
	_clear_selection()
