class_name CraftingUI
extends CanvasLayer
## Crafting menu: lists recipes, shows requirements, executes crafting.

var _player_inventory: Inventory = null
var _skills: SkillsComponent = null
var _selected_recipe_id: String = ""
var _open: bool = false
var _near_heat: bool = false

@onready var _root: Control = $Root
@onready var _recipe_list: ItemList = %RecipeList
@onready var _details: Label = %DetailsLabel
@onready var _craft_button: Button = %CraftButton
@onready var _close_button: Button = %CloseButton
@onready var _status_label: Label = %StatusLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.visible = false

	_craft_button.pressed.connect(_on_craft_pressed)
	_close_button.pressed.connect(close)
	_recipe_list.item_selected.connect(_on_recipe_selected)

	EventBus.ui_modal_close_requested.connect(_on_modal_close_requested)
	call_deferred("_bind_player")


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused:
		return
	if event.is_action_pressed(&"toggle_crafting"):
		if _open:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func _bind_player() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var players: Array = tree.get_nodes_in_group(&"player")
	if players.is_empty():
		return
	var player: Node = players[0]
	if player.has_method("get_inventory"):
		_player_inventory = player.get_inventory()
	if player.has_method("get_skills"):
		_skills = player.get_skills()


func open() -> void:
	if _player_inventory == null:
		_bind_player()
	if _player_inventory == null:
		push_warning("[CraftingUI] No hay inventario de jugador.")
		return
	_open = true
	_root.visible = true
	GameState.ui_modal_open = true
	_refresh_list()
	_update_details()


func close() -> void:
	_open = false
	_root.visible = false
	GameState.ui_modal_open = false


func _on_modal_close_requested() -> void:
	if _open:
		close()


func _refresh_list() -> void:
	_recipe_list.clear()
	RecipeDatabase.load_recipes()
	SkillDatabase.load_skills()
	_near_heat = _check_near_heat()
	var ids: Array[String] = RecipeDatabase.get_all_ids()
	for id: String in ids:
		var r: RecipeData = RecipeDatabase.get_recipe(id)
		if r == null:
			continue
		var craftable: bool = CraftingSystem.can_craft(r, _player_inventory)
		var suffix: String = " ✓" if craftable else ""
		_recipe_list.add_item(r.display_name + suffix)
		var idx: int = _recipe_list.item_count - 1
		_recipe_list.set_item_metadata(idx, r.id)


func _on_recipe_selected(index: int) -> void:
	var id: Variant = _recipe_list.get_item_metadata(index)
	_selected_recipe_id = str(id)
	_update_details()


func _update_details() -> void:
	if _selected_recipe_id.is_empty():
		_details.text = "Selecciona una receta."
		_craft_button.disabled = true
		return
	var r: RecipeData = RecipeDatabase.get_recipe(_selected_recipe_id)
	if r == null:
		_details.text = "Receta no encontrada."
		_craft_button.disabled = true
		return
	var lines: Array[String] = []
	lines.append(r.display_name)
	lines.append(r.description)
	lines.append("")
	lines.append("Estación: %s" % r.station)
	if r.requires_heat:
		lines.append("Requiere fuente de calor: %s" % ("sí" if _near_heat else "NO"))
	lines.append("Habilidad: %s (+%.0f XP)" % [SkillDatabase.get_skill_name(r.skill_id), r.xp_reward])
	lines.append("Tiempo: %d min" % r.time_minutes)
	lines.append("")
	lines.append("Materiales:")
	for inp: Dictionary in r.inputs:
		var id: String = str(inp.get("item_id", ""))
		var qty: int = int(inp.get("quantity", 1))
		var item: ItemData = ItemDatabase.get_item(id)
		var name: String = item.display_name if item != null else id
		var have: int = _player_inventory.count_item(id)
		lines.append("  - %s x%d (tienes %d)" % [name, qty, have])
	lines.append("")
	lines.append("Resultado:")
	for out: Dictionary in r.outputs:
		var id: String = str(out.get("item_id", ""))
		var qty: int = int(out.get("quantity", 1))
		var item: ItemData = ItemDatabase.get_item(id)
		var name: String = item.display_name if item != null else id
		lines.append("  - %s x%d" % [name, qty])
	_details.text = "\n".join(lines)

	var can: bool = CraftingSystem.can_craft(r, _player_inventory)
	if r.requires_heat and not _near_heat:
		can = false
	_craft_button.disabled = not can


func _on_craft_pressed() -> void:
	if _selected_recipe_id.is_empty():
		return
	var r: RecipeData = RecipeDatabase.get_recipe(_selected_recipe_id)
	if r == null:
		return
	if r.requires_heat and not _near_heat:
		EventBus.notification_pushed.emit("Necesitas una fuente de calor cercana.", &"warning")
		return
	var ok: bool = CraftingSystem.craft(r, _player_inventory, _skills, r.station)
	if ok:
		_refresh_list()
		_update_details()
	_status_label.text = "Fabricado: %s" % r.display_name if ok else "No se pudo fabricar."


func _check_near_heat() -> bool:
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	for node: Node in tree.get_nodes_in_group(&"heat_source"):
		if node is Node2D:
			# approximate: any heat source in scene counts for MVP
			return true
	# Also check interactables nearby? Fallback: if any HeatSource exists.
	for node: Node in tree.get_nodes_in_group(&"interactables"):
		if node is HeatSource:
			return true
	return false
