class_name GroundTextureFactory
extends RefCounted
## Procedural generation of isometric ground textures (128x64 diamond).
## Uses a seamless large image (P x P tiles) for continuity between tiles.
## All art is generated at runtime (original, MIT). No external assets.

const TILE_W: int = 128
const TILE_H: int = 64
const P: int = 8  # tiles per block (seamless period)


static func create_material_atlas(material: String) -> ImageTexture:
	var key: String = "ground_%s_%s_sob=%d_cv=%d_det=%d_P=%d" % [material, IsoTileSetFactory.GENERATOR_VERSION, int(VisualDebug.sobredibujado_enabled), int(VisualDebug.color_by_variant), int(VisualDebug.details_enabled), GroundTextureFactory.P]
	var cached: ImageTexture = TextureCache.load_tex(key)
	if cached != null:
		return cached
	var base: Color = material_color(material)
	# Generate a seamless noise image of P x P tiles.
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = hash(material)
	noise.frequency = 0.12
	var big_w: int = P * TILE_W
	var big_h: int = P * TILE_H
	var noise_img: Image = noise.get_seamless_image(big_w, big_h, 0.0, 0.0, 0.1)

	# Tint noise with base color.
	var tinted: Image = Image.create(big_w, big_h, false, Image.FORMAT_RGBA8)
	for y in range(big_h):
		for x in range(big_w):
			var n: float = noise_img.get_pixel(x, y).r
			var c: Color = base
			c.r = clampf(base.r * (0.9 + 0.2 * n), 0.0, 1.0)
			c.g = clampf(base.g * (0.9 + 0.2 * n), 0.0, 1.0)
			c.b = clampf(base.b * (0.9 + 0.2 * n), 0.0, 1.0)
			tinted.set_pixel(x, y, c)

	# Build atlas: P x P tiles, each a 128x64 diamond sampled from tinted.
	var atlas: Image = Image.create(P * TILE_W, P * TILE_H, false, Image.FORMAT_RGBA8)
	# Fill with transparent.
	for y in range(P * TILE_H):
		for x in range(P * TILE_W):
			atlas.set_pixel(x, y, Color(0, 0, 0, 0))

	for ti in range(P):
		for tj in range(P):
			for ly in range(TILE_H):
				for lx in range(TILE_W):
					var dx: float = float(lx) - 63.5
					var dy: float = float(ly) - 31.5
					var inside: bool = (absf(dx) / 63.5 + absf(dy) / 31.5) <= 1.02
					if not inside:
						continue
					# Sample from large seamless image.
					var gx: float = dx / float(TILE_W) + dy / float(TILE_H)
					var gy: float = dy / float(TILE_H) - dx / float(TILE_W)
					var sx: int = int(((ti + 0.5 + gx) * TILE_W)) % big_w
					var sy: int = int(((tj + 0.5 + gy) * TILE_H)) % big_h
					if sx < 0:
						sx += big_w
					if sy < 0:
						sy += big_h
					var c: Color
					if VisualDebug.color_by_variant:
						var hue: float = float(ti * P + tj) / float(P * P)
						c = Color.from_hsv(hue, 0.6, 0.8)
					else:
						c = tinted.get_pixel(sx, sy)
					atlas.set_pixel(ti * TILE_W + lx, tj * TILE_H + ly, Color(c.r, c.g, c.b, 1.0))

	# Alpha bleeding pass on the whole atlas (dilate opaque into transparent border).
	# (Simplified: set transparent pixels to nearest opaque neighbor color, alpha 0.)
	for ty in range(P * TILE_H):
		for tx in range(P * TILE_W):
			var px: Color = atlas.get_pixel(tx, ty)
			if px.a > 0.5:
				continue
			var best: Color = Color(base.r, base.g, base.b, 0.0)
			var best_d: float = 999.0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var nx: int = tx + dx
					var ny: int = ty + dy
					if nx < 0 or ny < 0 or nx >= P * TILE_W or ny >= P * TILE_H:
						continue
					var npx: Color = atlas.get_pixel(nx, ny)
					if npx.a < 0.5:
						continue
					var d: float = sqrt(float(dx * dx + dy * dy))
					if d < best_d:
						best_d = d
						best = npx
			if best_d < 999.0:
				best.a = 0.0
				atlas.set_pixel(tx, ty, best)

	var tex: ImageTexture = ImageTexture.create_from_image(atlas)
	TextureCache.save_tex(key, tex)
	return tex


static func material_color(material: String) -> Color:
	match material:
		"asphalt":
			return Color(0.2, 0.2, 0.22)
		"sidewalk":
			return Color(0.62, 0.6, 0.56)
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
static func create_diamond_texture(base_color: Color, noise_strength: float = 0.1, seed: int = 0) -> ImageTexture:
	var img: Image = Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	return tex