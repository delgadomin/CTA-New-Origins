class_name LootTable
extends RefCounted
## Deterministic loot generation for world containers.
##
## Profiles are keyed by furniture kind (not by class) to avoid a cyclic
## dependency between the loot system and the furniture node. Every roll uses a
## seeded RNG, so the same fridge always contains the same items across reloads
## until the container is actually emptied and saved.

const PROFILES: Dictionary = {
	"fridge": [
		{"id": "water_bottle", "min": 1, "max": 3, "chance": 0.85},
		{"id": "sparkling_water", "min": 1, "max": 2, "chance": 0.35},
		{"id": "cheese", "min": 1, "max": 1, "chance": 0.55},
		{"id": "yogurt", "min": 1, "max": 2, "chance": 0.60},
		{"id": "apple", "min": 1, "max": 2, "chance": 0.50},
		{"id": "orange", "min": 1, "max": 2, "chance": 0.40},
		{"id": "beer", "min": 1, "max": 3, "chance": 0.45},
		{"id": "bread", "min": 1, "max": 1, "chance": 0.30},
		{"id": "canned_tuna", "min": 1, "max": 2, "chance": 0.25},
	],
	"closet": [
		{"id": "jacket", "min": 1, "max": 1, "chance": 0.35},
		{"id": "sweater", "min": 1, "max": 1, "chance": 0.40},
		{"id": "trousers", "min": 1, "max": 1, "chance": 0.35},
		{"id": "boots", "min": 1, "max": 1, "chance": 0.25},
		{"id": "cap", "min": 1, "max": 1, "chance": 0.30},
		{"id": "watch", "min": 1, "max": 1, "chance": 0.15},
		{"id": "book", "min": 1, "max": 1, "chance": 0.25},
		{"id": "phone", "min": 1, "max": 1, "chance": 0.08},
		{"id": "wallet", "min": 1, "max": 1, "chance": 0.10},
		{"id": "keys_house", "min": 1, "max": 1, "chance": 0.12},
		{"id": "candle", "min": 1, "max": 2, "chance": 0.20},
		{"id": "toilet_paper", "min": 1, "max": 2, "chance": 0.25},
	],
	"counter": [
		{"id": "kitchen_knife", "min": 1, "max": 1, "chance": 0.55},
		{"id": "lighter", "min": 1, "max": 1, "chance": 0.35},
		{"id": "coffee", "min": 1, "max": 1, "chance": 0.45},
		{"id": "canned_beans", "min": 1, "max": 2, "chance": 0.40},
		{"id": "bread", "min": 1, "max": 1, "chance": 0.35},
		{"id": "duct_tape", "min": 1, "max": 1, "chance": 0.20},
		{"id": "toilet_paper", "min": 1, "max": 1, "chance": 0.15},
	],
	"shop_rack": [
		{"id": "canned_beans", "min": 1, "max": 3, "chance": 0.75},
		{"id": "canned_tuna", "min": 1, "max": 3, "chance": 0.65},
		{"id": "canned_peaches", "min": 1, "max": 2, "chance": 0.55},
		{"id": "water_bottle", "min": 1, "max": 3, "chance": 0.70},
		{"id": "chocolate", "min": 1, "max": 3, "chance": 0.50},
		{"id": "energy_drink", "min": 1, "max": 2, "chance": 0.40},
		{"id": "battery", "min": 1, "max": 3, "chance": 0.35},
		{"id": "toilet_paper", "min": 1, "max": 2, "chance": 0.30},
		{"id": "cigarette_pack", "min": 1, "max": 1, "chance": 0.20},
	],
	"pharmacy": [
		{"id": "bandage", "min": 1, "max": 3, "chance": 0.80},
		{"id": "painkillers", "min": 1, "max": 2, "chance": 0.65},
		{"id": "disinfectant", "min": 1, "max": 1, "chance": 0.55},
		{"id": "antibiotics", "min": 1, "max": 1, "chance": 0.35},
		{"id": "vitamins", "min": 1, "max": 1, "chance": 0.40},
		{"id": "first_aid_kit", "min": 1, "max": 1, "chance": 0.20},
	],
	"warehouse": [
		{"id": "wood_plank", "min": 1, "max": 3, "chance": 0.70},
		{"id": "nails", "min": 1, "max": 4, "chance": 0.65},
		{"id": "scrap_metal", "min": 1, "max": 3, "chance": 0.60},
		{"id": "rope", "min": 1, "max": 2, "chance": 0.45},
		{"id": "duct_tape", "min": 1, "max": 2, "chance": 0.55},
		{"id": "hammer", "min": 1, "max": 1, "chance": 0.30},
		{"id": "screwdriver", "min": 1, "max": 1, "chance": 0.30},
		{"id": "wrench", "min": 1, "max": 1, "chance": 0.25},
	],
	"bar": [
		{"id": "beer", "min": 1, "max": 4, "chance": 0.85},
		{"id": "wine", "min": 1, "max": 2, "chance": 0.45},
		{"id": "coffee", "min": 1, "max": 1, "chance": 0.50},
		{"id": "canned_tuna", "min": 1, "max": 2, "chance": 0.35},
		{"id": "bread", "min": 1, "max": 1, "chance": 0.30},
		{"id": "lighter", "min": 1, "max": 1, "chance": 0.25},
	],
	"office": [
		{"id": "phone", "min": 1, "max": 1, "chance": 0.15},
		{"id": "battery", "min": 1, "max": 2, "chance": 0.30},
		{"id": "book", "min": 1, "max": 1, "chance": 0.25},
		{"id": "wallet", "min": 1, "max": 1, "chance": 0.10},
		{"id": "keys_house", "min": 1, "max": 1, "chance": 0.12},
		{"id": "coffee", "min": 1, "max": 1, "chance": 0.40},
	],
	"church": [
		{"id": "candle", "min": 1, "max": 3, "chance": 0.80},
		{"id": "book", "min": 1, "max": 1, "chance": 0.35},
		{"id": "toilet_paper", "min": 1, "max": 1, "chance": 0.20},
	],
	"toolbox": [
		{"id": "hammer", "min": 1, "max": 1, "chance": 0.45},
		{"id": "screwdriver", "min": 1, "max": 1, "chance": 0.50},
		{"id": "wrench", "min": 1, "max": 1, "chance": 0.40},
		{"id": "nails", "min": 1, "max": 3, "chance": 0.45},
		{"id": "duct_tape", "min": 1, "max": 1, "chance": 0.35},
		{"id": "multitool", "min": 1, "max": 1, "chance": 0.20},
	],
}


## Rolls a container's contents. The same (profile, seed) pair always returns
## the same result, which keeps hand-placed furniture stable across sessions.
static func generate(profile: String, seed_value: int, now_minutes: int) -> Array[ItemStack]:
	var result: Array[ItemStack] = []
	var entries: Variant = PROFILES.get(profile, null)
	if not entries is Array:
		return result

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value

	for entry: Variant in (entries as Array):
		if not entry is Dictionary:
			continue
		var data: Dictionary = entry
		var chance: float = float(data.get("chance", 0.5))
		if rng.randf() > chance:
			continue
		var id: String = str(data.get("id", ""))
		if id.is_empty() or not ItemDatabase.has_item(id):
			continue
		var min_qty: int = maxi(1, int(data.get("min", 1)))
		var max_qty: int = maxi(min_qty, int(data.get("max", min_qty)))
		var amount: int = rng.randi_range(min_qty, max_qty)
		result.append(ItemStack.create(id, amount, now_minutes))

	return result


static func has_profile(profile: String) -> bool:
	return PROFILES.has(profile)


static func profile_names() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for key: String in PROFILES.keys():
		names.append(key)
	names.sort()
	return names
