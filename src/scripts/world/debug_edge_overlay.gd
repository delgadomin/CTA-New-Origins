class_name DebugEdgeOverlay
extends Node2D
## Draws EdgeGrid edges on top of the world for debugging (F3+6).

var edge_grid: EdgeGrid = null
var reference_layer: TileMapLayer = null
var enabled: bool = false

const N_COLOR: Color = Color.RED
const W_COLOR: Color = Color.BLUE
const DOOR_COLOR: Color = Color.GREEN
const WINDOW_COLOR: Color = Color.CYAN


func _ready() -> void:
	z_index = 100


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not enabled or edge_grid == null or reference_layer == null:
		return
	var used: Rect2i = reference_layer.get_used_rect()
	for y in range(used.position.y, used.position.y + used.size.y):
		for x in range(used.position.x, used.position.x + used.size.x):
			var mask: int = edge_grid.get_edges(x, y, 0)
			if mask == 0:
				continue
			var origin: Vector2 = reference_layer.map_to_local(Vector2i(x, y))
			var half_w: float = IsoMath.HALF_WIDTH
			var half_h: float = IsoMath.HALF_HEIGHT
			# North edge: from (origin.x, origin.y - half_h) to (origin.x + half_w, origin.y).
			# Draw as line.
			if mask & EdgeGrid.WALL_N:
				var is_door: bool = (mask & EdgeGrid.DOOR_N) != 0
				var is_win: bool = (mask & EdgeGrid.WINDOW_N) != 0
				var col: Color = N_COLOR
				var width: float = 2.0
				if is_door:
					col = DOOR_COLOR
					width = 5.0
				elif is_win:
					col = WINDOW_COLOR
					width = 4.0
				draw_line(origin + Vector2(0, -half_h), origin + Vector2(half_w, 0), col, width)
			if mask & EdgeGrid.WALL_W:
				var is_door: bool = (mask & EdgeGrid.DOOR_W) != 0
				var is_win: bool = (mask & EdgeGrid.WINDOW_W) != 0
				var col: Color = W_COLOR
				var width: float = 2.0
				if is_door:
					col = DOOR_COLOR
					width = 5.0
				elif is_win:
					col = WINDOW_COLOR
					width = 4.0
				draw_line(origin + Vector2(0, -half_h), origin + Vector2(-half_w, 0), col, width)