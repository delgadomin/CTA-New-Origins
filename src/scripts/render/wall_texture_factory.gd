class_name WallTextureFactory
extends RefCounted
## Procedural thin wall faces for isometric edge rendering. Original placeholder art.

enum PieceKind { STRAIGHT, CORNER, DOOR_CLOSED, DOOR_OPEN, WINDOW, HALF_WALL }
enum Side { NORTH, WEST }

const TEXTURE_WIDTH: int = 128
const TEXTURE_HEIGHT: int = 256
const WALL_HEIGHT_PX: int = 192
const GENERATOR_VERSION: String = "wall-edge-v3"
const DEFAULT_TINT: Color = Color("#827a70")
static var _memory_cache: Dictionary = {}


static func clear_memory_cache() -> void:
	_memory_cache.clear()


static func create_piece(
	kind: int,
	side: int,
	tint: Color = DEFAULT_TINT,
	seed: int = 0
) -> ImageTexture:
	var parameters: String = "%s|%d|%d|%s|%d|%d|%d|%d" % [
		GENERATOR_VERSION,
		kind,
		side,
		tint.to_html(true),
		seed,
		TEXTURE_WIDTH,
		TEXTURE_HEIGHT,
		WALL_HEIGHT_PX,
	]
	var digest: String = parameters.sha256_text()
	var cache_key: String = "wall_" + digest
	if _memory_cache.has(cache_key):
		TextureCache.last_load_from_cache = true
		return _memory_cache[cache_key] as ImageTexture
	var cached: ImageTexture = TextureCache.load_tex(cache_key)
	if cached != null:
		_memory_cache[cache_key] = cached
		StartupProfiler.mark("wall_texture_cache_hit")
		return cached

	var started_usec: int = Time.get_ticks_usec()
	var image: Image = Image.create(TEXTURE_WIDTH, TEXTURE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	var first_row: int = 0
	if kind == PieceKind.HALF_WALL:
		first_row = TEXTURE_HEIGHT - int(float(WALL_HEIGHT_PX) * 0.5 / 0.75)
	for y in range(first_row, TEXTURE_HEIGHT):
		for x in range(TEXTURE_WIDTH):
			var band: float = 0.94 if int(float(x) / 8.0) % 2 == 0 else 1.0
			var vertical: float = 0.90 + 0.10 * float(y - first_row) / float(maxi(1, TEXTURE_HEIGHT - first_row))
			var side_shade: float = 0.82 if side == Side.WEST else 1.0
			var grain: float = 0.98 + float(posmod(x * 3 + y * 7 + seed, 8)) * 0.006
			image.set_pixel(x, y, Color(
				clampf(tint.r * band * vertical * side_shade * grain, 0.0, 1.0),
				clampf(tint.g * band * vertical * side_shade * grain, 0.0, 1.0),
				clampf(tint.b * band * vertical * side_shade * grain, 0.0, 1.0),
				1.0
			))

	match kind:
		PieceKind.CORNER:
			_fill_rect(image, Rect2i(59, 48, 10, 180), tint.darkened(0.28))
		PieceKind.DOOR_CLOSED:
			_fill_rect(image, Rect2i(28, 79, 72, TEXTURE_HEIGHT - 79), Color("#3d3027"))
			_fill_rect(image, Rect2i(33, 84, 62, TEXTURE_HEIGHT - 84), tint.darkened(0.38))
			_fill_rect(image, Rect2i(38, 90, 2, TEXTURE_HEIGHT - 90), tint.lightened(0.16))
			_fill_rect(image, Rect2i(86, 164, 5, 5), Color("#c5a45e"))
		PieceKind.DOOR_OPEN:
			_fill_rect(image, Rect2i(28, 79, 72, TEXTURE_HEIGHT - 79), Color("#211c18"))
			_fill_rect(image, Rect2i(29, 100, 34, 156), tint.darkened(0.30))
			_fill_rect(image, Rect2i(57, 178, 4, 5), Color("#c5a45e"))
		PieceKind.WINDOW:
			_fill_rect(image, Rect2i(27, 105, 74, 65), tint.darkened(0.40))
			_fill_rect(image, Rect2i(33, 111, 62, 53), Color("#65747a"))
			_fill_rect(image, Rect2i(62, 111, 3, 53), tint.lightened(0.25))
			_fill_rect(image, Rect2i(33, 135, 62, 3), tint.lightened(0.25))
		PieceKind.HALF_WALL:
			_fill_rect(image, Rect2i(0, first_row, TEXTURE_WIDTH, 3), tint.lightened(0.18))

	var texture: ImageTexture = ImageTexture.create_from_image(image)
	TextureCache.save_tex(cache_key, texture)
	_memory_cache[cache_key] = texture
	StartupProfiler.mark("wall_texture_generated_%dms" % int(float(Time.get_ticks_usec() - started_usec) / 1000.0))
	return texture


static func _fill_rect(image: Image, rect: Rect2i, color: Color) -> void:
	var x_end: int = mini(image.get_width(), rect.position.x + rect.size.x)
	var y_end: int = mini(image.get_height(), rect.position.y + rect.size.y)
	for y in range(maxi(0, rect.position.y), y_end):
		for x in range(maxi(0, rect.position.x), x_end):
			image.set_pixel(x, y, color)
