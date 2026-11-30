class_name AIVehicle
extends Vehicle
## AI-controlled vehicle that follows a set of waypoints and stops at red lights.

@export var waypoints: Array[Vector2] = []
@export var cruise_speed: float = 200.0

var _waypoint_index: int = 0
var _ai_throttle: float = 0.0
var _ai_steer: float = 0.0


func _ready() -> void:
	super._ready()
	engine_state = State.ON
	# Remove from generic vehicle group? keep.


func _physics_process(delta: float) -> void:
	if engine_state == State.BROKEN or waypoints.is_empty():
		super._physics_process(delta)
		return
	if fuel <= 0.0:
		engine_state = State.OFF
		super._physics_process(delta)
		return

	# Determine target waypoint.
	var target: Vector2 = waypoints[_waypoint_index]
	var to_target: Vector2 = target - global_position
	var dist: float = to_target.length()
	if dist < 32.0:
		_waypoint_index = (_waypoint_index + 1) % waypoints.size()
		target = waypoints[_waypoint_index]
		to_target = target - global_position
		dist = to_target.length()

	# Check traffic lights ahead.
	var should_stop: bool = false
	for tl: Node in get_tree().get_nodes_in_group(&"traffic_light"):
		if tl is TrafficLight:
			var light: TrafficLight = tl as TrafficLight
			if global_position.distance_to(light.global_position) < 120.0:
				# If light is red and in front, stop.
				var to_light: Vector2 = light.global_position - global_position
				var forward: Vector2 = Vector2.RIGHT.rotated(_heading)
				if to_light.dot(forward) > 0.0 and light.is_red():
					should_stop = true

	var desired_heading: float = to_target.angle()
	# Steering toward desired heading.
	var heading_diff: float = wrapf(desired_heading - _heading, -PI, PI)
	_ai_steer = clampf(heading_diff * 2.0, -1.0, 1.0)

	if should_stop and dist < 100.0:
		_ai_throttle = -0.5
	else:
		_ai_throttle = 1.0

	# Apply movement (reuse Vehicle physics manually).
	var target_speed: float = _ai_throttle * cruise_speed
	var current_speed: float = velocity.length()
	velocity = velocity.lerp(Vector2(target_speed, 0.0).rotated(_heading), clampf(delta * acceleration, 0.0, 1.0))

	if current_speed > 20.0:
		_heading += _ai_steer * turn_speed * delta

	var speed: float = velocity.length()
	if speed > 0.01:
		velocity = Vector2(speed, 0.0).rotated(_heading)

	rotation = _heading
	fuel = maxf(0.0, fuel - fuel_consumption * absf(_ai_throttle) * delta * 60.0)
	move_and_slide()

	if get_slide_collision_count() > 0:
		health = maxf(0.0, health - 2.0 * delta)