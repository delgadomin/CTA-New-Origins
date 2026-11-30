class_name ItemIconFactory
extends RefCounted
## Generates small pixel-art item icons at runtime from ItemData metadata.
##
## Why procedural instead of PNG files?
## - Zero binary assets to license, track or keep in Git LFS during prototyping.
## - Every icon is original geometry written in this repository (MIT).
## - Swapping in hand-drawn art later only requires changing get_icon().
##
## Icons are 48x48 RGBA and cached by item id.

const SIZE: int = 48
const OUTLINE: Color = Color(0.06, 0.07, 0.09, 0.9)

static var _cache: Dictionary = {}


static func get_icon(item: ItemData) -> Texture2D:
	if item == null:
		return _fallback_icon()
	if _cache.has(item.id):
		return _cache[item.id]

	var image: Image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))

	var base: Color = item.icon_color
	var dark: Color = base.darkened(0.35)
	var light: Color = base.lightened(0.25)

	_ellipse(image, 24, 42, 13, 4, Color(0.0, 0.0, 0.0, 0.22))

	match item.icon_shape:
		"bottle":
			_draw_bottle(image, base, dark, light)
		"can":
			_draw_can(image, base, dark, light)
		"bread":
			_draw_bread(image, base, dark)
		"apple":
			_draw_apple(image, base, dark, light)
		"cheese":
			_draw_cheese(image, base, dark)
		"cup":
			_draw_cup(image, base, dark, light)
		"bar":
			_draw_bar(image, base, dark)
		"bag":
			_draw_bag(image, base, dark, light)
		"bandage":
			_draw_bandage(image)
		"pill":
			_draw_pill(image, base, light)
		"tool":
			_draw_tool(image, base, dark, light)
		"material":
			_draw_tape(image, base, dark)
		"rope":
			_draw_rope(image, base, dark)
		"flashlight":
			_draw_flashlight(image, base, dark, light)
		"battery":
			_draw_battery(image, base, dark, light)
		"weapon":
			_draw_weapon(image, base, dark)
		"wallet":
			_draw_wallet(image, base, dark, light)
		"phone":
			_draw_phone(image, base, light)
		"key":
			_draw_key(image, base, dark)
		"watch":
			_draw_watch(image, base, dark, light)
		"clothing":
			_draw_clothing(image, base, dark)
		"book":
			_draw_book(image, base, dark)
		"candle":
			_draw_candle(image, base, light)
		"paper":
			_draw_paper(image, base)
		"plank":
			_draw_plank(image, base, dark)
		"nails":
			_draw_nails(image, base, dark)
		"metal":
			_draw_metal(image, base, dark)
		_:
			_draw_box(image, base, dark)

	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_cache[item.id] = texture
	return texture


static func clear_cache() -> void:
	_cache.clear()


static func _fallback_icon() -> Texture2D:
	if _cache.has("__fallback"):
		return _cache["__fallback"]
	var image: Image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_box(image, Color(0.6, 0.6, 0.6, 1.0), Color(0.35, 0.35, 0.35, 1.0))
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_cache["__fallback"] = texture
	return texture


# --- Shape drawing -----------------------------------------------------------

static func _draw_bottle(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 19, 18, 10, 21, base)
	_rect(img, 19, 18, 10, 2, light)
	_rect(img, 21, 11, 6, 8, base)
	_rect(img, 21, 8, 6, 4, dark)
	_rect(img, 22, 20, 2, 16, light)
	_rect(img, 19, 38, 10, 2, dark)


static func _draw_can(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 15, 15, 18, 22, base)
	_ellipse(img, 24, 15, 9, 3, light)
	_ellipse(img, 24, 37, 9, 3, dark)
	_rect(img, 15, 24, 18, 5, light)
	_rect(img, 17, 17, 2, 18, Color(1.0, 1.0, 1.0, 0.25))


static func _draw_bread(img: Image, base: Color, dark: Color) -> void:
	_ellipse(img, 24, 28, 15, 10, base)
	_ellipse(img, 24, 27, 12, 7, base.lightened(0.12))
	for x: int in range(16, 34, 4):
		_line(img, x, 22, x - 2, 30, dark)


static func _draw_apple(img: Image, base: Color, dark: Color, light: Color) -> void:
	_circle(img, 24, 28, 11, base)
	_circle(img, 20, 25, 4, light)
	_rect(img, 23, 14, 2, 6, Color(0.35, 0.22, 0.1, 1.0))
	_ellipse(img, 29, 16, 5, 3, Color(0.3, 0.6, 0.25, 1.0))
	_rect(img, 17, 34, 14, 2, dark)


static func _draw_cheese(img: Image, base: Color, dark: Color) -> void:
	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(10, 36), Vector2(38, 36), Vector2(38, 22)
	])
	_fill_polygon(img, poly, base)
	_line(img, 10, 36, 38, 36, dark)
	_line(img, 38, 22, 38, 36, dark)
	_circle(img, 24, 32, 2, dark)
	_circle(img, 31, 29, 2, dark)
	_circle(img, 18, 33, 1, dark)


static func _draw_cup(img: Image, base: Color, dark: Color, light: Color) -> void:
	for y: int in range(18, 38):
		var inset: int = int((float(y - 18) / 20.0) * 5.0)
		_rect(img, 16 + inset, y, 16 - inset * 2, 1, base)
	_ellipse(img, 24, 18, 8, 3, light)
	_ellipse(img, 24, 37, 5, 2, dark)
	_rect(img, 20, 22, 2, 12, Color(1.0, 1.0, 1.0, 0.3))


static func _draw_bar(img: Image, base: Color, dark: Color) -> void:
	_rect(img, 10, 19, 28, 12, base)
	_rect(img, 10, 19, 28, 2, base.lightened(0.2))
	for x: int in range(16, 36, 6):
		_rect(img, x, 21, 1, 8, dark)


static func _draw_bag(img: Image, base: Color, dark: Color, light: Color) -> void:
	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(13, 18), Vector2(35, 18), Vector2(38, 38), Vector2(10, 38)
	])
	_fill_polygon(img, poly, base)
	_line(img, 10, 38, 38, 38, dark)
	# Handle
	for i: int in range(9):
		_px(img, 18 + i, 14 - int(sin(float(i) / 8.0 * PI) * 5.0), dark)
		_px(img, 30 - i, 14 - int(sin(float(i) / 8.0 * PI) * 5.0), dark)
	_rect(img, 22, 24, 4, 4, light)
	_rect(img, 16, 30, 16, 2, dark)


static func _draw_bandage(img: Image) -> void:
	var white: Color = Color(0.96, 0.96, 0.94, 1.0)
	var shade: Color = Color(0.82, 0.82, 0.80, 1.0)
	# Diagonal strip
	for i: int in range(24):
		_rect(img, 12 + i, 32 - i, 4, 4, white if i % 4 != 0 else shade)
	# Cross pad
	_rect(img, 20, 18, 8, 14, shade)
	_rect(img, 17, 21, 14, 8, shade)
	_rect(img, 21, 19, 6, 12, white)
	_rect(img, 18, 22, 12, 6, white)


static func _draw_pill(img: Image, base: Color, light: Color) -> void:
	_circle(img, 18, 24, 7, base)
	_circle(img, 30, 24, 7, light)
	_rect(img, 18, 17, 12, 14, base)
	_rect(img, 30, 17, 7, 14, light)
	_line(img, 24, 17, 24, 31, Color(0.2, 0.2, 0.2, 0.35))


static func _draw_tool(img: Image, base: Color, dark: Color, light: Color) -> void:
	# Wrench: open head + handle
	_circle(img, 30, 16, 8, base)
	_circle(img, 30, 16, 4, Color(0.0, 0.0, 0.0, 0.0))
	_rect(img, 26, 20, 5, 5, base)
	for i: int in range(18):
		_rect(img, 24 - int(i * 0.45), 24 + i, 5, 1, base)
	_rect(img, 18, 36, 6, 4, dark)
	_rect(img, 27, 13, 2, 6, light)


static func _draw_tape(img: Image, base: Color, dark: Color) -> void:
	_circle(img, 24, 25, 13, base)
	_circle(img, 24, 25, 6, Color(0.0, 0.0, 0.0, 0.0))
	_circle(img, 24, 25, 7, dark)
	_circle(img, 24, 25, 6, Color(0.0, 0.0, 0.0, 0.0))
	_rect(img, 34, 24, 6, 3, base.lightened(0.15))


static func _draw_rope(img: Image, base: Color, dark: Color) -> void:
	for r: int in range(7, 14):
		for a: int in range(0, 360, 3):
			var rad: float = deg_to_rad(float(a))
			var x: int = 24 + int(cos(rad) * float(r))
			var y: int = 25 + int(sin(rad) * float(r) * 0.75)
			_px(img, x, y, base if r % 2 == 0 else dark)
	_rect(img, 10, 24, 5, 3, base)


static func _draw_flashlight(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 10, 21, 20, 8, base)
	_rect(img, 28, 18, 6, 14, light)
	_rect(img, 34, 20, 4, 10, Color(1.0, 0.95, 0.6, 0.55))
	_rect(img, 12, 22, 14, 2, dark)
	_rect(img, 34, 17, 2, 16, Color(1.0, 0.95, 0.6, 0.25))


static func _draw_battery(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 17, 12, 14, 26, base)
	_rect(img, 20, 8, 8, 4, dark)
	_rect(img, 17, 12, 14, 3, light)
	_rect(img, 19, 20, 10, 3, Color(1.0, 1.0, 1.0, 0.85))
	_rect(img, 22, 17, 3, 9, Color(1.0, 1.0, 1.0, 0.85))


static func _draw_weapon(img: Image, base: Color, dark: Color) -> void:
	for i: int in range(24):
		_rect(img, 12 + i, 30 - i, 4, 3, base)
	_rect(img, 10, 32, 10, 3, dark)
	_rect(img, 8, 34, 5, 6, Color(0.35, 0.22, 0.12, 1.0))


static func _draw_wallet(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 10, 16, 28, 20, base)
	_rect(img, 10, 16, 28, 3, light)
	_rect(img, 10, 25, 28, 2, dark)
	_rect(img, 28, 28, 6, 5, Color(0.85, 0.7, 0.2, 1.0))


static func _draw_phone(img: Image, base: Color, light: Color) -> void:
	_rect(img, 15, 8, 18, 32, base)
	_rect(img, 17, 12, 14, 22, light)
	_rect(img, 21, 36, 6, 2, Color(0.2, 0.2, 0.2, 1.0))


static func _draw_key(img: Image, base: Color, dark: Color) -> void:
	_circle(img, 15, 18, 7, base)
	_circle(img, 15, 18, 3, Color(0.0, 0.0, 0.0, 0.0))
	for i: int in range(18):
		_rect(img, 19 + i, 21 + int(i * 0.6), 3, 3, base)
	_rect(img, 31, 31, 6, 3, base)
	_rect(img, 31, 34, 3, 4, base)
	_rect(img, 35, 31, 2, 6, dark)


static func _draw_watch(img: Image, base: Color, dark: Color, light: Color) -> void:
	_rect(img, 21, 8, 6, 32, dark)
	_circle(img, 24, 24, 9, base)
	_circle(img, 24, 24, 7, light)
	_line(img, 24, 24, 24, 19, Color(0.1, 0.1, 0.1, 1.0))
	_line(img, 24, 24, 28, 26, Color(0.1, 0.1, 0.1, 1.0))


static func _draw_clothing(img: Image, base: Color, dark: Color) -> void:
	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(14, 14), Vector2(20, 10), Vector2(28, 10), Vector2(34, 14),
		Vector2(38, 20), Vector2(33, 24), Vector2(31, 21), Vector2(31, 38),
		Vector2(17, 38), Vector2(17, 21), Vector2(15, 24), Vector2(10, 20)
	])
	_fill_polygon(img, poly, base)
	_line(img, 20, 10, 24, 18, dark)
	_line(img, 28, 10, 24, 18, dark)


static func _draw_book(img: Image, base: Color, dark: Color) -> void:
	_rect(img, 13, 10, 22, 28, base)
	_rect(img, 13, 10, 4, 28, dark)
	_rect(img, 18, 13, 14, 22, Color(0.95, 0.93, 0.88, 1.0))
	for y: int in range(16, 33, 4):
		_rect(img, 20, y, 10, 1, Color(0.6, 0.6, 0.6, 1.0))


static func _draw_candle(img: Image, base: Color, light: Color) -> void:
	_rect(img, 19, 20, 10, 18, base)
	_rect(img, 21, 20, 2, 18, light)
	_rect(img, 23, 16, 2, 4, Color(0.2, 0.2, 0.2, 1.0))
	_ellipse(img, 24, 13, 3, 5, Color(1.0, 0.65, 0.15, 1.0))
	_ellipse(img, 24, 12, 1, 3, Color(1.0, 0.95, 0.5, 1.0))


static func _draw_paper(img: Image, base: Color) -> void:
	_rect(img, 13, 10, 22, 28, base)
	for y: int in range(15, 34, 4):
		_rect(img, 17, y, 14, 1, Color(0.55, 0.55, 0.55, 1.0))
	_ellipse(img, 24, 20, 5, 5, Color(0.8, 0.8, 0.8, 0.4))


static func _draw_plank(img: Image, base: Color, dark: Color) -> void:
	_rect(img, 8, 20, 32, 9, base)
	_rect(img, 8, 20, 32, 2, base.lightened(0.15))
	_line(img, 12, 25, 36, 25, dark)
	_line(img, 16, 22, 16, 28, dark)


static func _draw_nails(img: Image, base: Color, dark: Color) -> void:
	for i: int in range(3):
		var x: int = 16 + i * 8
		_rect(img, x, 14, 4, 3, base)
		_rect(img, x + 1, 17, 2, 18, base)
		_px(img, x + 1, 35, dark)
		_px(img, x + 2, 35, dark)


static func _draw_metal(img: Image, base: Color, dark: Color) -> void:
	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(10, 34), Vector2(14, 20), Vector2(22, 24), Vector2(28, 14),
		Vector2(38, 22), Vector2(34, 34)
	])
	_fill_polygon(img, poly, base)
	_line(img, 14, 20, 22, 24, dark)
	_line(img, 28, 14, 38, 22, dark)
	_rect(img, 12, 34, 22, 3, dark)


static func _draw_box(img: Image, base: Color, dark: Color) -> void:
	_rect(img, 12, 14, 24, 26, base)
	_rect(img, 12, 14, 24, 3, base.lightened(0.18))
	_rect(img, 22, 14, 4, 26, dark)
	_rect(img, 12, 26, 24, 3, dark)


# --- Pixel primitives --------------------------------------------------------

static func _px(img: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and x < SIZE and y >= 0 and y < SIZE:
		img.set_pixel(x, y, color)


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy: int in range(y, y + h):
		for xx: int in range(x, x + w):
			_px(img, xx, yy, color)


static func _circle(img: Image, cx: int, cy: int, radius: int, color: Color) -> void:
	_ellipse(img, cx, cy, radius, radius, color)


static func _ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, color: Color) -> void:
	if rx <= 0 or ry <= 0:
		return
	for yy: int in range(cy - ry, cy + ry + 1):
		for xx: int in range(cx - rx, cx + rx + 1):
			var nx: float = float(xx - cx) / float(rx)
			var ny: float = float(yy - cy) / float(ry)
			if nx * nx + ny * ny <= 1.0:
				_px(img, xx, yy, color)


static func _line(img: Image, x0: int, y0: int, x1: int, y1: int, color: Color) -> void:
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx + dy
	var x: int = x0
	var y: int = y0
	while true:
		_px(img, x, y, color)
		if x == x1 and y == y1:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy


static func _fill_polygon(img: Image, points: PackedVector2Array, color: Color) -> void:
	if points.size() < 3:
		return
	var min_y: int = SIZE
	var max_y: int = 0
	for p: Vector2 in points:
		min_y = mini(min_y, int(floor(p.y)))
		max_y = maxi(max_y, int(ceil(p.y)))
	min_y = clampi(min_y, 0, SIZE - 1)
	max_y = clampi(max_y, 0, SIZE - 1)

	for y: int in range(min_y, max_y + 1):
		var nodes: Array[float] = []
		var j: int = points.size() - 1
		for i: int in range(points.size()):
			var pi: Vector2 = points[i]
			var pj: Vector2 = points[j]
			if (pi.y < float(y) and pj.y >= float(y)) or (pj.y < float(y) and pi.y >= float(y)):
				var t: float = (float(y) - pi.y) / (pj.y - pi.y)
				nodes.append(pi.x + t * (pj.x - pi.x))
			j = i
		nodes.sort()
		var k: int = 0
		while k + 1 < nodes.size():
			var x0: int = int(ceil(nodes[k]))
			var x1: int = int(floor(nodes[k + 1]))
			for x: int in range(x0, x1 + 1):
				_px(img, x, y, color)
			k += 2
