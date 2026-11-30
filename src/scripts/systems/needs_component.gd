class_name NeedsComponent
extends Node
## Attaches a Needs model to an actor and advances it with game time.

signal needs_changed(needs: Needs)
signal status_changed(flags: Array[String])

@export var hunger_decay: float = 0.08
@export var thirst_decay: float = 0.12

var needs: Needs = Needs.new()
var equipment: EquipmentComponent = null
var _activity: Needs.Activity = Needs.Activity.IDLE
var _indoors: bool = false
var _last_flags: Array[String] = []


func _ready() -> void:
	needs.hunger_decay = hunger_decay
	needs.thirst_decay = thirst_decay
	EventBus.minute_changed.connect(_on_minute_changed)
	EventBus.item_consumed.connect(_on_item_consumed)


func _on_minute_changed(_minute: int, _hour: int) -> void:
	if equipment != null:
		needs.set_clothing(equipment.get_total_insulation(), equipment.get_total_waterproof())
	var ambient: float = _compute_ambient_temperature()
	# Weather effects.
	var wetness_rate: float = WeatherManager.get_wetness_rate()
	if not _indoors and wetness_rate > 0.0:
		needs.set_wetness(needs.wetness + wetness_rate)
	# Clothing waterproof reduces wetness gain.
	if needs.wetness > 0.0 and equipment != null:
		var wp: float = equipment.get_total_waterproof()
		needs.set_wetness(needs.wetness * (1.0 - wp * 0.5))
	ambient += WeatherManager.get_temperature_modifier()
	# Movement modifier from weather applied externally? Store for reference.
	needs.tick_minute(_activity, _indoors, ambient)
	needs_changed.emit(needs)
	var flags: Array[String] = needs.get_status_flags()
	if flags != _last_flags:
		_last_flags = flags
		status_changed.emit(flags)


func _on_item_consumed(item_id: String, _nutrition: float, _hydration: float) -> void:
	var item: ItemData = ItemDatabase.get_item(item_id)
	needs.apply_consumption(item)
	needs_changed.emit(needs)
	var flags: Array[String] = needs.get_status_flags()
	if flags != _last_flags:
		_last_flags = flags
		status_changed.emit(flags)


func set_activity(activity: Needs.Activity) -> void:
	_activity = activity


func set_indoors(value: bool) -> void:
	_indoors = value


func set_wetness(value: float) -> void:
	needs.set_wetness(value)


func get_movement_multiplier() -> float:
	return needs.get_movement_multiplier()


func _compute_ambient_temperature() -> float:
	# Simple ambient curve based on season (month) and hour.
	var month: int = GameTime.month
	var hour: int = GameTime.hour
	var base: float = 18.0
	match month:
		12, 1, 2:
			base = 6.0
		3, 4, 5:
			base = 14.0
		6, 7, 8:
			base = 26.0
		9, 10, 11:
			base = 16.0
	# Diurnal swing +/- 6 degrees.
	var swing: float = 6.0 * sin((float(hour) - 6.0) / 24.0 * TAU)
	return base + swing


func serialize() -> Dictionary:
	return {"needs": needs.serialize()}


func deserialize(data: Dictionary) -> void:
	var src: Variant = data.get("needs", {})
	if src is Dictionary:
		needs.deserialize(src)
