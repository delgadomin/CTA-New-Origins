extends Node
## Runtime debug toggles for visual diagnosis. Persisted via environment or defaults.

var details_enabled: bool = false          # juntas/grietas
var macro_enabled: bool = true             # macro noise shader
var sobredibujado_enabled: bool = true     # 2% overlap
var color_by_variant: bool = false         # each variant a flat color
var texture_filter_linear: bool = true     # true=LINEAR+mips, false=NEAREST

var _reload_pending: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func toggle_details() -> void:
	details_enabled = not details_enabled
	_reload()


func toggle_macro() -> void:
	macro_enabled = not macro_enabled
	_reload()


func toggle_sobredibujado() -> void:
	sobredibujado_enabled = not sobredibujado_enabled
	_reload()


func toggle_color_by_variant() -> void:
	color_by_variant = not color_by_variant
	_reload()


func _reload() -> void:
	if _reload_pending:
		return
	_reload_pending = true
	call_deferred("_do_reload")


func _do_reload() -> void:
	_reload_pending = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.reload_current_scene()