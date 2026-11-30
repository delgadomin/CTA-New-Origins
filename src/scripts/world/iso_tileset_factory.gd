class_name IsoTileSetFactory
extends RefCounted
## Builds the 2:1 isometric TileSet programmatically from placeholder textures.
##
## Tile layout in iso_placeholder_tiles.png (4 columns x 1 row, 128x128 px each):
## (0,0) = Asphalt, (1,0) = Sidewalk, (2,0) = Grass, (3,0) = Wall Block.

const TILESET_TEXTURE_PATH: String = "res://assets/tilesets/iso_placeholder_tiles.png"

const TILE_ASPHALT: Vector2i = Vector2i(0, 0)
const TILE_SIDEWALK: Vector2i = Vector2i(1, 0)
const TILE_GRASS: Vector2i = Vector2i(2, 0)
const TILE_WALL: Vector2i = Vector2i(3, 0)


static func create_placeholder_tileset() -> TileSet:
	var tileset: TileSet = TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_size = Vector2i(int(IsoMath.TILE_WIDTH), int(IsoMath.TILE_HEIGHT))
	tileset.add_physics_layer(0)
	tileset.set_physics_layer_collision_layer(0, 1) # World_Walls
	tileset.set_physics_layer_collision_mask(0, 0)

	var texture: Texture2D = load(TILESET_TEXTURE_PATH)
	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = texture
	atlas.texture_region_size = Vector2i(128, 128)

	var iso_diamond: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, -IsoMath.HALF_HEIGHT),
		Vector2(IsoMath.HALF_WIDTH, 0.0),
		Vector2(0.0, IsoMath.HALF_HEIGHT),
		Vector2(-IsoMath.HALF_WIDTH, 0.0),
	])

	for col: int in range(4):
		var coords: Vector2i = Vector2i(col, 0)
		atlas.create_tile(coords)
		var data: TileData = atlas.get_tile_data(coords, 0)
		# Bottom 64px of the 128x128 cell holds the isometric diamond base
		data.texture_origin = Vector2i(0, 32)
		if coords == TILE_WALL:
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, iso_diamond)

	tileset.add_source(atlas, 0)
	return tileset
