class_name FurnitureProp
extends Interactable
## Y-sorted interior furniture piece with walking collision and, for some kinds,
## a real Inventory container with deterministic loot.

enum PropKind {
	BED = 0,
	TABLE = 1,
	CHAIR = 2,
	FRIDGE = 3,
	CLOSET = 4,
	COUNTER = 5,
	SHOP_RACK = 6,
	SOFA = 7,
}

const PROP_NAMES: Dictionary = {
	PropKind.BED: "Cama",
	PropKind.TABLE: "Mesa",
	PropKind.CHAIR: "Silla",
	PropKind.FRIDGE: "Nevera",
	PropKind.CLOSET: "Armario",
	PropKind.COUNTER: "Mostrador",
	PropKind.SHOP_RACK: "Estantería",
	PropKind.SOFA: "Sofá / Banco",
}

const CONTAINER_KINDS: Array[int] = [
	PropKind.FRIDGE,
	PropKind.CLOSET,
	PropKind.COUNTER,
	PropKind.SHOP_RACK,
]

## Default slots/capacity/loot profile per furniture kind.
const CONTAINER_STATS: Dictionary = {
	PropKind.FRIDGE: {"slots": 12, "capacity": 25.0, "profile": "fridge"},
	PropKind.CLOSET: {"slots": 18, "capacity": 40.0, "profile": "closet"},
	PropKind.COUNTER: {"slots": 8, "capacity": 15.0, "profile": "counter"},
	PropKind.SHOP_RACK: {"slots": 16, "capacity": 30.0, "profile": "shop_rack"},
}

@export var prop_kind: PropKind = PropKind.TABLE
## Overrides the default capacity when > 0.0.
@export var container_capacity: float = 0.0
## Overrides the default slot count when > 0.
@export var container_slots: int = 0
## Overrides the loot profile (e.g. "pharmacy", "bar", "warehouse").
@export var loot_profile: String = ""

var is_container: bool = false
var inventory: Inventory = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _blocker_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D


func _ready() -> void:
	super._ready()
	is_container = prop_kind in CONTAINER_KINDS
	prompt_label = PROP_NAMES.get(prop_kind, "Mueble")
	monitorable = is_container
	if _sprite != null:
		_sprite.frame = int(prop_kind)
	if is_container:
		_build_container()


func interact(_actor: Node2D) -> void:
	if not is_container or inventory == null:
		return
	EventBus.container_open_requested.emit(inventory, prompt_label)


func get_prompt_text() -> String:
	if not is_container:
		return ""
	return "[E] Abrir %s" % prompt_label


func get_container_inventory() -> Inventory:
	return inventory


func set_floor_active(active: bool) -> void:
	monitorable = active and is_container
	if _blocker_shape != null:
		_blocker_shape.set_deferred("disabled", not active)


func serialize() -> Dictionary:
	return {
		"prop_kind": int(prop_kind),
		"inventory": inventory.serialize() if inventory != null else {},
	}


func deserialize(data: Dictionary) -> void:
	var inv_data: Variant = data.get("inventory", null)
	if inv_data is Dictionary and inventory != null and not (inv_data as Dictionary).is_empty():
		inventory.deserialize(inv_data)


func _build_container() -> void:
	var stats: Dictionary = CONTAINER_STATS.get(prop_kind, {})
	var slots: int = int(stats.get("slots", 8))
	var capacity: float = float(stats.get("capacity", 15.0))
	var profile: String = str(stats.get("profile", ""))

	if container_slots > 0:
		slots = container_slots
	if container_capacity > 0.0:
		capacity = container_capacity
	if not loot_profile.is_empty():
		profile = loot_profile

	inventory = Inventory.new(prompt_label, slots, capacity)

	if profile.is_empty():
		return

	# Deterministic seed: same furniture position/kind always yields the same
	# initial contents, which makes hand-placed buildings feel authored.
	var seed_value: int = hash(Vector2i(roundi(position.x), roundi(position.y)))
	seed_value ^= int(prop_kind) * 7919
	seed_value ^= floor_index * 104729
	var now: int = GameTime.get_elapsed_minutes()
	for stack: ItemStack in LootTable.generate(profile, seed_value, now):
		inventory.add_stack(stack)
