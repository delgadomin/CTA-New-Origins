extends Node
## Headless test suite for Phase C (edge grid).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_edge_grid_basic()
	_test_is_blocked()
	_test_serialization()

	print("[TESTS PC] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_edge_grid_basic() -> void:
	var g: EdgeGrid = EdgeGrid.new()
	g.add_edge(0, 0, 0, EdgeGrid.WALL_N)
	_check(g.has_wall_north(0, 0, 0), "Pared norte se agrega")
	g.remove_edge(0, 0, 0, EdgeGrid.WALL_N)
	_check(not g.has_wall_north(0, 0, 0), "Pared norte se quita")
	g.add_edge(1, 1, 0, EdgeGrid.DOOR_N)
	_check(g.has_door_north(1, 1, 0), "Puerta norte se agrega")


func _test_is_blocked() -> void:
	var g: EdgeGrid = EdgeGrid.new()
	# Wall north of (0,0) blocks moving from (0,0) to (0,-1).
	g.add_edge(0, 0, 0, EdgeGrid.WALL_N)
	_check(g.is_blocked(0, 0, 0, -1, 0), "Pared norte bloquea movimiento norte")
	_check(not g.is_blocked(0, 0, 0, 1, 0), "Sin pared, movimiento sur libre")
	# Door on north wall blocks passage when closed (default).
	g.add_edge(2, 2, 0, EdgeGrid.DOOR_N)
	_check(g.is_blocked(2, 2, 2, 1, 0), "Puerta cerrada bloquea paso")


func _test_serialization() -> void:
	var g: EdgeGrid = EdgeGrid.new()
	g.add_edge(3, 4, 0, EdgeGrid.WALL_N | EdgeGrid.WALL_W)
	var data: Dictionary = g.serialize()
	var g2: EdgeGrid = EdgeGrid.new()
	g2.deserialize(data)
	_check(g2.has_wall_north(3, 4, 0), "Pared norte se serializa")
	_check(g2.has_wall_west(3, 4, 0), "Pared oeste se serializa")