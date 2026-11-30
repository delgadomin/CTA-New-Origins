extends Node
## Handles saving and loading game state to user://.

const SAVE_DIR: String = "user://saves/"
const SAVE_EXT: String = ".save"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


func save_slot(slot: String = "autosave") -> bool:
	var data: Dictionary = _collect_state()
	var path: String = SAVE_DIR + slot + SAVE_EXT
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] No se pudo abrir %s para escritura." % path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	EventBus.game_saved.emit(slot)
	return true


func load_slot(slot: String = "autosave") -> bool:
	var path: String = SAVE_DIR + slot + SAVE_EXT
	if not FileAccess.file_exists(path):
		push_warning("[SaveManager] No existe el guardado %s." % path)
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("[SaveManager] Guardado corrupto: %s." % path)
		return false
	_apply_state(parsed)
	EventBus.game_loaded.emit(slot)
	return true


func has_save(slot: String = "autosave") -> bool:
	return FileAccess.file_exists(SAVE_DIR + slot + SAVE_EXT)


func delete_slot(slot: String = "autosave") -> bool:
	var path: String = SAVE_DIR + slot + SAVE_EXT
	if not FileAccess.file_exists(path):
		return false
	return DirAccess.remove_absolute(path) == OK


func _collect_state() -> Dictionary:
	var player: Node = _get_player()
	var player_data: Dictionary = {}
	if player != null:
		player_data = {
			"position": {"x": player.global_position.x, "y": player.global_position.y},
			"current_floor": player.current_floor if "current_floor" in player else 0,
			"inventory": player.get_inventory().serialize() if player.get_inventory() != null else {},
			"needs": player.get_needs().serialize() if player.get_needs() != null else {},
			"body_health": player.get_body_health().serialize() if player.get_body_health() != null else {},
			"skills": player.get_skills().serialize() if player.get_skills() != null else {},
			"equipment": player.get_equipment().serialize() if player.get_equipment() != null else {},
		}
	return {
		"version": 1,
		"game_time": GameTime.serialize(),
		"game_state": GameState.serialize(),
		"crime": CrimeManager.serialize(),
		"weather": WeatherManager.serialize(),
		"events": EventManager.serialize(),
		"player": player_data,
	}


func _apply_state(data: Dictionary) -> void:
	if data.has("game_time"):
		GameTime.deserialize(data["game_time"])
	if data.has("game_state"):
		GameState.deserialize(data["game_state"])
	if data.has("crime"):
		CrimeManager.deserialize(data["crime"])
	if data.has("weather"):
		WeatherManager.deserialize(data["weather"])
	if data.has("events"):
		EventManager.deserialize(data["events"])
	var player: Node = _get_player()
	var pd: Variant = data.get("player", {})
	if player != null and pd is Dictionary:
		var p: Dictionary = pd
		if p.has("position"):
			var pos: Dictionary = p["position"]
			player.global_position = Vector2(float(pos.get("x", 0.0)), float(pos.get("y", 0.0)))
		if player.has_method("current_floor"):
			pass
		if p.has("inventory") and player.get_inventory() != null:
			player.get_inventory().deserialize(p["inventory"])
		if p.has("needs") and player.get_needs() != null:
			player.get_needs().deserialize(p["needs"])
		if p.has("body_health") and player.get_body_health() != null:
			player.get_body_health().deserialize(p["body_health"])
		if p.has("skills") and player.get_skills() != null:
			player.get_skills().deserialize(p["skills"])
		if p.has("equipment") and player.get_equipment() != null:
			player.get_equipment().deserialize(p["equipment"])


func _get_player() -> Node:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var players: Array = tree.get_nodes_in_group(&"player")
	if players.is_empty():
		return null
	return players[0]