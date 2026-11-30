class_name BodyHealth
extends RefCounted
## Pure-data model of a character's body-part health and injuries.
##
## Each body part has its own HP pool and injury state. Damage can cause
## bleeding and, if untreated, infection. Healing regenerates HP slowly
## when the part is not bleeding. Serialization is supported for save games.

enum Part {
	HEAD,
	TORSO,
	LEFT_ARM,
	RIGHT_ARM,
	LEFT_LEG,
	RIGHT_LEG,
}

enum Injury {
	NONE,
	SCRATCH,
	BRUISE,
	CUT,
	BURN,
	FRACTURE,
}

const PART_NAMES: Dictionary = {
	Part.HEAD: "Cabeza",
	Part.TORSO: "Torso",
	Part.LEFT_ARM: "Brazo izq.",
	Part.RIGHT_ARM: "Brazo der.",
	Part.LEFT_LEG: "Pierna izq.",
	Part.RIGHT_LEG: "Pierna der.",
}

const PART_MAX_HP: Dictionary = {
	Part.HEAD: 40.0,
	Part.TORSO: 60.0,
	Part.LEFT_ARM: 30.0,
	Part.RIGHT_ARM: 30.0,
	Part.LEFT_LEG: 40.0,
	Part.RIGHT_LEG: 40.0,
}

const INJURY_SEVERITY: Dictionary = {
	Injury.NONE: 0,
	Injury.SCRATCH: 1,
	Injury.BRUISE: 2,
	Injury.CUT: 3,
	Injury.BURN: 3,
	Injury.FRACTURE: 4,
}

const BLEEDING_INJURIES: Array[int] = [Injury.CUT, Injury.FRACTURE]

var _parts: Dictionary = {}


func _init() -> void:
	reset()


func reset() -> void:
	_parts.clear()
	for part: int in Part.values():
		_parts[part] = {
			"max_hp": float(PART_MAX_HP.get(part, 30.0)),
			"hp": float(PART_MAX_HP.get(part, 30.0)),
			"injury": Injury.NONE,
			"bleeding": false,
			"infected": false,
			"bandaged": false,
			"bleed_timer": 0.0,
		}


func get_max_hp(part: Part) -> float:
	return float(_parts.get(part, {}).get("max_hp", 0.0))


func get_hp(part: Part) -> float:
	return float(_parts.get(part, {}).get("hp", 0.0))


func get_injury(part: Part) -> Injury:
	return int(_parts.get(part, {}).get("injury", Injury.NONE)) as Injury


func is_bleeding(part: Part) -> bool:
	return bool(_parts.get(part, {}).get("bleeding", false))


func is_infected(part: Part) -> bool:
	return bool(_parts.get(part, {}).get("infected", false))


func is_bandaged(part: Part) -> bool:
	return bool(_parts.get(part, {}).get("bandaged", false))


## Applies damage to a body part. Injury is upgraded to the more severe type.
func apply_damage(part: Part, amount: float, injury: Injury = Injury.NONE) -> void:
	if not _parts.has(part):
		return
	var p: Dictionary = _parts[part]
	p["hp"] = maxf(0.0, float(p["hp"]) - maxf(0.0, amount))
	var current: Injury = int(p["injury"]) as Injury
	if INJURY_SEVERITY.get(injury, 0) > INJURY_SEVERITY.get(current, 0):
		p["injury"] = injury
	if injury in BLEEDING_INJURIES:
		p["bleeding"] = true
	_parts[part] = p


## Heals a body part up to its max HP.
func heal(part: Part, amount: float) -> void:
	if not _parts.has(part):
		return
	var p: Dictionary = _parts[part]
	p["hp"] = minf(float(p["max_hp"]), float(p["hp"]) + maxf(0.0, amount))
	_parts[part] = p


## Bandages a part: stops bleeding, small heal, marks bandaged.
func bandage(part: Part) -> bool:
	if not _parts.has(part):
		return false
	var p: Dictionary = _parts[part]
	if float(p["hp"]) <= 0.0:
		return false
	p["bleeding"] = false
	p["bandaged"] = true
	p["hp"] = minf(float(p["max_hp"]), float(p["hp"]) + 2.0)
	_parts[part] = p
	return true


## Disinfects a part, clearing infection.
func disinfect(part: Part) -> void:
	if not _parts.has(part):
		return
	var p: Dictionary = _parts[part]
	p["infected"] = false
	_parts[part] = p


## Advances injuries over time (bleeding damage, regeneration, infection).
func tick(minutes: int) -> void:
	if minutes <= 0:
		return
	for part: int in _parts.keys():
		var p: Dictionary = _parts[part]
		var hp: float = float(p["hp"])
		var max_hp: float = float(p["max_hp"])
		if hp <= 0.0:
			continue
		# Bleeding drains HP.
		if bool(p["bleeding"]):
			var bleed: float = 0.5 * float(minutes)
			p["hp"] = maxf(0.0, hp - bleed)
			p["bleed_timer"] = float(p.get("bleed_timer", 0.0)) + float(minutes)
		# Regeneration when not bleeding and bandaged or healthy.
		elif bool(p["bandaged"]) or int(p["injury"]) == Injury.NONE:
			var regen: float = 0.1 * float(minutes)
			p["hp"] = minf(max_hp, float(p["hp"]) + regen)
		# Infection progression: unbandaged cut/scratch left untreated.
		if not bool(p["bandaged"]) and int(p["injury"]) in [Injury.CUT, Injury.SCRATCH] and not bool(p["infected"]):
			var timer: float = float(p.get("bleed_timer", 0.0))
			if timer > 60.0:
				p["infected"] = true
		_parts[part] = p


## Overall health as a 0..1 fraction.
func get_overall_health() -> float:
	var total: float = 0.0
	var max_total: float = 0.0
	for part: int in _parts.keys():
		total += float(_parts[part]["hp"])
		max_total += float(_parts[part]["max_hp"])
	if max_total <= 0.0:
		return 0.0
	return total / max_total


func is_dead() -> bool:
	if get_hp(Part.HEAD) <= 0.0:
		return true
	if get_hp(Part.TORSO) <= 0.0:
		return true
	return get_overall_health() <= 0.0


func get_injured_parts() -> Array[int]:
	var result: Array[int] = []
	for part: int in _parts.keys():
		if int(_parts[part]["injury"]) != Injury.NONE:
			result.append(part)
	return result


func get_bleeding_parts() -> Array[int]:
	var result: Array[int] = []
	for part: int in _parts.keys():
		if bool(_parts[part]["bleeding"]):
			result.append(part)
	return result


func get_infected_parts() -> Array[int]:
	var result: Array[int] = []
	for part: int in _parts.keys():
		if bool(_parts[part]["infected"]):
			result.append(part)
	return result


func get_part_name(part: Part) -> String:
	return str(PART_NAMES.get(part, "Parte"))


func serialize() -> Dictionary:
	var data: Dictionary = {}
	for part: int in _parts.keys():
		var p: Dictionary = _parts[part]
		data[str(part)] = {
			"max_hp": p["max_hp"],
			"hp": p["hp"],
			"injury": p["injury"],
			"bleeding": p["bleeding"],
			"infected": p["infected"],
			"bandaged": p["bandaged"],
			"bleed_timer": p["bleed_timer"],
		}
	return {"parts": data}


func deserialize(data: Dictionary) -> void:
	reset()
	var parts_data: Variant = data.get("parts", {})
	if not parts_data is Dictionary:
		return
	for key: String in (parts_data as Dictionary).keys():
		var part: int = int(key)
		if not _parts.has(part):
			continue
		var p: Dictionary = (parts_data as Dictionary)[key]
		var dst: Dictionary = _parts[part]
		dst["max_hp"] = float(p.get("max_hp", dst["max_hp"]))
		dst["hp"] = clampf(float(p.get("hp", dst["hp"])), 0.0, float(dst["max_hp"]))
		dst["injury"] = int(p.get("injury", dst["injury"]))
		dst["bleeding"] = bool(p.get("bleeding", dst["bleeding"]))
		dst["infected"] = bool(p.get("infected", dst["infected"]))
		dst["bandaged"] = bool(p.get("bandaged", dst["bandaged"]))
		dst["bleed_timer"] = float(p.get("bleed_timer", dst["bleed_timer"]))
		_parts[part] = dst
