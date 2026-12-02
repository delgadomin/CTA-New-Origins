class_name EdgeGrid
extends RefCounted
signal edge_changed(cell: Vector2i, floor_index: int, mask: int)
signal edge_structure_changed(cell: Vector2i, floor_index: int)
## Stores wall edges per cell/plant as a bitmask.
##
## Bitmask layout (per cell, per floor):
##   bit 0 = North wall
##   bit 1 = West wall
##   bit 2 = corner pillar (NW corner)
##   bit 3 = door on north wall
##   bit 4 = window on north wall
##   bit 5 = door on west wall
##   bit 6 = window on west wall
##   bit 7 = door is open (applies to the door edge in this cell)
##   bit 8 = window is open
##   bit 9 = compatibility curtain state (all apertures on the cell)
##   bit 10/11 = closed curtain at north/west window edge
##   bit 12/13 = open door at north/west edge
##   bit 14/15 = open window at north/west edge

const WALL_N: int = 1 << 0
const WALL_W: int = 1 << 1
const PILLAR: int = 1 << 2
const DOOR_N: int = 1 << 3
const WINDOW_N: int = 1 << 4
const DOOR_W: int = 1 << 5
const WINDOW_W: int = 1 << 6
const DOOR_OPEN: int = 1 << 7
const WINDOW_OPEN: int = 1 << 8
const CURTAIN_CLOSED: int = 1 << 9
const CURTAIN_CLOSED_N: int = 1 << 10
const CURTAIN_CLOSED_W: int = 1 << 11
const DOOR_OPEN_N: int = 1 << 12
const DOOR_OPEN_W: int = 1 << 13
const WINDOW_OPEN_N: int = 1 << 14
const WINDOW_OPEN_W: int = 1 << 15
const STRUCTURAL_EDGE_MASK: int = WALL_N | WALL_W | DOOR_N | WINDOW_N | DOOR_W | WINDOW_W

var _cells: Dictionary = {}  # Vector3i (x,y,z) -> int bitmask
var _manual_cells: Dictionary = {} # Edges not owned by a replaceable source.
var _edge_sources: Dictionary = {} # StringName -> Dictionary[Vector3i, int]


func _key(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


func get_edges(x: int, y: int, z: int = 0) -> int:
	return int(_cells.get(_key(x, y, z), 0))


func set_edges(x: int, y: int, z: int, mask: int) -> void:
	var key: Vector3i = _key(x, y, z)
	if int(_manual_cells.get(key, 0)) == mask:
		return
	if mask == 0:
		_manual_cells.erase(key)
	else:
		_manual_cells[key] = mask
	_recompute_cell(key)


## Replaces every edge contributed by a named source without touching other data.
func replace_edge_source(source_id: StringName, source_edges: Dictionary) -> void:
	var affected: Dictionary = {}
	var previous: Dictionary = _edge_sources.get(source_id, {})
	for key: Vector3i in previous:
		affected[key] = true
	var replacement: Dictionary = {}
	for key: Vector3i in source_edges:
		var mask: int = int(source_edges[key])
		if mask != 0:
			replacement[key] = mask
			affected[key] = true
	_edge_sources[source_id] = replacement
	for key: Vector3i in affected:
		_recompute_cell(key)


func remove_edge_source(source_id: StringName) -> void:
	if not _edge_sources.has(source_id):
		return
	var affected: Dictionary = _edge_sources[source_id]
	_edge_sources.erase(source_id)
	for key: Vector3i in affected:
		_recompute_cell(key)


func _recompute_cell(key: Vector3i) -> void:
	var previous_mask: int = get_edges(key.x, key.y, key.z)
	var combined: int = int(_manual_cells.get(key, 0))
	for source_edges: Dictionary in _edge_sources.values():
		combined |= int(source_edges.get(key, 0))
	if previous_mask == combined:
		return
	if combined == 0:
		_cells.erase(key)
	else:
		_cells[key] = combined
	edge_changed.emit(Vector2i(key.x, key.y), key.z, combined)
	if (previous_mask & STRUCTURAL_EDGE_MASK) != (combined & STRUCTURAL_EDGE_MASK):
		edge_structure_changed.emit(Vector2i(key.x, key.y), key.z)


func set_edge(x: int, y: int, z: int, flag: int, enabled: bool = true) -> void:
	if enabled:
		add_edge(x, y, z, flag)
	else:
		remove_edge(x, y, z, flag)


func add_edge(x: int, y: int, z: int, flag: int) -> void:
	var key: Vector3i = _key(x, y, z)
	var m: int = int(_manual_cells.get(key, 0))
	m |= flag
	set_edges(x, y, z, m)


func remove_edge(x: int, y: int, z: int, flag: int) -> void:
	var key: Vector3i = _key(x, y, z)
	var m: int = int(_manual_cells.get(key, 0))
	m &= ~flag
	set_edges(x, y, z, m)


func has_wall_north(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WALL_N) != 0


func has_wall_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WALL_W) != 0


func has_door_north(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & DOOR_N) != 0


func is_door_open(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & (DOOR_OPEN | DOOR_OPEN_N | DOOR_OPEN_W)) != 0


func has_window_north(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WINDOW_N) != 0


## Returns true if movement from (x1,y1) to (x2,y2) on floor z is blocked by a wall edge.
func is_blocked(x1: int, y1: int, x2: int, y2: int, z: int = 0) -> bool:
	var dx: int = x2 - x1
	var dy: int = y2 - y1
	# Moving north (decreasing y): check north wall of source cell.
	if dx == 0 and dy == -1:
		return _edge_blocks(x1, y1, z, WALL_N, DOOR_N, WINDOW_N)
	# Moving south (increasing y): check north wall of destination cell.
	if dx == 0 and dy == 1:
		return _edge_blocks(x2, y2, z, WALL_N, DOOR_N, WINDOW_N)
	# Moving west (decreasing x): check west wall of source cell.
	if dx == -1 and dy == 0:
		return _edge_blocks(x1, y1, z, WALL_W, DOOR_W, WINDOW_W)
	# Moving east (increasing x): check west wall of destination cell.
	if dx == 1 and dy == 0:
		return _edge_blocks(x2, y2, z, WALL_W, DOOR_W, WINDOW_W)
	# Diagonal or same cell: not blocked by single edge (handled by caller).
	return false


func _edge_blocks(x: int, y: int, z: int, wall_flag: int, door_flag: int, window_flag: int) -> bool:
	var mask: int = get_edges(x, y, z)
	if (mask & wall_flag) != 0:
		return true
	if (mask & door_flag) != 0:
		var open_flag: int = DOOR_OPEN_N if door_flag == DOOR_N else DOOR_OPEN_W
		return (mask & (DOOR_OPEN | open_flag)) == 0
	if (mask & window_flag) != 0:
		var open_flag: int = WINDOW_OPEN_N if window_flag == WINDOW_N else WINDOW_OPEN_W
		return (mask & (WINDOW_OPEN | open_flag)) == 0
	return false


## Sight crosses windows, but not solid walls, closed doors, or closed curtains.
## Diagonal movement is intentionally left to callers; for sight, a diagonal
## transition is blocked only when both orthogonal routes are blocked.
func blocks_sight(x1: int, y1: int, x2: int, y2: int, z: int = 0) -> bool:
	var dx: int = x2 - x1
	var dy: int = y2 - y1
	if dx == 0 and abs(dy) == 1:
		return _edge_blocks_sight(x1, y1, x2, y2, z)
	if dy == 0 and abs(dx) == 1:
		return _edge_blocks_sight(x1, y1, x2, y2, z)
	if abs(dx) == 1 and abs(dy) == 1:
		var horizontal_route: bool = _edge_blocks_sight(x1, y1, x1 + dx, y1, z) \
			or _edge_blocks_sight(x1 + dx, y1, x2, y2, z)
		var vertical_route: bool = _edge_blocks_sight(x1, y1, x1, y1 + dy, z) \
			or _edge_blocks_sight(x1, y1 + dy, x2, y2, z)
		return horizontal_route and vertical_route
	return false


func _edge_blocks_sight(x1: int, y1: int, x2: int, y2: int, z: int) -> bool:
	var dx: int = x2 - x1
	var dy: int = y2 - y1
	var edge_x: int = x1
	var edge_y: int = y1
	var wall_flag: int
	var door_flag: int
	var window_flag: int
	if dx == 0 and dy == -1:
		wall_flag = WALL_N
		door_flag = DOOR_N
		window_flag = WINDOW_N
	elif dx == 0 and dy == 1:
		edge_y = y2
		wall_flag = WALL_N
		door_flag = DOOR_N
		window_flag = WINDOW_N
	elif dx == -1 and dy == 0:
		wall_flag = WALL_W
		door_flag = DOOR_W
		window_flag = WINDOW_W
	elif dx == 1 and dy == 0:
		edge_x = x2
		wall_flag = WALL_W
		door_flag = DOOR_W
		window_flag = WINDOW_W
	else:
		return false
	var mask: int = get_edges(edge_x, edge_y, z)
	if (mask & wall_flag) != 0:
		return true
	if (mask & door_flag) != 0:
		var open_flag: int = DOOR_OPEN_N if door_flag == DOOR_N else DOOR_OPEN_W
		if (mask & (DOOR_OPEN | open_flag)) == 0:
			return true
	var curtain_flag: int = CURTAIN_CLOSED_N if window_flag == WINDOW_N else CURTAIN_CLOSED_W
	return (mask & window_flag) != 0 and (mask & (CURTAIN_CLOSED | curtain_flag)) != 0


func has_door_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & DOOR_W) != 0


func has_window_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WINDOW_W) != 0


func clear() -> void:
	var affected: Dictionary = _cells.duplicate()
	_cells.clear()
	_manual_cells.clear()
	_edge_sources.clear()
	for key: Vector3i in affected:
		edge_changed.emit(Vector2i(key.x, key.y), key.z, 0)
		if (int(affected[key]) & STRUCTURAL_EDGE_MASK) != 0:
			edge_structure_changed.emit(Vector2i(key.x, key.y), key.z)


func serialize() -> Dictionary:
	var data: Dictionary = {}
	for key: Vector3i in _cells.keys():
		data["%d,%d,%d" % [key.x, key.y, key.z]] = _cells[key]
	return {"cells": data}


func deserialize(data: Dictionary) -> void:
	clear()
	var cells: Variant = data.get("cells", {})
	if cells is Dictionary:
		for k: String in (cells as Dictionary).keys():
			var parts: PackedStringArray = k.split(",")
			if parts.size() == 3:
				var x: int = int(parts[0])
				var y: int = int(parts[1])
				var z: int = int(parts[2])
				set_edges(x, y, z, int((cells as Dictionary)[k]))
