class_name FurnitureProp
extends Interactable
## Y-sorted interior furniture piece with walking collision and optional container interaction.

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

@export var prop_kind: PropKind = PropKind.TABLE
@export var container_capacity: float = 20.0

var is_container: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _blocker_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D


func _ready() -> void:
	super._ready()
	is_container = prop_kind in CONTAINER_KINDS
	prompt_label = PROP_NAMES.get(prop_kind, "Mueble")
	monitorable = is_container
	if _sprite != null:
		_sprite.frame = int(prop_kind)


func interact(_actor: Node2D) -> void:
	if not is_container:
		return
	EventBus.notification_pushed.emit("Abriendo %s (capacidad %.0f kg)" % [prompt_label, container_capacity], &"info")


func get_prompt_text() -> String:
	if not is_container:
		return ""
	return "[E] Registrar %s" % prompt_label


func set_floor_active(active: bool) -> void:
	monitorable = active and is_container
	if _blocker_shape != null:
		_blocker_shape.set_deferred("disabled", not active)
