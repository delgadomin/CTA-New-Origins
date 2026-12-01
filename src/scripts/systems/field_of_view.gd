class_name FieldOfView
extends RefCounted
## Computes visible cells from (ox, oy) given an EdgeGrid and radius.

var visible: Dictionary = {}  # Vector2i -> bool


func compute(grid: EdgeGrid, ox: int, oy: int, radius: int, z: int = 0) -> void:
	visible.clear()
	# Simple raycasting FOV: cast rays in all directions.
	var steps: int = radius * 8
	for i in range(steps):
		var angle: float = (float(i) / float(steps)) * TAU
		var dx: float = cos(angle)
		var dy: float = sin(angle)
		var x: float = float(ox)
		var y: float = float(oy)
		for r in range(radius):
			var cx: int = int(round(x))
			var cy: int = int(round(y))
			if cx < 0 or cy < 0:
				break
			visible[Vector2i(cx, cy)] = true
			# Check blocking: if moving into a cell blocked by wall, stop.
			var nx: int = int(round(x + dx))
			var ny: int = int(round(y + dy))
			if grid != null and grid.is_blocked(cx, cy, nx, ny, z):
				break
			x += dx
			y += dy


func is_visible(x: int, y: int) -> bool:
	return visible.has(Vector2i(x, y))