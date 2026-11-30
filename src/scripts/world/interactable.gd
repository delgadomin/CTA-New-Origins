class_name Interactable
extends Area2D
## Base class for world objects the player or NPCs can interact with.

@export var floor_index: int = 0
@export var prompt_label: String = "Interactuar"


func _ready() -> void:
	collision_layer = 16 # Layer 5: Interactables
	collision_mask = 0
	monitoring = false
	monitorable = true


func interact(_actor: Node2D) -> void:
	pass


func interact_alt(_actor: Node2D) -> void:
	pass


func get_prompt_text() -> String:
	return "[E] %s" % prompt_label


func set_floor_active(_active: bool) -> void:
	pass
