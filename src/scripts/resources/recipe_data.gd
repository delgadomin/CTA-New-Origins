class_name RecipeData
extends RefCounted
## Immutable definition of a crafting recipe.

var id: String = ""
var display_name: String = ""
var description: String = ""
var category: String = "misc"
var skill_id: String = ""
var xp_reward: float = 0.0
var station: String = "hand"
var requires_heat: bool = false
var time_minutes: int = 1
var inputs: Array[Dictionary] = []   # { item_id, quantity }
var outputs: Array[Dictionary] = []  # { item_id, quantity }


static func from_dict(data: Dictionary) -> RecipeData:
	var r: RecipeData = RecipeData.new()
	r.id = str(data.get("id", "")).strip_edges()
	r.display_name = str(data.get("name", r.id))
	r.description = str(data.get("description", ""))
	r.category = str(data.get("category", "misc"))
	r.skill_id = str(data.get("skill", ""))
	r.xp_reward = maxf(0.0, float(data.get("xp", 0.0)))
	r.station = str(data.get("station", "hand"))
	r.requires_heat = bool(data.get("requires_heat", false))
	r.time_minutes = maxi(1, int(data.get("time_minutes", 1)))
	var ins: Variant = data.get("inputs", [])
	if ins is Array:
		for e: Variant in (ins as Array):
			if e is Dictionary:
				r.inputs.append({"item_id": str((e as Dictionary).get("item_id", "")), "quantity": maxi(1, int((e as Dictionary).get("quantity", 1)))})
	var outs: Variant = data.get("outputs", [])
	if outs is Array:
		for e: Variant in (outs as Array):
			if e is Dictionary:
				r.outputs.append({"item_id": str((e as Dictionary).get("item_id", "")), "quantity": maxi(1, int((e as Dictionary).get("quantity", 1)))})
	return r


func get_skill_name() -> String:
	return SkillDatabase.get_skill_name(skill_id) if skill_id != "" else ""