class_name HealthPanel
extends VBoxContainer
## Displays body-part health as a list of labels.

var _labels: Dictionary = {}


func _ready() -> void:
	for part in BodyHealth.Part.values():
		var lbl: Label = Label.new()
		lbl.text = "%s: 100%%" % BodyHealth.PART_NAMES.get(part, "Parte")
		add_child(lbl)
		_labels[part] = lbl


func update_from(health: BodyHealth) -> void:
	if health == null:
		return
	for part in BodyHealth.Part.values():
		if not _labels.has(part):
			continue
		var hp: float = health.get_hp(part)
		var maxhp: float = health.get_max_hp(part)
		var pct: int = int((hp / maxhp) * 100.0) if maxhp > 0.0 else 0
		var lbl: Label = _labels[part] as Label
		lbl.text = "%s: %d%%" % [BodyHealth.PART_NAMES.get(part, "Parte"), pct]
		if health.is_bleeding(part):
			lbl.text += " (sangrando)"
		if health.is_infected(part):
			lbl.text += " (infectado)"