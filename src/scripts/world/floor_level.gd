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
var edge_collision_mode: bool = false
var _is_active_floor: bool = false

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
	visible = (floor_index <= active_floor)
	modulate = Color.WHITE if is_current else Color(0.55, 0.58, 0.65, 1.0)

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

