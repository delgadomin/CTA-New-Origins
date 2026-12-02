class_name InteriorZone
extends Area2D
## Detects when the player is indoors and smoothly hides/shows the building roof.

@export var floor_index: int = 0
@export var roof_target: CanvasItem
var room_grid: RoomGrid
var ground_layer: TileMapLayer
@export var fade_duration: float = 0.2

var _tween: Tween
var _tracked_player: PlayerController
var _target_alpha: float = -1.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 # Layer 2: Player
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if roof_target != null:
		_target_alpha = roof_target.modulate.a


func _physics_process(_delta: float) -> void:
	# body_entered can fire as the player's collision shape first touches the zone,
	# while their center still maps to an exterior cell beside the doorway. Keep
	# checking until body_exited so crossing the threshold is not missed.
	if is_instance_valid(_tracked_player):
		_update_roof_for_player(_tracked_player)


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController and body.current_floor == floor_index:
		_tracked_player = body
		_update_roof_for_player(body)


func _on_body_exited(body: Node2D) -> void:
	if body == _tracked_player:
		_tracked_player = null
		_fade_roof(1.0)


func _update_roof_for_player(player: PlayerController) -> void:
	if player.current_floor != floor_index:
		_fade_roof(1.0)
		return
	var target_alpha: float = 0.0
	if room_grid != null and ground_layer != null:
		var cell: Vector2i = ground_layer.local_to_map(ground_layer.to_local(player.global_position))
		if not room_grid.is_interior_world_cell(cell):
			target_alpha = 1.0
	_fade_roof(target_alpha)


func _fade_roof(target_alpha: float) -> void:
	if roof_target == null:
		return
	if is_equal_approx(_target_alpha, target_alpha):
		return
	_target_alpha = target_alpha
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(roof_target, "modulate:a", target_alpha, fade_duration)
