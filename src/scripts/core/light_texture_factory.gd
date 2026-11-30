class_name LightTextureFactory
extends RefCounted
## Generates procedural 2D light textures (radial and directional cone) in memory.


static func create_radial_light(size: int = 256) -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.55),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = size
	tex.height = size
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex


## Creates a directional spotlight cone pointing toward +X (0 radians) from the center.
static func create_cone_light(size: int = 256, half_angle_deg: float = 34.0) -> ImageTexture:
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(size) * 0.5, float(size) * 0.5)
	var max_radius: float = float(size) * 0.5
	var half_rad: float = deg_to_rad(half_angle_deg)

	for y: int in range(size):
		for x: int in range(size):
			var delta: Vector2 = Vector2(float(x), float(y)) - center
			var dist: float = delta.length()
			if dist > max_radius:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.0))
				continue

			var radial_falloff: float = clampf(1.0 - (dist / max_radius), 0.0, 1.0)
			radial_falloff = pow(radial_falloff, 1.4)

			# Small 360-degree glow right around the origin so the player isn't blind at feet
			var close_glow: float = clampf(1.0 - (dist / (max_radius * 0.14)), 0.0, 1.0) * 0.65

			var angle_diff: float = absf(delta.angle())
			var cone_falloff: float = 0.0
			if angle_diff <= half_rad:
				cone_falloff = clampf(1.0 - (angle_diff / half_rad), 0.0, 1.0)
				cone_falloff = smoothstep(0.0, 0.55, cone_falloff)

			var alpha: float = clampf(maxf(cone_falloff * radial_falloff, close_glow), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))

	return ImageTexture.create_from_image(img)
