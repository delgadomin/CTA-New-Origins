class_name ItemDatabase
extends RefCounted
## Static, lazily-loaded registry of every item definition in the game.
##
## Data lives in res://data/items.json. Keeping it out of GDScript means the
## content team can add items without risking code regressions, and it keeps the
## simulation layer independent from presentation.

const DATA_PATH: String = "res://data/items.json"
const MIN_SCHEMA_VERSION: int = 1

static var _items: Dictionary = {} # String -> ItemData
static var _loaded: bool = false
static var _load_error: String = ""


static func load_items(force_reload: bool = false) -> bool:
	if _loaded and not force_reload:
		return true

	_items.clear()
	_load_error = ""

	if not FileAccess.file_exists(DATA_PATH):
		_load_error = "No se encontró %s" % DATA_PATH
		push_error("[ItemDatabase] " + _load_error)
		return false

	var file: FileAccess = FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		_load_error = "No se pudo abrir %s (error %d)" % [DATA_PATH, FileAccess.get_open_error()]
		push_error("[ItemDatabase] " + _load_error)
		return false

	var raw_text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw_text)
	if not parsed is Dictionary:
		_load_error = "JSON inválido en %s" % DATA_PATH
		push_error("[ItemDatabase] " + _load_error)
		return false

	var root: Dictionary = parsed
	var schema_version: int = int(root.get("schema_version", 0))
	if schema_version < MIN_SCHEMA_VERSION:
		push_warning("[ItemDatabase] Esquema antiguo (%d). Se intentará cargar igualmente." % schema_version)

	var entries: Variant = root.get("items", [])
	if not entries is Array:
		_load_error = "La clave 'items' no es un array en %s" % DATA_PATH
		push_error("[ItemDatabase] " + _load_error)
		return false

	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var item: ItemData = ItemData.from_dict(entry)
		if item.id.is_empty():
			push_warning("[ItemDatabase] Entrada sin id ignorada.")
			continue
		if _items.has(item.id):
			push_warning("[ItemDatabase] id duplicado '%s'; se conserva el primero." % item.id)
			continue
		_items[item.id] = item

	_loaded = true
	if _items.is_empty():
		_load_error = "No se cargó ningún objeto."
		push_error("[ItemDatabase] " + _load_error)
		return false

	return true


static func get_item(id: String) -> ItemData:
	if not _loaded:
		load_items()
	return _items.get(id, null)


static func has_item(id: String) -> bool:
	return get_item(id) != null


static func all_items() -> Array[ItemData]:
	if not _loaded:
		load_items()
	var result: Array[ItemData] = []
	for item: ItemData in _items.values():
		result.append(item)
	result.sort_custom(func(a: ItemData, b: ItemData) -> bool: return a.id < b.id)
	return result


static func ids() -> PackedStringArray:
	if not _loaded:
		load_items()
	var result: PackedStringArray = PackedStringArray()
	for key: String in _items.keys():
		result.append(key)
	result.sort()
	return result


static func get_load_error() -> String:
	return _load_error


static func get_item_count() -> int:
	if not _loaded:
		load_items()
	return _items.size()


## Returns a list of human-readable problems. Empty means the dataset is sane.
## Used by tools and by the headless test suite.
static func validate() -> PackedStringArray:
	if not _loaded:
		load_items()
	var problems: PackedStringArray = PackedStringArray()
	var seen: Dictionary = {}

	for item: ItemData in _items.values():
		if seen.has(item.id):
			problems.append("id duplicado: %s" % item.id)
		seen[item.id] = true

		if item.id.is_empty():
			problems.append("objeto con id vacío")
		if item.display_name.is_empty():
			problems.append("%s: sin nombre visible" % item.id)
		if item.weight_kg < 0.0:
			problems.append("%s: peso negativo" % item.id)
		if item.stack_max < 1:
			problems.append("%s: stack_max < 1" % item.id)
		if item.container_capacity_kg > 0.0 and item.container_slots < 1:
			problems.append("%s: contenedor sin huecos" % item.id)
		if item.container_capacity_kg <= 0.0 and item.container_slots > 0:
			problems.append("%s: huecos de contenedor sin capacidad" % item.id)
		if item.is_consumable() and item.nutrition <= 0.0 and item.hydration <= 0.0:
			problems.append("%s: consumible sin nutrición ni hidratación" % item.id)

	return problems
