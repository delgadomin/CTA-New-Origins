extends Node
## Central configuration for isometric projection and rendering constants.
## Single source of truth for all visual scaling.

# --- Tile dimensions (pixels) ---
const TILE_W: float = 128.0
const TILE_H: float = 64.0
const HALF_W: float = TILE_W * 0.5   # 64
const HALF_H: float = TILE_H * 0.5   # 32

# --- 3D projection (camera 30 deg elevation, 45 deg azimuth) ---
# ppm = TILE_W/2 * sqrt(2) ≈ 90.5 px/m (horizontal)
const PPM_H: float = 90.50966799187809
# vertical = PPM_H * cos(30°) ≈ 78.4 px/m
const PPM_V: float = 78.37668594870847

# --- Level / character heights ---
const LEVEL_HEIGHT_PX: float = 192.0   # ≈ 2.45 m (3 * TILE_H)

# --- Z ordering (CanvasItem z_index) ---
# Cada planta ocupa una banda de FLOOR_Z_STRIDE para que TODO su contenido
# (suelo, muros, muebles, jugador) quede por encima de la planta inferior.
# Sin esto, los muros de 192 px de la planta 0 se dibujan sobre el suelo de la
# planta 1 (z=-1) y la habitación superior parece un agujero negro.
const FLOOR_Z_STRIDE: int = 1000
const WALL_Z_STEP: int = 10
const ROOF_Z_OFFSET: int = 5
const CHARACTER_HEIGHT_M: float = 1.75
const CHARACTER_HEIGHT_PX: float = 137.0  # ≈ 1.75 m in px

# --- Sprite canvas sizes ---
const SPRITE_TILE_W: int = 128
const SPRITE_TILE_H: int = 64
const SPRITE_MAX_W: int = 128
const SPRITE_MAX_H: int = 256

# --- Atlas ---
const ATLAS_SIZE: int = 2048

# --- Camera zoom levels (discrete) ---
const ZOOM_LEVELS: Array[float] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5]

# --- Texture filtering decision ---
# LINEAR + mipmaps for pre-rendered 3D art scaled at 2x; NEAREST for pixel-art.
# We use LINEAR+mipmaps (art rendered at 2x resolution).
const USE_LINEAR_FILTER: bool = true
const USE_MIPMAPS: bool = true


## Converts a 3D world position (x,y in tiles, z in meters) to 2D screen position.
static func world_to_screen(pos: Vector3) -> Vector2:
	var sx: float = (pos.x - pos.y) * HALF_W
	var sy: float = (pos.x + pos.y) * HALF_H - pos.z * PPM_V
	return Vector2(sx, sy)


## Converts a 2D screen position back to a 3D world position at a given z (meters).
static func screen_to_world(screen: Vector2, z: float = 0.0) -> Vector3:
	# Invert the projection.
	var world_x_plus_y: float = screen.y / HALF_H + (z * PPM_V) / HALF_H
	var world_x_minus_y: float = screen.x / HALF_W
	var wx: float = (world_x_plus_y + world_x_minus_y) * 0.5
	var wy: float = (world_x_plus_y - world_x_minus_y) * 0.5
	return Vector3(wx, wy, z)


## Snaps a screen position to the nearest tile origin.
static func snap_to_tile(screen: Vector2) -> Vector2:
	var grid: Vector2 = IsoMath.iso_to_grid(screen)
	grid = Vector2(floor(grid.x), floor(grid.y))
	return IsoMath.grid_to_iso(grid)


## Returns the Z offset in pixels for a given height in meters.
static func meters_to_px(meters: float) -> float:
	return meters * PPM_V


## Returns the nearest discrete zoom level for a given zoom value.
static func nearest_zoom(zoom: float) -> float:
	var best: float = ZOOM_LEVELS[0]
	var best_dist: float = absf(zoom - best)
	for z: float in ZOOM_LEVELS:
		var d: float = absf(zoom - z)
		if d < best_dist:
			best_dist = d
			best = z
	return best