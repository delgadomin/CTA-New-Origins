class_name TexturedTilesetFactory
extends RefCounted
## Builds an isometric TileSet using procedurally generated ground textures.

const SOURCE_OFFSET: int = 100


static func create_textured_tileset() -> TileSet:
	var ts: TileSet = TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.use_texture_padding = true
	ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	ts.tile_size = Vector2i(128, 64)

	var materials: Array[String] = ["asphalt", "sidewalk", "grass", "dirt", "gravel", "stone", "wood", "tile"]
	var source_id: int = 0
	for mat: String in materials:
		var tex: ImageTexture = GroundTextureFactory.create_material_atlas(mat, GroundTextureFactory.VARIANTS)
		var source: TileSetAtlasSource = TileSetAtlasSource.new()
		source.texture = tex
		source.texture_region_size = Vector2i(128, 64)
		for v in range(GroundTextureFactory.VARIANTS):
			source.create_tile(Vector2i(v, 0))
			var td: TileData = source.get_tile_data(Vector2i(v, 0), 0)
			if td != null:
				td.y_sort_origin = 0
		ts.add_source(source, source_id)
		source_id += 1

	return ts