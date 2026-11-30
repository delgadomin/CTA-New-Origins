extends Control

func _ready() -> void:
	var btn: Button = get_node_or_null("VBox/BackButton") as Button
	if btn != null:
		btn.pressed.connect(_on_back_pressed)


func _on_back_pressed() -> void:
	SceneManager.change_scene("res://scenes/ui/main_menu.tscn")