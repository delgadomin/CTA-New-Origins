extends Node2D
## Calibration scene to validate IsoConfig constants visually.

func _ready() -> void:
	print("IsoConfig TILE_W/H: ", IsoConfig.TILE_W, "x", IsoConfig.TILE_H)
	print("PPM_H: ", IsoConfig.PPM_H, " PPM_V: ", IsoConfig.PPM_V)
	print("LEVEL_HEIGHT_PX: ", IsoConfig.LEVEL_HEIGHT_PX)
	print("CHARACTER_HEIGHT_PX: ", IsoConfig.CHARACTER_HEIGHT_PX)
	print("world_to_screen(1,1,0): ", IsoConfig.world_to_screen(Vector3(1, 1, 0)))
	print("world_to_screen(0,0,1.75): ", IsoConfig.world_to_screen(Vector3(0, 0, 1.75)))
	print("screen_to_world(roundtrip): ", IsoConfig.screen_to_world(IsoConfig.world_to_screen(Vector3(2, 3, 1.0)), 1.0))


func _draw() -> void:
	# Draw a reference tile diamond.
	var tile_pts: PackedVector2Array = PackedVector2Array([
		Vector2(0, -IsoConfig.HALF_H),
		Vector2(IsoConfig.HALF_W, 0),
		Vector2(0, IsoConfig.HALF_H),
		Vector2(-IsoConfig.HALF_W, 0),
	])
	draw_polyline(tile_pts + PackedVector2Array([tile_pts[0]]), Color.WHITE, 2.0)

	# Draw level height marker (vertical line).
	draw_line(Vector2(0, 0), Vector2(0, -IsoConfig.LEVEL_HEIGHT_PX), Color.CYAN, 2.0)

	# Draw character height silhouette.
	draw_line(Vector2(80, 0), Vector2(80, -IsoConfig.CHARACTER_HEIGHT_PX), Color.YELLOW, 2.0)
	draw_circle(Vector2(80, -IsoConfig.CHARACTER_HEIGHT_PX), 6.0, Color.YELLOW)

	# Label.
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(-60, 20), "Tile 128x64 (2:1)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	draw_string(font, Vector2(-60, 40), "Level height: 192px (~2.45m)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.CYAN)
	draw_string(font, Vector2(60, 40), "Char: 137px (1.75m)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.YELLOW)