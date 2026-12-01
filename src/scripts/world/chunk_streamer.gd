class_name ChunkStreamer
extends Node
## Dynamically loads and unloads 32x32 tile chunks around the player.
##
## Reads transformed JSON chunks from ../data/generated/osm_chunks/ (when generated
## by the Python pipeline) or falls back to deterministic street/plaza tiles.

signal chunk_loaded(chunk_coords: Vector2i)
signal chunk_unloaded(chunk_coords: Vector2i)

const CHUNK_SIZE: int = 32

@export var load_radius: int = 1
@export var unload_radius: int = 2
@export var protected_rect: Rect2i = Rect2i(-14, -8, 23, 17)

var _loaded_chunks: Dictionary = {} # Vector2i -> bool
var _last_player_chunk: Vector2i = Vector2i(999999, 999999)
var _ground_layer: TileMapLayer
var _walls_layer: TileMapLayer
var _edge_grid: EdgeGrid
var _floor_index: int = 0
var _loaded_direct_edge_sources: Dictionary = {} # chunk -> StringName source in EdgeGrid
var _chunks_dir: String = ""


func setup(ground_layer: TileMapLayer, walls_layer: TileMapLayer, edge_grid: EdgeGrid = null, floor_index: int = 0) -> void:
	_ground_layer = ground_layer
	_walls_layer = walls_layer
	_edge_grid = edge_grid
	_floor_index = floor_index
	var project_root: String = ProjectSettings.globalize_path("res://").get_base_dir()
	var repo_root: String = project_root.get_base_dir()
	_chunks_dir = repo_root.path_join("data/generated/osm_chunks")


func update_around_world_pos(world_pos: Vector2) -> void:
	if _ground_layer == null:
		return
	var tile_pos: Vector2i = _ground_layer.local_to_map(_ground_layer.to_local(world_pos))
	var chunk_pos: Vector2i = Vector2i(
		floori(float(tile_pos.x) / float(CHUNK_SIZE)),
		floori(float(tile_pos.y) / float(CHUNK_SIZE))
	)
	if chunk_pos == _last_player_chunk:
		return
	_last_player_chunk = chunk_pos
	_stream_chunks(chunk_pos)


func get_loaded_chunk_count() -> int:
	return _loaded_chunks.size()


func _stream_chunks(center: Vector2i) -> void:
	# Load missing chunks within radius
	for cx: int in range(center.x - load_radius, center.x + load_radius + 1):
		for cy: int in range(center.y - load_radius, center.y + load_radius + 1):
			var cc: Vector2i = Vector2i(cx, cy)
			if not _loaded_chunks.has(cc):
				_load_chunk(cc)

	# Unload distant chunks
	var to_unload: Array[Vector2i] = []
	for cc: Vector2i in _loaded_chunks.keys():
		if absi(cc.x - center.x) > unload_radius or absi(cc.y - center.y) > unload_radius:
			to_unload.append(cc)
	for cc: Vector2i in to_unload:
		_unload_chunk(cc)


func _load_chunk(cc: Vector2i) -> void:
	var file_path: String = _chunks_dir.path_join("chunk_%d_%d.json" % [cc.x, cc.y])
	var tile_map: Dictionary = {}
	var wall_edge_map: Dictionary = {}

	if FileAccess.file_exists(file_path):
		var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				tile_map = parsed.get("tiles", {})
				wall_edge_map = parsed.get("wall_edges", {})

	var base_x: int = cc.x * CHUNK_SIZE
	var base_y: int = cc.y * CHUNK_SIZE

	for lx: int in range(CHUNK_SIZE):
		for ly: int in range(CHUNK_SIZE):
			var wx: int = base_x + lx
			var wy: int = base_y + ly
			var world_tile: Vector2i = Vector2i(wx, wy)

			# Preserve hand-crafted central test plaza/house area
			if protected_rect.has_point(world_tile):
				continue

			var kind: String = tile_map.get("%d,%d" % [lx, ly], "")
			if kind.is_empty():
				kind = _fallback_tile_kind(wx, wy)

			match kind:
				"wall":
					GroundPainter.paint(_ground_layer, world_tile, "sidewalk")
					_walls_layer.set_cell(world_tile, IsoTileSetFactory.SOURCE_EXTERIOR, IsoTileSetFactory.TILE_WALL)
				_:
					GroundPainter.paint(_ground_layer, world_tile, GroundPainter.kind_to_material(kind))
	var chunk_edge_source: StringName = StringName("chunk_edges_%d_%d_floor_%d" % [cc.x, cc.y, _floor_index])
	var chunk_edge_output: Dictionary = {}
	if _edge_grid != null and wall_edge_map is Dictionary:
		for local_key: String in wall_edge_map.keys():
			var parts: PackedStringArray = local_key.split(",")
			if parts.size() != 2:
				continue
			var edge_cell := Vector2i(base_x + int(parts[0]), base_y + int(parts[1]))
			var flags: int = 0
			var sides: Variant = wall_edge_map[local_key]
			if sides is Array:
				for side: Variant in sides:
					if side == "N" and not protected_rect.has_point(edge_cell) and not protected_rect.has_point(edge_cell + Vector2i(0, -1)):
						flags |= EdgeGrid.WALL_N
					elif side == "W" and not protected_rect.has_point(edge_cell) and not protected_rect.has_point(edge_cell + Vector2i(-1, 0)):
						flags |= EdgeGrid.WALL_W
			if flags != 0:
				chunk_edge_output[Vector3i(edge_cell.x, edge_cell.y, _floor_index)] = flags
		_edge_grid.replace_edge_source(chunk_edge_source, chunk_edge_output)
		_loaded_direct_edge_sources[cc] = chunk_edge_source

	_loaded_chunks[cc] = true
	chunk_loaded.emit(cc)


func _unload_chunk(cc: Vector2i) -> void:
	var base_x: int = cc.x * CHUNK_SIZE
	var base_y: int = cc.y * CHUNK_SIZE
	if _edge_grid != null:
		var edge_source: StringName = _loaded_direct_edge_sources.get(cc, &"")
		if edge_source != &"":
			_edge_grid.remove_edge_source(edge_source)
	_loaded_direct_edge_sources.erase(cc)

	for lx: int in range(CHUNK_SIZE):
		for ly: int in range(CHUNK_SIZE):
			var world_tile: Vector2i = Vector2i(base_x + lx, base_y + ly)
			if protected_rect.has_point(world_tile):
				continue
			_ground_layer.erase_cell(world_tile)
			_walls_layer.erase_cell(world_tile)

	_loaded_chunks.erase(cc)
	chunk_unloaded.emit(cc)


func _fallback_tile_kind(wx: int, wy: int) -> String:
	# Deterministic street grid fallback when Python pipeline chunks are not yet generated
	if (wx >= -6 and wx <= -4) or (wy >= 10 and wy <= 12):
		return "asphalt"
	if posmod(wx, 24) in [0, 1] or posmod(wy, 24) in [0, 1]:
		return "asphalt"
	if abs(wx) > 10 and abs(wy) > 10 and posmod(wx + wy, 17) < 3:
		return "grass"
	return "sidewalk"
