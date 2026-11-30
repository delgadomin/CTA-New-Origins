class_name Inventory
extends RefCounted
## Weight- and slot-limited collection of ItemStacks.
##
## Design notes:
## - Slot-based (like a grid) *and* weight-based, because both constraints matter
##   for a survival inventory: a fridge has few shelves but high weight, a
##   backpack has many pockets but a low limit.
## - Pure data + signals. No nodes, no UI, no scene dependencies, so it can be
##   unit-tested headlessly and serialized for save games or future multiplayer.
## - Nested inventories (backpacks inside backpacks) are allowed but depth is
##   capped to avoid runaway recursion and weight cycles.

signal changed()
signal item_added(stack: ItemStack, index: int)
signal item_removed(item_id: String, quantity: int, index: int)

const MAX_NESTING_DEPTH: int = 4

var display_name: String = "Inventario"
var max_slots: int = 20
var max_weight_kg: float = 20.0

var _slots: Array[ItemStack] = []


func _init(p_display_name: String = "Inventario", p_max_slots: int = 20, p_max_weight_kg: float = 20.0) -> void:
	display_name = p_display_name
	max_slots = maxi(1, p_max_slots)
	max_weight_kg = maxf(0.0, p_max_weight_kg)
	_slots.resize(max_slots)


func get_slot(index: int) -> ItemStack:
	if index < 0 or index >= _slots.size():
		return null
	return _slots[index]


func get_used_slots() -> int:
	var used: int = 0
	for stack: ItemStack in _slots:
		if stack != null:
			used += 1
	return used


func is_empty() -> bool:
	return get_used_slots() == 0


func get_total_weight(include_nested: bool = true, _depth: int = 0) -> float:
	if _depth > MAX_NESTING_DEPTH:
		return 0.0
	var total: float = 0.0
	for stack: ItemStack in _slots:
		if stack == null:
			continue
		total += stack.get_own_weight()
		if include_nested and stack.inventory != null:
			total += stack.inventory.get_total_weight(true, _depth + 1)
	return total


func get_free_weight() -> float:
	return maxf(0.0, max_weight_kg - get_total_weight())


func count_item(id: String) -> int:
	var total: int = 0
	for stack: ItemStack in _slots:
		if stack != null and stack.item_id == id:
			total += stack.quantity
	return total


func has_item(id: String, amount: int = 1) -> bool:
	return count_item(id) >= amount


## How many units of `stack` fit right now, considering weight only.
## Slot availability is handled by the caller.
func can_accept_units(stack: ItemStack, requested: int) -> int:
	if stack == null or requested <= 0:
		return 0
	return _affordable_units(stack.get_unit_weight_total(), requested)


## Adds as much of `stack` as possible. Returns the leftover quantity.
## The input stack is never mutated.
func add_stack(stack: ItemStack) -> int:
	if stack == null or stack.is_empty():
		return 0
	if stack.inventory == self:
		push_warning("[Inventory] Intento de meter un contenedor dentro de sí mismo.")
		return stack.quantity

	var item: ItemData = stack.get_item()
	if item == null:
		push_warning("[Inventory] Objeto desconocido: %s" % stack.item_id)
		return stack.quantity

	var remaining: int = stack.quantity
	var unit_weight: float = stack.get_unit_weight_total()

	# 1) Top up existing stacks of the same item first (saves slots).
	for i: int in range(_slots.size()):
		if remaining <= 0:
			break
		var dst: ItemStack = _slots[i]
		if dst == null or dst.item_id != stack.item_id:
			continue
		var slot_space: int = item.stack_max - dst.quantity
		if slot_space <= 0:
			continue
		var affordable: int = _affordable_units(unit_weight, remaining)
		if affordable <= 0:
			break
		var moved: int = mini(slot_space, mini(remaining, affordable))
		dst.merge_from(stack, moved)
		remaining -= moved

	# 2) Use empty slots, splitting into stack_max-sized chunks.
	for i: int in range(_slots.size()):
		if remaining <= 0:
			break
		if _slots[i] != null:
			continue
		var affordable: int = _affordable_units(unit_weight, remaining)
		if affordable <= 0:
			break
		var moved: int = mini(item.stack_max, mini(remaining, affordable))
		var new_stack: ItemStack = stack.clone_with_quantity(moved)
		_slots[i] = new_stack
		remaining -= moved
		item_added.emit(new_stack, i)

	if remaining != stack.quantity:
		changed.emit()

	return remaining


## Convenience wrapper that creates a stack and adds it. Returns leftover units.
func add_item(id: String, amount: int = 1, now_minutes: int = 0) -> int:
	if amount <= 0:
		return 0
	return add_stack(ItemStack.create(id, amount, now_minutes))


## Removes up to `amount` units from a slot and returns the removed stack
## (or null if nothing was removed). The returned stack is a safe copy.
func remove_at(index: int, amount: int = 1) -> ItemStack:
	var stack: ItemStack = get_slot(index)
	if stack == null or amount <= 0:
		return null
	var moved: int = mini(amount, stack.quantity)
	if moved <= 0:
		return null

	var removed: ItemStack = stack.clone_with_quantity(moved)
	stack.quantity -= moved
	if stack.quantity <= 0:
		_slots[index] = null

	item_removed.emit(removed.item_id, moved, index)
	changed.emit()
	return removed


## Removes up to `amount` units of an item across all slots. Returns how many
## units were actually removed.
func remove_item(id: String, amount: int = 1) -> int:
	var remaining: int = amount
	for i: int in range(_slots.size()):
		if remaining <= 0:
			break
		var stack: ItemStack = _slots[i]
		if stack == null or stack.item_id != id:
			continue
		var moved: int = mini(remaining, stack.quantity)
		stack.quantity -= moved
		remaining -= moved
		item_removed.emit(id, moved, i)
		if stack.quantity <= 0:
			_slots[i] = null
	if remaining != amount:
		changed.emit()
	return amount - remaining


func clear() -> void:
	var had_items: bool = not is_empty()
	for i: int in range(_slots.size()):
		_slots[i] = null
	if had_items:
		changed.emit()


## Moves or swaps a slot between two inventories (or within the same one).
## Returns true only if the operation fully succeeded.
func transfer_to(other: Inventory, from_index: int, to_index: int) -> bool:
	if other == null:
		return false
	if from_index < 0 or from_index >= _slots.size():
		return false
	var source_stack: ItemStack = _slots[from_index]
	if source_stack == null:
		return false
	if other == self:
		return _swap_within(from_index, to_index)
	return other._receive_from(self, from_index, to_index)


func serialize() -> Dictionary:
	var slot_data: Array = []
	for stack: ItemStack in _slots:
		if stack == null:
			slot_data.append(null)
		else:
			slot_data.append(stack.serialize())
	return {
		"display_name": display_name,
		"max_slots": max_slots,
		"max_weight_kg": max_weight_kg,
		"slots": slot_data,
	}


func deserialize(data: Dictionary) -> void:
	display_name = str(data.get("display_name", display_name))
	max_slots = maxi(1, int(data.get("max_slots", max_slots)))
	max_weight_kg = maxf(0.0, float(data.get("max_weight_kg", max_weight_kg)))
	_slots.clear()
	_slots.resize(max_slots)

	var slot_data: Variant = data.get("slots", [])
	if not slot_data is Array:
		changed.emit()
		return

	var limit: int = mini(max_slots, (slot_data as Array).size())
	for i: int in range(limit):
		var entry: Variant = (slot_data as Array)[i]
		if entry is Dictionary:
			var stack: ItemStack = ItemStack.new()
			stack.deserialize(entry)
			if not stack.is_empty():
				_slots[i] = stack
	changed.emit()


func _swap_within(from_index: int, to_index: int) -> bool:
	if to_index < 0 or to_index >= _slots.size() or from_index == to_index:
		return false
	var src: ItemStack = _slots[from_index]
	if src == null:
		return false
	var dst: ItemStack = _slots[to_index]

	if dst != null and dst.item_id == src.item_id:
		var space: int = dst.get_stack_max() - dst.quantity
		var moved: int = mini(space, src.quantity)
		if moved <= 0:
			return false
		dst.merge_from(src, moved)
		src.quantity -= moved
		if src.quantity <= 0:
			_slots[from_index] = null
		changed.emit()
		return true

	_slots[to_index] = src
	_slots[from_index] = dst
	changed.emit()
	return true


func _receive_from(source: Inventory, from_index: int, to_index: int) -> bool:
	if to_index < 0 or to_index >= _slots.size():
		return false
	var src: ItemStack = source.get_slot(from_index)
	if src == null:
		return false
	var dst: ItemStack = _slots[to_index]

	# Merge into a matching stack.
	if dst != null and dst.item_id == src.item_id:
		var item: ItemData = dst.get_item()
		if item == null:
			return false
		var space: int = item.stack_max - dst.quantity
		var affordable: int = _affordable_units(src.get_unit_weight_total(), src.quantity)
		var moved: int = mini(space, mini(src.quantity, affordable))
		if moved <= 0:
			return false
		dst.merge_from(src, moved)
		src.quantity -= moved
		if src.quantity <= 0:
			source._slots[from_index] = null
		changed.emit()
		source.changed.emit()
		return true

	# Move into an empty slot, splitting if weight is tight.
	if dst == null:
		var affordable: int = _affordable_units(src.get_unit_weight_total(), src.quantity)
		var moved: int = mini(src.quantity, affordable)
		if moved <= 0:
			return false
		if moved == src.quantity:
			_slots[to_index] = src
			source._slots[from_index] = null
		else:
			_slots[to_index] = src.clone_with_quantity(moved)
			src.quantity -= moved
		changed.emit()
		source.changed.emit()
		return true

	# Swap two different items: only if the full exchange fits by weight.
	var projected: float = get_total_weight() - dst.get_total_weight() + src.get_total_weight()
	if projected > max_weight_kg + 0.0001:
		return false
	_slots[to_index] = src
	source._slots[from_index] = dst
	changed.emit()
	source.changed.emit()
	return true


func _affordable_units(unit_weight: float, requested: int) -> int:
	if requested <= 0:
		return 0
	if unit_weight <= 0.0001:
		return requested
	var free: float = get_free_weight()
	if free <= 0.0:
		return 0
	return clampi(int(floor((free + 0.0001) / unit_weight)), 0, requested)
