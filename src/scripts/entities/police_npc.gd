class_name PoliceNPC
extends NPC
## Fictional police officer that chases and arrests wanted players.

@export var chase_speed: float = 150.0
@export var arrest_distance: float = 24.0
@export var fine_amount: float = 100.0

var _target: Node2D = null
var _arresting: bool = false


func _ready() -> void:
	super._ready()
	npc_name = "Policía"
	add_to_group(&"police")


func _physics_process(delta: float) -> void:
	if CrimeManager.get_wanted_level() <= 0:
		# Patrol like normal NPC.
		super._physics_process(delta)
		return
	# Find player.
	if _target == null or not is_instance_valid(_target):
		var players: Array = get_tree().get_nodes_in_group(&"player")
		if not players.is_empty():
			_target = players[0] as Node2D
	if _target == null:
		super._physics_process(delta)
		return
	var to_player: Vector2 = _target.global_position - global_position
	var dist: float = to_player.length()
	if dist < arrest_distance:
		if not _arresting:
			_arresting = true
			_arrest(_target)
		return
	velocity = to_player.normalized() * chase_speed
	move_and_slide()


func _arrest(player: Node2D) -> void:
	if CrimeManager.get_wanted_level() <= 0:
		_arresting = false
		return
	EventBus.notification_pushed.emit("¡Arrestado! Multa de %.2f." % fine_amount, &"error")
	CrimeManager.wanted_level = 0
	CrimeManager.wanted_changed.emit(0)
	if GameState.money >= fine_amount:
		GameState.money -= fine_amount
	else:
		GameState.money = 0.0
	# Teleport player to "station" (origin).
	if player != null:
		player.global_position = Vector2(0.0, 0.0)
	_arresting = false