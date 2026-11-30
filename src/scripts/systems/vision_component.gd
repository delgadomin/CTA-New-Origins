class_name VisionComponent
extends Node2D
## Computes 2D cone of vision and raycasted line-of-sight against Vision_Occluders (Layer 6).

@export var vision_range: float = 460.0
@export var fov_degrees: float = 105.0
@export var close_awareness_radius: float = 85.0
@export var ray_count: int = 28

var look_angle: float = 0.0
var _cone_points: PackedVector2Array = PackedVector2Array()


func _physics_process(_delta: float) -> void:
	if GameState.debug_mode:
		_update_cone_polygon()
		queue_redraw()
	elif not _cone_points.is_empty():
		_cone_points = PackedVector2Array()
		queue_redraw()


func set_look_direction(world_dir: Vector2) -> void:
	if not world_dir.is_zero_approx():
		look_angle = world_dir.angle()


func can_see_point(target_world_pos: Vector2, exclude_rids: Array[RID] = []) -> bool:
	var delta: Vector2 = target_world_pos - global_position
	var dist: float = delta.length()
	if dist > vision_range:
		return false

	if dist > close_awareness_radius:
		var angle_diff: float = absf(wrapf(delta.angle() - look_angle, -PI, PI))
		if angle_diff > deg_to_rad(fov_degrees * 0.5):
			return false

	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		global_position,
		target_world_pos,
		32, # Layer 6: Vision_Occluders
		exclude_rids
	)
	var hit: Dictionary = space.intersect_ray(query)
	return hit.is_empty()


func _update_cone_polygon() -> void:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var half_rad: float = deg_to_rad(fov_degrees * 0.5)
	var points: PackedVector2Array = PackedVector2Array([Vector2.ZERO])

	for i: int in range(ray_count + 1):
		var t: float = float(i) / float(ray_count)
		var ray_angle: float = look_angle - half_rad + (t * half_rad * 2.0)
		var ray_end: Vector2 = global_position + Vector2.from_angle(ray_angle) * vision_range
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
			global_position,
			ray_end,
			32 # Layer 6: Vision_Occluders
		)
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			points.append(to_local(ray_end))
		else:
			points.append(to_local(hit["position"]))

	_cone_points = points


func _draw() -> void:
	if GameState.debug_mode and _cone_points.size() >= 3:
		draw_colored_polygon(_cone_points, Color(0.3, 0.9, 0.45, 0.18))
		draw_arc(Vector2.ZERO, close_awareness_radius, 0.0, TAU, 24, Color(0.3, 0.9, 0.45, 0.35), 1.5)
