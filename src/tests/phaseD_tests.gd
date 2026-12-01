extends Node
## Headless test suite for Phase D (RoomGrid + cutaway).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_room_grid_exterior()
	_test_room_grid_interior()
	_test_room_grid_walls()
	_test_shader_loads()

	print("[TESTS PD] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_room_grid_exterior() -> void:
	# 5x5 all walkable -> all exterior.
	var walls: Array = []
	for y in range(5):
		var row: Array = []
		for x in range(5):
			row.append(false)
		walls.append(row)
	var rg: RoomGrid = RoomGrid.new(5, 5)
	rg.compute(walls)
	_check(rg.get_room(0, 0) == -1, "Esquina es exterior")
	_check(rg.get_room(2, 2) == -1, "Centro es exterior (sin paredes)")


func _test_room_grid_interior() -> void:
	# 7x7 with a 3x3 room in the center surrounded by walls.
	var walls: Array = []
	for y in range(7):
		var row: Array = []
		for x in range(7):
			row.append(false)
		walls.append(row)
	# Build walls around center room (cells 2..4, 2..4).
	for y in range(1, 6):
		walls[y][1] = true
		walls[y][5] = true
	for x in range(1, 6):
		walls[1][x] = true
		walls[5][x] = true
	var rg: RoomGrid = RoomGrid.new(7, 7)
	rg.compute(walls)
	_check(rg.is_interior_cell(3, 3), "Centro es interior")
	_check(rg.get_room(3, 3) >= 0, "Centro tiene room_id >= 0")
	_check(not rg.is_interior_cell(0, 0), "Esquina es exterior")


func _test_room_grid_walls() -> void:
	var walls: Array = []
	for y in range(3):
		var row: Array = []
		for x in range(3):
			row.append(true)
		walls.append(row)
	var rg: RoomGrid = RoomGrid.new(3, 3)
	rg.compute(walls)
	_check(rg.get_room(1, 1) == -3, "Celda pared tiene -3")


func _test_shader_loads() -> void:
	var sh: Shader = load("res://shaders/cutaway.gdshader") as Shader
	_check(sh != null, "Shader cutaway se carga")