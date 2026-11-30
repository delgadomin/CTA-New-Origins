class_name NPC
extends CharacterBody2D
## Fictional civilian NPC with a simple waypoint routine.

@export var npc_name: String = "Vecino"
@export var walk_speed: float = 90.0
@export var waypoints: Array[Vector2] = []

var _waypoint_index: int = 0
var _pause_timer: float = 0.0


func _ready() -> void:
	add_to_group(&"npc")
	if get_node_or_null("CollisionShape2D") == null:
		var shape: CollisionShape2D = CollisionShape2D.new()
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = 10.0
		shape.shape = circle
		add_child(shape)


func _physics_process(delta: float) -> void:
	if waypoints.is_empty():
		return
	if _pause_timer > 0.0:
		_pause_timer -= delta
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var target: Vector2 = waypoints[_waypoint_index]
	var to_target: Vector2 = target - global_position
	if to_target.length() < 16.0:
		_waypoint_index = (_waypoint_index + 1) % waypoints.size()
		_pause_timer = 1.0
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var dir: Vector2 = to_target.normalized()
	velocity = dir * walk_speed
	move_and_slide()


func interact(_actor: Node2D) -> void:
	EventBus.notification_pushed.emit("%s: Hola, ¿qué tal?" % npc_name, &"info")


func get_prompt_text() -> String:
	return "[E] Hablar con %s" % npc_name