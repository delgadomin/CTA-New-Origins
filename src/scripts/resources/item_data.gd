class_name ItemData
extends Resource
## Immutable definition of an inventory item.
##
## Definitions live in res://data/items.json (game data, not code) so that
## designers can add content without touching GDScript. This resource is built
## at runtime by ItemDatabase and is never mutated by gameplay systems.

enum Category {
	FOOD,
	DRINK,
	MEDICAL,
	TOOL,
	WEAPON,
	CLOTHING,
	CONTAINER,
	MATERIAL,
	KEY,
	MISC,
}

const CATEGORY_NAMES: Dictionary = {
	Category.FOOD: "Comida",
	Category.DRINK: "Bebida",
	Category.MEDICAL: "Médico",
	Category.TOOL: "Herramienta",
	Category.WEAPON: "Arma",
	Category.CLOTHING: "Ropa",
	Category.CONTAINER: "Contenedor",
	Category.MATERIAL: "Material",
	Category.KEY: "Llave",
	Category.MISC: "Miscelánea",
}

const CATEGORY_FROM_STRING: Dictionary = {
	"food": Category.FOOD,
	"drink": Category.DRINK,
	"medical": Category.MEDICAL,
	"tool": Category.TOOL,
	"weapon": Category.WEAPON,
	"clothing": Category.CLOTHING,
	"container": Category.CONTAINER,
	"material": Category.MATERIAL,
	"key": Category.KEY,
	"misc": Category.MISC,
}

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: Category = Category.MISC

@export_group("Físico")
@export var weight_kg: float = 0.1
@export var stack_max: int = 1
@export var base_value: float = 1.0

@export_group("Presentación")
@export var icon_shape: String = "box"
@export var icon_color: Color = Color(0.8, 0.8, 0.8, 1.0)

@export_group("Consumibles")
@export var nutrition: float = 0.0
@export var hydration: float = 0.0
## Fatigue relieved (reduces fatigue) when consumed. 0.0 means none.
@export var fatigue_relief: float = 0.0
## Stress relieved (reduces stress) when consumed.
@export var stress_relief: float = 0.0
## Morale gained when consumed.
@export var morale_boost: float = 0.0
## Effect on core body temperature (positive warms, negative cools).
@export var temperature_effect: float = 0.0
## Days until the item spoils. 0.0 means it never spoils.
@export var shelf_life_days: float = 0.0

@export_group("Contenedor")
@export var container_capacity_kg: float = 0.0
@export var container_slots: int = 0

@export_group("Equipamiento (Fase 8+)")
@export var equip_slot: String = ""
@export var insulation: float = 0.0
@export var waterproof: float = 0.0
@export var weapon_damage: float = 0.0


## Builds an ItemData from one JSON entry. Missing fields fall back to safe defaults.
static func from_dict(data: Dictionary) -> ItemData:
	var item: ItemData = ItemData.new()
	item.id = str(data.get("id", "")).strip_edges()
	item.display_name = str(data.get("name", item.id))
	item.description = str(data.get("description", ""))
	item.category = _parse_category(str(data.get("category", "misc")))
	item.weight_kg = maxf(0.0, float(data.get("weight_kg", 0.1)))
	item.stack_max = maxi(1, int(data.get("stack_max", 1)))
	item.base_value = maxf(0.0, float(data.get("value", 1.0)))
	item.icon_shape = str(data.get("icon_shape", "box")).to_lower()
	item.icon_color = _parse_color(str(data.get("icon_color", "#cccccc")))
	item.nutrition = maxf(0.0, float(data.get("nutrition", 0.0)))
	item.hydration = maxf(0.0, float(data.get("hydration", 0.0)))
	item.fatigue_relief = float(data.get("fatigue_relief", 0.0))
	item.stress_relief = maxf(0.0, float(data.get("stress_relief", 0.0)))
	item.morale_boost = float(data.get("morale_boost", 0.0))
	item.temperature_effect = float(data.get("temperature_effect", 0.0))
	item.shelf_life_days = maxf(0.0, float(data.get("shelf_life_days", 0.0)))
	item.container_capacity_kg = maxf(0.0, float(data.get("container_capacity_kg", 0.0)))
	item.container_slots = maxi(0, int(data.get("container_slots", 0)))
	item.equip_slot = str(data.get("equip_slot", ""))
	item.insulation = clampf(float(data.get("insulation", 0.0)), 0.0, 1.0)
	item.waterproof = clampf(float(data.get("waterproof", 0.0)), 0.0, 1.0)
	item.weapon_damage = maxf(0.0, float(data.get("weapon_damage", 0.0)))

	# A container without slots cannot be opened; give it a sensible minimum.
	if item.container_capacity_kg > 0.0 and item.container_slots <= 0:
		item.container_slots = 4

	return item


func get_category_name() -> String:
	return CATEGORY_NAMES.get(category, "Miscelánea")


func is_consumable() -> bool:
	return category == Category.FOOD or category == Category.DRINK


func is_container_item() -> bool:
	return container_capacity_kg > 0.0 and container_slots > 0


func is_perishable() -> bool:
	return shelf_life_days > 0.0


static func _parse_category(raw: String) -> Category:
	return CATEGORY_FROM_STRING.get(raw.to_lower(), Category.MISC)


static func _parse_color(raw: String) -> Color:
	var hex: String = raw.strip_edges()
	if hex.is_empty() or not Color.html_is_valid(hex):
		return Color(0.8, 0.8, 0.8, 1.0)
	return Color.html(hex)
