class_name MainMenu
extends Control
## Main menu with New Game, Load, Settings, Credits, Quit.

@onready var _new_game: Button = %NewGameButton
@onready var _load_game: Button = %LoadGameButton
@onready var _settings: Button = %SettingsButton
@onready var _credits: Button = %CreditsButton
@onready var _quit: Button = %QuitButton
@onready var _status: Label = %StatusLabel


func _ready() -> void:
	_new_game.pressed.connect(_on_new_game)
	_load_game.pressed.connect(_on_load_game)
	_settings.pressed.connect(_on_settings)
	_credits.pressed.connect(_on_credits)
	_quit.pressed.connect(_on_quit)
	_load_game.disabled = not SaveManager.has_save("autosave")


func _on_new_game() -> void:
	GameState.money = 50.0
	GameState.current_floor = 0
	GameState.ui_modal_open = false
	SceneManager.change_scene("res://scenes/main/main.tscn")


func _on_load_game() -> void:
	if SaveManager.load_slot("autosave"):
		SceneManager.change_scene("res://scenes/main/main.tscn")
	else:
		_status.text = "No se pudo cargar el guardado."


func _on_settings() -> void:
	_status.text = "Ajustes (pendiente de implementacion detallada)."


func _on_credits() -> void:
	SceneManager.change_scene("res://scenes/ui/credits_screen.tscn")


func _on_quit() -> void:
	SceneManager.quit_game()