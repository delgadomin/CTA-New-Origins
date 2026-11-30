class_name WindowInteractable
extends Interactable
## Interactive window that blocks movement when closed and supports curtains.

@export var is_open: bool = false
@export var curtains_closed: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _blocker_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D


func _ready() -> void:
	super._ready()
	_apply_state()


func interact(actor: Node2D) -> void:
	is_open = not is_open
	_apply_state()
	EventBus.noise_emitted.emit(global_position, floor_index, 130.0, actor.get_instance_id())


func get_prompt_text() -> String:
	return "[E] Cerrar ventana" if is_open else "[E] Abrir ventana"


func set_floor_active(active: bool) -> void:
	monitorable = active
	_blocker_shape.set_deferred("disabled", not active or is_open)


func _apply_state() -> void:
	if _sprite != null:
		_sprite.frame = 3 if is_open else 2
	if _blocker_shape != null:
		# Windows block walking unless open (climbing through can be added later)
		_blocker_shape.set_deferred("disabled", is_open)
