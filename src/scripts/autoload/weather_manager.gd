extends Node
## Manages weather conditions that change with seasons and time.

signal weather_changed(weather: int)

enum Weather { CLEAR, CLOUDY, RAIN, STORM, FOG, SNOW }

var current_weather: Weather = Weather.CLEAR
var _timer: float = 0.0
var _change_interval: float = 120.0  # game minutes


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	EventBus.minute_changed.connect(_on_minute_changed)
	_pick_weather()


func _on_minute_changed(_minute: int, _hour: int) -> void:
	_timer += 1.0
	if _timer >= _change_interval:
		_timer = 0.0
		_pick_weather()


func _pick_weather() -> void:
	var season: StringName = GameTime.get_season_name()
	var r: float = randf()
	var new_weather: Weather = Weather.CLEAR
	match season:
		&"Invierno":
			if r < 0.25:
				new_weather = Weather.SNOW
			elif r < 0.45:
				new_weather = Weather.FOG
			elif r < 0.65:
				new_weather = Weather.CLOUDY
			elif r < 0.75:
				new_weather = Weather.RAIN
			else:
				new_weather = Weather.CLEAR
		&"Primavera":
			if r < 0.2:
				new_weather = Weather.RAIN
			elif r < 0.35:
				new_weather = Weather.CLOUDY
			elif r < 0.4:
				new_weather = Weather.STORM
			else:
				new_weather = Weather.CLEAR
		&"Verano":
			if r < 0.1:
				new_weather = Weather.STORM
			elif r < 0.2:
				new_weather = Weather.RAIN
			elif r < 0.35:
				new_weather = Weather.CLOUDY
			else:
				new_weather = Weather.CLEAR
		&"Otoño":
			if r < 0.3:
				new_weather = Weather.RAIN
			elif r < 0.45:
				new_weather = Weather.FOG
			elif r < 0.6:
				new_weather = Weather.CLOUDY
			else:
				new_weather = Weather.CLEAR
	if new_weather != current_weather:
		current_weather = new_weather
		weather_changed.emit(current_weather)
		EventBus.notification_pushed.emit("Tiempo: %s" % get_weather_name(), &"info")


func get_weather_name() -> String:
	match current_weather:
		Weather.CLEAR:
			return "Despejado"
		Weather.CLOUDY:
			return "Nublado"
		Weather.RAIN:
			return "Lluvia"
		Weather.STORM:
			return "Tormenta"
		Weather.FOG:
			return "Niebla"
		Weather.SNOW:
			return "Nieve"
	return "Despejado"


## Wetness increase per minute outdoors.
func get_wetness_rate() -> float:
	match current_weather:
		Weather.RAIN:
			return 0.05
		Weather.STORM:
			return 0.1
		Weather.SNOW:
			return 0.02
	return 0.0


## Temperature modifier (Celsius) applied to ambient.
func get_temperature_modifier() -> float:
	match current_weather:
		Weather.RAIN:
			return -2.0
		Weather.STORM:
			return -4.0
		Weather.SNOW:
			return -8.0
		Weather.FOG:
			return -1.0
	return 0.0


## Movement speed multiplier.
func get_movement_modifier() -> float:
	match current_weather:
		Weather.STORM:
			return 0.85
		Weather.SNOW:
			return 0.9
		Weather.FOG:
			return 0.95
	return 1.0


## Visibility range multiplier.
func get_visibility_modifier() -> float:
	match current_weather:
		Weather.FOG:
			return 0.4
		Weather.RAIN:
			return 0.7
		Weather.STORM:
			return 0.5
		Weather.SNOW:
			return 0.6
	return 1.0


func serialize() -> Dictionary:
	return {"current_weather": current_weather, "timer": _timer}


func deserialize(data: Dictionary) -> void:
	current_weather = int(data.get("current_weather", Weather.CLEAR)) as Weather
	_timer = float(data.get("timer", 0.0))