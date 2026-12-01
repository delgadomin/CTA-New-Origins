class_name TextureCache
extends RefCounted
## Disk cache for procedurally generated textures. Files live in user://cache/.

const CACHE_DIR: String = "user://cache/"
const VERSION: String = "v2"


static func ensure_dir() -> void:
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)


static func cache_path(key: String) -> String:
	return CACHE_DIR + key + "_" + VERSION + ".png"


static func has(key: String) -> bool:
	return FileAccess.file_exists(cache_path(key))


static var last_load_from_cache: bool = false

static func load_tex(key: String) -> ImageTexture:
	var path: String = cache_path(key)
	if not FileAccess.file_exists(path):
		last_load_from_cache = false
		return null
	var img: Image = Image.load_from_file(path)
	if img == null:
		last_load_from_cache = false
		return null
	last_load_from_cache = true
	return ImageTexture.create_from_image(img)


static func save_tex(key: String, tex: ImageTexture) -> void:
	if tex == null:
		return
	ensure_dir()
	var img: Image = tex.get_image()
	if img == null:
		return
	img.save_png(cache_path(key))