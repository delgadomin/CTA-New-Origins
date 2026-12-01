class_name LegacyWallAdapter
extends RefCounted
## Converts legacy full-cell wall tiles into EdgeGrid edges.
##
## Convention (must match IsoConfig/IsoMath):
##   - Edge N of cell (x,y,z) = boundary between (x,y-1) and (x,y).
##     On screen this is the upper-right edge of the diamond.
##   - Edge W of cell (x,y,z) = boundary between (x-1,y) and (x,y).
##     On screen this is the upper-left edge of the diamond.
##
## Rule: an edge is placed where a wall cell borders a non-wall (exterior or
## walkable) cell. The wall cell becomes interior floor. Flood fill from the
## grid border identifies exterior cells.

static func convert(walls_layer: TileMapLayer, grid: EdgeGrid, z: int = 0) -> void:
	if walls_layer == null or grid == null:
		return
	var used_rect: Rect2i = walls_layer.get_used_rect()
	if used_rect.size == Vector2i.ZERO:
		return
	var min_x: int = used_rect.position.x
	var min_y: int = used_rect.position.y
	var max_x: int = used_rect.position.x + used_rect.size.x
	var max_y: int = used_rect.position.y + used_rect.size.y

	# Build a 2D wall mask with a 1-cell border for flood fill.
	var pad: int = 1
	var w: int = max_x - min_x + 2 * pad
	var h: int = max_y - min_y + 2 * pad
	var is_wall: Array = []
	for y in range(h):
		var row: Array[bool] = []
		for x in range(w):
			row.append(false)
		is_wall.append(row)

	for y in range(min_y, max_y):
		for x in range(min_x, max_x):
			var cell: Vector2i = Vector2i(x, y)
			var td: TileData = walls_layer.get_cell_tile_data(cell)
			if td != null:
				is_wall[y - min_y + pad][x - min_x + pad] = true

	# Flood fill from border to mark exterior.
	var exterior: Array = []
	for y in range(h):
		var row: Array[bool] = []
		for x in range(w):
			row.append(false)
		exterior.append(row)
	var queue: Array[Vector2i] = []
	for x in range(w):
		if not is_wall[0][x]:
			exterior[0][x] = true
			queue.append(Vector2i(x, 0))
		if not is_wall[h - 1][x]:
			exterior[h - 1][x] = true
			queue.append(Vector2i(x, h - 1))
	for y in range(h):
		if not is_wall[y][0]:
			if not exterior[y][0]:
				exterior[y][0] = true
				queue.append(Vector2i(0, y))
		if not is_wall[y][w - 1]:
			if not exterior[y][w - 1]:
				exterior[y][w - 1] = true
				queue.append(Vector2i(w - 1, y))
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for d: Vector2i in dirs:
			var nx: int = c.x + d.x
			var ny: int = c.y + d.y
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			if exterior[ny][nx] or is_wall[ny][nx]:
				continue
			exterior[ny][nx] = true
			queue.append(Vector2i(nx, ny))

	# For each wall cell, add edges where it borders a non-wall/exterior cell.
	for y in range(min_y, max_y):
		for x in range(min_x, max_x):
			var ix: int = x - min_x + pad
			var iy: int = y - min_y + pad
			if not is_wall[iy][ix]:
				continue
			# North neighbor (x, y-1).
			var n_ix: int = ix
			var n_iy: int = iy - 1
			var north_exterior: bool = (iy - 1 < 0) or (n_iy >= 0 and n_iy < h and n_ix >= 0 and n_ix < w and not is_wall[n_iy][n_ix])
			if north_exterior or (n_iy >= 0 and n_iy < h and n_ix >= 0 and n_ix < w and exterior[n_iy][n_ix]):
				grid.add_edge(x, y, z, EdgeGrid.WALL_N)
			# West neighbor (x-1, y).
			var w_ix: int = ix - 1
			var w_iy: int = iy
			var west_exterior: bool = (ix - 1 < 0) or (w_iy >= 0 and w_iy < h and w_ix >= 0 and w_ix < w and not is_wall[w_iy][w_ix])
			if west_exterior or (w_iy >= 0 and w_iy < h and w_ix >= 0 and w_ix < w and exterior[w_iy][w_ix]):
				grid.add_edge(x, y, z, EdgeGrid.WALL_W)

	# Doors and windows: convert from interactables is handled by caller.