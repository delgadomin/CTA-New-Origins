class_name RestrictedZone
extends Area2D
## An area where entering without authorization is a crime (trespass).

@export var zone_name: String = "Zona restringida"


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # Player
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		CrimeManager.report_crime(CrimeManager.CrimeType.TRESPASS, 1)
		EventBus.notification_pushed.emit("Has entrado en zona restringida: %s" % zone_name, &"warning")