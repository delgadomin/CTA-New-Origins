extends Node
## Headless test suite for Phase 8 (needs, body health, equipment, skills).

var _passes: int = 0
var _failures: int = 0


func _ready() -> void:
	_test_needs_decay()
	_test_needs_consumption()
	_test_needs_movement_multiplier()
	_test_needs_status_flags()
	_test_needs_serialization()
	_test_body_health_damage_heal()
	_test_body_health_bandage_bleeding()
	_test_body_health_serialization()
	_test_equipment()
	_test_skills()
	_test_skill_database()
	await _test_player_integration()

	print("[TESTS P8] %d passed, %d failed" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
	else:
		_failures += 1
		printerr("[FAIL] " + message)


func _approx(a: float, b: float, epsilon: float = 0.001) -> bool:
	return absf(a - b) <= epsilon


func _test_needs_decay() -> void:
	var n: Needs = Needs.new()
	var before_hunger: float = n.hunger
	var before_thirst: float = n.thirst
	n.tick_minute(Needs.Activity.WALK, false, 20.0)
	_check(n.hunger < before_hunger, "El hambre baja al caminar")
	_check(n.thirst < before_thirst, "La sed baja al caminar")
	_check(n.fatigue > 0.0, "La fatiga sube al caminar")

	# Sprint drains more.
	var n2: Needs = Needs.new()
	n2.tick_minute(Needs.Activity.SPRINT, false, 20.0)
	_check(n2.fatigue > n.fatigue, "Esprintar cansa mas que caminar")

	# Rest recovers fatigue.
	var n3: Needs = Needs.new()
	n3.fatigue = 50.0
	n3.tick_minute(Needs.Activity.IDLE, true, 20.0)
	_check(n3.fatigue < 50.0, "Descansar reduce la fatiga")

	# Temperature moves toward ambient.
	var n4: Needs = Needs.new()
	n4.body_temperature = 36.5
	n4.tick_minute(Needs.Activity.IDLE, false, 0.0)
	_check(n4.body_temperature < 36.5, "El frio baja la temperatura corporal")


func _test_needs_consumption() -> void:
	var n: Needs = Needs.new()
	n.hunger = 10.0
	n.thirst = 10.0
	n.fatigue = 80.0
	n.stress = 60.0
	n.morale = 30.0
	var item: ItemData = ItemDatabase.get_item("water_bottle")
	_check(item != null, "water_bottle existe para consumo")
	n.apply_consumption(item)
	_check(n.thirst > 10.0, "Beber agua restaura la sed")
	_check(n.hunger >= 10.0, "El agua no reduce el hambre")

	var bread: ItemData = ItemDatabase.get_item("bread")
	if bread != null:
		var n2: Needs = Needs.new()
		n2.hunger = 20.0
		n2.apply_consumption(bread)
		_check(n2.hunger > 20.0, "Comer pan restaura el hambre")


func _test_needs_movement_multiplier() -> void:
	var n: Needs = Needs.new()
	_check(_approx(n.get_movement_multiplier(), 1.0), "Sin penalizaciones el multiplicador es 1.0")
	n.hunger = 10.0
	_check(n.get_movement_multiplier() < 1.0, "Hambre baja reduce la velocidad")
	n.hunger = 100.0
	n.thirst = 10.0
	_check(n.get_movement_multiplier() < 1.0, "Sed baja reduce la velocidad")
	n.thirst = 100.0
	n.fatigue = 99.0
	_check(n.get_movement_multiplier() < 1.0, "Fatiga alta reduce la velocidad")
	n.body_temperature = 33.0
	_check(n.get_movement_multiplier() < 1.0, "Hipotermia reduce la velocidad")


func _test_needs_status_flags() -> void:
	var n: Needs = Needs.new()
	_check(n.get_status_flags().is_empty(), "Sin problemas no hay flags")
	n.hunger = 10.0
	_check("Hambriento" in n.get_status_flags(), "Hambre baja marca Hambriento")
	n.hunger = 100.0
	n.thirst = 10.0
	_check("Deshidratado" in n.get_status_flags(), "Sed baja marca Deshidratado")
	n.body_temperature = 33.0
	_check("Hipotermia" in n.get_status_flags(), "Temp baja marca Hipotermia")


func _test_needs_serialization() -> void:
	var n: Needs = Needs.new()
	n.hunger = 42.0
	n.thirst = 33.0
	n.fatigue = 77.0
	n.body_temperature = 35.5
	n.stress = 12.0
	n.morale = 66.0
	n.set_clothing(0.4, 0.2)
	n.wetness = 0.3
	var data: Dictionary = n.serialize()
	var n2: Needs = Needs.new()
	n2.deserialize(data)
	_check(_approx(n2.hunger, 42.0), "Hambre se serializa")
	_check(_approx(n2.thirst, 33.0), "Sed se serializa")
	_check(_approx(n2.fatigue, 77.0), "Fatiga se serializa")
	_check(_approx(n2.body_temperature, 35.5), "Temperatura se serializa")
	_check(_approx(n2.clothing_insulation, 0.4), "Abrigo se serializa")


func _test_body_health_damage_heal() -> void:
	var bh: BodyHealth = BodyHealth.new()
	var max_hp: float = bh.get_max_hp(BodyHealth.Part.HEAD)
	_check(_approx(max_hp, 40.0), "Cabeza tiene 40 HP max")
	bh.apply_damage(BodyHealth.Part.HEAD, 10.0, BodyHealth.Injury.CUT)
	_check(_approx(bh.get_hp(BodyHealth.Part.HEAD), 30.0), "El dano reduce HP")
	_check(bh.get_injury(BodyHealth.Part.HEAD) == BodyHealth.Injury.CUT, "La herida queda registrada")
	_check(bh.is_bleeding(BodyHealth.Part.HEAD), "Un corte produce sangrado")
	bh.heal(BodyHealth.Part.HEAD, 5.0)
	_check(_approx(bh.get_hp(BodyHealth.Part.HEAD), 35.0), "Curar restaura HP")
	_check(bh.get_overall_health() < 1.0, "Salud global baja tras dano")


func _test_body_health_bandage_bleeding() -> void:
	var bh: BodyHealth = BodyHealth.new()
	bh.apply_damage(BodyHealth.Part.LEFT_ARM, 5.0, BodyHealth.Injury.CUT)
	_check(bh.is_bleeding(BodyHealth.Part.LEFT_ARM), "El brazo sangra")
	var ok: bool = bh.bandage(BodyHealth.Part.LEFT_ARM)
	_check(ok, "Vendar funciona")
	_check(not bh.is_bleeding(BodyHealth.Part.LEFT_ARM), "Vendar detiene el sangrado")
	_check(bh.is_bandaged(BodyHealth.Part.LEFT_ARM), "El brazo queda vendado")

	# Bleeding drains HP over time.
	var bh2: BodyHealth = BodyHealth.new()
	bh2.apply_damage(BodyHealth.Part.TORSO, 5.0, BodyHealth.Injury.CUT)
	var hp_before: float = bh2.get_hp(BodyHealth.Part.TORSO)
	bh2.tick(10)
	_check(bh2.get_hp(BodyHealth.Part.TORSO) < hp_before, "El sangrado drena HP con el tiempo")


func _test_body_health_serialization() -> void:
	var bh: BodyHealth = BodyHealth.new()
	bh.apply_damage(BodyHealth.Part.RIGHT_LEG, 12.0, BodyHealth.Injury.BRUISE)
	bh.bandage(BodyHealth.Part.RIGHT_LEG)
	var data: Dictionary = bh.serialize()
	var bh2: BodyHealth = BodyHealth.new()
	bh2.deserialize(data)
	_check(_approx(bh2.get_hp(BodyHealth.Part.RIGHT_LEG), bh.get_hp(BodyHealth.Part.RIGHT_LEG)), "HP se serializa")
	_check(bh2.get_injury(BodyHealth.Part.RIGHT_LEG) == BodyHealth.Injury.BRUISE, "Lesion se serializa")
	_check(bh2.is_bandaged(BodyHealth.Part.RIGHT_LEG), "Vendaje se serializa")


func _test_equipment() -> void:
	var inv: Inventory = Inventory.new("Test", 20, 100.0)
	inv.add_item("jacket", 1, 0)
	var eq: EquipmentComponent = EquipmentComponent.new()
	add_child(eq)
	var ok: bool = eq.equip("jacket", "torso", inv)
	_check(ok, "Se puede equipar la chaqueta")
	_check(eq.get_equipped("torso") == "jacket", "La chaqueta queda en torso")
	_check(inv.count_item("jacket") == 0, "La chaqueta sale del inventario")
	_check(eq.get_total_insulation() > 0.0, "El abrigo total aumenta")
	var ok2: bool = eq.unequip("torso", inv)
	_check(ok2, "Se puede desequipar")
	_check(eq.get_equipped("torso") == "", "El slot queda vacio")
	_check(inv.count_item("jacket") == 1, "La chaqueta vuelve al inventario")
	eq.queue_free()


func _test_skills() -> void:
	var ss: SkillSet = SkillSet.new()
	_check(ss.get_level("cooking") == 0, "Nivel inicial 0")
	ss.add_xp("cooking", 100.0)
	_check(ss.get_level("cooking") >= 1, "100 XP sube a nivel 1")
	ss.add_xp("cooking", 300.0)
	_check(ss.get_level("cooking") >= 2, "Mas XP sube de nivel")
	var data: Dictionary = ss.serialize()
	var ss2: SkillSet = SkillSet.new()
	ss2.deserialize(data)
	_check(_approx(ss2.get_xp("cooking"), ss.get_xp("cooking")), "XP se serializa")


func _test_skill_database() -> void:
	_check(SkillDatabase.load_skills(), "SkillDatabase carga skills.json")
	_check(SkillDatabase.get_count() >= 10, "Hay al menos 10 habilidades")
	var problems: PackedStringArray = SkillDatabase.validate()
	_check(problems.is_empty(), "skills.json sin problemas")
	_check(SkillDatabase.get_skill("cooking").has("name"), "cooking tiene nombre")


func _test_player_integration() -> void:
	var player_scene: PackedScene = load("res://scenes/entities/player.tscn") as PackedScene
	_check(player_scene != null, "Escena de jugador se carga")
	if player_scene == null:
		return
	var player: PlayerController = player_scene.instantiate() as PlayerController
	add_child(player)
	await get_tree().process_frame
	await get_tree().process_frame

	_check(player.get_needs() != null, "El jugador tiene Needs")
	_check(player.get_body_health() != null, "El jugador tiene BodyHealth")
	_check(player.get_equipment() != null, "El jugador tiene Equipment")
	_check(player.get_skills() != null, "El jugador tiene Skills")
	_check(not player.get_inventory().is_empty(), "El kit inicial no esta vacio")

	# Consumption restores needs via signal.
	var needs: Needs = player.get_needs()
	var before_thirst: float = needs.thirst
	needs.thirst = 10.0
	EventBus.item_consumed.emit("water_bottle", 0.0, 40.0)
	await get_tree().process_frame
	_check(needs.thirst > 10.0, "Consumir agua restaura la sed del jugador")

	player.queue_free()
	await get_tree().process_frame