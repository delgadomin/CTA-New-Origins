class_name FloorLevel
extends Node2D
## Represents a single vertical building/world floor (Z-level).
##
## Isolates TileMapLayer collisions, Y-sorting, wall cutaway shader, and
## interactables per floor, while hiding floors above the player.

const FLOOR_HEIGHT_PX: float = IsoConfig.LEVEL_HEIGHT_PX

@export var floor_index: int = 0

var ground_layer: TileMapLayer
var y_sort_root: Node2D
var walls_layer: TileMapLayer
var roof_layer: TileMapLayer
var room_grid: RoomGrid
var edge_collision_mode: bool = false
var _is_active_floor: bool = false
var room_grid_bounds: Rect2i = Rect2i()

var _wall_shader_mat: ShaderMaterial


func _init(p_floor_index: int = 0) -> void:
	floor_index = p_floor_index


func setup_layers(tileset: TileSet, cutaway_shader: Shader) -> void:
	StartupProfiler.mark("floor_%d_setup_start" % floor_index)
	name = "Floor_%d" % floor_index
	position.y = -float(floor_index) * FLOOR_HEIGHT_PX

	ground_layer = TileMapLayer.new()
	ground_layer.name = "GroundLayer"
	ground_layer.tile_set = tileset
	ground_layer.z_index = -1
	var macro_shader: Shader = load("res://shaders/ground_macro.gdshader") as Shader
	if macro_shader != null and VisualDebug.macro_enabled:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = macro_shader
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.frequency = 0.02
		var noise_tex: NoiseTexture2D = NoiseTexture2D.new()
		noise_tex.noise = noise
		noise_tex.seamless = true
		noise_tex.width = 256
		noise_tex.height = 256
		mat.set_shader_parameter("macro_noise", noise_tex)
		mat.set_shader_parameter("macro_strength", 0.08)
		ground_layer.material = mat
	add_child(ground_layer)

	y_sort_root = Node2D.new()
	y_sort_root.name = "YSortRoot"
	y_sort_root.y_sort_enabled = true
	add_child(y_sort_root)

	walls_layer = TileMapLayer.new()
	walls_layer.name = "WallsLayer"
	walls_layer.tile_set = tileset
	walls_layer.y_sort_enabled = true
	if cutaway_shader != null:
		_wall_shader_mat = ShaderMaterial.new()
		_wall_shader_mat.shader = cutaway_shader
		walls_layer.material = _wall_shader_mat
	y_sort_root.add_child(walls_layer)

	roof_layer = TileMapLayer.new()
	roof_layer.name = "RoofLayer"
	roof_layer.tile_set = tileset
	roof_layer.z_index = 10
	add_child(roof_layer)


func set_active_floor(active_floor: int) -> void:
	var is_current: bool = (floor_index == active_floor)
	_is_active_floor = is_current
	visible = true
	var floor_contents_visible: bool = floor_index <= active_floor
	var show_roof: bool = floor_index >= active_floor
	var floor_tint: Color = Color.WHITE if is_current else Color(0.55, 0.58, 0.65, 1.0)
	if ground_layer != null:
		ground_layer.visible = floor_contents_visible
		ground_layer.modulate = floor_tint
	if y_sort_root != null:
		y_sort_root.visible = floor_contents_visible
		y_sort_root.modulate = floor_tint
	if roof_layer != null:
		roof_layer.visible = show_roof
		roof_layer.modulate = Color.WHITE

	if walls_layer != null:
		walls_layer.collision_enabled = is_current and not edge_collision_mode
	if _wall_shader_mat != null:
		_wall_shader_mat.set_shader_parameter("cutaway_enabled", is_current)

	if y_sort_root != null:
		for child: Node in y_sort_root.get_children():
			if child is Interactable:
				child.set_floor_active(is_current)
	StartupProfiler.mark("floor_%d_setup_done" % floor_index)


func set_edge_collision_mode(enabled: bool) -> void:
	edge_collision_mode = enabled
	if walls_layer != null:
		walls_layer.collision_enabled = _is_active_floor and not enabled
	if y_sort_root != null:
		for child: Node in y_sort_root.get_children():
			if child is Interactable and child.has_method("set_edge_collision_mode"):
				child.call("set_edge_collision_mode", enabled)


func update_player_cutaway(player_world_pos: Vector2) -> void:
	if _wall_shader_mat != null:
		_wall_shader_mat.set_shader_parameter("player_world_pos", player_world_pos)


func rebuild_room_grid(edge_grid: EdgeGrid, bounds: Rect2i = Rect2i()) -> void:
	if ground_layer == null:
		return
	StartupProfiler.mark("room_grid_floor_%d_start" % floor_index)
	room_grid_bounds = bounds if bounds.size != Vector2i.ZERO else ground_layer.get_used_rect().grow(2)
	room_grid = RoomGrid.new()
	room_grid.compute_from_edge_grid(edge_grid, room_grid_bounds, floor_index)
	StartupProfiler.mark("room_grid_floor_%d_ready" % floor_index)


func is_interior_world_pos(world_pos: Vector2) -> bool:
	if room_grid == null or ground_layer == null:
		return false
	var local_cell: Vector2i = ground_layer.local_to_map(ground_layer.to_local(world_pos))
	return room_grid.is_interior_world_cell(local_cell)


func get_wall_cutaway_material() -> ShaderMaterial:
	return _wall_shader_mat


func set_macro_enabled(enabled: bool) -> void:
	if ground_layer == null:
		return
	if enabled:
		var macro_shader: Shader = load("res://shaders/ground_macro.gdshader") as Shader
		if macro_shader != null:
			var mat: ShaderMaterial = ShaderMaterial.new()
			mat.shader = macro_shader
			var noise: FastNoiseLite = FastNoiseLite.new()
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
			noise.frequency = 0.02
			var noise_tex: NoiseTexture2D = NoiseTexture2D.new()
			noise_tex.noise = noise
			noise_tex.seamless = true
			noise_tex.width = 256
			noise_tex.height = 256
			mat.set_shader_parameter("macro_noise", noise_tex)
			mat.set_shader_parameter("macro_strength", 0.08)
			ground_layer.material = mat
	else:
		ground_layer.material = null
