extends Node
## Holds global runtime state, pause handling, and debug flags.

var is_paused: bool = false:
	set(value):
		if is_paused == value:
			return
		is_paused = value
		get_tree().paused = is_paused
		EventBus.game_paused.emit(is_paused)

var debug_mode: bool = false:
	set(value):
		if debug_mode == value:
			return
		debug_mode = value
		EventBus.debug_mode_toggled.emit(debug_mode)

var current_floor: int = 0
var active_save_slot: String = "autosave"
## True while a modal UI (inventory, container, menu) owns the input.
## Gameplay scripts must early-return instead of moving the player.
var ui_modal_open: bool = false
## Player money (fictional currency).
var money: float = 50.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if ui_modal_open:
			EventBus.ui_modal_close_requested.emit()
		else:
			toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"toggle_debug"):
		debug_mode = not debug_mode
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	is_paused = not is_paused


func serialize() -> Dictionary:
	return {
		"current_floor": current_floor,
		"active_save_slot": active_save_slot,
		"money": money,
	}


func deserialize(data: Dictionary) -> void:
	current_floor = int(data.get("current_floor", 0))
	active_save_slot = str(data.get("active_save_slot", "autosave"))
	money = float(data.get("money", 50.0))
