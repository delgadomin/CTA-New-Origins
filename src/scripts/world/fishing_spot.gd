class_name FishingSpot
extends Interactable
## A spot where the player can fish using a fishing rod.

@export var fish_id: String = "fish"
@export var catch_chance: float = 0.6
@export var time_minutes: int = 5

var _cooldown_until: int = 0


func _ready() -> void:
	super._ready()
	prompt_label = "Pescar"


func interact(actor: Node2D) -> void:
	var inv: Inventory = _get_inventory(actor)
	if inv == null:
		return
	if not inv.has_item("fishing_rod", 1):
		EventBus.notification_pushed.emit("Necesitas una caña de pescar.", &"warning")
		return
	var now: int = GameTime.get_elapsed_minutes()
	if now < _cooldown_until:
		EventBus.notification_pushed.emit("El pez no pica ahora. Espera un poco.", &"info")
		return
	# Simple deterministic-ish roll using GameTime.
	var roll: float = fmod(float(now) * 0.137 + float(get_instance_id()), 1.0)
	if roll < catch_chance:
		var leftover: int = inv.add_item(fish_id, 1, now)
		if leftover == 0:
			EventBus.notification_pushed.emit("¡Has pescado un pez!", &"info")
			if actor != null and actor.has_method("get_skills"):
				var skills: SkillsComponent = actor.get_skills()
				if skills != null:
					skills.add_xp("fishing", 8.0)
		else:
			EventBus.notification_pushed.emit("No cabe el pez en el inventario.", &"warning")
	else:
		EventBus.notification_pushed.emit("No has picado nada.", &"info")
	_cooldown_until = now + time_minutes


func _get_inventory(actor: Node2D) -> Inventory:
	if actor == null:
		return null
	if actor.has_method("get_inventory"):
		return actor.get_inventory()
	return null
