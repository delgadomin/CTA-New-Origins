extends Node
## Schedules and triggers random world events.

signal event_triggered(event_name: String)

var _timer: float = 0.0
var _interval: float = 180.0  # game minutes


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	EventBus.minute_changed.connect(_on_minute_changed)


func _on_minute_changed(_minute: int, _hour: int) -> void:
	_timer += 1.0
	if _timer >= _interval:
		_timer = 0.0
		_trigger_random_event()


func _trigger_random_event() -> void:
	var r: float = randf()
	var event_name: String = ""
	if r < 0.25:
		event_name = "Corte de luz"
		# Toggle lights? Notify only for MVP.
	elif r < 0.45:
		event_name = "Lluvia repentina"
		WeatherManager.current_weather = WeatherManager.Weather.RAIN
		WeatherManager.weather_changed.emit(WeatherManager.current_weather)
	elif r < 0.6:
		event_name = "Hallazgo"
		# Spawn a random item near player (notify).
	elif r < 0.75:
		event_name = "Incidente menor"
	else:
		event_name = "Nada ocurre"
	if event_name != "Nada ocurre":
		event_triggered.emit(event_name)
		EventBus.notification_pushed.emit("Evento: %s" % event_name, &"info")


func serialize() -> Dictionary:
	return {"timer": _timer}


func deserialize(data: Dictionary) -> void:
	_timer = float(data.get("timer", 0.0))