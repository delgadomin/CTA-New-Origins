class_name HeatSource
extends Interactable
## A stove/campfire that provides heat for cooking recipes.

func _ready() -> void:
	super._ready()
	add_to_group(&"heat_source")
	prompt_label = "Fuente de calor"


func interact(_actor: Node2D) -> void:
	EventBus.notification_pushed.emit("Fuente de calor disponible.", &"info")


func get_prompt_text() -> String:
	return "[E] Fuente de calor"