extends Node
## Handles scene transitions cleanly and safely.


func change_scene(scene_path: String) -> Error:
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: Scene not found at '%s'" % scene_path)
		return ERR_FILE_NOT_FOUND
	GameState.is_paused = false
	return get_tree().change_scene_to_file(scene_path)


func reload_current_scene() -> Error:
	GameState.is_paused = false
	return get_tree().reload_current_scene()


func quit_game() -> void:
	get_tree().quit()
