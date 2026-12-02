extends Node

# Requested before switching the active map; carries the target map id.
signal map_change_requested(map_id: StringName)
# Emitted after the active map changes; carries the new map id.
signal map_changed(map_id: StringName)
# Emitted when a map becomes available; carries the unlocked map id.
signal map_unlocked(map_id: StringName)
# Emitted when cultivation realm or rank changes.
signal realm_changed(realm_id: StringName, rank: int)
# Emitted when the player moves; direction is normalized on the XZ plane.
signal player_moved(direction: Vector3)
# Requests a camera shake; intensity is a non-negative strength value.
signal camera_shook(intensity: float)
