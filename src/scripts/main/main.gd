extends Node2D
## Main entry point scene for Phase 1 verification.
##
## Displays live GameTime, pause state, debug toggle, and engine license metadata.

@onready var _clock_label: Label = %ClockLabel
@onready var _status_label: Label = %StatusLabel
@onready var _license_label: Label = %LicenseInfoLabel


func _ready() -> void:
	EventBus.minute_changed.connect(_on_minute_changed)
	EventBus.game_paused.connect(_on_game_paused)
	EventBus.debug_mode_toggled.connect(_on_debug_mode_toggled)

	_update_clock()
	_update_status()
	_update_license_info()


func _on_minute_changed(_minute: int, _hour: int) -> void:
	_update_clock()


func _on_game_paused(_is_paused: bool) -> void:
	_update_status()


func _on_debug_mode_toggled(_enabled: bool) -> void:
	_update_status()


func _update_clock() -> void:
	_clock_label.text = "Fecha: %s | Hora: %s | Estación: %s" % [
		GameTime.get_date_string(),
		GameTime.get_time_string(),
		String(GameTime.get_season_name()),
	]


func _update_status() -> void:
	var pause_text: String = "PAUSADO" if GameState.is_paused else "EN EJECUCIÓN"
	var debug_text: String = "ON" if GameState.debug_mode else "OFF"
	_status_label.text = "Estado: %s | Debug (F3): %s | Pausa: Esc" % [pause_text, debug_text]


func _update_license_info() -> void:
	var licenses: Dictionary = Engine.get_license_info()
	var version_info: Dictionary = Engine.get_version_info()
	_license_label.text = "Godot %s | Componentes de terceros registrados: %d (Engine.get_license_info)" % [
		version_info.get("string", "4.x"),
		licenses.size(),
	]
