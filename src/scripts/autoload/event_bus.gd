extends Node
## Global decoupled signal bus for cross-system communication.
##
## Use EventBus for events spanning unrelated systems (UI, audio, time, world).
## Prefer direct child-to-parent signals for tightly coupled components.

# --- Time & Calendar ---
signal minute_changed(minute: int, hour: int)
signal hour_changed(hour: int)
signal day_changed(day: int, month: int, year: int)
signal season_changed(season: StringName)

# --- Player & World ---
signal player_floor_changed(new_floor: int)
signal noise_emitted(world_position: Vector2, floor_level: int, radius: float, source_id: int)
signal interaction_requested(target: Node)
signal notification_pushed(message: String, severity: StringName)

# --- Inventory & Items ---
signal container_open_requested(container: Inventory, title: String)
signal item_drop_requested(stack: ItemStack)
signal item_consumed(item_id: String, nutrition: float, hydration: float)
signal ui_modal_close_requested()

# --- System & Persistence ---
signal game_paused(is_paused: bool)
signal debug_mode_toggled(enabled: bool)
signal game_saved(slot_name: String)
signal game_loaded(slot_name: String)
