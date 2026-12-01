class_name MoodlePanel
extends VBoxContainer
## Displays status moodles (hunger, thirst, fatigue, etc.) as colored icons.

var needs: Needs = null

var _icons: Dictionary = {}


func _ready() -> void:
	# Create icon labels for each moodle.
	for mood in ["Hambre", "Sed", "Fatiga", "Frío", "Calor", "Dolor", "Estrés"]:
		var lbl: Label = Label.new()
		lbl.text = mood
		lbl.visible = false
		add_child(lbl)
		_icons[mood] = lbl


func update_from(needs_ref: Needs, health: BodyHealth) -> void:
	if needs_ref == null:
		return
	_set_visible("Hambre", needs_ref.hunger < 30.0)
	_set_visible("Sed", needs_ref.thirst < 30.0)
	_set_visible("Fatiga", needs_ref.fatigue > 70.0)
	_set_visible("Frío", needs_ref.body_temperature < 35.0)
	_set_visible("Calor", needs_ref.body_temperature > 39.0)
	_set_visible("Estrés", needs_ref.stress > 60.0)
	if health != null:
		_set_visible("Dolor", health.get_overall_health() < 0.7)


func _set_visible(mood: String, v: bool) -> void:
	if _icons.has(mood):
		(_icons[mood] as Label).visible = v