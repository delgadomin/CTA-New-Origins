class_name BodyHealthComponent
extends Node
## Attaches a BodyHealth model to an actor and advances it with game time.

signal health_changed(health: BodyHealth)
signal part_damaged(part: BodyHealth.Part, amount: float)
signal died()

var body_health: BodyHealth = BodyHealth.new()
var _was_dead: bool = false


func _ready() -> void:
	EventBus.minute_changed.connect(_on_minute_changed)


func _on_minute_changed(_minute: int, _hour: int) -> void:
	body_health.tick(1)
	health_changed.emit(body_health)
	if body_health.is_dead() and not _was_dead:
		_was_dead = true
		died.emit()


func apply_damage(part: BodyHealth.Part, amount: float, injury: BodyHealth.Injury = BodyHealth.Injury.NONE) -> void:
	body_health.apply_damage(part, amount, injury)
	part_damaged.emit(part, amount)
	health_changed.emit(body_health)
	if body_health.is_dead() and not _was_dead:
		_was_dead = true
		died.emit()


func heal(part: BodyHealth.Part, amount: float) -> void:
	body_health.heal(part, amount)
	health_changed.emit(body_health)


func bandage(part: BodyHealth.Part) -> bool:
	var ok: bool = body_health.bandage(part)
	if ok:
		health_changed.emit(body_health)
	return ok


func disinfect(part: BodyHealth.Part) -> void:
	body_health.disinfect(part)
	health_changed.emit(body_health)


func get_overall_health() -> float:
	return body_health.get_overall_health()


func serialize() -> Dictionary:
	return {"body_health": body_health.serialize()}


func deserialize(data: Dictionary) -> void:
	var src: Variant = data.get("body_health", {})
	if src is Dictionary:
		body_health.deserialize(src)
	_was_dead = body_health.is_dead()
