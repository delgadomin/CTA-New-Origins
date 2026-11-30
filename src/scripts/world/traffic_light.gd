class_name TrafficLight
extends Node2D
## Simple traffic light with red/green phases.

enum Phase { RED, GREEN }

@export var red_duration: float = 5.0
@export var green_duration: float = 5.0

var phase: Phase = Phase.RED
var _timer: float = 0.0

signal phase_changed(new_phase: Phase)


func _ready() -> void:
	add_to_group(&"traffic_light")
	_timer = red_duration


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		if phase == Phase.RED:
			phase = Phase.GREEN
			_timer = green_duration
		else:
			phase = Phase.RED
			_timer = red_duration
		phase_changed.emit(phase)
		queue_redraw()


func is_red() -> bool:
	return phase == Phase.RED


func _draw() -> void:
	var color: Color = Color.RED if phase == Phase.RED else Color.GREEN
	draw_circle(Vector2.ZERO, 8.0, color)