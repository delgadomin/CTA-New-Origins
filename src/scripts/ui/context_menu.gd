class_name GameContextMenu
extends PopupMenu
## Right-click context menu for world objects.

signal action_selected(action: String, target: Node)


func _ready() -> void:
	index_pressed.connect(_on_index_pressed)


func show_at(pos: Vector2, target: Node, actions: Array[String]) -> void:
	clear()
	for a: String in actions:
		add_item(a)
	# Store target in metadata of first item (simplified).
	set_meta("target", target)
	popup(Rect2i(pos, Vector2i(200, 100)))


func _on_index_pressed(index: int) -> void:
	var target: Node = get_meta("target", null)
	var action: String = get_item_text(index)
	action_selected.emit(action, target)