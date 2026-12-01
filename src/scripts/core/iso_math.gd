class_name IsoMath
extends RefCounted
## Isometric 2:1 projection utilities and 8-direction helpers.
##
## Tile dimensions: 128x64 px (approx. 1m x 1m in world coordinates).

# Delegate to IsoConfig (single source of truth). Aliases kept for backward compat.
static var TILE_WIDTH: float = IsoConfig.TILE_W
static var TILE_HEIGHT: float = IsoConfig.TILE_H
static var HALF_WIDTH: float = IsoConfig.HALF_W
static var HALF_HEIGHT: float = IsoConfig.HALF_H

## Direction order matching spritesheet columns:
## 0=E, 1=SE, 2=S, 3=SW, 4=W, 5=NW, 6=N, 7=NE
const DIRECTION_NAMES: Array[StringName] = [
	&"E", &"SE", &"S", &"SW", &"W", &"NW", &"N", &"NE"
]


## Converts logical grid coordinates (x, y) to 2D isometric screen coordinates.
static func grid_to_iso(grid_pos: Vector2) -> Vector2:
	var sx: float = (grid_pos.x - grid_pos.y) * HALF_WIDTH
	var sy: float = (grid_pos.x + grid_pos.y) * HALF_HEIGHT
	return Vector2(sx, sy)


## Converts 2D isometric screen coordinates back to logical grid coordinates.
static func iso_to_grid(iso_pos: Vector2) -> Vector2:
	var gx: float = (iso_pos.x / HALF_WIDTH + iso_pos.y / HALF_HEIGHT) * 0.5
	var gy: float = (iso_pos.y / HALF_HEIGHT - iso_pos.x / HALF_WIDTH) * 0.5
	return Vector2(gx, gy)


## Converts a screen-space movement vector into an isometric-compensated velocity direction.
## In 2:1 isometric projection, moving vertically on screen covers twice the world distance
## compared to horizontal movement unless Y is scaled by 0.5.
static func compensate_iso_input(raw_input: Vector2) -> Vector2:
	if raw_input.is_zero_approx():
		return Vector2.ZERO
	var normalized: Vector2 = raw_input.normalized()
	return Vector2(normalized.x, normalized.y * 0.5)


## Returns an 8-direction index (0..7) for a non-zero screen-space vector.
## 0=E, 1=SE, 2=S, 3=SW, 4=W, 5=NW, 6=N, 7=NE.
static func get_direction_index_8(vec: Vector2) -> int:
	if vec.is_zero_approx():
		return 2 # Default facing South
	var angle: float = vec.angle()
	var octant: int = int(round(angle / (PI / 4.0)))
	return wrapi(octant, 0, 8)


static func get_direction_name(dir_index: int) -> StringName:
	return DIRECTION_NAMES[clampi(dir_index, 0, 7)]
