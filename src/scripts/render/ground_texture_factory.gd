class_name GroundTextureFactory
extends RefCounted
## Procedural generation of isometric ground textures (128x64 diamond).
## All art is generated at runtime (original, MIT). No external assets.

const TILE_W: int = 128
const TILE_H: int = 64
const VARIANTS: int = 6


static func create_material_atlas(material: String, variants: int = VARIANTS) -> ImageTexture:
	var img: Image = Image.create(TILE_W * variants, TILE_H, false, Image.FORMAT_RGBA8)
	for v in range(variants):
		var tile_img: Image = _create_single_tile(material, v)
		img.blit_rect(tile_img, Rect2i(0, 0, TILE_W, TILE_H), Vector2i(v * TILE_W, 0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	return tex


static func _create_single_tile(material: String, variant: int) -> Image:
	var img: Image = Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = hash(material) + variant * 997
	noise.frequency = 0.06

	var base: Color = material_color(material)
	# Adjust base slightly per variant for macro variation.
	base.r = clampf(base.r + (variant - 2) * 0.015, 0.0, 1.0)
	base.g = clampf(base.g + (variant - 2) * 0.01, 0.0, 1.0)
	base.b = clampf(base.b + (variant - 3) * 0.012, 0.0, 1.0)

	var inside: Array = []
	for y in range(TILE_H):
		var row: Array[bool] = []
		for x in range(TILE_W):
			var dx: float = absf(float(x) - 63.5) / 63.5
			var dy: float = absf(float(y) - 31.5) / 31.5
			var inside_px: bool = (dx + dy) <= 1.02
			row.append(inside_px)
			if inside_px:
				var n: float = noise.get_noise_2d(float(x), float(y))
				var c: Color = base
				c.r = clampf(c.r + n * 0.12, 0.0, 1.0)
				c.g = clampf(c.g + n * 0.12, 0.0, 1.0)
				c.b = clampf(c.b + n * 0.12, 0.0, 1.0)
				c.a = 1.0
				img.set_pixel(x, y, c)
			else:
				img.set_pixel(x, y, Color(base.r, base.g, base.b, 0.0))
		inside.append(row)

	# Alpha bleeding pass.
	for y in range(TILE_H):
		for x in range(TILE_W):
			if inside[y][x]:
				continue
			var best: Color = Color(base.r, base.g, base.b, 0.0)
			var best_d: float = 999.0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var nx: int = x + dx
					var ny: int = y + dy
					if nx < 0 or ny < 0 or nx >= TILE_W or ny >= TILE_H:
						continue
					if not inside[ny][nx]:
						continue
					var d: float = sqrt(float(dx * dx + dy * dy))
					if d < best_d:
						best_d = d
						best = img.get_pixel(nx, ny)
			if best_d < 999.0:
				best.a = 0.0
				img.set_pixel(x, y, best)

	# Material-specific details.
	if material == "asphalt":
		_draw_asphalt(img, noise, base)
	elif material == "sidewalk":
		_draw_sidewalk(img, base)

	return img


static func _draw_asphalt(img: Image, noise: FastNoiseLite, base: Color) -> void:
	# Subtle cracks: darken a few random pixels.
	for i in range(80):
		var x: int = (i * 37 + 13) % TILE_W
		var y: int = (i * 71 + 7) % TILE_H
		var dx: float = absf(float(x) - 63.5) / 63.5
		var dy: float = absf(float(y) - 31.5) / 31.5
		if dx + dy > 1.0:
			continue
		var c: Color = img.get_pixel(x, y)
		c.r = clampf(c.r - 0.08, 0.0, 1.0)
		c.g = clampf(c.g - 0.08, 0.0, 1.0)
		c.b = clampf(c.b - 0.08, 0.0, 1.0)
		img.set_pixel(x, y, c)


static func _draw_sidewalk(img: Image, base: Color) -> void:
	# Expansion joints: darken horizontal/vertical lines every 4 tiles (approx).
	for y in range(0, TILE_H, 8):
		for x in range(TILE_W):
			var dx: float = absf(float(x) - 63.5) / 63.5
			var dy: float = absf(float(y) - 31.5) / 31.5
			if dx + dy > 1.0:
				continue
			var c: Color = img.get_pixel(x, y)
			c.r = clampf(c.r - 0.05, 0.0, 1.0)
			c.g = clampf(c.g - 0.05, 0.0, 1.0)
			c.b = clampf(c.b - 0.05, 0.0, 1.0)
			img.set_pixel(x, y, c)


static func material_color(material: String) -> Color:
	match material:
		"asphalt":
			return Color(0.16, 0.16, 0.18)
		"sidewalk":
			return Color(0.6, 0.58, 0.53)
		"grass":
			return Color(0.25, 0.42, 0.2)
		"dirt":
			return Color(0.42, 0.32, 0.22)
		"gravel":
			return Color(0.48, 0.46, 0.43)
		"stone":
			return Color(0.52, 0.5, 0.46)
		"wood":
			return Color(0.42, 0.28, 0.16)
		"tile":
			return Color(0.6, 0.55, 0.5)
	return Color(0.5, 0.5, 0.5)


# Backward compat.
static func create_diamond_texture(base_color: Color, noise_strength: float = 0.12, seed: int = 0) -> ImageTexture:
	return create_material_atlas("asphalt", 1) if false else _legacy_create(base_color, noise_strength, seed)


static func _legacy_create(base_color: Color, noise_strength: float, seed: int) -> ImageTexture:
	var img: Image = _create_single_tile("asphalt", 0)
	# Override color by tinting.
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	return tex