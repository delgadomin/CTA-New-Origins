extends Node2D
## Phase 2 isometric test arena (plaza, street, park, and Y-sorted wall structures).

const GRID_HALF_SIZE: int = 12

@onready var _ground_layer: TileMapLayer = $GroundLayer
@onready var _walls_layer: TileMapLayer = $YSortRoot/WallsLayer
@onready var _player: PlayerController = $YSortRoot/Player


func _ready() -> void:
	var tileset: TileSet = IsoTileSetFactory.create_placeholder_tileset()
	_ground_layer.tile_set = tileset
	_walls_layer.tile_set = tileset

	_build_test_plaza()
	# Place player near the center of the plaza
	_player.global_position = _ground_layer.map_to_local(Vector2i(0, 0))


func _build_test_plaza() -> void:
	for x: int in range(-GRID_HALF_SIZE, GRID_HALF_SIZE + 1):
		for y: int in range(-GRID_HALF_SIZE, GRID_HALF_SIZE + 1):
			var coords: Vector2i = Vector2i(x, y)
			var ground_tile: Vector2i = IsoTileSetFactory.TILE_SIDEWALK

			# Road along x = -6..-4
			if x >= -6 and x <= -4:
				ground_tile = IsoTileSetFactory.TILE_ASPHALT
			# Small park patch on the east side
			elif x >= 5 and y >= -4 and y <= 4:
				ground_tile = IsoTileSetFactory.TILE_GRASS

			_ground_layer.set_cell(coords, 0, ground_tile)

	# Perimeter border walls with openings
	for i: int in range(-GRID_HALF_SIZE, GRID_HALF_SIZE + 1):
		if absi(i) > 2:
			_walls_layer.set_cell(Vector2i(i, -GRID_HALF_SIZE), 0, IsoTileSetFactory.TILE_WALL)
			_walls_layer.set_cell(Vector2i(i, GRID_HALF_SIZE), 0, IsoTileSetFactory.TILE_WALL)
			_walls_layer.set_cell(Vector2i(-GRID_HALF_SIZE, i), 0, IsoTileSetFactory.TILE_WALL)
			_walls_layer.set_cell(Vector2i(GRID_HALF_SIZE, i), 0, IsoTileSetFactory.TILE_WALL)

	# Sample L-shaped building structure to test Y-sort occlusion and collisions
	for bx: int in range(2, 6):
		_walls_layer.set_cell(Vector2i(bx, -5), 0, IsoTileSetFactory.TILE_WALL)
	for by: int in range(-4, -1):
		_walls_layer.set_cell(Vector2i(2, by), 0, IsoTileSetFactory.TILE_WALL)

	# Columns in the plaza to test walking behind & in front of obstacles
	_walls_layer.set_cell(Vector2i(-1, 2), 0, IsoTileSetFactory.TILE_WALL)
	_walls_layer.set_cell(Vector2i(2, 2), 0, IsoTileSetFactory.TILE_WALL)


func get_player() -> PlayerController:
	return _player


func get_player_tile_coords() -> Vector2i:
	return _ground_layer.local_to_map(_ground_layer.to_local(_player.global_position))
