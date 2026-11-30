extends Node
## Headless test suite for Phase 9 (crafting, cooking, garden, fishing, foraging).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_recipe_database()
	_test_crafting_can_craft()
	_test_crafting_execute()
	_test_crafting_skills_xp()
	_test_new_items()
	await _test_player_integration()

	print("[TESTS P9] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_recipe_database() -> void:
	_check(RecipeDatabase.load_recipes(), "RecipeDatabase carga recipes.json")
	_check(RecipeDatabase.get_count() >= 4, "Hay al menos 4 recetas")
	var problems: PackedStringArray = RecipeDatabase.validate()
	for p: String in problems:
		printerr("  validate: " + p)
	_check(problems.is_empty(), "recipes.json sin problemas de validacion")
	_check(RecipeDatabase.get_recipe("craft_wooden_crate") != null, "craft_wooden_crate existe")
	_check(RecipeDatabase.get_recipe("cook_simple_meal") != null, "cook_simple_meal existe")


func _test_crafting_can_craft() -> void:
	var inv: Inventory = Inventory.new("Test", 20, 100.0)
	inv.add_item("wood_plank", 3, 0)
	inv.add_item("nails", 4, 0)
	var r: RecipeData = RecipeDatabase.get_recipe("craft_wooden_crate")
	_check(r != null and CraftingSystem.can_craft(r, inv), "Se puede craftear caja con materiales")
	inv.remove_item("nails", 4)
	_check(not CraftingSystem.can_craft(r, inv), "Sin clavos no se puede craftear")


func _test_crafting_execute() -> void:
	var inv: Inventory = Inventory.new("Test", 20, 100.0)
	inv.add_item("wood_plank", 3, 0)
	inv.add_item("nails", 4, 0)
	var r: RecipeData = RecipeDatabase.get_recipe("craft_wooden_crate")
	var ok: bool = CraftingSystem.craft(r, inv, null, "hand")
	_check(ok, "Craftear devuelve true")
	_check(inv.count_item("wooden_crate") == 1, "Se produce 1 caja")
	_check(inv.count_item("wood_plank") == 0, "Se consumen las tablas")
	_check(inv.count_item("nails") == 0, "Se consumen los clavos")


func _test_crafting_skills_xp() -> void:
	var inv: Inventory = Inventory.new("Test", 20, 100.0)
	inv.add_item("wood_plank", 3, 0)
	inv.add_item("nails", 4, 0)
	var skills: SkillsComponent = SkillsComponent.new()
	add_child(skills)
	var r: RecipeData = RecipeDatabase.get_recipe("craft_wooden_crate")
	var before: float = skills.get_xp("carpentry")
	CraftingSystem.craft(r, inv, skills, "hand")
	_check(skills.get_xp("carpentry") > before, "Craftear otorga XP de carpinteria")
	skills.queue_free()


func _test_new_items() -> void:
	for id: String in ["fishing_rod", "fish", "seeds_tomato", "tomato", "berry", "mushroom", "cooked_meal", "wooden_crate", "compost"]:
		_check(ItemDatabase.get_item(id) != null, "Item nuevo existe: %s" % id)
	var problems: PackedStringArray = ItemDatabase.validate()
	_check(problems.is_empty(), "items.json sigue valido tras anadir items")


func _test_player_integration() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(player.get_skills() != null, "El jugador tiene Skills")
	# Give materials and craft via system.
	var inv: Inventory = player.get_inventory()
	inv.add_item("wood_plank", 3, GameTime.get_elapsed_minutes())
	inv.add_item("nails", 4, GameTime.get_elapsed_minutes())
	var r: RecipeData = RecipeDatabase.get_recipe("craft_wooden_crate")
	var ok: bool = CraftingSystem.craft(r, inv, player.get_skills(), "hand")
	_check(ok, "El jugador puede craftear")
	_check(inv.count_item("wooden_crate") >= 1, "El jugador obtiene la caja")

	player.queue_free()
	await get_tree().process_frame