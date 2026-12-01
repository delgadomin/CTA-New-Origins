class_name EdgeCollisionLayer
extends RefCounted
## Fine, reversible physical colliders for wall edges stored in EdgeGrid.

var _grid: EdgeGrid
var _reference_layer: TileMapLayer
var _parent: Node2D
var _floor_index: int = 0
var _bodies: Array[StaticBody2D] = []
var _north_shapes: Dictionary = {}
var _west_shapes: Dictionary = {}
var _enabled: bool = false


func configure(grid: EdgeGrid, reference_layer: TileMapLayer, floor_index: int, parent: Node2D) -> void:
	_grid = grid
	_reference_layer = reference_layer
	_parent = parent
	_floor_index = floor_index
	if _grid == null or _reference_layer == null or parent == null:
		return
	var used: Rect2i = _reference_layer.get_used_rect().grow(1)
	for y in range(used.position.y, used.end.y):
		for x in range(used.position.x, used.end.x):
			var cell := Vector2i(x, y)
			var mask: int = _grid.get_edges(x, y, _floor_index)
			_ensure_edge_shape(cell, "N", mask)
			_ensure_edge_shape(cell, "W", mask)
	_grid.edge_changed.connect(_on_edge_changed)
	set_enabled(false)


func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	for cell: Vector2i in _north_shapes:
		_update_shape_enabled(_north_shapes[cell], _edge_blocks(cell, "N"))
	for cell: Vector2i in _west_shapes:
		_update_shape_enabled(_west_shapes[cell], _edge_blocks(cell, "W"))


func is_enabled() -> bool:
	return _enabled


func dispose() -> void:
	if _grid != null and _grid.edge_changed.is_connected(_on_edge_changed):
		_grid.edge_changed.disconnect(_on_edge_changed)
	_north_shapes.clear()
	_west_shapes.clear()
	_bodies.clear()
	_grid = null
	_reference_layer = null
	_parent = null


func get_collider_count() -> int:
	return _bodies.size()


func _add_collider(parent: Node2D, cell: Vector2i, start: Vector2, finish: Vector2, side: String) -> CollisionShape2D:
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
	return shape


func _on_edge_changed(cell: Vector2i, floor_index: int, mask: int) -> void:
	if floor_index != _floor_index:
		return
	_ensure_edge_shape(cell, "N", mask)
	_ensure_edge_shape(cell, "W", mask)


func _ensure_edge_shape(cell: Vector2i, side: String, mask: int) -> void:
	var flags: int = EdgeGrid.WALL_N | EdgeGrid.DOOR_N | EdgeGrid.WINDOW_N
	var shapes: Dictionary = _north_shapes
	var start: Vector2 = Vector2(0.0, -IsoConfig.HALF_H)
	var finish: Vector2 = Vector2(IsoConfig.HALF_W, 0.0)
	if side == "W":
		flags = EdgeGrid.WALL_W | EdgeGrid.DOOR_W | EdgeGrid.WINDOW_W
		shapes = _west_shapes
		start = Vector2(-IsoConfig.HALF_W, 0.0)
		finish = Vector2(0.0, -IsoConfig.HALF_H)
	var has_edge: bool = (mask & flags) != 0
	if has_edge and not shapes.has(cell):
		shapes[cell] = _add_collider(_parent, cell, start, finish, side)
	if shapes.has(cell):
		if has_edge:
			_update_shape_enabled(shapes[cell], _edge_blocks(cell, side))
		else:
			_remove_collider(cell, side, shapes)


func _remove_collider(cell: Vector2i, side: String, shapes: Dictionary) -> void:
	var shape: CollisionShape2D = shapes[cell]
	var body: StaticBody2D = shape.get_parent() as StaticBody2D
	if body != null:
		if body.get_parent() != null:
			body.get_parent().remove_child(body)
		body.queue_free()
		_bodies.erase(body)
	shapes.erase(cell)


func _edge_blocks(cell: Vector2i, side: String) -> bool:
	if side == "N":
		return _grid.is_blocked(cell.x, cell.y - 1, cell.x, cell.y, _floor_index)
	return _grid.is_blocked(cell.x - 1, cell.y, cell.x, cell.y, _floor_index)


func _update_shape_enabled(shape: CollisionShape2D, blocked: bool) -> void:
	shape.set_deferred("disabled", not _enabled or not blocked)
