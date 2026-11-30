extends Node
## Manages in-game calendar, clock, and seasonal progression.

enum Season {
	SPRING,
	SUMMER,
	AUTUMN,
	WINTER,
}

const SEASON_NAMES: Dictionary = {
	Season.SPRING: &"Primavera",
	Season.SUMMER: &"Verano",
	Season.AUTUMN: &"Otoño",
	Season.WINTER: &"Invierno",
}

const DAYS_PER_MONTH: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

## Real seconds per in-game minute (e.g., 1.0 = 1 real second equals 1 game minute).
@export var seconds_per_game_minute: float = 1.0

const TIME_SPEED_PRESETS: Array[float] = [1.0, 15.0, 90.0]

var year: int = 2026
var month: int = 5
var day: int = 15
var hour: int = 8
var minute: int = 0
var time_scale: float = 1.0
var is_running: bool = true
## Total in-game minutes elapsed since the save was created. Used by spoilage,
## routines and any system that needs a monotonic clock.
var elapsed_minutes: int = 0

var _accumulator: float = 0.0
var _current_season: Season = Season.SPRING
var _speed_preset_idx: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_update_season()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_modal_open:
		return
	if event.is_action_pressed(&"cycle_time_speed"):
		_speed_preset_idx = (_speed_preset_idx + 1) % TIME_SPEED_PRESETS.size()
		time_scale = TIME_SPEED_PRESETS[_speed_preset_idx]
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not is_running or time_scale <= 0.0:
		return

	_accumulator += delta * time_scale
	while _accumulator >= seconds_per_game_minute:
		_accumulator -= seconds_per_game_minute
		_advance_minute()


func _advance_minute() -> void:
	minute += 1
	elapsed_minutes += 1
	if minute >= 60:
		minute = 0
		_advance_hour()
	EventBus.minute_changed.emit(minute, hour)


func _advance_hour() -> void:
	hour += 1
	if hour >= 24:
		hour = 0
		_advance_day()
	EventBus.hour_changed.emit(hour)


func _advance_day() -> void:
	day += 1
	var max_days: int = DAYS_PER_MONTH[month - 1]
	if day > max_days:
		day = 1
		month += 1
		if month > 12:
			month = 1
			year += 1
		_update_season()
	EventBus.day_changed.emit(day, month, year)


func _update_season() -> void:
	var next_season: Season
	match month:
		3, 4, 5:
			next_season = Season.SPRING
		6, 7, 8:
			next_season = Season.SUMMER
		9, 10, 11:
			next_season = Season.AUTUMN
		_:
			next_season = Season.WINTER

	if next_season != _current_season:
		_current_season = next_season
		EventBus.season_changed.emit(SEASON_NAMES[_current_season])


func get_time_string() -> String:
	return "%02d:%02d" % [hour, minute]


func get_date_string() -> String:
	return "%02d/%02d/%04d" % [day, month, year]


func get_season_name() -> StringName:
	return SEASON_NAMES[_current_season]


## Returns normalized time of day in [0.0, 1.0) for day/night lighting curves.
func get_day_progress() -> float:
	return (float(hour) * 60.0 + float(minute)) / 1440.0


## Monotonic in-game clock in minutes. Use this for spoilage and durations.
func get_elapsed_minutes() -> int:
	return elapsed_minutes


func serialize() -> Dictionary:
	return {
		"year": year,
		"month": month,
		"day": day,
		"hour": hour,
		"minute": minute,
		"time_scale": time_scale,
		"elapsed_minutes": elapsed_minutes,
	}


func deserialize(data: Dictionary) -> void:
	year = int(data.get("year", 2026))
	month = clampi(int(data.get("month", 5)), 1, 12)
	day = clampi(int(data.get("day", 15)), 1, DAYS_PER_MONTH[month - 1])
	hour = clampi(int(data.get("hour", 8)), 0, 23)
	minute = clampi(int(data.get("minute", 0)), 0, 59)
	time_scale = float(data.get("time_scale", 1.0))
	elapsed_minutes = maxi(0, int(data.get("elapsed_minutes", 0)))
	_update_season()
