class_name FloorManager
extends Node2D
## Coordinates multi-floor visibility, physics isolation, and stair transitions.

var _floors: Dictionary = {} # int -> FloorLevel
var _active_floor: int = 0
var _player: PlayerController


func register_floor(level: FloorLevel) -> void:
	_floors[level.floor_index] = level
	if not level.is_inside_tree():
		add_child(level)


func bind_player(player: PlayerController, initial_floor: int = 0) -> void:
	_player = player
	_connect_stairs()
	switch_player_to_floor(initial_floor, _player.global_position)


func _process(_delta: float) -> void:
	if _player != null and _floors.has(_active_floor):
		var active_level: FloorLevel = _floors[_active_floor]
		active_level.update_player_cutaway(_player.global_position)


func switch_player_to_floor(target_floor: int, world_pos: Vector2) -> void:
	if not _floors.has(target_floor):
		push_warning("FloorManager: Target floor %d does not exist." % target_floor)
		return

	var target_level: FloorLevel = _floors[target_floor]
	var prev_floor: int = _active_floor
	_active_floor = target_floor

	if _player != null:
		var old_parent: Node = _player.get_parent()
		if old_parent != null and old_parent != target_level.y_sort_root:
			old_parent.remove_child(_player)
		if _player.get_parent() != target_level.y_sort_root:
			target_level.y_sort_root.add_child(_player)

		# Adjust Y for visual floor elevation difference when stepping onto stairs
		var floor_delta: int = target_floor - prev_floor
		_player.global_position = Vector2(world_pos.x, world_pos.y - float(floor_delta) * FloorLevel.FLOOR_HEIGHT_PX * 0.15)
		_player.current_floor = target_floor

	for idx: int in _floors.keys():
		var lvl: FloorLevel = _floors[idx]
		lvl.set_active_floor(_active_floor)

	GameState.current_floor = _active_floor
	EventBus.player_floor_changed.emit(_active_floor)


func _connect_stairs() -> void:
	for idx: int in _floors.keys():
		var lvl: FloorLevel = _floors[idx]
		for child: Node in lvl.y_sort_root.get_children():
			if child is StairsInteractable:
				var stairs: StairsInteractable = child
				if not stairs.floor_transition_requested.is_connected(_on_stairs_transition):
					stairs.floor_transition_requested.connect(_on_stairs_transition)


func _on_stairs_transition(actor: Node2D, target_floor: int, target_world_pos: Vector2) -> void:
	if actor == _player:
		switch_player_to_floor(target_floor, target_world_pos)
