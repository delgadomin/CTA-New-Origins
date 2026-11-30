class_name PlayerController
extends CharacterBody2D
## Isometric 8-direction player controller with walk/sprint/sneak and noise emission.

enum MoveState {
	IDLE,
	SNEAK,
	WALK,
	SPRINT,
}

@export var walk_speed: float = 180.0
@export var sprint_speed: float = 300.0
@export var sneak_speed: float = 95.0
@export var acceleration: float = 16.0
@export var friction: float = 18.0
@export var footstep_interval_walk: float = 0.42
@export var footstep_interval_sprint: float = 0.26

var facing_index: int = 2 # Default: South
var current_floor: int = 0
var move_state: MoveState = MoveState.IDLE

var _step_timer: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	var raw_input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var target_dir: Vector2 = IsoMath.compensate_iso_input(raw_input)

	var speed: float = _resolve_move_state(raw_input)
	var target_velocity: Vector2 = target_dir * speed

	var rate: float = acceleration if not raw_input.is_zero_approx() else friction
	velocity = velocity.lerp(target_velocity, clampf(delta * rate, 0.0, 1.0))

	move_and_slide()

	if not raw_input.is_zero_approx():
		facing_index = IsoMath.get_direction_index_8(raw_input)
		_sprite.frame = facing_index
		_process_footsteps(delta)
	else:
		_step_timer = 0.0


func _resolve_move_state(raw_input: Vector2) -> float:
	if raw_input.is_zero_approx():
		move_state = MoveState.IDLE
		return 0.0
	if Input.is_action_pressed(&"sneak"):
		move_state = MoveState.SNEAK
		return sneak_speed
	if Input.is_action_pressed(&"sprint"):
		move_state = MoveState.SPRINT
		return sprint_speed
	move_state = MoveState.WALK
	return walk_speed


func _process_footsteps(delta: float) -> void:
	if move_state == MoveState.SNEAK or move_state == MoveState.IDLE:
		return

	var interval: float = footstep_interval_sprint if move_state == MoveState.SPRINT else footstep_interval_walk
	_step_timer += delta
	if _step_timer >= interval:
		_step_timer = 0.0
		var noise_radius: float = 320.0 if move_state == MoveState.SPRINT else 140.0
		EventBus.noise_emitted.emit(global_position, current_floor, noise_radius, get_instance_id())


func get_move_state_name() -> String:
	match move_state:
		MoveState.SNEAK:
			return "Sigilo"
		MoveState.WALK:
			return "Caminando"
		MoveState.SPRINT:
			return "Esprintando"
		_:
			return "Quieto"
