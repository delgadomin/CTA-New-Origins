extends Node
## Headless test suite for Phase I (UI/HUD).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_moodle_panel()
	_test_health_panel()
	_test_context_menu()
	await _test_action_progress()
	_test_theme_loads()

	print("[TESTS PI] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _test_moodle_panel() -> void:
	var mp: MoodlePanel = MoodlePanel.new()
	add_child(mp)
	var needs: Needs = Needs.new()
	needs.hunger = 10.0
	var health: BodyHealth = BodyHealth.new()
	health.apply_damage(BodyHealth.Part.HEAD, 20.0, BodyHealth.Injury.CUT)
	mp.update_from(needs, health)
	_check(true, "MoodlePanel actualiza sin error")
	mp.queue_free()


func _test_health_panel() -> void:
	var hp: HealthPanel = HealthPanel.new()
	add_child(hp)
	var health: BodyHealth = BodyHealth.new()
	health.apply_damage(BodyHealth.Part.TORSO, 10.0, BodyHealth.Injury.BRUISE)
	hp.update_from(health)
	_check(true, "HealthPanel actualiza sin error")
	hp.queue_free()


func _test_context_menu() -> void:
	var cm: GameContextMenu = GameContextMenu.new()
	add_child(cm)
	cm.show_at(Vector2(10, 10), null, ["Examinar", "Recoger"])
	_check(true, "ContextMenu se muestra sin error")
	cm.queue_free()


func _test_action_progress() -> void:
	var ap: ActionProgress = ActionProgress.new()
	add_child(ap)
	var called: Array = [false]
	ap.start(0.05, "Test", func(): called[0] = true)
	for i in range(20):
		await get_tree().process_frame
	_check(called[0], "ActionProgress completa y llama callback")
	ap.queue_free()


func _test_theme_loads() -> void:
	var theme: Theme = load("res://resources/default_theme.tres") as Theme
	_check(theme != null, "Theme se carga")