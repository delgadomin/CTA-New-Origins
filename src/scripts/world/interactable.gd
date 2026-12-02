class_name Interactable
extends Area2D
## Base class for world objects the player or NPCs can interact with.

enum WallSide { AUTO, NORTH, SOUTH, EAST, WEST }

@export var floor_index: int = 0
@export var prompt_label: String = "Interactuar"
@export var wall_side: WallSide = WallSide.AUTO

var edge_grid: EdgeGrid
var edge_cell: Vector2i = Vector2i.ZERO
var edge_opening_flag: int = 0


func configure_edge_state(grid: EdgeGrid, cell: Vector2i, opening_flag: int) -> void:
	edge_grid = grid
	edge_cell = cell
	edge_opening_flag = opening_flag
	_sync_edge_state()


func _sync_edge_state() -> void:
	if edge_grid == null or edge_opening_flag == 0:
		return
	edge_grid.set_edge(edge_cell.x, edge_cell.y, floor_index, edge_opening_flag, true)


func _ready() -> void:
	collision_layer = 16 # Layer 5: Interactables
	collision_mask = 0
	monitoring = false
	monitorable = true
	# Ensure a default interaction shape exists for code-created instances.
	if get_node_or_null("InteractShape") == null:
		var shape: CollisionShape2D = CollisionShape2D.new()
		shape.name = "InteractShape"
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = 32.0
		shape.shape = circle
		add_child(shape)


func interact(_actor: Node2D) -> void:
	pass


func interact_alt(_actor: Node2D) -> void:
	pass


func get_prompt_text() -> String:
	return "[E] %s" % prompt_label


func set_floor_active(_active: bool) -> void:
	pass
