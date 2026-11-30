class_name SkillSet
extends RefCounted
## Tracks experience points and levels for a set of skills.
##
## Level curve: cumulative XP thresholds grow quadratically. Level 1 is
## reached at 100 XP, level 2 at 300, level 3 at 600, etc.

signal xp_gained(skill_id: String, amount: float, new_total: float)
signal level_up(skill_id: String, new_level: int)

var xp: Dictionary = {}  # skill_id -> float


func _init() -> void:
	xp.clear()


func add_xp(skill_id: String, amount: float) -> int:
	if skill_id.is_empty() or amount <= 0.0:
		return get_level(skill_id)
	var before_level: int = get_level(skill_id)
	xp[skill_id] = float(xp.get(skill_id, 0.0)) + amount
	xp_gained.emit(skill_id, amount, float(xp[skill_id]))
	var after_level: int = get_level(skill_id)
	if after_level > before_level:
		level_up.emit(skill_id, after_level)
	return after_level


func get_xp(skill_id: String) -> float:
	return float(xp.get(skill_id, 0.0))


func get_level(skill_id: String) -> int:
	var total: float = get_xp(skill_id)
	var level: int = 0
	while total >= _xp_for_level(level + 1):
		level += 1
		if level >= 20:
			break
	return level


func _xp_for_level(level: int) -> float:
	# Cumulative XP needed to reach `level` (level 0 needs 0).
	if level <= 0:
		return 0.0
	# level n requires 100 * n * (n+1) / 2? Use simpler: 100 * n^2.
	return 100.0 * float(level) * float(level)


func get_level_progress(skill_id: String) -> float:
	var total: float = get_xp(skill_id)
	var level: int = get_level(skill_id)
	var current_threshold: float = _xp_for_level(level)
	var next_threshold: float = _xp_for_level(level + 1)
	var span: float = next_threshold - current_threshold
	if span <= 0.0:
		return 1.0
	return clampf((total - current_threshold) / span, 0.0, 1.0)


func serialize() -> Dictionary:
	return {"xp": xp.duplicate()}


func deserialize(data: Dictionary) -> void:
	xp.clear()
	var src: Variant = data.get("xp", {})
	if src is Dictionary:
		for key: String in (src as Dictionary).keys():
			xp[key] = float((src as Dictionary)[key])
