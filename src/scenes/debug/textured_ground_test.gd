extends Node2D

func _ready() -> void:
	var tileset: TileSet = TexturedTilesetFactory.create_textured_tileset()
	var layer: TileMapLayer = TileMapLayer.new()
	layer.tile_set = tileset
	add_child(layer)
	# Paint a grid of materials.
	var mats: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
	for i in range(mats.size()):
		for j in range(4):
			layer.set_cell(Vector2i(i, j), mats[i], Vector2i(0, 0))