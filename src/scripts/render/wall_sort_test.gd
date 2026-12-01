extends Node2D
## Interactive visual check for front/behind ordering around edge walls.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/test_world.tscn")
const POSITION_NAMES: Array[String] = ["Norte", "Sur", "Este", "Oeste"]
const POSITION_CELLS: Array[Vector2i] = [
	Vector2i(3, -6),
	Vector2i(3, -4),
	Vector2i(7, -3),
	Vector2i(0, -3),
]

var _world: Node2D
var _player: PlayerController
var _position_label: Label
var _position_index: int = 0


func _ready() -> void:
	_world = WORLD_SCENE.instantiate() as Node2D
	add_child(_world)
	for frame in range(900):
		if _world.has_method("get_player") and _world.get_player() != null:
			break
		await get_tree().process_frame
	_player = _world.get_player() as PlayerController
	_world.call("set_edge_walls_enabled", true)
	var canvas: CanvasLayer = CanvasLayer.new()
	add_child(canvas)
	_position_label = Label.new()
	_position_label.position = Vector2(16.0, 170.0)
	_position_label.add_theme_color_override("font_color", Color.WHITE)
	_position_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_position_label.add_theme_constant_override("shadow_offset_x", 2)
	_position_label.add_theme_constant_override("shadow_offset_y", 2)
	canvas.add_child(_position_label)
	var requested_position: int = int(OS.get_environment("SORT_POSITION"))
	_move_player_to_position(clampi(requested_position, 0, POSITION_CELLS.size() - 1))


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.physical_keycode:
		KEY_1:
			_move_player_to_position(0)
		KEY_2:
			_move_player_to_position(1)
		KEY_3:
			_move_player_to_position(2)
		KEY_4:
			_move_player_to_position(3)


func _move_player_to_position(index: int) -> void:
	_position_index = clampi(index, 0, POSITION_CELLS.size() - 1)
	var floor_level: FloorLevel = _world.get("_floor_0") as FloorLevel
	_player.global_position = floor_level.ground_layer.to_global(
		floor_level.ground_layer.map_to_local(POSITION_CELLS[_position_index])
	)
	if _position_label != null:
		_position_label.text = "K1.3b — profundidad de muros\n" \
			+ "Posición %d: jugador al %s  (1 Norte · 2 Sur · 3 Este · 4 Oeste)\n" % [_position_index + 1, POSITION_NAMES[_position_index]] \
			+ "Pulsa 7 para alternar aristas/legacy. Captura cada posición y observa solapamiento."
	print("[SortTest] posición=", POSITION_NAMES[_position_index], " tile=", POSITION_CELLS[_position_index])
