extends Node
## Saves a PNG screenshot after N frames when CAPTURE env var is set.
## Usage: set CAPTURE=1 and CAPTURE_PATH (optional) env vars, then run the game.

var _frames: int = 0
var _target: int = 120
var _enabled: bool = false
var _path: String = "user://capture.png"


func _ready() -> void:
	_enabled = OS.get_environment("CAPTURE") == "1"
	if _enabled:
		var p: String = OS.get_environment("CAPTURE_PATH")
		if p != "":
			_path = p
		var scene: String = OS.get_environment("CAPTURE_SCENE")
		if scene != "":
			call_deferred("_change_to_capture_scene", scene)
		print("[ScreenshotHelper] Captura habilitada -> ", _path)


func _change_to_capture_scene(scene_path: String) -> void:
	SceneManager.change_scene(scene_path)


func _process(_delta: float) -> void:
	if not _enabled:
		return
	_frames += 1
	if _frames == _target:
		var img: Image = get_viewport().get_texture().get_image()
		var err: Error = img.save_png(_path)
		if err == OK:
			print("[ScreenshotHelper] Guardado: ", _path)
		else:
			print("[ScreenshotHelper] Error al guardar: ", err)
		_enabled = false
