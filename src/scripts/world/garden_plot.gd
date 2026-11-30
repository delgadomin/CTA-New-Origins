class_name GardenPlot
extends Interactable
## A small garden plot where the player can plant seeds and harvest crops.

enum State { EMPTY, GROWING, READY }

@export var seed_id: String = "seeds_tomato"
@export var harvest_id: String = "tomato"
@export var harvest_amount: int = 3
@export var growth_days: float = 3.0

var state: State = State.EMPTY
var planted_at_minutes: int = 0
var _growth_minutes: int = 0


func _ready() -> void:
	super._ready()
	_growth_minutes = int(growth_days * 1440.0)
	prompt_label = "Huerto vacío"
	EventBus.minute_changed.connect(_on_minute_changed)


func _on_minute_changed(_minute: int, _hour: int) -> void:
	if state != State.GROWING:
		return
	var elapsed: int = GameTime.get_elapsed_minutes() - planted_at_minutes
	if elapsed >= _growth_minutes:
		state = State.READY
		prompt_label = "Cosechar %s" % ItemDatabase.get_item(harvest_id).display_name if ItemDatabase.get_item(harvest_id) != null else "Cosechar"
		queue_redraw()


func interact(actor: Node2D) -> void:
	var inv: Inventory = _get_inventory(actor)
	if inv == null:
		return
	match state:
		State.EMPTY:
			if inv.has_item(seed_id, 1):
				inv.remove_item(seed_id, 1)
				state = State.GROWING
				planted_at_minutes = GameTime.get_elapsed_minutes()
				prompt_label = "Creciendo..."
				EventBus.notification_pushed.emit("Sembrado: %s" % seed_id, &"info")
				queue_redraw()
			else:
				EventBus.notification_pushed.emit("Necesitas semillas para plantar.", &"warning")
		State.GROWING:
			EventBus.notification_pushed.emit("Aún no está listo para cosechar.", &"info")
		State.READY:
			var leftover: int = inv.add_item(harvest_id, harvest_amount, GameTime.get_elapsed_minutes())
			var harvested: int = harvest_amount - leftover
			if harvested > 0:
				state = State.EMPTY
				prompt_label = "Huerto vacío"
				EventBus.notification_pushed.emit("Cosechado: %s x%d" % [harvest_id, harvested], &"info")
				queue_redraw()
			else:
				EventBus.notification_pushed.emit("No cabe la cosecha en el inventario.", &"warning")


func get_prompt_text() -> String:
	match state:
		State.EMPTY:
			return "[E] Plantar semillas"
		State.GROWING:
			var elapsed: int = GameTime.get_elapsed_minutes() - planted_at_minutes
			var remaining: int = maxi(0, _growth_minutes - elapsed)
			return "[E] Creciendo (%d min restantes)" % remaining
		State.READY:
			return "[E] Cosechar"
	return "[E] Huerto"


func _get_inventory(actor: Node2D) -> Inventory:
	if actor == null:
		return null
	if actor.has_method("get_inventory"):
		return actor.get_inventory()
	return null


func _draw() -> void:
	# Simple visual marker.
	var color: Color = Color(0.4, 0.25, 0.1)
	match state:
		State.EMPTY:
			color = Color(0.35, 0.22, 0.1)
		State.GROWING:
			color = Color(0.2, 0.5, 0.2)
		State.READY:
			color = Color(0.8, 0.3, 0.2)
	draw_rect(Rect2(-16, -8, 32, 16), color)