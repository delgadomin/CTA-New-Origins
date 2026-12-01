class_name LightGrid
extends RefCounted
## Propagates light per tile (BFS) and writes to an ImageTexture.
## One pixel per tile. Light values 0..1.

var width: int = 0
var height: int = 0
var _light: Array = []  # 2D array of floats
var _texture: ImageTexture = null
var _image: Image = null


func _init(w: int = 0, h: int = 0) -> void:
	resize(w, h)


func resize(w: int, h: int) -> void:
	width = w
	height = h
	_light.clear()
	_image = Image.create(maxi(1, w), maxi(1, h), false, Image.FORMAT_RF)
	for y in range(h):
		var row: Array[float] = []
		for x in range(w):
			row.append(0.0)
			_image.set_pixel(x, y, Color(0, 0, 0, 1))
		_light.append(row)
	_texture = ImageTexture.create_from_image(_image)


func get_light(x: int, y: int) -> float:
	if x < 0 or y < 0 or x >= width or y >= height:
		return 0.0
	return _light[y][x]


func set_light(x: int, y: int, value: float) -> void:
	if x < 0 or y < 0 or x >= width or y >= height:
		return
	_light[y][x] = clampf(value, 0.0, 1.0)


## Propagates light from (sx, sy) with intensity and falloff per tile.
## `blocked` is a callable (x,y)->bool returning true if light is blocked.
func propagate(sx: int, sy: int, intensity: float, falloff: float, blocked: Callable) -> void:
	if sx < 0 or sy < 0 or sx >= width or sy >= height:
		return
	var queue: Array[Vector3] = [Vector3(sx, sy, intensity)]
	var visited: Array = []
	for y in range(height):
		var row: Array[bool] = []
		for x in range(width):
			row.append(false)
		visited.append(row)
	visited[sy][sx] = true
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not queue.is_empty():
		var cur: Vector3 = queue.pop_front()
		var cx: int = int(cur.x)
		var cy: int = int(cur.y)
		var ci: float = cur.z
		_light[cy][cx] = maxf(_light[cy][cx], ci)
		for d: Vector2i in dirs:
			var nx: int = cx + d.x
			var ny: int = cy + d.y
			if nx < 0 or ny < 0 or nx >= width or ny >= height:
				continue
			if visited[ny][nx]:
				continue
			if blocked.is_valid() and blocked.call(nx, ny):
				continue
			visited[ny][nx] = true
			var ni: float = ci - falloff
			if ni > 0.0:
				queue.append(Vector3(nx, ny, ni))


func update_texture() -> void:
	if _image == null:
		return
	for y in range(height):
		for x in range(width):
			_image.set_pixel(x, y, Color(_light[y][x], _light[y][x], _light[y][x], 1.0))
	if _texture != null:
		_texture.update(_image)


func get_texture() -> ImageTexture:
	return _texture


func clear() -> void:
	for y in range(height):
		for x in range(width):
			_light[y][x] = 0.0


func serialize() -> Dictionary:
	var data: Array = []
	for y in range(height):
		var row: Array[float] = []
		for x in range(width):
			row.append(_light[y][x])
		data.append(row)
	return {"width": width, "height": height, "light": data}


func deserialize(data: Dictionary) -> void:
	width = int(data.get("width", 0))
	height = int(data.get("height", 0))
	resize(width, height)
	var l: Variant = data.get("light", [])
	if l is Array:
		for y in range(mini(height, (l as Array).size())):
			var row: Variant = (l as Array)[y]
			if row is Array:
				for x in range(mini(width, (row as Array).size())):
					_light[y][x] = float((row as Array)[x])