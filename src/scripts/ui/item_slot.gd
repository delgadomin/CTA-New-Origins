class_name ItemSlot
extends PanelContainer
## One inventory grid cell. Handles selection, drag & drop, tooltips and the
## freshness bar. It is deliberately dumb: all decisions are delegated to the
## InventoryUI through Callables, so slots can be reused in shops, vehicles, etc.

signal clicked(slot: ItemSlot)
signal hovered(slot: ItemSlot)
signal activated(slot: ItemSlot)

var inventory: Inventory
var slot_index: int = 0
var is_selected: bool = false

var click_handler: Callable
var drop_handler: Callable
var hover_handler: Callable
var activate_handler: Callable

@onready var _icon: TextureRect = %Icon
@onready var _quantity: Label = %Quantity
@onready var _freshness: ProgressBar = %Freshness


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	refresh()


func refresh() -> void:
	if inventory == null:
		_clear_visuals()
		return

	var stack: ItemStack = inventory.get_slot(slot_index)
	if stack == null:
		_clear_visuals()
		return

	var item: ItemData = stack.get_item()
	if item == null:
		_clear_visuals()
		return

	_icon.texture = ItemIconFactory.get_icon(item)
	_quantity.text = str(stack.quantity) if stack.quantity > 1 else ""
	modulate = Color.WHITE

	var now: int = GameTime.get_elapsed_minutes()
	_freshness.visible = item.is_perishable()
	if item.is_perishable():
		_freshness.value = stack.get_freshness(now) * 100.0

	var weight_text: String = "%.2f kg" % stack.get_total_weight()
	if item.is_container_item() and stack.inventory != null:
		weight_text += " (%.1f/%.1f kg)" % [
			stack.inventory.get_total_weight(),
			stack.inventory.max_weight_kg,
		]
	tooltip_text = "%s\n%s · %s" % [item.display_name, item.get_category_name(), weight_text]


func set_selected(value: bool) -> void:
	is_selected = value
	self_modulate = Color(1.25, 1.18, 0.75, 1.0) if value else Color.WHITE


func get_stack() -> ItemStack:
	return inventory.get_slot(slot_index) if inventory != null else null


func _clear_visuals() -> void:
	_icon.texture = null
	_quantity.text = ""
	tooltip_text = ""
	_freshness.visible = false
	modulate = Color(1.0, 1.0, 1.0, 0.35)


func _on_gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	var mouse_event: InputEventMouseButton = event
	if not mouse_event.pressed:
		return

	if mouse_event.button_index == MOUSE_BUTTON_LEFT:
		if mouse_event.double_click:
			_emit_activated()
		else:
			if click_handler.is_valid():
				click_handler.call(self)
			else:
				clicked.emit(self)
	elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
		_emit_activated()


func _on_mouse_entered() -> void:
	if hover_handler.is_valid():
		hover_handler.call(self)
	else:
		hovered.emit(self)


func _emit_activated() -> void:
	if activate_handler.is_valid():
		activate_handler.call(self)
	else:
		activated.emit(self)


func _get_drag_data(_at_position: Vector2) -> Variant:
	if inventory == null:
		return null
	var stack: ItemStack = inventory.get_slot(slot_index)
	if stack == null or _icon.texture == null:
		return null

	var preview_root: Control = Control.new()
	var preview: TextureRect = TextureRect.new()
	preview.texture = _icon.texture
	preview.size = Vector2(44.0, 44.0)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.modulate = Color(1.0, 1.0, 1.0, 0.85)
	preview_root.add_child(preview)
	set_drag_preview(preview_root)

	return {"slot": self}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var source: Variant = data.get("slot", null)
	return source is ItemSlot and source != self


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not data is Dictionary:
		return
	var source: Variant = data.get("slot", null)
	if not source is ItemSlot:
		return
	if drop_handler.is_valid():
		drop_handler.call(source, self)
