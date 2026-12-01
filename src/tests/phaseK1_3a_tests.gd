extends Node
## Headless test suite for K1.3a (EdgeGrid adapter + debug overlay).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_adapter_loads()
	_test_edge_grid_not_null()
	_test_debug_overlay_loads()

	print("[TESTS K1.3a] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_adapter_loads() -> void:
	var s: GDScript = load("res://scripts/world/legacy_wall_adapter.gd") as GDScript
	_check(s != null, "LegacyWallAdapter script se carga")


func _test_edge_grid_not_null() -> void:
	var g: EdgeGrid = EdgeGrid.new()
	LegacyWallAdapter.convert(null, g, 0)
	_check(g != null, "convert con null no crashea")


func _test_debug_overlay_loads() -> void:
	var s: GDScript = load("res://scripts/world/debug_edge_overlay.gd") as GDScript
	_check(s != null, "DebugEdgeOverlay script se carga")