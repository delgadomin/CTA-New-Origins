class_name CraftingSystem
extends RefCounted
## Static helpers for validating and executing crafting recipes.

## Returns true if all inputs are present in the inventory.
static func can_craft(recipe: RecipeData, inventory: Inventory) -> bool:
	if recipe == null or inventory == null:
		return false
	for inp: Dictionary in recipe.inputs:
		var id: String = str(inp.get("item_id", ""))
		var qty: int = int(inp.get("quantity", 1))
		if not inventory.has_item(id, qty):
			return false
	# Weight check: ensure outputs fit.
	var now: int = GameTime.get_elapsed_minutes()
	var projected_weight: float = 0.0
	for out: Dictionary in recipe.outputs:
		var item: ItemData = ItemDatabase.get_item(str(out.get("item_id", "")))
		if item != null:
			projected_weight += item.weight_kg * float(int(out.get("quantity", 1)))
	# Remove inputs weight (approx) then add outputs; check capacity.
	var input_weight: float = 0.0
	for inp: Dictionary in recipe.inputs:
		var item: ItemData = ItemDatabase.get_item(str(inp.get("item_id", "")))
		if item != null:
			input_weight += item.weight_kg * float(int(inp.get("quantity", 1)))
	var free_after: float = inventory.get_free_weight() + input_weight
	if projected_weight > free_after + 0.001:
		return false
	return true


## Executes a recipe: removes inputs, adds outputs, awards XP. Returns true on success.
static func craft(recipe: RecipeData, inventory: Inventory, skills: SkillsComponent = null, station: String = "") -> bool:
	if recipe == null or inventory == null:
		return false
	if station != "" and recipe.station != "hand" and recipe.station != station:
		return false
	if not can_craft(recipe, inventory):
		return false
	# Remove inputs.
	for inp: Dictionary in recipe.inputs:
		var id: String = str(inp.get("item_id", ""))
		var qty: int = int(inp.get("quantity", 1))
		inventory.remove_item(id, qty)
	# Add outputs.
	var now: int = GameTime.get_elapsed_minutes()
	for out: Dictionary in recipe.outputs:
		var id: String = str(out.get("item_id", ""))
		var qty: int = int(out.get("quantity", 1))
		var leftover: int = inventory.add_item(id, qty, now)
		if leftover > 0:
			# Rollback not implemented; warn.
			push_warning("[Crafting] No cupo para %s" % id)
	# Award XP.
	if skills != null and recipe.skill_id != "":
		skills.add_xp(recipe.skill_id, recipe.xp_reward)
	EventBus.notification_pushed.emit("Fabricado: %s" % recipe.display_name, &"info")
	return true


## Returns list of craftable recipe ids for a station given an inventory.
static func get_craftable(recipe_ids: Array[String], inventory: Inventory) -> Array[String]:
	var result: Array[String] = []
	for id: String in recipe_ids:
		var r: RecipeData = RecipeDatabase.get_recipe(id)
		if r != null and can_craft(r, inventory):
			result.append(id)
	return result
