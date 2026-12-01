class_name GroundTextureFactory
extends RefCounted
## Procedural generation of isometric ground textures (128x64 diamond).
## All art is generated at runtime (original, MIT). No external assets.

const TILE_W: int = 128
const TILE_H: int = 64


static func create_diamond_texture(base_color: Color, noise_strength: float = 0.15, seed: int = 0) -> ImageTexture:
	var img: Image = Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = seed
	noise.frequency = 0.05

	for y in range(TILE_H):
		for x in range(TILE_W):
			# Diamond mask: pixel is inside the diamond if |x-64|/64 + |y-32|/32 <= 1
			var dx: float = absf(float(x) - 64.0) / 64.0
			var dy: float = absf(float(y) - 32.0) / 32.0
			if dx + dy > 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var n: float = noise.get_noise_2d(float(x), float(y))
			var c: Color = base_color
			c.r = clampf(c.r + n * noise_strength, 0.0, 1.0)
			c.g = clampf(c.g + n * noise_strength, 0.0, 1.0)
			c.b = clampf(c.b + n * noise_strength, 0.0, 1.0)
			c.a = 1.0
			img.set_pixel(x, y, c)

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	return tex


static func material_color(material: String) -> Color:
	match material:
		"asphalt":
			return Color(0.22, 0.22, 0.24)
		"sidewalk":
			return Color(0.72, 0.68, 0.6)
		"grass":
			return Color(0.28, 0.45, 0.22)
		"dirt":
			return Color(0.45, 0.35, 0.25)
		"gravel":
			return Color(0.5, 0.48, 0.45)
		"stone":
			return Color(0.55, 0.52, 0.48)
		"wood":
			return Color(0.45, 0.3, 0.18)
		"tile":
			return Color(0.65, 0.6, 0.55)
	return Color(0.5, 0.5, 0.5)