class_name ForagingSpot
extends Interactable
## A bush or patch where the player can forage berries/mushrooms.

@export var item_id: String = "berry"
@export var amount: int = 2
@export var regrow_days: float = 2.0

var _available: int = amount
var _depleted_at: int = -1


func _ready() -> void:
	super._ready()
	prompt_label = "Recolectar"
	EventBus.minute_changed.connect(_on_minute_changed)


func _on_minute_changed(_minute: int, _hour: int) -> void:
	if _available >= amount:
		return
	if _depleted_at < 0:
		return
	var regrow_minutes: int = int(regrow_days * 1440.0)
	if GameTime.get_elapsed_minutes() - _depleted_at >= regrow_minutes:
		_available = amount
		_depleted_at = -1
		queue_redraw()


func interact(actor: Node2D) -> void:
	var inv: Inventory = _get_inventory(actor)
	if inv == null:
		return
	if _available <= 0:
		EventBus.notification_pushed.emit("No queda nada que recolectar.", &"info")
		return
	var to_take: int = mini(_available, amount)
	var leftover: int = inv.add_item(item_id, to_take, GameTime.get_elapsed_minutes())
	var taken: int = to_take - leftover
	if taken > 0:
		_available -= taken
		if _available <= 0:
			_depleted_at = GameTime.get_elapsed_minutes()
		EventBus.notification_pushed.emit("Recolectado: %s x%d" % [item_id, taken], &"info")
		if actor != null and actor.has_method("get_skills"):
			var skills: SkillsComponent = actor.get_skills()
			if skills != null:
				skills.add_xp("foraging", 4.0)
	else:
		EventBus.notification_pushed.emit("No cabe en el inventario.", &"warning")


func get_prompt_text() -> String:
	if _available <= 0:
		return "[E] Agotado (regenerando)"
	return "[E] Recolectar %s" % item_id


func _get_inventory(actor: Node2D) -> Inventory:
	if actor == null:
		return null
	if actor.has_method("get_inventory"):
		return actor.get_inventory()
	return null


func _draw() -> void:
	var color: Color = Color(0.2, 0.6, 0.2) if _available > 0 else Color(0.4, 0.4, 0.4)
	draw_circle(Vector2.ZERO, 10.0, color)