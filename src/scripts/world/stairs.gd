class_name StairsInteractable
extends Interactable
## Connects two FloorLevels, moving the actor to target_floor on interaction.

signal floor_transition_requested(actor: Node2D, target_floor: int, target_world_pos: Vector2)

@export var target_floor: int = 1
@export var arrival_offset: Vector2 = Vector2(0.0, 24.0)


func interact(actor: Node2D) -> void:
	var dest_pos: Vector2 = Vector2(global_position.x, global_position.y) + arrival_offset
	floor_transition_requested.emit(actor, target_floor, dest_pos)


func get_prompt_text() -> String:
	if target_floor > floor_index:
		return "[E] Subir a Planta %d" % target_floor
	if target_floor < 0:
		return "[E] Bajar al Sótano (%d)" % target_floor
	return "[E] Bajar a Planta %d" % target_floor


func set_floor_active(active: bool) -> void:
	monitorable = active
