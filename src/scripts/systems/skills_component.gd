class_name SkillsComponent
extends Node
## Wraps a SkillSet for an actor and exposes serialization.

signal xp_changed(skill_id: String, new_xp: float, new_level: int)

var skills: SkillSet = SkillSet.new()


func _ready() -> void:
	SkillDatabase.load_skills()


func add_xp(skill_id: String, amount: float) -> int:
	var level: int = skills.add_xp(skill_id, amount)
	xp_changed.emit(skill_id, skills.get_xp(skill_id), level)
	return level


func get_level(skill_id: String) -> int:
	return skills.get_level(skill_id)


func get_xp(skill_id: String) -> float:
	return skills.get_xp(skill_id)


func serialize() -> Dictionary:
	return {"skills": skills.serialize()}


func deserialize(data: Dictionary) -> void:
	var src: Variant = data.get("skills", {})
	if src is Dictionary:
		skills.deserialize(src)
