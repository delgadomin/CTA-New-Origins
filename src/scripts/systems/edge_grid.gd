class_name EdgeGrid
extends RefCounted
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

const WALL_N: int = 1 << 0
const WALL_W: int = 1 << 1
const PILLAR: int = 1 << 2
const DOOR_N: int = 1 << 3
const WINDOW_N: int = 1 << 4
const DOOR_W: int = 1 << 5
const WINDOW_W: int = 1 << 6
const DOOR_OPEN: int = 1 << 7

var _cells: Dictionary = {}  # Vector3i (x,y,z) -> int bitmask


func _key(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


func get_edges(x: int, y: int, z: int = 0) -> int:
	return int(_cells.get(_key(x, y, z), 0))


func set_edges(x: int, y: int, z: int, mask: int) -> void:
	_cells[_key(x, y, z)] = mask


func set_edge(x: int, y: int, z: int, flag: int, enabled: bool = true) -> void:
	if enabled:
		add_edge(x, y, z, flag)
	else:
		remove_edge(x, y, z, flag)


func add_edge(x: int, y: int, z: int, flag: int) -> void:
	var m: int = get_edges(x, y, z)
	m |= flag
	set_edges(x, y, z, m)


func remove_edge(x: int, y: int, z: int, flag: int) -> void:
	var m: int = get_edges(x, y, z)
	m &= ~flag
	set_edges(x, y, z, m)


func has_wall_north(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WALL_N) != 0


func has_wall_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WALL_W) != 0


func has_door_north(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & DOOR_N) != 0


func is_door_open(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & DOOR_OPEN) != 0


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
	if (mask & wall_flag) != 0 or (mask & window_flag) != 0:
		return true
	return (mask & door_flag) != 0 and (mask & DOOR_OPEN) == 0


func has_door_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & DOOR_W) != 0


func has_window_west(x: int, y: int, z: int = 0) -> bool:
	return (get_edges(x, y, z) & WINDOW_W) != 0


func clear() -> void:
	_cells.clear()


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
				_cells[_key(x, y, z)] = int((cells as Dictionary)[k])
