class_name SkillDatabase
extends RefCounted
## Static registry of skill definitions loaded from res://data/skills.json.

static var _skills: Dictionary = {}  # id -> Dictionary
static var _loaded: bool = false


static func load_skills(force: bool = false) -> bool:
	if _loaded and not force:
		return true
	_skills.clear()
	var path: String = "res://data/skills.json"
	if not FileAccess.file_exists(path):
		push_error("[SkillDatabase] No existe %s" % path)
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[SkillDatabase] No se pudo abrir %s" % path)
		return false
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("[SkillDatabase] JSON invalido en %s" % path)
		return false
	var data: Dictionary = parsed
	var list: Variant = data.get("skills", [])
	if not list is Array:
		push_error("[SkillDatabase] Falta 'skills' array en %s" % path)
		return false
	for entry: Variant in (list as Array):
		if not entry is Dictionary:
			continue
		var d: Dictionary = entry
		var id: String = str(d.get("id", "")).strip_edges()
		if id.is_empty():
			continue
		_skills[id] = {
			"id": id,
			"name": str(d.get("name", id)),
			"category": str(d.get("category", "misc")),
		}
	_loaded = true
	return true


static func get_skill(id: String) -> Dictionary:
	if not _loaded:
		load_skills()
	return _skills.get(id, {})


static func get_skill_name(id: String) -> String:
	var s: Dictionary = get_skill(id)
	return str(s.get("name", id))


static func get_all_ids() -> Array[String]:
	if not _loaded:
		load_skills()
	var result: Array[String] = []
	for key: String in _skills.keys():
		result.append(key)
	return result


static func get_count() -> int:
	if not _loaded:
		load_skills()
	return _skills.size()


static func validate() -> PackedStringArray:
	if not _loaded:
		load_skills()
	var problems: PackedStringArray = PackedStringArray()
	if _skills.is_empty():
		problems.append("No se cargaron habilidades.")
	for id: String in _skills.keys():
		var s: Dictionary = _skills[id]
		if str(s.get("name", "")).is_empty():
			problems.append("Habilidad '%s' sin nombre." % id)
	return problems
