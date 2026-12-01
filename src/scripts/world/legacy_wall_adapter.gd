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
			var north_exterior: bool = (n_iy < 0) or (n_iy >= 0 and n_iy < h and n_ix >= 0 and n_ix < w and not is_wall[n_iy][n_ix])
			if north_exterior or (n_iy >= 0 and n_iy < h and n_ix >= 0 and n_ix < w and exterior[n_iy][n_ix]):
				grid.add_edge(x, y, z, EdgeGrid.WALL_N)
			# West neighbor (x-1, y).
			var w_ix: int = ix - 1
			var w_iy: int = iy
			var west_exterior: bool = (w_ix < 0) or (w_iy >= 0 and w_iy < h and w_ix >= 0 and w_ix < w and not is_wall[w_iy][w_ix])
			if west_exterior or (w_iy >= 0 and w_iy < h and w_ix >= 0 and w_ix < w and exterior[w_iy][w_ix]):
				grid.add_edge(x, y, z, EdgeGrid.WALL_W)
			# South neighbor (x, y+1): the south edge of (x,y) is the N edge of (x, y+1).
			var s_ix: int = ix
			var s_iy: int = iy + 1
			var south_exterior: bool = (s_iy >= h) or (s_iy >= 0 and s_iy < h and s_ix >= 0 and s_ix < w and not is_wall[s_iy][s_ix])
			if south_exterior or (s_iy >= 0 and s_iy < h and s_ix >= 0 and s_ix < w and exterior[s_iy][s_ix]):
				# Write to the exterior cell (x, y+1) as WALL_N.
				grid.add_edge(x, y + 1, z, EdgeGrid.WALL_N)
			# East neighbor (x+1, y): the east edge of (x,y) is the W edge of (x+1, y).
			var e_ix: int = ix + 1
			var e_iy: int = iy
			var east_exterior: bool = (e_ix >= w) or (e_iy >= 0 and e_iy < h and e_ix >= 0 and e_ix < w and not is_wall[e_iy][e_ix])
			if east_exterior or (e_iy >= 0 and e_iy < h and e_ix >= 0 and e_ix < w and exterior[e_iy][e_ix]):
				grid.add_edge(x + 1, y, z, EdgeGrid.WALL_W)

## Converts DoorInteractable and WindowInteractable nodes to edge types.
## A door/window on the south wall of cell (x,y) becomes an edge on cell (x, y+1)
## (its north wall). On the east wall, becomes west wall of cell (x+1, y).
static func convert_doors_and_windows(parent: Node, grid: EdgeGrid, floor_level: FloorLevel, z: int = 0) -> void:
	if parent == null or grid == null or floor_level == null:
		return
	for child: Node in parent.get_children():
		var is_door: bool = child is DoorInteractable
		var is_window: bool = child is WindowInteractable
		if not is_door and not is_window:
			continue
		var pos: Vector2 = (child as Node2D).global_position
		var cell: Vector2i = floor_level.ground_layer.local_to_map(floor_level.ground_layer.to_local(pos))
		# Determine which side: compare position to cell center.
		var cell_center: Vector2 = floor_level.ground_layer.map_to_local(cell)
		var offset: Vector2 = pos - cell_center
		var half_w: float = IsoMath.HALF_WIDTH
		var half_h: float = IsoMath.HALF_HEIGHT
		# Normalize offset to diamond space.
		# If offset.y > 0 (south), the door is on the south wall -> mark N of cell below.
		# If offset.y < 0 (north), mark N of this cell.
		# If offset.x > 0 (east), mark W of cell to the right.
		# If offset.x < 0 (west), mark W of this cell.
		if absf(offset.y) >= absf(offset.x):
			if offset.y >= 0:
				# South wall -> N edge of cell below.
				if is_door:
					grid.add_edge(cell.x, cell.y + 1, z, EdgeGrid.DOOR_N)
				else:
					grid.add_edge(cell.x, cell.y + 1, z, EdgeGrid.WINDOW_N)
			else:
				if is_door:
					grid.add_edge(cell.x, cell.y, z, EdgeGrid.DOOR_N)
				else:
					grid.add_edge(cell.x, cell.y, z, EdgeGrid.WINDOW_N)
		else:
			if offset.x >= 0:
				if is_door:
					grid.add_edge(cell.x + 1, cell.y, z, EdgeGrid.DOOR_W)
				else:
					grid.add_edge(cell.x + 1, cell.y, z, EdgeGrid.WINDOW_W)
			else:
				if is_door:
					grid.add_edge(cell.x, cell.y, z, EdgeGrid.DOOR_W)
				else:
					grid.add_edge(cell.x, cell.y, z, EdgeGrid.WINDOW_W)