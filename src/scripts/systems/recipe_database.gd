class_name RecipeDatabase
extends RefCounted
## Static registry of recipes loaded from res://data/recipes.json.

static var _recipes: Dictionary = {}
static var _loaded: bool = false


static func load_recipes(force: bool = false) -> bool:
	if _loaded and not force:
		return true
	_recipes.clear()
	var path: String = "res://data/recipes.json"
	if not FileAccess.file_exists(path):
		push_error("[RecipeDatabase] No existe %s" % path)
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return false
	var list: Variant = (parsed as Dictionary).get("recipes", [])
	if not list is Array:
		return false
	for entry: Variant in (list as Array):
		if not entry is Dictionary:
			continue
		var r: RecipeData = RecipeData.from_dict(entry)
		if r.id.is_empty():
			continue
		_recipes[r.id] = r
	_loaded = true
	return true


static func get_recipe(id: String) -> RecipeData:
	if not _loaded:
		load_recipes()
	var v: Variant = _recipes.get(id, null)
	return v as RecipeData


static func get_all_ids() -> Array[String]:
	if not _loaded:
		load_recipes()
	var result: Array[String] = []
	for key: String in _recipes.keys():
		result.append(key)
	return result


static func get_count() -> int:
	if not _loaded:
		load_recipes()
	return _recipes.size()


static func get_by_station(station: String) -> Array[String]:
	if not _loaded:
		load_recipes()
	var result: Array[String] = []
	for key: String in _recipes.keys():
		var r: RecipeData = _recipes[key]
		if r.station == station:
			result.append(key)
	return result


static func validate() -> PackedStringArray:
	if not _loaded:
		load_recipes()
	var problems: PackedStringArray = PackedStringArray()
	if _recipes.is_empty():
		problems.append("No se cargaron recetas.")
	for id: String in _recipes.keys():
		var r: RecipeData = _recipes[id]
		for inp: Dictionary in r.inputs:
			if ItemDatabase.get_item(str(inp.get("item_id", ""))) == null:
				problems.append("Receta '%s': input desconocido '%s'." % [id, inp.get("item_id", "")])
		for out: Dictionary in r.outputs:
			if ItemDatabase.get_item(str(out.get("item_id", ""))) == null:
				problems.append("Receta '%s': output desconocido '%s'." % [id, out.get("item_id", "")])
	return problems
