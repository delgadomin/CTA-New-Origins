class_name EdgeCollisionLayer
extends RefCounted
## Fine, reversible physical colliders for wall edges stored in EdgeGrid.

var _grid: EdgeGrid
var _reference_layer: TileMapLayer
var _floor_index: int = 0
var _bodies: Array[StaticBody2D] = []
var _enabled: bool = false


func configure(grid: EdgeGrid, reference_layer: TileMapLayer, floor_index: int, parent: Node2D) -> void:
	_grid = grid
	_reference_layer = reference_layer
	_floor_index = floor_index
	if _grid == null or _reference_layer == null or parent == null:
		return
	var used: Rect2i = _reference_layer.get_used_rect().grow(1)
	for y in range(used.position.y, used.end.y):
		for x in range(used.position.x, used.end.x):
			var cell := Vector2i(x, y)
			var mask: int = _grid.get_edges(x, y, _floor_index)
			if (mask & EdgeGrid.WALL_N) != 0 and not _has_opening(mask, EdgeGrid.DOOR_N, EdgeGrid.WINDOW_N):
				_add_collider(parent, cell, Vector2(0.0, -IsoConfig.HALF_H), Vector2(IsoConfig.HALF_W, 0.0), "N")
			if (mask & EdgeGrid.WALL_W) != 0 and not _has_opening(mask, EdgeGrid.DOOR_W, EdgeGrid.WINDOW_W):
				_add_collider(parent, cell, Vector2(-IsoConfig.HALF_W, 0.0), Vector2(0.0, -IsoConfig.HALF_H), "W")
	set_enabled(false)


func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	for body: StaticBody2D in _bodies:
		for child: Node in body.get_children():
			if child is CollisionShape2D:
				(child as CollisionShape2D).set_deferred("disabled", not enabled)


func is_enabled() -> bool:
	return _enabled


func get_collider_count() -> int:
	return _bodies.size()


func _add_collider(parent: Node2D, cell: Vector2i, start: Vector2, finish: Vector2, side: String) -> void:
	var center: Vector2 = _reference_layer.map_to_local(cell)
	var a: Vector2 = center + start
	var b: Vector2 = center + finish
	var midpoint: Vector2 = (a + b) * 0.5
	var body := StaticBody2D.new()
	body.name = "EdgeCollision_%s_%d_%d" % [side, cell.x, cell.y]
	body.position = midpoint
	body.collision_layer = 33 # World_Walls + Vision_Occluders.
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(a.distance_to(b), 10.0)
	shape.shape = rectangle
	shape.rotation = (b - a).angle()
	shape.disabled = true
	body.add_child(shape)
	parent.add_child(body)
	_bodies.append(body)


func _has_opening(mask: int, door_flag: int, window_flag: int) -> bool:
	return (mask & (door_flag | window_flag)) != 0
