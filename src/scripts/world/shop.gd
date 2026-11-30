class_name Shop
extends Interactable
## A fictional shop with stock and prices. Opens the shop UI on interact.

var shop_name: String = "Tienda"
var stock: Array[Dictionary] = []  # { item_id, price, quantity }


func _ready() -> void:
	super._ready()
	prompt_label = "Comprar/Vender"


func interact(_actor: Node2D) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for node: Node in tree.get_nodes_in_group(&"shop_ui"):
		if node is ShopUI:
			(node as ShopUI).open(self, _actor)
			return
	EventBus.notification_pushed.emit("No hay interfaz de tienda.", &"warning")


func get_prompt_text() -> String:
	return "[E] %s" % shop_name