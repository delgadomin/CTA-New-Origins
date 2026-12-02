extends Node
## Procedural wall texture, edge render toggle, and floor-height checks.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/test_world.tscn")
const WALL_TEXTURE_FACTORY = preload("res://scripts/render/wall_texture_factory.gd")

var _passes: int = 0
var _failures: int = 0
var _world: Node2D


func _ready() -> void:
	_test_wall_textures()
	await _test_world_renderer_and_floor_height()
	print("[TESTS K1.3b] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _test_wall_textures() -> void:
	var straight: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.STRAIGHT,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786543
	)
	_check(straight.get_width() == 128 and straight.get_height() == 256, "Pieza de muro mide 128×256")
	var half: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.HALF_WALL,
		WALL_TEXTURE_FACTORY.Side.WEST,
		Color("#81766b"),
		786544
	)
	var half_image: Image = half.get_image()
	_check(half_image.get_pixel(32, 20).a == 0.0 and half_image.get_pixel(32, 180).a > 0.9, "Medio muro deja libre la mitad superior")
	var closed: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.DOOR_CLOSED,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786545
	)
	var opened: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.DOOR_OPEN,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786546
	)
	_check(closed.get_image().get_pixel(50, 200) != opened.get_image().get_pixel(50, 200), "Puertas abierta y cerrada tienen texturas distintas")
	var window: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.WINDOW,
		WALL_TEXTURE_FACTORY.Side.WEST,
		Color("#81766b"),
		786547
	)
	var corner: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.CORNER,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786548
	)
	_check(window.get_width() == 128 and corner.get_height() == 256, "Ventana y esquina salen de la fábrica")
	var cached: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.STRAIGHT,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786543
	)
	_check(TextureCache.last_load_from_cache and cached.get_image().get_data() == straight.get_image().get_data(), "La segunda solicitud reutiliza la caché")
	var changed_seed: ImageTexture = WALL_TEXTURE_FACTORY.create_piece(
		WALL_TEXTURE_FACTORY.PieceKind.STRAIGHT,
		WALL_TEXTURE_FACTORY.Side.NORTH,
		Color("#81766b"),
		786549
	)
	_check(changed_seed.get_image().get_data() != straight.get_image().get_data(), "La semilla cambia el arte y su clave de caché")


func _test_world_renderer_and_floor_height() -> void:
	_world = WORLD_SCENE.instantiate() as Node2D
	add_child(_world)
	for frame in range(900):
		if _world.has_method("get_player") and _world.get_player() != null:
			break
		await get_tree().process_frame
	var renderers: Array = _world.get("_wall_edge_renderers")
	_check(renderers.size() == 2, "Se prepara un renderizador por planta")
	var edge_count: int = 0
	for i in range(renderers.size()):
		var renderer: RefCounted = renderers[i]
		var level: FloorLevel = _world.get("_floor_%d" % i) as FloorLevel
		edge_count += int(renderer.call("get_edge_piece_count"))
		var north_layer: Node2D = level.y_sort_root.get_node("WallsN") as Node2D
		var west_layer: Node2D = level.y_sort_root.get_node("WallsW") as Node2D
		var north_piece: Polygon2D = _find_group_child(north_layer, "WallsN")
		var west_piece: Polygon2D = _find_group_child(west_layer, "WallsW")
		_check(level.y_sort_root.y_sort_enabled and north_layer.y_sort_enabled and west_layer.y_sort_enabled and north_piece != null and west_piece != null, "Capas WallsN y WallsW ordenan cada pieza por Y")
		_check(north_piece != null and north_piece.get_meta("tile_texture_origin") == Vector2i(64, -96) and north_piece.get_meta("tile_y_sort_origin") == -16, "WallsN conserva orígenes de textura y orden por tile")
		_check(west_piece != null and west_piece.get_meta("tile_texture_origin") == Vector2i(0, -96) and west_piece.get_meta("tile_y_sort_origin") == -16, "WallsW conserva orígenes de textura y orden por tile")
	_check(edge_count > 0, "EdgeGrid produce piezas visibles de arista")
	var floor_0_for_toggle: FloorLevel = _world.get("_floor_0") as FloorLevel
	_check(_world.call("get_wall_rendering_mode") == "aristas", "El modo de aristas (altura 192 px) arranca por defecto")
	_check(not floor_0_for_toggle.walls_layer.visible, "El modo aristas oculta las losetas legacy")
	await _send_key(KEY_7)
	_check(_world.call("get_wall_rendering_mode") == "legacy", "La tecla 7 permite comparar con el modo legacy")
	_check(floor_0_for_toggle.walls_layer.visible, "El modo legacy vuelve a mostrar las losetas")
	_check(get_viewport().get_camera_2d() != null and floor_0_for_toggle.ground_layer.get_used_cells().size() > 0, "KEY_7 mantiene cámara y suelo activos")
	var floor_1: FloorLevel = _world.get("_floor_1") as FloorLevel
	_check(is_equal_approx(floor_1.position.y, -IsoConfig.LEVEL_HEIGHT_PX), "La planta superior usa LEVEL_HEIGHT_PX=192")
	_check(is_equal_approx(FloorLevel.FLOOR_HEIGHT_PX, IsoConfig.LEVEL_HEIGHT_PX), "FloorLevel e IsoConfig comparten la misma altura")
	var player: PlayerController = _world.get_player()
	var source_position: Vector2 = player.global_position
	var manager: FloorManager = _world.get_node("FloorManager") as FloorManager
	manager.switch_player_to_floor(1, source_position)
	_check(is_equal_approx(player.global_position.y, source_position.y - IsoConfig.LEVEL_HEIGHT_PX), "Subir escaleras aplica una altura completa")
	var upstairs_position: Vector2 = player.global_position
	manager.switch_player_to_floor(0, upstairs_position)
	_check(is_equal_approx(player.global_position.y, source_position.y), "Bajar escaleras revierte la altura")
	await _send_key(KEY_7)
	_check(_world.call("get_wall_rendering_mode") == "aristas" and not floor_0_for_toggle.walls_layer.visible, "KEY_7 vuelve al modo aristas")
	_check(get_viewport().get_camera_2d() != null and floor_0_for_toggle.ground_layer.get_used_cells().size() > 0, "Volver a aristas no deja la escena en negro")


func _find_group_child(parent: Node, group_name: String) -> Polygon2D:
	for child: Node in parent.get_children():
		if child is Polygon2D and child.is_in_group(group_name):
			return child as Polygon2D
	return null


func _send_key(key: Key) -> void:
	var pressed: InputEventKey = InputEventKey.new()
	pressed.physical_keycode = key
	pressed.pressed = true
	Input.parse_input_event(pressed)
	await get_tree().process_frame
	var released: InputEventKey = InputEventKey.new()
	released.physical_keycode = key
	released.pressed = false
	Input.parse_input_event(released)
	await get_tree().process_frame


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)
	print("[K1.3b] ", "PASS: " if condition else "FAIL: ", message)
