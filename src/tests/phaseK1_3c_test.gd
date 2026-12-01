extends Node
## K1.3c: edge movement, pathfinding, visibility, and scene integration.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/test_world.tscn")
const WALL_TEXTURE_FACTORY = preload("res://scripts/render/wall_texture_factory.gd")

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_edge_semantics_and_mutations()
	_test_pathfinder_and_mutations()
	_test_edge_visibility_and_mutations()
	_test_field_of_view_and_mutations()
	await _test_main_world_integration()
	print("[TESTS K1.3c] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _test_edge_semantics_and_mutations() -> void:
	var grid := EdgeGrid.new()
	grid.add_edge(4, 5, 0, EdgeGrid.WALL_N)
	_check(grid.is_blocked(4, 4, 4, 5) and grid.is_blocked(4, 5, 4, 4), "Pared N bloquea movimiento simétrico")
	grid.remove_edge(4, 5, 0, EdgeGrid.WALL_N)
	grid.add_edge(4, 5, 0, EdgeGrid.DOOR_N)
	_check(grid.is_blocked(4, 4, 4, 5), "Puerta cerrada bloquea movimiento")
	grid.set_edge(4, 5, 0, EdgeGrid.DOOR_OPEN)
	_check(not grid.is_blocked(4, 4, 4, 5), "Puerta abierta permite movimiento")
	var door_open_result: bool = grid.is_blocked(4, 4, 4, 5)
	grid.set_edge(4, 5, 0, EdgeGrid.DOOR_OPEN, false)
	_check(_mutation_rejected(door_open_result, grid.is_blocked(4, 4, 4, 5), false), "Mutación de estado de puerta detectada")
	grid.remove_edge(4, 5, 0, EdgeGrid.DOOR_N)
	grid.add_edge(4, 5, 0, EdgeGrid.DOOR_N | EdgeGrid.DOOR_W)
	grid.set_edge(4, 5, 0, EdgeGrid.DOOR_OPEN_N)
	_check(not grid.is_blocked(4, 4, 4, 5) and grid.is_blocked(3, 5, 4, 5), "Estado abierto se limita a la cara N de su celda")
	grid.remove_edge(4, 5, 0, EdgeGrid.DOOR_N | EdgeGrid.DOOR_W | EdgeGrid.DOOR_OPEN_N)
	grid.add_edge(4, 5, 0, EdgeGrid.WINDOW_N)
	_check(grid.is_blocked(4, 4, 4, 5), "Ventana cerrada bloquea movimiento")
	grid.set_edge(4, 5, 0, EdgeGrid.WINDOW_OPEN)
	_check(not grid.is_blocked(4, 4, 4, 5), "Ventana abierta permite movimiento")
	var window_open_result: bool = grid.is_blocked(4, 4, 4, 5)
	grid.set_edge(4, 5, 0, EdgeGrid.WINDOW_OPEN, false)
	_check(_mutation_rejected(window_open_result, grid.is_blocked(4, 4, 4, 5), false), "Mutación de estado de ventana detectada")


func _test_pathfinder_and_mutations() -> void:
	var grid := EdgeGrid.new()
	grid.add_edge(2, 1, 0, EdgeGrid.DOOR_N)
	var pathfinder := EdgePathfinder.new()
	pathfinder.configure(grid, 0, Rect2i(2, 0, 1, 2))
	var closed_path: Array[Vector2i] = pathfinder.find_path(Vector2i(2, 0), Vector2i(2, 1))
	_check(closed_path.is_empty(), "AStar respeta la puerta cerrada en la arista")
	grid.set_edge(2, 1, 0, EdgeGrid.DOOR_OPEN)
	var open_path: Array[Vector2i] = pathfinder.find_path(Vector2i(2, 0), Vector2i(2, 1))
	_check(open_path == [Vector2i(2, 0), Vector2i(2, 1)], "AStar usa la puerta abierta tras reconstruir el bloque")
	_check(pathfinder.chunk_rebuild_count == 1 and pathfinder.last_rebuilt_chunk == Vector2i(0, 0), "Cambio de apertura reconstruye exactamente su bloque")
	_check(_path_is_cardinal(open_path), "Las rutas AStar no contienen diagonales")
	grid.set_edge(2, 1, 0, EdgeGrid.DOOR_OPEN, false)
	_check(pathfinder.find_path(Vector2i(2, 0), Vector2i(2, 1)).is_empty(), "Mutación de conexión abierta detectada por la ruta")
	pathfinder.dispose()


func _test_edge_visibility_and_mutations() -> void:
	var grid := EdgeGrid.new()
	var vision := VisionComponent.new()
	vision.configure_edge_grid(grid, null, 0)
	grid.add_edge(1, 1, 0, EdgeGrid.WALL_N)
	_check(not vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1)), "Muro bloquea visión por arista")
	grid.remove_edge(1, 1, 0, EdgeGrid.WALL_N)
	grid.add_edge(1, 1, 0, EdgeGrid.DOOR_N)
	_check(not vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1)), "Puerta cerrada bloquea visión")
	grid.set_edge(1, 1, 0, EdgeGrid.DOOR_OPEN)
	_check(vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1)), "Puerta abierta permite visión")
	grid.remove_edge(1, 1, 0, EdgeGrid.DOOR_N | EdgeGrid.DOOR_OPEN)
	grid.add_edge(1, 1, 0, EdgeGrid.WINDOW_N)
	_check(vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1)), "Ventana sin cortina permite visión")
	grid.set_edge(1, 1, 0, EdgeGrid.WINDOW_OPEN)
	grid.set_edge(1, 1, 0, EdgeGrid.CURTAIN_CLOSED)
	var curtained_visible: bool = vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1))
	_check(not curtained_visible, "Cortina cerrada bloquea visión")
	grid.set_edge(1, 1, 0, EdgeGrid.CURTAIN_CLOSED, false)
	var mutated_visible: bool = vision.has_edge_line_of_sight(Vector2i(1, 0), Vector2i(1, 1))
	_check(_mutation_rejected(curtained_visible, mutated_visible, false), "Mutación de cortina detectada por la línea de visión")
	grid.set_edge(1, 1, 0, EdgeGrid.CURTAIN_CLOSED)
	_check(not grid.is_blocked(1, 0, 1, 1), "La cortina no altera el bloqueo de paso")
	vision.configure_edge_grid(null, null, 0)
	vision.free()


func _test_field_of_view_and_mutations() -> void:
	var grid := EdgeGrid.new()
	var fov := FieldOfView.new()
	grid.add_edge(1, 1, 0, EdgeGrid.WALL_N)
	fov.compute(grid, 1, 0, 3)
	_check(fov.is_visible(1, 0), "FOV incluye la celda de origen")
	_check(not fov.is_visible(1, 1), "FOV aplica blocks_sight en la arista del muro")
	_check(not fov.is_visible(1, 2), "FOV no ve a través del muro")
	grid.remove_edge(1, 1, 0, EdgeGrid.WALL_N)
	grid.add_edge(-3, -2, 0, EdgeGrid.CURTAIN_CLOSED_N | EdgeGrid.WINDOW_N)
	fov.compute(grid, -3, -3, 3)
	_check(not fov.is_visible(-3, -2), "FOV admite coordenadas negativas y ve la cortina cerrada")
	var curtained_result: bool = fov.is_visible(-3, -2)
	grid.set_edge(-3, -2, 0, EdgeGrid.CURTAIN_CLOSED_N, false)
	fov.compute(grid, -3, -3, 3)
	_check(_mutation_rejected(curtained_result, fov.is_visible(-3, -2), false), "Mutación de blocks_sight cambia el resultado del FOV")


func _test_main_world_integration() -> void:
	var world: Node2D = WORLD_SCENE.instantiate() as Node2D
	add_child(world)
	for _frame in range(900):
		if world.has_method("get_edge_grid") and world.get_edge_grid() != null:
			break
		await get_tree().process_frame
	var grid: EdgeGrid = world.get_edge_grid() as EdgeGrid
	var pathfinder: EdgePathfinder = world.get_edge_pathfinder(0) as EdgePathfinder
	var floor_zero: FloorLevel = world.get("_floor_0") as FloorLevel
	var collisions: Array = world.get("_edge_collision_layers")
	_check(grid != null and pathfinder != null and floor_zero != null, "TestWorld conecta EdgeGrid y AStar2D")
	_check(collisions.size() == 2 and int(collisions[0].call("get_collider_count")) > 0, "TestWorld genera colisiones finas por arista")
	world.set_edge_walls_enabled(true)
	await get_tree().physics_frame
	_check(not floor_zero.walls_layer.collision_enabled and collisions[0].call("is_enabled"), "Modo aristas desactiva colisión legacy y activa aristas")
	var collision_result: bool = _has_edge_collision_at_house_corner(world, floor_zero)
	_check(collision_result, "Una arista activa responde a consulta física en su posición")
	collisions[0].call("set_enabled", false)
	await get_tree().physics_frame
	var mutated_collision: bool = _has_edge_collision_at_house_corner(world, floor_zero)
	_check(_mutation_rejected(collision_result, mutated_collision, true), "Mutación de colisión desactivada detectada por la consulta física")
	collisions[0].call("set_enabled", true)
	await get_tree().physics_frame
	world.set_edge_walls_enabled(false)
	await get_tree().physics_frame
	_check(floor_zero.walls_layer.collision_enabled and not collisions[0].call("is_enabled"), "Modo legacy restaura colisión de casillas")
	var door: DoorInteractable = _find_interactable(floor_zero.y_sort_root, true) as DoorInteractable
	var window: WindowInteractable = _find_interactable(floor_zero.y_sort_root, false) as WindowInteractable
	var vision: VisionComponent = (world.get("_player") as Node).get_node("VisionComponent") as VisionComponent
	_check(door != null and door.edge_grid == grid and door.edge_cell == Vector2i(3, 0) and door.edge_opening_flag == EdgeGrid.DOOR_N, "Puerta de casa conserva celda y cara norte de arista")
	_check(window != null and window.edge_grid == grid and window.edge_cell == Vector2i(5, 0) and window.edge_opening_flag == EdgeGrid.WINDOW_N, "Ventana de casa conserva celda y cara norte de arista")
	var door_piece: Polygon2D = floor_zero.y_sort_root.get_node("WallsN/WallsN_3_0") as Polygon2D
	_check(door_piece != null and int(door_piece.get_meta("piece_kind")) == WALL_TEXTURE_FACTORY.PieceKind.DOOR_CLOSED, "La escena dibuja la puerta EdgeGrid cerrada")
	_check(vision._edge_grid == grid and not vision.has_edge_line_of_sight(Vector2i(3, -1), Vector2i(3, 0)), "VisionComponent principal consulta EdgeGrid ante una puerta cerrada")
	if door != null:
		var rebuild_before: int = pathfinder.chunk_rebuild_count
		var closed_route: Array[Vector2i] = pathfinder.find_path(Vector2i(3, -1), Vector2i(3, 0))
		_check(closed_route.is_empty(), "El perímetro del edificio impide el paso mientras la puerta está cerrada")
		var player: PlayerController = world.get("_player") as PlayerController
		player.global_position = door.global_position
		await get_tree().physics_frame
		_check(player.get_closest_interactable() == door, "El jugador reconoce la puerta al alcance de interacción")
		await _send_key(KEY_E)
		_check(grid.is_door_open(3, 0) and not grid.is_blocked(3, -1, 3, 0), "E actualiza EdgeGrid y abre el paso de la puerta")
		door_piece = floor_zero.y_sort_root.get_node("WallsN/WallsN_3_0") as Polygon2D
		_check(door_piece != null and int(door_piece.get_meta("piece_kind")) == WALL_TEXTURE_FACTORY.PieceKind.DOOR_OPEN, "El renderer actualiza la pieza de puerta al abrirla")
		_check(vision.has_edge_line_of_sight(Vector2i(3, -1), Vector2i(3, 0)), "VisionComponent ve a través de la puerta abierta")
		_check(pathfinder.chunk_rebuild_count > rebuild_before, "AStar recibe el cambio de la puerta del mundo")
		_check(not pathfinder.find_path(Vector2i(3, -1), Vector2i(3, 0)).is_empty(), "AStar encuentra paso por la puerta abierta del edificio")
		await _send_key(KEY_E)
		door_piece = floor_zero.y_sort_root.get_node("WallsN/WallsN_3_0") as Polygon2D
		_check(door_piece != null and int(door_piece.get_meta("piece_kind")) == WALL_TEXTURE_FACTORY.PieceKind.DOOR_CLOSED, "El renderer actualiza la pieza de puerta al cerrarla")
	if window != null:
		var player: PlayerController = world.get("_player") as PlayerController
		player.global_position = window.global_position
		player._on_interactable_entered(window)
		await get_tree().physics_frame
		_check(player.get_closest_interactable() == window, "El manejador de entrada registra la ventana para E/C")
		await _send_key(KEY_C)
		_check((grid.get_edges(5, 0) & EdgeGrid.CURTAIN_CLOSED_N) != 0, "C actualiza estado de cortina en EdgeGrid")
		_check(not vision.has_edge_line_of_sight(Vector2i(5, -1), Vector2i(5, 0)), "VisionComponent oculta línea de visión tras cortina cerrada")
		await _send_key(KEY_C)
		_check(vision.has_edge_line_of_sight(Vector2i(5, -1), Vector2i(5, 0)), "Ventana sin cortina deja pasar línea de visión")
		await _send_key(KEY_E)
		_check((grid.get_edges(5, 0) & EdgeGrid.WINDOW_OPEN_N) != 0, "E actualiza estado de ventana en EdgeGrid")
		await _send_key(KEY_E)
	world.queue_free()
	await get_tree().process_frame


func _find_interactable(parent: Node, find_door: bool) -> Node:
	for child: Node in parent.get_children():
		if find_door and child is DoorInteractable:
			return child
		if not find_door and child is WindowInteractable:
			return child
	return null


func _path_is_cardinal(path: Array[Vector2i]) -> bool:
	for i in range(1, path.size()):
		if absi(path[i].x - path[i - 1].x) + absi(path[i].y - path[i - 1].y) != 1:
			return false
	return true


func _has_edge_collision_at_house_corner(world: Node2D, floor_level: FloorLevel) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	var cell_center: Vector2 = floor_level.ground_layer.map_to_local(Vector2i(1, -5))
	query.position = floor_level.to_global(cell_center + Vector2(32.0, -16.0))
	query.collision_mask = 1
	query.collide_with_bodies = true
	for hit: Dictionary in world.get_world_2d().direct_space_state.intersect_point(query, 16):
		var collider: Object = hit.get("collider")
		if collider is StaticBody2D and String((collider as Node).name).begins_with("EdgeCollision_"):
			return true
	return false


func _send_key(key: Key) -> void:
	var pressed := InputEventKey.new()
	pressed.physical_keycode = key
	pressed.pressed = true
	Input.parse_input_event(pressed)
	await get_tree().process_frame
	var released := InputEventKey.new()
	released.physical_keycode = key
	released.pressed = false
	Input.parse_input_event(released)
	await get_tree().process_frame


func _mutation_rejected(actual: bool, mutated: bool, expected: bool) -> bool:
	return actual == expected and mutated != expected


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
		print("PASS: ", message)
	else:
		_failures += 1
		push_error("FAIL: " + message)
