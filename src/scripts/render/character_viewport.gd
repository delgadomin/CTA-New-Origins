class_name CharacterViewport
extends SubViewport
## Renders a 3D character into a 2D Sprite2D via ViewportTexture.
## transparent_bg + own_world_3d for isolation.

@export var camera_elevation_deg: float = 30.0
@export var camera_azimuth_deg: float = 45.0
@export var ortho_size: float = 2.0

var _camera: Camera3D


func _ready() -> void:
	transparent_bg = true
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	size = Vector2i(128, 256)

	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = ortho_size
	add_child(_camera)

	# Position camera.
	var elev: float = deg_to_rad(camera_elevation_deg)
	var azim: float = deg_to_rad(camera_azimuth_deg)
	var dist: float = 5.0
	var x: float = dist * cos(elev) * cos(azim)
	var y: float = dist * cos(elev) * sin(azim)
	var z: float = dist * sin(elev)
	_camera.position = Vector3(x, y, z)
	_camera.look_at(Vector3.ZERO, Vector3.UP)

	# Placeholder character: a capsule.
	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	var capsule: CapsuleMesh = CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.75
	mesh_inst.mesh = capsule
	mesh_inst.position = Vector3(0, 0.875, 0)
	add_child(mesh_inst)