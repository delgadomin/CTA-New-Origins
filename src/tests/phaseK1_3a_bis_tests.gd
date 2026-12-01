extends Node
## Headless test suite for K1.3a-bis (watertightness, edge counts).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	await _test_watertightness()

	print("[TESTS K1.3a-bis] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_watertightness() -> void:
	var tw_scene: PackedScene = load("res://scenes/world/test_world.tscn") as PackedScene
	_check(tw_scene != null, "TestWorld se carga")
	if tw_scene == null:
		return
	var tw: Node = tw_scene.instantiate()
	add_child(tw)
	await get_tree().process_frame
	await get_tree().process_frame

	# Access edge_grid via a property if exposed; otherwise skip.
	var grid: EdgeGrid = null
	if "_edge_grid" in tw and tw._edge_grid != null:
		grid = tw._edge_grid
	_check(grid != null, "EdgeGrid disponible en TestWorld")
	if grid == null:
		tw.queue_free()
		await get_tree().process_frame
		return

	# Find an interior cell of the house (approx center).
	var start: Vector2i = Vector2i(3, -3)
	# Flood fill with is_blocked, doors closed.
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [start]
	visited[start] = true
	var leaked: bool = false
	var leak_cell: Vector2i = Vector2i.ZERO
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		# Check if exterior: outside the house bounds.
		if c.x < 1 or c.x > 6 or c.y < -5 or c.y > -1:
			leaked = true
			leak_cell = c
			break
		var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		for d: Vector2i in dirs:
			var nx: int = c.x + d.x
			var ny: int = c.y + d.y
			var nc: Vector2i = Vector2i(nx, ny)
			if visited.has(nc):
				continue
			if grid.is_blocked(c.x, c.y, nx, ny, 0):
				continue
			visited[nc] = true
			queue.append(nc)
	_check(not leaked, "Con puertas cerradas no hay fuga (leak=%s)" % str(leak_cell))

	# Count edges by type.
	var counts: Dictionary = {"N": 0, "W": 0, "doorN": 0, "doorW": 0, "winN": 0, "winW": 0}
	for y in range(-6, 1):
		for x in range(0, 8):
			var m: int = grid.get_edges(x, y, 0)
			if m & EdgeGrid.WALL_N:
				counts["N"] += 1
			if m & EdgeGrid.WALL_W:
				counts["W"] += 1
			if m & EdgeGrid.DOOR_N:
				counts["doorN"] += 1
			if m & EdgeGrid.DOOR_W:
				counts["doorW"] += 1
			if m & EdgeGrid.WINDOW_N:
				counts["winN"] += 1
			if m & EdgeGrid.WINDOW_W:
				counts["winW"] += 1
	print("[K1.3a-bis] Edge counts (house area): ", counts)

	tw.queue_free()
	await get_tree().process_frame