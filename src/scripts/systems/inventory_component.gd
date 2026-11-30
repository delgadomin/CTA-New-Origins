class_name InventoryComponent
extends Node
## Attaches a personal Inventory to an actor (player, NPC, vehicle).
##
## The component is the only thing that knows about starting kits and save
## serialization; the Inventory itself stays a pure data structure.

signal inventory_ready(inventory: Inventory)

@export var display_name: String = "Inventario"
@export var base_slots: int = 20
@export var base_capacity_kg: float = 20.0
@export var grant_starting_kit: bool = true

var inventory: Inventory


func _ready() -> void:
	inventory = Inventory.new(display_name, base_slots, base_capacity_kg)
	if grant_starting_kit:
		_grant_starting_kit()
	inventory_ready.emit(inventory)


func get_inventory() -> Inventory:
	return inventory


func _grant_starting_kit() -> void:
	var now: int = GameTime.get_elapsed_minutes()

	# Everyday carry.
	_add("water_bottle", 2, now)
	_add("bread", 1, now)
	_add("bandage", 2, now)
	_add("phone", 1, now)
	_add("wallet", 1, now)
	_add("keys_house", 1, now)
	_add("flashlight", 1, now)
	_add("battery", 2, now)

	# A small backpack with a few supplies inside, to exercise nested containers.
	var backpack: ItemStack = ItemStack.create("backpack_small", 1, now)
	backpack.ensure_container()
	if backpack.inventory != null:
		backpack.inventory.add_item("bandage", 2, now)
		backpack.inventory.add_item("water_bottle", 1, now)
		backpack.inventory.add_item("chocolate", 1, now)
	inventory.add_stack(backpack)


func _add(id: String, amount: int, now_minutes: int) -> void:
	var leftover: int = inventory.add_item(id, amount, now_minutes)
	if leftover > 0:
		push_warning("[InventoryComponent] No cabía %s x%d (sobrante %d)." % [id, amount, leftover])


func serialize() -> Dictionary:
	return {
		"inventory": inventory.serialize() if inventory != null else {},
	}


func deserialize(data: Dictionary) -> void:
	var inv_data: Variant = data.get("inventory", null)
	if inv_data is Dictionary and inventory != null:
		inventory.deserialize(inv_data)
