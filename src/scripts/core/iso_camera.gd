class_name IsoCamera
extends Camera2D
## Smooth isometric camera with mouse-wheel zoom and subtle cursor look-ahead.

@export var min_zoom: float = 0.5
@export var max_zoom: float = 2.5
@export var zoom_step: float = 0.15
@export var zoom_smooth_speed: float = 10.0
@export var look_ahead_strength: float = 0.12
@export var max_look_ahead: float = 90.0

var _target_zoom: float = 1.0


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 8.0
	zoom = Vector2.ONE * _target_zoom


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_zoom = clampf(_target_zoom + zoom_step, min_zoom, max_zoom)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_zoom = clampf(_target_zoom - zoom_step, min_zoom, max_zoom)


func _process(delta: float) -> void:
	var next_zoom: float = lerpf(zoom.x, _target_zoom, clampf(delta * zoom_smooth_speed, 0.0, 1.0))
	zoom = Vector2(next_zoom, next_zoom)

	if look_ahead_strength > 0.0:
		var viewport_center: Vector2 = get_viewport_rect().size * 0.5
		var mouse_offset: Vector2 = (get_viewport().get_mouse_position() - viewport_center) * look_ahead_strength
		offset = offset.lerp(mouse_offset.limit_length(max_look_ahead), clampf(delta * 6.0, 0.0, 1.0))
