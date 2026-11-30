class_name StreetLamp
extends Node2D
## Automatic street lamp that turns on at dusk/night and casts 2D shadows.

@export var light_color: Color = Color(1.0, 0.85, 0.58, 1.0)
@export var light_energy: float = 1.15
@export var light_scale: float = 2.2

var _light: PointLight2D
var _is_lit: bool = false


func _ready() -> void:
	_light = PointLight2D.new()
	_light.texture = LightTextureFactory.create_radial_light(256)
	_light.color = light_color
	_light.energy = 0.0
	_light.texture_scale = light_scale
	_light.shadow_enabled = true
	_light.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
	_light.position = Vector2(0.0, -42.0)
	add_child(_light)

	EventBus.hour_changed.connect(_on_hour_changed)
	_evaluate_schedule(GameTime.hour)


func _on_hour_changed(hour: int) -> void:
	_evaluate_schedule(hour)


func _evaluate_schedule(hour: int) -> void:
	var should_be_lit: bool = (hour >= 20 or hour < 7)
	if should_be_lit == _is_lit:
		return
	_is_lit = should_be_lit
	var target_energy: float = light_energy if _is_lit else 0.0
	var tween: Tween = create_tween()
	tween.tween_property(_light, "energy", target_energy, 0.6)
