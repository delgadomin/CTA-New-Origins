class_name TexturedTilesetFactory
extends RefCounted
## Builds an isometric TileSet using procedurally generated ground textures.

const SOURCE_OFFSET: int = 100


static func create_textured_tileset() -> TileSet:
	var ts: TileSet = TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	ts.tile_size = Vector2i(128, 64)

	var materials: Array[String] = ["asphalt", "sidewalk", "grass", "dirt", "gravel", "stone", "wood", "tile"]
	var source_id: int = 0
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
		ts.add_source(source, source_id)
		source_id += 1

	return ts