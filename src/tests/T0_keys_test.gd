extends Node
## Reproduces the black-screen bug: press debug keys 1-4,0 in main scene.

var _passes: int = 0
var _failures: int = 0
var _errors: Array[String] = []


func _ready() -> void:
	# Load main scene.
	var main_scene: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
	if main_scene == null:
		print("[T0] FAIL: main scene not found")
		get_tree().quit(1)
		return
	var inst: Node = main_scene.instantiate()
	add_child(inst)
	for i in range(30):
		await get_tree().process_frame

	# Simulate key presses.
	for key in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_0]:
		var ev: InputEventKey = InputEventKey.new()
		ev.physical_keycode = key
		ev.pressed = true
		Input.parse_input_event(ev)
		# Wait up to 60 frames.
		for j in range(60):
			await get_tree().process_frame
		print("[T0] After key ", key, " frames done")

	# Check world still has ground layer with cells.
	var world: Node = inst.get_node_or_null("TestWorld")
	if world != null and world.has_method("get_edge_counts"):
		print("[T0] edge counts: ", world.get_edge_counts())
	print("[T0] DONE")
	get_tree().quit(0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass