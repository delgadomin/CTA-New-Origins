class_name DayNightCanvas
extends CanvasModulate
## Modulates the whole canvas based on time of day, season, and weather.

func _ready() -> void:
	color = Color.WHITE
	EventBus.minute_changed.connect(_on_minute_changed)
	_update()


func _on_minute_changed(_minute: int, _hour: int) -> void:
	_update()


func _update() -> void:
	var progress: float = GameTime.get_day_progress()  # 0..1
	# Simple curve: dark at night, bright at day.
	var brightness: float = 0.15
	var tint: Color = Color(0.6, 0.7, 1.0)
	if progress < 0.25 or progress > 0.75:
		brightness = 0.15
		tint = Color(0.5, 0.6, 0.9)
	elif progress < 0.35:
		brightness = lerpf(0.15, 1.0, (progress - 0.25) / 0.1)
		tint = Color(1.0, 0.85, 0.7)
	elif progress < 0.65:
		brightness = 1.0
		tint = Color(1.0, 1.0, 1.0)
	else:
		brightness = lerpf(1.0, 0.15, (progress - 0.65) / 0.1)
		tint = Color(1.0, 0.7, 0.5)
	color = tint * brightness
	color.a = 1.0