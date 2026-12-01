class_name GroundPainter
extends RefCounted
## Maps material names to textured tileset source ids and atlas coords.

static func material_to_source(material: String) -> int:
	match material:
		"asphalt":
			return IsoTileSetFactory.SOURCE_GROUND_ASPHALT
		"grass":
			return IsoTileSetFactory.SOURCE_GROUND_GRASS
		"dirt":
			return IsoTileSetFactory.SOURCE_GROUND_DIRT
		"gravel":
			return IsoTileSetFactory.SOURCE_GROUND_GRAVEL
		"stone":
			return IsoTileSetFactory.SOURCE_GROUND_STONE
		"wood":
			return IsoTileSetFactory.SOURCE_GROUND_WOOD
		"tile":
			return IsoTileSetFactory.SOURCE_GROUND_TILE
		_:
			return IsoTileSetFactory.SOURCE_GROUND_SIDEWALK


static func paint(layer: TileMapLayer, coords: Vector2i, material: String) -> void:
	if layer == null:
		return
	var vx: int = posmod(coords.x, GroundTextureFactory.P)
	var vy: int = posmod(coords.y, GroundTextureFactory.P)
	layer.set_cell(coords, material_to_source(material), Vector2i(vx, vy))


static func kind_to_material(kind: String) -> String:
	match kind:
		"asphalt":
			return "asphalt"
		"grass":
			return "grass"
		"wall":
			return "sidewalk"
		_:
			return "sidewalk"