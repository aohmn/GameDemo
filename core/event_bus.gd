extends Node

# Requested before switching the active map; carries the target map id.
signal map_change_requested(map_id: StringName)
# Emitted after the active map changes; carries the new map id.
signal map_changed(map_id: StringName)
# Emitted when a map becomes available; carries the unlocked map id.
signal map_unlocked(map_id: StringName)
# Emitted when cultivation progress or its current threshold changes.
signal cultivation_changed(total: float, threshold: float)
# Emitted when cultivation realm or rank changes.
signal realm_changed(realm_id: StringName, rank: int)
# Emitted when the player moves; carries the player's global position.
signal player_moved(position: Vector3)
# Requests a camera shake; intensity is a non-negative strength value.
signal camera_shook(intensity: float)
# Emitted when a player enters or leaves a fishing spot.
signal fishing_spot_entered(spot: Area3D)
signal fishing_spot_exited(spot: Area3D)
# Emitted when the player confirms fishing at a spot.
signal fishing_started(spot: Area3D)
# Emitted whenever the fishing state machine changes state.
signal fishing_state_changed(state_name: StringName)
# Emitted with normalized fishing tension in the range 0.0–1.0.
signal fishing_tension_changed(tension: float)
# Emitted when a fish bites, a catch succeeds, or a fishing attempt fails.
signal fish_hooked(fish_data: FishData)
signal fish_caught(fish_data: FishData)
signal fishing_failed(reason: String)
