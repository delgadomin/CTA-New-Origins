class_name IsoTileSetFactory
extends RefCounted
## Builds the 2:1 isometric TileSet programmatically from placeholder textures.
##
## Source 0 (iso_placeholder_tiles.png):
##   (0,0) Asphalt, (1,0) Sidewalk, (2,0) Grass, (3,0) Wall Block.
## Source 1 (iso_architecture_tiles.png):
##   (0,0) Wood Floor, (1,0) Terracotta Roof, (2,0) Stairs Up, (3,0) Stairs Down.

const TILESET_EXTERIOR_PATH: String = "res://assets/tilesets/iso_placeholder_tiles.png"
const TILESET_ARCH_PATH: String = "res://assets/tilesets/iso_architecture_tiles.png"

const SOURCE_EXTERIOR: int = 0
const SOURCE_ARCH: int = 1

const TILE_ASPHALT: Vector2i = Vector2i(0, 0)
const TILE_SIDEWALK: Vector2i = Vector2i(1, 0)
const TILE_GRASS: Vector2i = Vector2i(2, 0)
const TILE_WALL: Vector2i = Vector2i(3, 0)

const TILE_WOOD_FLOOR: Vector2i = Vector2i(0, 0)
const TILE_ROOF: Vector2i = Vector2i(1, 0)
const TILE_STAIRS_UP: Vector2i = Vector2i(2, 0)
const TILE_STAIRS_DOWN: Vector2i = Vector2i(3, 0)

# Textured ground sources (added to placeholder tileset).
const SOURCE_GROUND_ASPHALT: int = 2
const SOURCE_GROUND_SIDEWALK: int = 3
const SOURCE_GROUND_GRASS: int = 4
const SOURCE_GROUND_DIRT: int = 5
const SOURCE_GROUND_GRAVEL: int = 6
const SOURCE_GROUND_STONE: int = 7
const SOURCE_GROUND_WOOD: int = 8
const SOURCE_GROUND_TILE: int = 9
const GROUND_TILE_COORD: Vector2i = Vector2i(0, 0)
const GENERATOR_VERSION: String = "v3"


static func create_placeholder_tileset() -> TileSet:
	var tileset: TileSet = TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_size = Vector2i(int(IsoMath.TILE_WIDTH), int(IsoMath.TILE_HEIGHT))
	tileset.add_physics_layer(0)
	tileset.set_physics_layer_collision_layer(0, 1 + 32) # World_Walls + Vision_Occluders
	tileset.set_physics_layer_collision_mask(0, 0)
	tileset.add_occlusion_layer(0)

	var iso_diamond: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, -IsoMath.HALF_HEIGHT),
		Vector2(IsoMath.HALF_WIDTH, 0.0),
		Vector2(0.0, IsoMath.HALF_HEIGHT),
		Vector2(-IsoMath.HALF_WIDTH, 0.0),
	])

	# IMPORTANT: a TileSetAtlasSource only inherits the TileSet's physics/occlusion
	# layers after it has been added to the TileSet. Modifying TileData before
	# add_source() silently fails (layers.size() == 0) and leaves walls without
	# collision or light occlusion. Always add the source first, then configure.
	var ext_atlas: TileSetAtlasSource = _create_atlas(TILESET_EXTERIOR_PATH, 4)
	tileset.add_source(ext_atlas, SOURCE_EXTERIOR)

	var wall_data: TileData = ext_atlas.get_tile_data(TILE_WALL, 0)
	wall_data.add_collision_polygon(0)
	wall_data.set_collision_polygon_points(0, 0, iso_diamond)
	var occluder: OccluderPolygon2D = OccluderPolygon2D.new()
	occluder.polygon = iso_diamond
	wall_data.add_occluder_polygon(0)
	wall_data.set_occluder_polygon(0, 0, occluder)

	var arch_atlas: TileSetAtlasSource = _create_atlas(TILESET_ARCH_PATH, 4)
	tileset.add_source(arch_atlas, SOURCE_ARCH)

	return tileset


static func create_textured_placeholder_tileset() -> TileSet:
	var tileset: TileSet = create_placeholder_tileset()
	var materials: Array[String] = ["asphalt", "sidewalk", "grass", "dirt", "gravel", "stone", "wood", "tile"]
	var source_id: int = 2
	for mat: String in materials:
		var tex: ImageTexture = GroundTextureFactory.create_material_atlas(mat)
		var source: TileSetAtlasSource = TileSetAtlasSource.new()
		source.texture = tex
		source.texture_region_size = Vector2i(128, 64)
		for vy in range(GroundTextureFactory.P):
			for vx in range(GroundTextureFactory.P):
				source.create_tile(Vector2i(vx, vy))
				var td: TileData = source.get_tile_data(Vector2i(vx, vy), 0)
				if td != null:
					td.y_sort_origin = 0
					td.texture_origin = Vector2i(0, 0)
		tileset.add_source(source, source_id)
		source_id += 1
	return tileset


## Async version: creates one material per frame for progress feedback.
static func create_textured_placeholder_tileset_async(tree: SceneTree) -> TileSet:
	var tileset: TileSet = create_placeholder_tileset()
	TextureCache.ensure_dir()
	var materials: Array[String] = ["asphalt", "sidewalk", "grass", "dirt", "gravel", "stone", "wood", "tile"]
	var source_id: int = 2
	for mat: String in materials:
		var tex: ImageTexture = GroundTextureFactory.create_material_atlas(mat)
		var source: TileSetAtlasSource = TileSetAtlasSource.new()
		source.texture = tex
		source.texture_region_size = Vector2i(128, 64)
		for vy in range(GroundTextureFactory.P):
			for vx in range(GroundTextureFactory.P):
				source.create_tile(Vector2i(vx, vy))
				var td: TileData = source.get_tile_data(Vector2i(vx, vy), 0)
				if td != null:
					td.y_sort_origin = 0
					td.texture_origin = Vector2i(0, 0)
		tileset.add_source(source, source_id)
		source_id += 1
		if tree != null:
			await tree.process_frame
	return tileset


static func _create_atlas(texture_path: String, columns: int) -> TileSetAtlasSource:
	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = load(texture_path)
	atlas.texture_region_size = Vector2i(128, 128)
	for col: int in range(columns):
		var coords: Vector2i = Vector2i(col, 0)
		atlas.create_tile(coords)
		var data: TileData = atlas.get_tile_data(coords, 0)
		data.texture_origin = Vector2i(0, 32)
	return atlas
