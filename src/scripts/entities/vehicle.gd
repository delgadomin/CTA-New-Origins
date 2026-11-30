class_name Vehicle
extends CharacterBody2D
## Drivable vehicle with fuel, battery, engine, wear, and a trunk inventory.

enum State { OFF, ON, BROKEN }

@export var max_speed: float = 420.0
@export var acceleration: float = 6.0
@export var braking: float = 8.0
@export var turn_speed: float = 3.5
@export var fuel_consumption: float = 0.05  # per physics frame at full throttle
@export var key_item_id: String = "car_key"

var fuel: float = 100.0
var battery: float = 100.0
var health: float = 100.0
var engine_state: State = State.OFF
var driver: Node2D = null
var trunk: Inventory

var _heading: float = 0.0


func _ready() -> void:
	add_to_group(&"vehicle")
	trunk = Inventory.new("Maletero", 12, 40.0)
	# Basic collision shape if missing.
	if get_node_or_null("CollisionShape2D") == null:
		var shape: CollisionShape2D = CollisionShape2D.new()
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = Vector2(48.0, 24.0)
		shape.shape = rect
		add_child(shape)


func _physics_process(delta: float) -> void:
	if engine_state == State.BROKEN:
		velocity = velocity.lerp(Vector2.ZERO, clampf(delta * 4.0, 0.0, 1.0))
		move_and_slide()
		return

	if engine_state == State.OFF or driver == null:
		# Coasting friction.
		velocity = velocity.lerp(Vector2.ZERO, clampf(delta * 2.0, 0.0, 1.0))
		move_and_slide()
		return

	# Driving input.
	var throttle: float = Input.get_axis(&"move_down", &"move_up")  # W/S
	var steer: float = Input.get_axis(&"move_left", &"move_right")   # A/D

	# Fuel consumption.
	if absf(throttle) > 0.01:
		fuel = maxf(0.0, fuel - fuel_consumption * absf(throttle))
	if fuel <= 0.0:
		engine_state = State.OFF
		EventBus.notification_pushed.emit("Sin combustible.", &"warning")
		return

	var target_speed: float = throttle * max_speed
	var current_speed: float = velocity.length()
	var accel: float = acceleration if absf(target_speed) > current_speed else braking
	velocity = velocity.lerp(Vector2(target_speed, 0.0).rotated(_heading), clampf(delta * accel, 0.0, 1.0))

	# Steering.
	if current_speed > 20.0:
		_heading += steer * turn_speed * delta * (current_speed / max_speed)

	velocity = velocity.rotated(0.0)  # keep as is
	# Apply heading to velocity direction.
	var speed: float = velocity.length()
	if speed > 0.01:
		velocity = Vector2(speed, 0.0).rotated(_heading)

	rotation = _heading
	move_and_slide()

	# Collision damage.
	if get_slide_collision_count() > 0:
		health = maxf(0.0, health - 5.0 * delta)
		if health <= 0.0:
			engine_state = State.BROKEN
			EventBus.notification_pushed.emit("Vehículo destruido.", &"error")


func enter(driver_node: Node2D) -> bool:
	if driver != null:
		return false
	if driver_node == null or not driver_node.has_method("get_inventory"):
		return false
	# Require key.
	var inv: Inventory = driver_node.get_inventory()
	if key_item_id != "" and not inv.has_item(key_item_id, 1) and not trunk.has_item(key_item_id, 1):
		EventBus.notification_pushed.emit("Necesitas la llave del vehículo.", &"warning")
		return false
	driver = driver_node
	if driver_node.has_method("set_current_vehicle"):
		driver_node.set_current_vehicle(self)
	return true


func exit() -> void:
	if driver == null:
		return
	var d: Node2D = driver
	driver = null
	if d.has_method("set_current_vehicle"):
		d.set_current_vehicle(null)
	if engine_state == State.ON:
		engine_state = State.OFF
	# Place driver beside vehicle.
	d.global_position = global_position + Vector2(40.0, 20.0)


func start_engine() -> bool:
	if engine_state == State.BROKEN:
		return false
	if fuel <= 0.0:
		EventBus.notification_pushed.emit("Sin combustible.", &"warning")
		return false
	if battery < 10.0:
		EventBus.notification_pushed.emit("Batería baja.", &"warning")
		return false
	engine_state = State.ON
	battery = maxf(0.0, battery - 2.0)
	return true


func stop_engine() -> void:
	if engine_state != State.BROKEN:
		engine_state = State.OFF


func refuel(amount: float) -> void:
	fuel = clampf(fuel + amount, 0.0, 100.0)


func recharge(amount: float) -> void:
	battery = clampf(battery + amount, 0.0, 100.0)


func repair(amount: float) -> void:
	health = clampf(health + amount, 0.0, 100.0)
	if health > 0.0 and engine_state == State.BROKEN:
		engine_state = State.OFF


func get_state_name() -> String:
	match engine_state:
		State.OFF:
			return "Apagado"
		State.ON:
			return "Encendido"
		State.BROKEN:
			return "Averiado"
	return "Desconocido"


func serialize() -> Dictionary:
	return {
		"fuel": fuel,
		"battery": battery,
		"health": health,
		"engine_state": engine_state,
		"heading": _heading,
		"trunk": trunk.serialize() if trunk != null else {},
		"position": {"x": global_position.x, "y": global_position.y},
	}


func deserialize(data: Dictionary) -> void:
	fuel = clampf(float(data.get("fuel", 100.0)), 0.0, 100.0)
	battery = clampf(float(data.get("battery", 100.0)), 0.0, 100.0)
	health = clampf(float(data.get("health", 100.0)), 0.0, 100.0)
	engine_state = int(data.get("engine_state", State.OFF)) as State
	_heading = float(data.get("heading", 0.0))
	var t: Variant = data.get("trunk", {})
	if t is Dictionary and trunk != null:
		trunk.deserialize(t)
	var pos: Variant = data.get("position", {})
	if pos is Dictionary:
		global_position = Vector2(float(pos.get("x", global_position.x)), float(pos.get("y", global_position.y)))
	rotation = _heading
