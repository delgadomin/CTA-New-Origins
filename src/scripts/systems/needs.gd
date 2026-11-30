class_name Needs
extends RefCounted
## Pure-data model of a character's vital needs.
##
## All values are in the range [0, 100] except body_temperature (Celsius).
## Decay is applied per in-game minute through `tick_minute`. The class has
## no node or scene dependencies so it can be unit-tested headlessly and
## serialized for save games.

enum Activity {
	IDLE,
	SNEAK,
	WALK,
	SPRINT,
	SLEEP,
}

const MIN_TEMP: float = 30.0
const MAX_TEMP: float = 42.0
const NORMAL_TEMP: float = 36.5

var hunger: float = 100.0
var thirst: float = 100.0
var fatigue: float = 0.0
var body_temperature: float = NORMAL_TEMP
var stress: float = 0.0
var morale: float = 50.0

var wetness: float = 0.0
var clothing_insulation: float = 0.0
var clothing_waterproof: float = 0.0

# Decay rates per game minute.
@export var hunger_decay: float = 0.08
@export var thirst_decay: float = 0.12
@export var fatigue_walk: float = 0.03
@export var fatigue_sprint: float = 0.12
@export var fatigue_sneak: float = 0.02
@export var fatigue_idle_recovery: float = -0.05
@export var fatigue_sleep_recovery: float = -0.5
@export var stress_decay: float = 0.05
@export var morale_drift: float = 0.02


func _init() -> void:
	reset()


func reset() -> void:
	hunger = 100.0
	thirst = 100.0
	fatigue = 0.0
	body_temperature = NORMAL_TEMP
	stress = 0.0
	morale = 50.0
	wetness = 0.0


## Advances all needs by one in-game minute.
func tick_minute(activity: Activity, indoors: bool, ambient_temperature: float) -> void:
	# --- Hunger ---
	var hunger_rate: float = hunger_decay
	if activity == Activity.SPRINT:
		hunger_rate *= 1.5
	hunger = maxf(0.0, hunger - hunger_rate)

	# --- Thirst ---
	var thirst_rate: float = thirst_decay
	if activity == Activity.SPRINT:
		thirst_rate *= 1.6
	if ambient_temperature > 28.0:
		thirst_rate *= 1.25
	thirst = maxf(0.0, thirst - thirst_rate)

	# --- Fatigue ---
	var fatigue_delta: float = 0.0
	match activity:
		Activity.IDLE:
			fatigue_delta = fatigue_idle_recovery
		Activity.SNEAK:
			fatigue_delta = fatigue_sneak
		Activity.WALK:
			fatigue_delta = fatigue_walk
		Activity.SPRINT:
			fatigue_delta = fatigue_sprint
		Activity.SLEEP:
			fatigue_delta = fatigue_sleep_recovery
	if indoors and activity == Activity.IDLE:
		fatigue_delta *= 1.25
	fatigue = clampf(fatigue + fatigue_delta, 0.0, 100.0)

	# --- Body temperature ---
	_update_temperature(activity, indoors, ambient_temperature)

	# --- Wetness ---
	if indoors:
		wetness = maxf(0.0, wetness - 0.02)
	else:
		wetness = clampf(wetness, 0.0, 1.0)

	# --- Stress ---
	var stress_delta: float = -stress_decay
	if hunger < 20.0 or thirst < 20.0:
		stress_delta += 0.04
	if body_temperature < 35.0 or body_temperature > 39.0:
		stress_delta += 0.06
	if fatigue > 90.0:
		stress_delta += 0.03
	stress = clampf(stress + stress_delta, 0.0, 100.0)

	# --- Morale ---
	var morale_delta: float = (50.0 - morale) * 0.001
	morale_delta -= stress * 0.005
	if hunger > 60.0 and thirst > 60.0:
		morale_delta += 0.01
	morale = clampf(morale + morale_delta, 0.0, 100.0)


func _update_temperature(activity: Activity, indoors: bool, ambient: float) -> void:
	var env_temp: float = ambient
	if indoors:
		env_temp = maxf(ambient, 18.0)

	var insulation: float = clampf(clothing_insulation * (1.0 - wetness * 0.6), 0.0, 0.95)
	var heat_gain: float = 0.0
	match activity:
		Activity.SPRINT:
			heat_gain = 0.08
		Activity.WALK:
			heat_gain = 0.03
		Activity.SNEAK:
			heat_gain = 0.01
		_:
			heat_gain = 0.0
	var heat_loss: float = (body_temperature - env_temp) * (1.0 - insulation) * 0.015
	body_temperature = clampf(body_temperature - heat_loss + heat_gain, MIN_TEMP, MAX_TEMP)


## Applies the effects of consuming an item.
func apply_consumption(item: ItemData) -> void:
	if item == null:
		return
	hunger = clampf(hunger + item.nutrition, 0.0, 100.0)
	thirst = clampf(thirst + item.hydration, 0.0, 100.0)
	fatigue = clampf(fatigue - item.fatigue_relief, 0.0, 100.0)
	stress = clampf(stress - item.stress_relief, 0.0, 100.0)
	morale = clampf(morale + item.morale_boost, 0.0, 100.0)
	body_temperature = clampf(body_temperature + item.temperature_effect, MIN_TEMP, MAX_TEMP)


## Multiplier applied to movement speed (1.0 = normal).
func get_movement_multiplier() -> float:
	var mult: float = 1.0
	if hunger < 20.0:
		mult *= 0.85
	if thirst < 20.0:
		mult *= 0.75
	if fatigue > 80.0:
		mult *= 0.85
	if fatigue > 95.0:
		mult *= 0.6
	if body_temperature < 35.0 or body_temperature > 39.0:
		mult *= 0.7
	return clampf(mult, 0.3, 1.2)


func get_status_flags() -> Array[String]:
	var flags: Array[String] = []
	if hunger < 20.0:
		flags.append("Hambriento")
	if thirst < 20.0:
		flags.append("Deshidratado")
	if fatigue > 80.0:
		flags.append("Cansado")
	if fatigue > 95.0:
		flags.append("Agotado")
	if body_temperature < 35.0:
		flags.append("Hipotermia")
	if body_temperature > 39.0:
		flags.append("Hipertermia")
	if stress > 70.0:
		flags.append("Estresado")
	if morale < 25.0:
		flags.append("Desanimado")
	return flags


func set_clothing(insulation: float, waterproof: float) -> void:
	clothing_insulation = clampf(insulation, 0.0, 1.0)
	clothing_waterproof = clampf(waterproof, 0.0, 1.0)


func set_wetness(value: float) -> void:
	wetness = clampf(value, 0.0, 1.0)


func serialize() -> Dictionary:
	return {
		"hunger": hunger,
		"thirst": thirst,
		"fatigue": fatigue,
		"body_temperature": body_temperature,
		"stress": stress,
		"morale": morale,
		"wetness": wetness,
		"clothing_insulation": clothing_insulation,
		"clothing_waterproof": clothing_waterproof,
	}


func deserialize(data: Dictionary) -> void:
	hunger = clampf(float(data.get("hunger", 100.0)), 0.0, 100.0)
	thirst = clampf(float(data.get("thirst", 100.0)), 0.0, 100.0)
	fatigue = clampf(float(data.get("fatigue", 0.0)), 0.0, 100.0)
	body_temperature = clampf(float(data.get("body_temperature", NORMAL_TEMP)), MIN_TEMP, MAX_TEMP)
	stress = clampf(float(data.get("stress", 0.0)), 0.0, 100.0)
	morale = clampf(float(data.get("morale", 50.0)), 0.0, 100.0)
	wetness = clampf(float(data.get("wetness", 0.0)), 0.0, 1.0)
	clothing_insulation = clampf(float(data.get("clothing_insulation", 0.0)), 0.0, 1.0)
	clothing_waterproof = clampf(float(data.get("clothing_waterproof", 0.0)), 0.0, 1.0)
