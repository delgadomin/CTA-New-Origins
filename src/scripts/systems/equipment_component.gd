class_name EquipmentComponent
extends Node
## Manages worn equipment/clothing slots for an actor.
##
## Equipping moves the item out of the supplied inventory; unequipping
## returns it. Aggregate insulation and waterproof values feed the needs
## system (body temperature).

const SLOTS: Array[String] = ["head", "torso", "legs", "feet", "hands", "back", "wrist"]

signal equipment_changed(slot: String, item_id: String)

var equipped: Dictionary = {}  # slot -> item_id


func _ready() -> void:
	for slot: String in SLOTS:
		equipped[slot] = ""


## Returns true if the slot is valid.
func is_valid_slot(slot: String) -> bool:
	return slot in SLOTS


## Equips an item from an inventory into a slot. Returns true on success.
func equip(item_id: String, slot: String, inventory: Inventory) -> bool:
	if not is_valid_slot(slot):
		return false
	var item: ItemData = ItemDatabase.get_item(item_id)
	if item == null:
		return false
	if item.equip_slot != slot and item.equip_slot != "":
		# Allow equipping into the item's declared slot only (or any if empty).
		if item.equip_slot != slot:
			return false
	if inventory != null and not inventory.has_item(item_id, 1):
		return false
	# Unequip current if any.
	if equipped.get(slot, "") != "":
		if not unequip(slot, inventory):
			return false
	if inventory != null:
		var removed: int = inventory.remove_item(item_id, 1)
		if removed <= 0:
			return false
	equipped[slot] = item_id
	equipment_changed.emit(slot, item_id)
	return true


## Unequips a slot, returning the item to the inventory. Returns true on success.
func unequip(slot: String, inventory: Inventory) -> bool:
	if not is_valid_slot(slot):
		return false
	var item_id: String = str(equipped.get(slot, ""))
	if item_id.is_empty():
		return false
	if inventory != null:
		var leftover: int = inventory.add_item(item_id, 1, GameTime.get_elapsed_minutes())
		if leftover > 0:
			return false
	equipped[slot] = ""
	equipment_changed.emit(slot, "")
	return true


func get_equipped(slot: String) -> String:
	return str(equipped.get(slot, ""))


func is_equipped(item_id: String) -> bool:
	for slot: String in SLOTS:
		if equipped.get(slot, "") == item_id:
			return true
	return false


func get_total_insulation() -> float:
	var total: float = 0.0
	for slot: String in SLOTS:
		var id: String = str(equipped.get(slot, ""))
		if id.is_empty():
			continue
		var item: ItemData = ItemDatabase.get_item(id)
		if item != null:
			total += item.insulation
	return clampf(total, 0.0, 1.0)


func get_total_waterproof() -> float:
	var total: float = 0.0
	for slot: String in SLOTS:
		var id: String = str(equipped.get(slot, ""))
		if id.is_empty():
			continue
		var item: ItemData = ItemDatabase.get_item(id)
		if item != null:
			total += item.waterproof
	return clampf(total, 0.0, 1.0)


func serialize() -> Dictionary:
	return {"equipped": equipped.duplicate()}


func deserialize(data: Dictionary) -> void:
	for slot: String in SLOTS:
		equipped[slot] = ""
	var src: Variant = data.get("equipped", {})
	if src is Dictionary:
		for key: String in (src as Dictionary).keys():
			if key in SLOTS:
				equipped[key] = str((src as Dictionary)[key])
