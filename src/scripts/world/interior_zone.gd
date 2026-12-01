class_name InteriorZone
extends Area2D
## Detects when the player is indoors and smoothly hides/shows the building roof.

@export var floor_index: int = 0
@export var roof_target: CanvasItem
var room_grid: RoomGrid
var ground_layer: TileMapLayer
@export var fade_duration: float = 0.2

var _tween: Tween


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 # Layer 2: Player
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController and body.current_floor == floor_index:
		if room_grid != null and ground_layer != null:
			var cell: Vector2i = ground_layer.local_to_map(ground_layer.to_local(body.global_position))
			if not room_grid.is_interior_world_cell(cell):
				return
		_fade_roof(0.0)


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerController and body.current_floor == floor_index:
		_fade_roof(1.0)


func _fade_roof(target_alpha: float) -> void:
	if roof_target == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(roof_target, "modulate:a", target_alpha, fade_duration)
