extends Node
## K1.3e direct-edge generation and streamed map integration tests.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/test_world.tscn")

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	await _test_streamed_direct_edges()
	print("[TESTS K1.3e] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _test_streamed_direct_edges() -> void:
	var world := WORLD_SCENE.instantiate() as Node2D
	add_child(world)
	for _frame in range(900):
		if world.has_method("get_edge_grid") and world.get_edge_grid() != null:
			break
		await get_tree().process_frame
	var grid: EdgeGrid = world.get_edge_grid() as EdgeGrid
	var floor_zero: FloorLevel = world.get("_floor_0") as FloorLevel
	var streamer: ChunkStreamer = world.get_node("ChunkStreamer") as ChunkStreamer
	var pathfinder: EdgePathfinder = world.get_edge_pathfinder(0) as EdgePathfinder
	_check(grid != null and floor_zero != null and pathfinder != null, "TestWorld conecta K1.3e a la escena principal")
	world.set_edge_walls_enabled(true)
	await get_tree().physics_frame

	var temp_dir: String = ProjectSettings.globalize_path("user://k13e_stream_test")
	DirAccess.make_dir_recursive_absolute(temp_dir)
	var payload := {
		"tiles": {"0,0": "wall", "1,0": "wall"},
		"wall_edges": {"0,0": ["W"], "1,0": ["N"]},
	}
	var chunk_path: String = temp_dir.path_join("chunk_5_5.json")
	var file := FileAccess.open(chunk_path, FileAccess.WRITE)
	_check(file != null, "La prueba crea un chunk temporal fuera del repo")
	if file == null:
		world.queue_free()
		return
	file.store_string(JSON.stringify(payload))
	file.close()
	streamer.set("_chunks_dir", temp_dir)
	var chunk_coords := Vector2i(5, 5)
	grid.add_edge(161, 160, 0, EdgeGrid.WALL_N)
	streamer.call("_load_chunk", chunk_coords)
	await get_tree().physics_frame
	await get_tree().process_frame

	_check((grid.get_edges(160, 160) & EdgeGrid.WALL_W) != 0, "ChunkStreamer lee directamente la cara W del JSON")
	_check((grid.get_edges(161, 160) & EdgeGrid.WALL_N) != 0, "ChunkStreamer lee directamente la cara N del JSON")
	_check(grid.is_blocked(159, 160, 160, 160), "La cara W cargada bloquea paso simétrico")
	_check(floor_zero.y_sort_root.get_node("WallsW").has_node("WallsW_160_160"), "WallEdgeRenderer dibuja la arista cargada en streaming")
	_check(floor_zero.has_node("EdgeCollision_W_160_160"), "EdgeCollisionLayer crea la colisión del chunk cargado")
	_check(pathfinder.bounds.has_point(Vector2i(160, 160)), "AStar2D extiende sus límites al chunk cargado")
	var west_id: int = int(pathfinder.call("_id", Vector2i(159, 160)))
	var inside_id: int = int(pathfinder.call("_id", Vector2i(160, 160)))
	_check(west_id >= 0 and inside_id >= 0 and not pathfinder.astar.are_points_connected(west_id, inside_id), "AStar2D desconecta la cara W cargada en el chunk remoto")

	streamer.call("_unload_chunk", chunk_coords)
	await get_tree().physics_frame
	await get_tree().process_frame
	_check(grid.get_edges(160, 160) == 0, "Descargar el chunk retira su arista directa")
	_check((grid.get_edges(161, 160) & EdgeGrid.WALL_N) != 0, "Descargar el chunk conserva la arista manual superpuesta")
	_check(not floor_zero.y_sort_root.get_node("WallsW").has_node("WallsW_160_160"), "Renderer retira la arista del chunk descargado")
	_check(floor_zero.get_node_or_null("EdgeCollision_W_160_160") == null, "Colisión retira el collider del chunk descargado")
	grid.remove_edge(161, 160, 0, EdgeGrid.WALL_N)
	_check(not grid.is_blocked(159, 160, 160, 160), "Retirar la arista manual elimina el bloqueo tras la descarga")

	DirAccess.remove_absolute(chunk_path)
	DirAccess.remove_absolute(temp_dir)
	world.queue_free()
	await get_tree().process_frame


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
		print("PASS: ", message)
	else:
		_failures += 1
		push_error("FAIL: " + message)
