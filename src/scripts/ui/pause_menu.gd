class_name PauseMenu
extends CanvasLayer
## Pause menu with Resume, Save, Load, Settings, Quit.

@onready var _root: Control = $Root
@onready var _resume: Button = %ResumeButton
@onready var _save: Button = %SaveButton
@onready var _load: Button = %LoadButton
@onready var _settings: Button = %SettingsButton
@onready var _quit: Button = %QuitButton
@onready var _status: Label = %StatusLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.visible = false
	_resume.pressed.connect(_on_resume)
	_save.pressed.connect(_on_save)
	_load.pressed.connect(_on_load)
	_settings.pressed.connect(_on_settings)
	_quit.pressed.connect(_on_quit)


func show_menu() -> void:
	_root.visible = true


func hide_menu() -> void:
	_root.visible = false


func _on_resume() -> void:
	GameState.is_paused = false


func _on_save() -> void:
	if SaveManager.save_slot("autosave"):
		_status.text = "Partida guardada."
	else:
		_status.text = "Error al guardar."


func _on_load() -> void:
	if SaveManager.load_slot("autosave"):
		SceneManager.reload_current_scene()
	else:
		_status.text = "No se pudo cargar."


func _on_settings() -> void:
	_status.text = "Ajustes (pendiente)."


func _on_quit() -> void:
	SceneManager.change_scene("res://scenes/ui/main_menu.tscn")