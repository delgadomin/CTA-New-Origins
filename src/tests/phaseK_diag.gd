extends Node
## Lightweight diagnostic for K1.2: numerical luminance analysis of a single ground tile.

func _ready() -> void:
	for mat in ["asphalt", "sidewalk"]:
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.seed = hash(mat)
		noise.frequency = 0.07
		var base: Color = GroundTextureFactory.material_color(mat)
		var img: Image = Image.create(128, 64, false, Image.FORMAT_RGBA8)
		for y in range(64):
			for x in range(128):
				var dx: float = absf(float(x) - 63.5) / 63.5
				var dy: float = absf(float(y) - 31.5) / 31.5
				if dx + dy > 1.02:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
					continue
				var n: float = noise.get_noise_2d(float(x), float(y))
				var c: Color = base
				c.r = clampf(base.r + n * 0.1, 0.0, 1.0)
				c.g = clampf(base.g + n * 0.1, 0.0, 1.0)
				c.b = clampf(base.b + n * 0.1, 0.0, 1.0)
				c.a = 1.0
				img.set_pixel(x, y, c)
		# Luminance per row.
		print("=== ", mat, " (single tile 128x64) ===")
		var row_lums: Array[float] = []
		for y in range(64):
			var sum: float = 0.0
			var n: int = 0
			for x in range(128):
				var px: Color = img.get_pixel(x, y)
				if px.a < 0.5:
					continue
				sum += 0.299 * px.r + 0.587 * px.g + 0.114 * px.b
				n += 1
			row_lums.append(sum / maxf(1.0, float(n)))
		# Print min/max/mean row luminance.
		var mn: float = row_lums[0]
		var mx: float = row_lums[0]
		var total: float = 0.0
		for v in row_lums:
			mn = minf(mn, v)
			mx = maxf(mx, v)
			total += v
		print("  row lum: min=%.4f max=%.4f mean=%.4f spread=%.2f%%" % [mn, mx, total / 64.0, (mx - mn) / maxf(0.001, total / 64.0) * 100.0])
		# Check periodicity: autocorrelation at lag 8.
		var mean: float = total / 64.0
		var ac8: float = 0.0
		var ac8n: float = 0.0
		for y in range(64 - 8):
			ac8 += (row_lums[y] - mean) * (row_lums[y + 8] - mean)
			ac8n += 1.0
		ac8 /= maxf(1.0, ac8n)
		print("  autocorr lag8: %.4f (positive = periodic stripes at 8px)" % ac8)
		# Save upscaled.
		var big: Image = img.duplicate()
		big.resize(128 * 4, 64 * 4, Image.INTERPOLATE_NEAREST)
		big.save_png("user://diag_%s.png" % mat)
		print("  saved: user://diag_%s.png" % mat)
	print("=== DONE ===")
	get_tree().quit()