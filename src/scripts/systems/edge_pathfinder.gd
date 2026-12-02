class_name EdgePathfinder
extends RefCounted
## Cardinal AStar2D graph backed by EdgeGrid, rebuilt in bounded chunks.

const CHUNK_SIZE: int = 16

var astar: AStar2D = AStar2D.new()
var grid: EdgeGrid
var floor_index: int = 0
var bounds: Rect2i
var chunk_rebuild_count: int = 0
var last_rebuilt_chunk: Vector2i = Vector2i.ZERO
var _point_ids: Dictionary = {} # Vector2i -> AStar point ID
var _next_point_id: int = 0


func configure(edge_grid: EdgeGrid, floor: int, map_bounds: Rect2i) -> void:
	if grid != null and grid.edge_changed.is_connected(_on_edge_changed):
		grid.edge_changed.disconnect(_on_edge_changed)
	grid = edge_grid
	floor_index = floor
	bounds = map_bounds
	astar.clear()
	_point_ids.clear()
	_next_point_id = 0
	if grid == null or bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			_add_point(Vector2i(x, y))
	_rebuild_all_connections()
	grid.edge_changed.connect(_on_edge_changed)


## Extends the navigable rectangle without renumbering existing AStar points.
func extend_bounds(new_bounds: Rect2i) -> void:
	if new_bounds.size.x <= 0 or new_bounds.size.y <= 0:
		return
	var union_min := Vector2i(mini(bounds.position.x, new_bounds.position.x), mini(bounds.position.y, new_bounds.position.y))
	var union_end := Vector2i(maxi(bounds.end.x, new_bounds.end.x), maxi(bounds.end.y, new_bounds.end.y))
	var expanded := Rect2i(union_min, union_end - union_min)
	if expanded == bounds:
		return
	bounds = expanded
	var added: Array[Vector2i] = []
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var cell := Vector2i(x, y)
			if not _point_ids.has(cell):
				_add_point(cell)
				added.append(cell)
	for cell: Vector2i in added:
		for neighbor: Vector2i in [cell + Vector2i.RIGHT, cell + Vector2i.LEFT, cell + Vector2i.DOWN, cell + Vector2i.UP]:
			_connect_if_open(cell, neighbor)
	if not added.is_empty():
		print("[EdgePathfinder] bounds extended to ", bounds, " points=", _point_ids.size())


func dispose() -> void:
	if grid != null and grid.edge_changed.is_connected(_on_edge_changed):
		grid.edge_changed.disconnect(_on_edge_changed)
	grid = null
	astar.clear()
	_point_ids.clear()


func find_path(from_cell: Vector2i, to_cell: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not _contains(from_cell) or not _contains(to_cell):
		return result
	var from_id: int = _id(from_cell)
	var to_id: int = _id(to_cell)
	if not astar.has_point(from_id) or not astar.has_point(to_id):
		return result
	var point_path: PackedVector2Array = astar.get_point_path(from_id, to_id)
	for point: Vector2 in point_path:
		result.append(Vector2i(roundi(point.x), roundi(point.y)))
	return result


func _on_edge_changed(cell: Vector2i, changed_floor: int, _mask: int) -> void:
	if changed_floor != floor_index or not _contains(cell):
		return
	last_rebuilt_chunk = Vector2i(_chunk_coord(cell.x), _chunk_coord(cell.y))
	_rebuild_chunk(last_rebuilt_chunk)
	chunk_rebuild_count += 1


func _rebuild_all_connections() -> void:
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			_connect_if_open(Vector2i(x, y), Vector2i(x + 1, y))
			_connect_if_open(Vector2i(x, y), Vector2i(x, y + 1))


func _rebuild_chunk(chunk: Vector2i) -> void:
	var chunk_rect := Rect2i(chunk * CHUNK_SIZE, Vector2i(CHUNK_SIZE, CHUNK_SIZE)).intersection(bounds)
	if chunk_rect.size == Vector2i.ZERO:
		return
	for y in range(chunk_rect.position.y, chunk_rect.end.y):
		for x in range(chunk_rect.position.x, chunk_rect.end.x):
			astar.set_point_disabled(_id(Vector2i(x, y)), false)
	# AStar2D exposes disconnect_points per segment, so remove only links touching
	# this chunk before rebuilding them from EdgeGrid.
	for y in range(chunk_rect.position.y - 1, chunk_rect.end.y + 1):
		for x in range(chunk_rect.position.x - 1, chunk_rect.end.x + 1):
			var cell := Vector2i(x, y)
			if not _contains(cell):
				continue
			for neighbor: Vector2i in [cell + Vector2i.RIGHT, cell + Vector2i.DOWN]:
				if not _contains(neighbor) or not (_inside_chunk(cell, chunk_rect) or _inside_chunk(neighbor, chunk_rect)):
					continue
				if astar.are_points_connected(_id(cell), _id(neighbor)):
					astar.disconnect_points(_id(cell), _id(neighbor), true)
	# Recreate each edge touching the chunk, including links across its border.
	for y in range(chunk_rect.position.y - 1, chunk_rect.end.y + 1):
		for x in range(chunk_rect.position.x - 1, chunk_rect.end.x + 1):
			var cell := Vector2i(x, y)
			if not _contains(cell):
				continue
			var east := cell + Vector2i.RIGHT
			var south := cell + Vector2i.DOWN
			if _inside_chunk(cell, chunk_rect) or _inside_chunk(east, chunk_rect):
				_connect_if_open(cell, east)
			if _inside_chunk(cell, chunk_rect) or _inside_chunk(south, chunk_rect):
				_connect_if_open(cell, south)


func _connect_if_open(a: Vector2i, b: Vector2i) -> void:
	if not _contains(a) or not _contains(b):
		return
	if grid.is_blocked(a.x, a.y, b.x, b.y, floor_index):
		return
	var a_id: int = _id(a)
	var b_id: int = _id(b)
	if not astar.are_points_connected(a_id, b_id):
		astar.connect_points(a_id, b_id, true)


func _add_point(cell: Vector2i) -> void:
	if _point_ids.has(cell):
		return
	var point_id: int = _next_point_id
	_next_point_id += 1
	_point_ids[cell] = point_id
	astar.add_point(point_id, Vector2(cell))


func _id(cell: Vector2i) -> int:
	return int(_point_ids.get(cell, -1))


func _contains(cell: Vector2i) -> bool:
	return _point_ids.has(cell)


func _chunk_coord(value: int) -> int:
	return floori(float(value) / float(CHUNK_SIZE))


func _inside_chunk(cell: Vector2i, chunk_rect: Rect2i) -> bool:
	return chunk_rect.has_point(cell)
