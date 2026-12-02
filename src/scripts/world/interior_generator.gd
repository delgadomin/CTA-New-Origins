class_name InteriorGenerator
extends RefCounted
## Deterministically populates building interiors with partitions and furniture
## based on BuildingType, floor index, and footprint geometry.

enum BuildingType {
	RESIDENTIAL,
	BAR,
	SUPERMARKET,
	PHARMACY,
	OFFICE,
	WAREHOUSE,
	CHURCH,
}

const FURNITURE_SCENE: PackedScene = preload("res://scenes/world/furniture_prop.tscn")
const DOOR_SCENE: PackedScene = preload("res://scenes/world/door.tscn")


static func populate_floor(
	level: FloorLevel,
	interior_rect: Rect2i,
	building_type: BuildingType,
	reserved_tiles: Array[Vector2i] = [],
	seed: int = -1,
	edge_grid: EdgeGrid = null
) -> void:
	if interior_rect.size.x < 2 or interior_rect.size.y < 2:
		return

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed if seed >= 0 else hash(interior_rect) ^ (level.floor_index * 7919) ^ int(building_type)

	var occupied: Dictionary = {} # Vector2i -> bool
	for tile: Vector2i in reserved_tiles:
		occupied[tile] = true

	# Optional interior partition wall on residential/office floors >= 5 tiles wide
	if building_type in [BuildingType.RESIDENTIAL, BuildingType.OFFICE] and interior_rect.size.x >= 5:
		_place_partition_wall(level, interior_rect, occupied, rng, edge_grid)

	match building_type:
		BuildingType.RESIDENTIAL:
			_populate_residential(level, interior_rect, occupied, rng)
		BuildingType.BAR:
			_populate_bar(level, interior_rect, occupied, rng)
		BuildingType.SUPERMARKET, BuildingType.PHARMACY:
			_populate_shop(level, interior_rect, occupied, rng, building_type)
		BuildingType.OFFICE:
			_populate_office(level, interior_rect, occupied, rng)
		BuildingType.WAREHOUSE:
			_populate_warehouse(level, interior_rect, occupied)
		BuildingType.CHURCH:
			_populate_church(level, interior_rect, occupied)


static func _place_partition_wall(
	level: FloorLevel,
	rect: Rect2i,
	occupied: Dictionary,
	rng: RandomNumberGenerator,
	edge_grid: EdgeGrid
) -> void:
	var split_x: int = rect.position.x + rect.size.x / 2
	var door_y: int = rect.position.y + rng.randi_range(0, rect.size.y - 1)
	# Ensure door_y isn't blocked by reserved tiles
	for y: int in range(rect.position.y, rect.end.y):
		var pos: Vector2i = Vector2i(split_x, y)
		if occupied.has(pos):
			continue
		if y == door_y:
			var door: DoorInteractable = DOOR_SCENE.instantiate() as DoorInteractable
			door.floor_index = level.floor_index
			door.wall_side = Interactable.WallSide.WEST
			door.position = level.ground_layer.map_to_local(pos)
			level.y_sort_root.add_child(door)
			if edge_grid != null:
				door.configure_edge_state(edge_grid, pos, EdgeGrid.DOOR_W)
			occupied[pos] = true
		else:
			level.walls_layer.set_cell(pos, IsoTileSetFactory.SOURCE_EXTERIOR, IsoTileSetFactory.TILE_WALL)
			if edge_grid != null:
				edge_grid.add_edge(pos.x, pos.y, level.floor_index, EdgeGrid.WALL_W)
			occupied[pos] = true


static func _populate_residential(level: FloorLevel, rect: Rect2i, occupied: Dictionary, rng: RandomNumberGenerator) -> void:
	if level.floor_index == 0:
		_try_place(level, Vector2i(rect.end.x - 1, rect.position.y), FurnitureProp.PropKind.FRIDGE, occupied)
		_try_place(level, Vector2i(rect.end.x - 1, rect.position.y + 1), FurnitureProp.PropKind.COUNTER, occupied)
		_try_place(level, Vector2i(rect.position.x, rect.end.y - 1), FurnitureProp.PropKind.SOFA, occupied)
		_try_place(level, Vector2i(rect.position.x + 1, rect.end.y - 1), FurnitureProp.PropKind.TABLE, occupied)
	else:
		_try_place(level, Vector2i(rect.end.x - 1, rect.position.y), FurnitureProp.PropKind.BED, occupied)
		_try_place(level, Vector2i(rect.end.x - 1, rect.end.y - 1), FurnitureProp.PropKind.CLOSET, occupied)
		_try_place(level, Vector2i(rect.position.x, rect.end.y - 1), FurnitureProp.PropKind.TABLE, occupied)
		if rng.randf() > 0.35:
			_try_place(level, Vector2i(rect.position.x + 1, rect.end.y - 1), FurnitureProp.PropKind.CHAIR, occupied)


static func _populate_bar(level: FloorLevel, rect: Rect2i, occupied: Dictionary, rng: RandomNumberGenerator) -> void:
	# Back counter along top wall
	for x: int in range(rect.position.x, mini(rect.position.x + 3, rect.end.x)):
		_try_place(level, Vector2i(x, rect.position.y), FurnitureProp.PropKind.COUNTER, occupied, "bar")
	_try_place(level, Vector2i(rect.end.x - 1, rect.position.y), FurnitureProp.PropKind.FRIDGE, occupied)

	# Tables in dining area
	for x: int in range(rect.position.x, rect.end.x, 2):
		var y: int = rect.position.y + 2
		if y < rect.end.y - 1 and rng.randf() > 0.15:
			_try_place(level, Vector2i(x, y), FurnitureProp.PropKind.TABLE, occupied)
			if x + 1 < rect.end.x:
				_try_place(level, Vector2i(x + 1, y), FurnitureProp.PropKind.CHAIR, occupied)


static func _populate_shop(
	level: FloorLevel,
	rect: Rect2i,
	occupied: Dictionary,
	rng: RandomNumberGenerator,
	building_type: BuildingType
) -> void:
	_try_place(level, Vector2i(rect.position.x, rect.end.y - 1), FurnitureProp.PropKind.COUNTER, occupied)
	var rack_profile: String = "pharmacy" if building_type == BuildingType.PHARMACY else "shop_rack"
	for x: int in range(rect.position.x + 1, rect.end.x, 2):
		for y: int in range(rect.position.y, rect.end.y - 1):
			if y == rect.position.y and rng.randf() > 0.5:
				_try_place(level, Vector2i(x, y), FurnitureProp.PropKind.FRIDGE, occupied)
			else:
				_try_place(level, Vector2i(x, y), FurnitureProp.PropKind.SHOP_RACK, occupied, rack_profile)


static func _populate_office(level: FloorLevel, rect: Rect2i, occupied: Dictionary, rng: RandomNumberGenerator) -> void:
	for x: int in range(rect.position.x, rect.end.x, 2):
		_try_place(level, Vector2i(x, rect.position.y), FurnitureProp.PropKind.CLOSET, occupied, "office")
		if rect.size.y >= 3:
			_try_place(level, Vector2i(x, rect.position.y + 2), FurnitureProp.PropKind.TABLE, occupied)
			if rng.randf() > 0.2:
				_try_place(level, Vector2i(x, rect.position.y + 1), FurnitureProp.PropKind.CHAIR, occupied)


static func _populate_warehouse(level: FloorLevel, rect: Rect2i, occupied: Dictionary) -> void:
	for x: int in range(rect.position.x, rect.end.x, 2):
		for y: int in range(rect.position.y, rect.end.y - 1):
			_try_place(level, Vector2i(x, y), FurnitureProp.PropKind.SHOP_RACK, occupied, "warehouse")


static func _populate_church(level: FloorLevel, rect: Rect2i, occupied: Dictionary) -> void:
	var center_x: int = rect.position.x + rect.size.x / 2
	_try_place(level, Vector2i(center_x, rect.position.y), FurnitureProp.PropKind.TABLE, occupied)
	for y: int in range(rect.position.y + 2, rect.end.y - 1):
		for x: int in range(rect.position.x, rect.end.x):
			if x != center_x:
				_try_place(level, Vector2i(x, y), FurnitureProp.PropKind.SOFA, occupied)


static func _try_place(
	level: FloorLevel,
	tile_pos: Vector2i,
	kind: FurnitureProp.PropKind,
	occupied: Dictionary,
	loot_profile: String = ""
) -> void:
	if occupied.has(tile_pos):
		return
	var prop: FurnitureProp = FURNITURE_SCENE.instantiate() as FurnitureProp
	prop.floor_index = level.floor_index
	prop.prop_kind = kind
	prop.loot_profile = loot_profile
	prop.position = level.ground_layer.map_to_local(tile_pos)
	level.y_sort_root.add_child(prop)
	occupied[tile_pos] = true
