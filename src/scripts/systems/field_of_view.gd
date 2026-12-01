class_name FieldOfView
extends RefCounted
## Computes visible cells from (ox, oy) given an EdgeGrid and radius.

var visible: Dictionary = {}  # Vector2i -> bool


func compute(grid: EdgeGrid, ox: int, oy: int, radius: int, z: int = 0) -> void:
	visible.clear()
	for y in range(oy - radius, oy + radius + 1):
		for x in range(ox - radius, ox + radius + 1):
			var target := Vector2i(x, y)
			if Vector2(ox, oy).distance_squared_to(Vector2(target)) > radius * radius:
				continue
			if _line_is_clear(grid, Vector2i(ox, oy), target, z):
				visible[target] = true


func _line_is_clear(grid: EdgeGrid, from_cell: Vector2i, to_cell: Vector2i, z: int) -> bool:
	if grid == null:
		return true
	var x: int = from_cell.x
	var y: int = from_cell.y
	var dx: int = absi(to_cell.x - from_cell.x)
	var dy: int = absi(to_cell.y - from_cell.y)
	var sx: int = 1 if from_cell.x < to_cell.x else -1
	var sy: int = 1 if from_cell.y < to_cell.y else -1
	var error: int = dx - dy
	while x != to_cell.x or y != to_cell.y:
		var doubled_error: int = error * 2
		var next_x: int = x
		var next_y: int = y
		if doubled_error > -dy:
			error -= dy
			next_x += sx
		if doubled_error < dx:
			error += dx
			next_y += sy
		if grid.blocks_sight(x, y, next_x, next_y, z):
			return false
		x = next_x
		y = next_y
	return true


func is_visible(x: int, y: int) -> bool:
	return visible.has(Vector2i(x, y))
