class_name ItemStack
extends RefCounted
## A quantity of one item inside an inventory slot.
##
## Stacks are the only mutable inventory state: ItemData stays immutable and is
## shared by every stack of the same item. Container items (backpacks, fridges)
## own a nested Inventory, so weight and contents travel with the stack.

const MINUTES_PER_DAY: int = 1440
const MAX_NESTING_DEPTH: int = 4

var item_id: String = ""
var quantity: int = 1
## Absolute in-game minute when the stack was created. Used for spoilage.
var created_at_minutes: int = 0
## 0.0..1.0. Reserved for tools/weapons durability in later phases.
var durability: float = 1.0
## Nested contents for container items (null for normal items).
var inventory: Inventory = null


static func create(id: String, amount: int = 1, now_minutes: int = 0) -> ItemStack:
	var stack: ItemStack = ItemStack.new()
	stack.item_id = id
	stack.quantity = maxi(1, amount)
	stack.created_at_minutes = now_minutes
	stack.ensure_container()
	return stack


func get_item() -> ItemData:
	return ItemDatabase.get_item(item_id)


func is_empty() -> bool:
	return item_id.is_empty() or quantity <= 0


func get_stack_max() -> int:
	var item: ItemData = get_item()
	return item.stack_max if item != null else 1


func get_own_weight() -> float:
	var item: ItemData = get_item()
	if item == null:
		return 0.0
	return item.weight_kg * float(quantity)


func get_total_weight() -> float:
	var total: float = get_own_weight()
	if inventory != null:
		total += inventory.get_total_weight(true, 1)
	return total


## Weight cost of a single unit, including nested container contents.
func get_unit_weight_total() -> float:
	if quantity <= 0:
		return 0.0
	return get_total_weight() / float(quantity)


## 1.0 = fresh, 0.0 = spoiled. Non-perishable items always return 1.0.
func get_freshness(now_minutes: int) -> float:
	var item: ItemData = get_item()
	if item == null or item.shelf_life_days <= 0.0:
		return 1.0
	var elapsed_days: float = float(maxi(0, now_minutes - created_at_minutes)) / float(MINUTES_PER_DAY)
	return clampf(1.0 - elapsed_days / item.shelf_life_days, 0.0, 1.0)


func is_spoiled(now_minutes: int) -> bool:
	var item: ItemData = get_item()
	if item == null or item.shelf_life_days <= 0.0:
		return false
	return get_freshness(now_minutes) <= 0.0


func get_freshness_label(now_minutes: int) -> String:
	var item: ItemData = get_item()
	if item == null or item.shelf_life_days <= 0.0:
		return "No caduca"
	var freshness: float = get_freshness(now_minutes)
	if freshness <= 0.0:
		return "Caducado"
	if freshness < 0.25:
		return "En mal estado (%d%%)" % int(freshness * 100.0)
	if freshness < 0.6:
		return "Pasable (%d%%)" % int(freshness * 100.0)
	return "Fresco (%d%%)" % int(freshness * 100.0)


## Creates the nested Inventory the first time a container stack is used.
func ensure_container() -> void:
	var item: ItemData = get_item()
	if item == null or not item.is_container_item():
		return
	if inventory == null:
		inventory = Inventory.new(item.display_name, item.container_slots, item.container_capacity_kg)


## Copies the stack. Nested inventories are deep-copied via serialization so
## that splitting a container never aliases the original contents.
func clone() -> ItemStack:
	var copy: ItemStack = ItemStack.new()
	copy.item_id = item_id
	copy.quantity = quantity
	copy.created_at_minutes = created_at_minutes
	copy.durability = durability
	if inventory != null:
		copy.inventory = Inventory.new(inventory.display_name, inventory.max_slots, inventory.max_weight_kg)
		copy.inventory.deserialize(inventory.serialize())
	copy.ensure_container()
	return copy


func clone_with_quantity(amount: int) -> ItemStack:
	var copy: ItemStack = clone()
	copy.quantity = clampi(amount, 1, maxi(1, quantity))
	return copy


## Merges `amount` units from `other` into this stack, averaging freshness and
## durability proportionally so that combining two half-fresh stacks is fair.
func merge_from(other: ItemStack, amount: int) -> void:
	if other == null or amount <= 0 or other.item_id != item_id:
		return
	var total: int = quantity + amount
	if total <= 0:
		return
	created_at_minutes = int(round(
		(float(created_at_minutes) * float(quantity) + float(other.created_at_minutes) * float(amount))
		/ float(total)
	))
	durability = (durability * float(quantity) + other.durability * float(amount)) / float(total)
	quantity = total


func serialize() -> Dictionary:
	var data: Dictionary = {
		"item_id": item_id,
		"quantity": quantity,
		"created_at": created_at_minutes,
		"durability": durability,
	}
	if inventory != null:
		data["inventory"] = inventory.serialize()
	return data


func deserialize(data: Dictionary) -> void:
	item_id = str(data.get("item_id", ""))
	quantity = maxi(1, int(data.get("quantity", 1)))
	created_at_minutes = int(data.get("created_at", 0))
	durability = clampf(float(data.get("durability", 1.0)), 0.0, 1.0)
	var nested: Variant = data.get("inventory", null)
	if nested is Dictionary:
		inventory = Inventory.new()
		inventory.deserialize(nested)
	else:
		inventory = null
	ensure_container()


func _to_string() -> String:
	return "%s x%d (%.2f kg)" % [item_id, quantity, get_total_weight()]
