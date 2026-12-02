extends Node
## Independent geometry, movement, openings, and mutation checks for K1.3a-ter.

const HOUSE_RECT := Rect2i(1, -5, 6, 5)
const BAR_RECT := Rect2i(-12, -5, 6, 6)
const SEEDS: Array[int] = [104729, 13007, 65537]

var _passes: int = 0
var _failures: int = 0
var _world: Node
var _floor_0: FloorLevel
var _floor_1: FloorLevel
var _grid: EdgeGrid


func _ready() -> void:
	await _run()
	print("[TESTS K1.3a-ter] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _run() -> void:
	var scene: PackedScene = load("res://scenes/world/test_world.tscn") as PackedScene
	_check(scene != null, "TestWorld se carga")
	if scene == null:
		return
	_world = scene.instantiate()
	add_child(_world)
	for frame in range(900):
		if _world.has_method("get_player") and _world.get_player() != null:
			break
		await get_tree().process_frame
	_floor_0 = _world.get("_floor_0") as FloorLevel
	_floor_1 = _world.get("_floor_1") as FloorLevel
	_grid = _world.get_edge_grid() as EdgeGrid
	_check(_floor_0 != null and _floor_1 != null and _grid != null, "Niveles y EdgeGrid disponibles")
	if _floor_0 == null or _floor_1 == null or _grid == null:
		return

	_test_house_and_bar_oracles()
	_test_red_roof_oracle()
	_test_opening_edges()
	_test_watertightness_and_open_door()
	_test_symmetry_and_mutation()
	await _test_window_and_curtain_collision()
	await _test_interior_generator_seeds()


func _test_house_and_bar_oracles() -> void:
	var house_footprint: TileMapLayer = _floor_1.roof_layer
	var house_walls: Dictionary = _wall_cells_in_rect(_floor_0.walls_layer, HOUSE_RECT)
	var house_expected: Dictionary = _oracle_from_legacy_footprint(house_walls, HOUSE_RECT, true)
	var house_actual: Dictionary = _actual_wall_edges(_grid, HOUSE_RECT)
	var house_counts: Dictionary = _counts(house_actual)
	var house_footprint_count: int = _cells_in_rect(house_footprint, HOUSE_RECT).size()
	print("[K1.3a-ter] HOUSE rect=", HOUSE_RECT, " footprint_cells=", house_footprint_count, " edges=", house_counts)
	_check(house_footprint_count == 30, "La casa real ocupa 6x5=30 celdas, no 6x6/8x7/9x7")
	_check(house_counts == {"N": 10, "W": 10}, "La casa tiene un contorno; W=10, no W=20")
	_check(_same_set(house_actual, house_expected), "Oráculo independiente coincide con la huella legacy de la casa")
	_check(_oracle_rejects_missing_edge(house_actual, house_expected), "Mutación de una arista detectada por el oráculo de la casa")
	var red_roof_tiles_ok: bool = true
	for cell: Vector2i in _cells_in_rect(house_footprint, HOUSE_RECT):
		if house_footprint.get_cell_atlas_coords(cell) != IsoTileSetFactory.TILE_ROOF:
			red_roof_tiles_ok = false
	print("[K1.3a-ter] RED_ROOF cells=", house_footprint_count, " atlas=", IsoTileSetFactory.TILE_ROOF)
	_check(red_roof_tiles_ok, "El tejado terracota de la casa usa la loseta de tejado en toda la huella")

	var bar_footprint: TileMapLayer = _floor_0.roof_layer
	var bar_walls: Dictionary = _wall_cells_in_rect(_floor_0.walls_layer, BAR_RECT)
	var bar_expected: Dictionary = _oracle_from_legacy_footprint(bar_walls, BAR_RECT, false)
	var bar_actual: Dictionary = _actual_wall_edges(_grid, BAR_RECT)
	var bar_counts: Dictionary = _counts(bar_actual)
	var bar_footprint_count: int = _cells_in_rect(bar_footprint, BAR_RECT).size()
	print("[K1.3a-ter] BAR rect=", BAR_RECT, " footprint_cells=", bar_footprint_count, " edges=", bar_counts)
	_check(bar_footprint_count == 36, "El bar real ocupa 6x6=36 celdas")
	_check(bar_counts == {"N": 12, "W": 11}, "El bar tiene un contorno y una puerta este: N=12, W=11")
	_check(_same_set(bar_actual, bar_expected), "Oráculo independiente coincide con la huella legacy del bar")
	_check(_oracle_rejects_missing_edge(bar_actual, bar_expected), "Mutación de una arista detectada por el oráculo del bar")
	print("[K1.3a-ter] WORLD_EDGE_COUNTS=", _world.get_edge_counts())


func _test_red_roof_oracle() -> void:
	var rect := Rect2i(20, 20, 8, 7)
	var fixture: FloorLevel = _make_fixture(rect, Vector2(1800.0, 0.0), null)
	var grid := EdgeGrid.new()
	LegacyWallAdapter.convert(fixture.walls_layer, grid, 0, [fixture.roof_layer])
	var walls: Dictionary = _wall_cells_in_rect(fixture.walls_layer, rect)
	var expected: Dictionary = _oracle_from_legacy_footprint(walls, rect, false)
	var actual: Dictionary = _actual_wall_edges(grid, rect)
	var roof_count: int = _cells_in_rect(fixture.roof_layer, rect).size()
	print("[K1.3a-ter] RED_ROOF_FIXTURE rect=", rect, " footprint_cells=", roof_count, " edges=", _counts(actual))
	_check(roof_count == 56, "Edificio de tejado rojo de prueba ocupa 8x7=56 celdas")
	_check(_counts(actual) == {"N": 16, "W": 14}, "El tejado rojo genera un solo contorno 8x7")
	_check(_same_set(actual, expected), "Oráculo independiente coincide con la huella legacy del tejado rojo")
	_check(_oracle_rejects_missing_edge(actual, expected), "Mutación de una arista detectada por el oráculo del tejado rojo")


func _test_opening_edges() -> void:
	var house_door: DoorInteractable = _find_opening(_floor_0, DoorInteractable, Vector2i(3, -1)) as DoorInteractable
	var house_window: WindowInteractable = _find_opening(_floor_0, WindowInteractable, Vector2i(5, -1)) as WindowInteractable
	var bar_door: DoorInteractable = _find_opening(_floor_0, DoorInteractable, Vector2i(-7, -2)) as DoorInteractable
	_check(house_door != null and house_door.wall_side == Interactable.WallSide.SOUTH, "Puerta de la casa: celda (3,-1), cara sur")
	_check(house_window != null and house_window.wall_side == Interactable.WallSide.SOUTH, "Ventana de la casa: celda (5,-1), cara sur")
	_check(bar_door != null and bar_door.wall_side == Interactable.WallSide.EAST, "Puerta del bar: celda (-7,-2), cara este")
	_check((_grid.get_edges(3, 0) & EdgeGrid.DOOR_N) != 0, "Puerta de casa se guarda como DOOR_N en (3,0)")
	_check((_grid.get_edges(5, 0) & EdgeGrid.WINDOW_N) != 0, "Ventana de casa se guarda como WINDOW_N en (5,0)")
	_check((_grid.get_edges(-6, -2) & EdgeGrid.DOOR_W) != 0, "Puerta del bar se guarda como DOOR_W en (-6,-2)")
	_check((_grid.get_edges(-7, -1) & EdgeGrid.DOOR_N) == 0, "La puerta del bar no se clasifica al norte")
	var broken_opening := _clone_grid(_grid)
	broken_opening.remove_edge(-6, -2, 0, EdgeGrid.DOOR_W)
	_check((broken_opening.get_edges(-6, -2, 0) & EdgeGrid.DOOR_W) == 0, "Mutación de la etiqueta de puerta detectada en el bar")
	print("[K1.3a-ter] OPENINGS house_door=(3,0,N) house_window=(5,0,N) bar_door=(-6,-2,W)")


func _test_watertightness_and_open_door() -> void:
	var start := Vector2i(3, -3)
	_check(not _can_escape(_grid, HOUSE_RECT, start), "Casa estanca con puerta cerrada y ventana bloqueante")
	var open_grid := _clone_grid(_grid)
	open_grid.set_edge(3, 0, 0, EdgeGrid.DOOR_OPEN, true)
	_check(open_grid.is_door_open(3, 0), "set_edge activa DOOR_OPEN en la arista de la puerta")
	_check(not open_grid.is_blocked(3, -1, 3, 0), "La puerta abierta permite cruzar en ambos sentidos")
	_check(not open_grid.is_blocked(3, 0, 3, -1), "La puerta abierta mantiene la simetría de paso")
	_check(_can_escape(open_grid, HOUSE_RECT, start), "Con DOOR_OPEN solo se abre el paso por la puerta")
	var lost_edge := _clone_grid(_grid)
	lost_edge.remove_edge(1, -5, 0, EdgeGrid.WALL_N)
	_check(_can_escape(lost_edge, HOUSE_RECT, start), "Mutación: quitar una arista exterior hace fallar la estanqueidad")


func _test_symmetry_and_mutation() -> void:
	_check(_is_symmetric(_grid, HOUSE_RECT, false), "is_blocked es simétrico en la casa")
	_check(_is_symmetric(_grid, BAR_RECT, false), "is_blocked es simétrico en el bar")
	_check(not _is_symmetric(_grid, BAR_RECT, true), "Mutación direccional de is_blocked detectada por la prueba de simetría")
	var expected := _oracle_from_legacy_footprint(_wall_cells_in_rect(_floor_0.walls_layer, HOUSE_RECT), HOUSE_RECT, false)
	var broken := _clone_grid(_grid)
	broken.remove_edge(1, -5, 0, EdgeGrid.WALL_N)
	_check(not _same_set(_actual_wall_edges(broken, HOUSE_RECT), expected), "Mutación de adaptador con una arista ausente rompe el oráculo")


func _test_window_and_curtain_collision() -> void:
	# Este caso valida el bloqueador legacy de la ventana. En modo aristas el
	# paso lo delega al EdgeCollisionLayer (cubierto por K1.3c); el juego arranca
	# ahora en aristas, así que se vuelve explícitamente a legacy aquí.
	_world.call("set_edge_walls_enabled", false)
	await get_tree().process_frame
	var window: WindowInteractable = _find_opening(_floor_0, WindowInteractable, Vector2i(5, -1)) as WindowInteractable
	if window == null:
		_check(false, "Ventana de casa disponible para prueba de paso/visión")
		return
	var movement_shape: CollisionShape2D = window.get_node("StaticBody2D/CollisionShape2D") as CollisionShape2D
	var vision_shape: CollisionShape2D = window.get_node("VisionBody2D/CollisionShape2D") as CollisionShape2D
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not movement_shape.disabled, "Ventana cerrada bloquea el paso")
	_check(vision_shape.disabled, "Ventana sin cortina cerrada no bloquea la visión")
	window.interact_alt(null)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not movement_shape.disabled, "Cerrar la cortina no cambia el bloqueo de paso")
	_check(not vision_shape.disabled, "La cortina cerrada bloquea la visión")
	print("[K1.3a-ter] WINDOW movement_disabled=", movement_shape.disabled, " vision_disabled_after_curtain=", vision_shape.disabled)
	_world.call("set_edge_walls_enabled", true)
	await get_tree().process_frame


func _test_interior_generator_seeds() -> void:
	var tileset: TileSet = _floor_0.ground_layer.tile_set
	var rect := Rect2i(1, 1, 9, 7)
	var door_cells: Array[Vector2i] = []
	for i in range(SEEDS.size()):
		var level := _make_fixture(rect, Vector2(1000.0 * float(i + 1), 0.0), tileset)
		var grid := EdgeGrid.new()
		# The compatibility adapter supplies only the fixture's outer legacy shell.
		LegacyWallAdapter.convert(level.walls_layer, grid, 0, [level.roof_layer])
		var interior := Rect2i(rect.position + Vector2i.ONE, rect.size - Vector2i(2, 2))
		InteriorGenerator.populate_floor(level, interior, InteriorGenerator.BuildingType.RESIDENTIAL, [], SEEDS[i], grid)
		var walls: Dictionary = _wall_cells_in_rect(level.walls_layer, rect)
		var expected: Dictionary = _oracle_from_legacy_footprint(walls, rect, true)
		var actual: Dictionary = _actual_wall_edges(grid, rect)
		var door_cell: Vector2i = _single_door_cell(level)
		door_cells.append(door_cell)
		print("[K1.3a-ter] INTERIOR seed=", SEEDS[i], " footprint=", rect, " wall_tiles=", walls.size(), " door=", door_cell, " direct_edges=", _counts(actual))
		_check(walls.size() == 32, "InteriorGenerator seed %d crea perímetro y un tabique con un hueco" % SEEDS[i])
		_check(_same_set(actual, expected), "InteriorGenerator escribe aristas directas coincidentes con el oráculo seed %d" % SEEDS[i])
		LegacyWallAdapter.convert(level.walls_layer, grid, 0, [level.roof_layer])
		_check(_same_set(_actual_wall_edges(grid, rect), expected), "El adaptador de compatibilidad no duplica ni altera seed %d" % SEEDS[i])
		_check(_oracle_rejects_missing_edge(actual, expected), "Mutación de una arista detectada por oráculo de seed %d" % SEEDS[i])
		_check((_grid_door_edge(level, grid, door_cell) & EdgeGrid.DOOR_W) != 0, "La puerta del tabique usa una arista W en seed %d" % SEEDS[i])
	_check(door_cells[0] != door_cells[1] and door_cells[1] != door_cells[2] and door_cells[0] != door_cells[2], "Las tres semillas distintas producen huecos de tabique distintos")


func _make_fixture(rect: Rect2i, world_position: Vector2, tileset: TileSet) -> FloorLevel:
	var level := FloorLevel.new(0)
	level.position = world_position
	level.setup_layers(tileset if tileset != null else _floor_0.ground_layer.tile_set, null)
	add_child(level)
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			level.ground_layer.set_cell(cell, IsoTileSetFactory.SOURCE_ARCH, IsoTileSetFactory.TILE_WOOD_FLOOR)
			level.roof_layer.set_cell(cell, IsoTileSetFactory.SOURCE_ARCH, IsoTileSetFactory.TILE_ROOF)
			if x == rect.position.x or x == rect.end.x - 1 or y == rect.position.y or y == rect.end.y - 1:
				level.walls_layer.set_cell(cell, IsoTileSetFactory.SOURCE_EXTERIOR, IsoTileSetFactory.TILE_WALL)
	return level


func _wall_cells_in_rect(layer: TileMapLayer, rect: Rect2i) -> Dictionary:
	var result: Dictionary = {}
	for cell: Vector2i in layer.get_used_cells():
		if rect.has_point(cell):
			result[cell] = true
	return result


func _cells_in_rect(layer: TileMapLayer, rect: Rect2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for cell: Vector2i in layer.get_used_cells():
		if rect.has_point(cell):
			result.append(cell)
	return result


func _oracle_from_legacy_footprint(walls: Dictionary, rect: Rect2i, vertical_partition: bool) -> Dictionary:
	var expected: Dictionary = {}
	for value: Variant in walls.keys():
		var cell: Vector2i = value as Vector2i
		var on_boundary: bool = false
		if cell.y == rect.position.y:
			expected[_edge_key("N", cell)] = true
			on_boundary = true
		if cell.y == rect.end.y - 1:
			expected[_edge_key("N", cell + Vector2i(0, 1))] = true
			on_boundary = true
		if cell.x == rect.position.x:
			expected[_edge_key("W", cell)] = true
			on_boundary = true
		if cell.x == rect.end.x - 1:
			expected[_edge_key("W", cell + Vector2i(1, 0))] = true
			on_boundary = true
		if vertical_partition and not on_boundary:
			expected[_edge_key("W", cell)] = true
	return expected


func _actual_wall_edges(grid: EdgeGrid, rect: Rect2i) -> Dictionary:
	var actual: Dictionary = {}
	for y in range(rect.position.y - 1, rect.end.y + 1):
		for x in range(rect.position.x - 1, rect.end.x + 1):
			var mask: int = grid.get_edges(x, y, 0)
			if (mask & EdgeGrid.WALL_N) != 0:
				actual[_edge_key("N", Vector2i(x, y))] = true
			if (mask & EdgeGrid.WALL_W) != 0:
				actual[_edge_key("W", Vector2i(x, y))] = true
	return actual


func _edge_key(axis: String, cell: Vector2i) -> String:
	return "%s:%d,%d" % [axis, cell.x, cell.y]


func _same_set(left: Dictionary, right: Dictionary) -> bool:
	if left.size() != right.size():
		return false
	for key: Variant in left.keys():
		if not right.has(key):
			return false
	return true


func _oracle_rejects_missing_edge(actual: Dictionary, expected: Dictionary) -> bool:
	if expected.is_empty():
		return false
	var mutated: Dictionary = actual.duplicate()
	mutated.erase(expected.keys()[0])
	return not _same_set(mutated, expected)


func _counts(edges: Dictionary) -> Dictionary:
	var result := {"N": 0, "W": 0}
	for key: String in edges.keys():
		result[key.substr(0, 1)] = int(result[key.substr(0, 1)]) + 1
	return result


func _find_opening(level: FloorLevel, type: Variant, expected_cell: Vector2i) -> Node:
	for child: Node in level.y_sort_root.get_children():
		if not is_instance_of(child, type):
			continue
		var cell: Vector2i = level.ground_layer.local_to_map(level.ground_layer.to_local((child as Node2D).global_position))
		if cell == expected_cell:
			return child
	return null


func _single_door_cell(level: FloorLevel) -> Vector2i:
	var doors: Array[Vector2i] = []
	for child: Node in level.y_sort_root.get_children():
		if child is DoorInteractable:
			doors.append(level.ground_layer.local_to_map(level.ground_layer.to_local((child as Node2D).global_position)))
	if doors.size() != 1:
		return Vector2i(-999, -999)
	return doors[0]


func _grid_door_edge(level: FloorLevel, grid: EdgeGrid, cell: Vector2i) -> int:
	var edge_cell := cell
	if level.get_node_or_null("YSortRoot") != null:
		for child: Node in level.y_sort_root.get_children():
			if child is DoorInteractable and (child as DoorInteractable).wall_side == Interactable.WallSide.WEST:
				edge_cell = cell
	return grid.get_edges(edge_cell.x, edge_cell.y, 0)


func _clone_grid(source: EdgeGrid) -> EdgeGrid:
	var result := EdgeGrid.new()
	result.deserialize(source.serialize())
	return result


func _can_escape(grid: EdgeGrid, rect: Rect2i, start: Vector2i) -> bool:
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for direction: Vector2i in dirs:
			var next := cell + direction
			if grid.is_blocked(cell.x, cell.y, next.x, next.y):
				continue
			if not rect.has_point(next):
				return true
			if visited.has(next):
				continue
			visited[next] = true
			queue.append(next)
	return false


func _is_symmetric(grid: EdgeGrid, rect: Rect2i, mutate_east: bool) -> bool:
	for y in range(rect.position.y - 1, rect.end.y + 1):
		for x in range(rect.position.x - 1, rect.end.x + 1):
			for direction: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var next := Vector2i(x, y) + direction
				var forward: bool = _mutated_blocked(grid, Vector2i(x, y), next, mutate_east)
				var reverse: bool = _mutated_blocked(grid, next, Vector2i(x, y), mutate_east)
				if forward != reverse:
					return false
	return true


func _mutated_blocked(grid: EdgeGrid, from: Vector2i, to: Vector2i, mutate_east: bool) -> bool:
	if mutate_east and to.x == from.x + 1 and to.y == from.y:
		return false
	return grid.is_blocked(from.x, from.y, to.x, to.y)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)
	print("[K1.3a-ter] ", "PASS: " if condition else "FAIL: ", message)
