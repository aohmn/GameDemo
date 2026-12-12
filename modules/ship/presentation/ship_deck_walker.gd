class_name ShipDeckWalker
extends Node3D
## Điều khiển nhân vật đi bộ trên boong thuyền trong không gian local của thuyền.

const PLAYER_VISUAL_SCENE: PackedScene = preload("res://modules/player/api/player_visual.tscn")
const WALK_SPEED: float = 3.2
const TURN_SPEED: float = 10.0
const DECK_MIN_Z: float = -2.0
const DECK_MAX_Z: float = 6.2
const PLAYER_HALF_WIDTH: float = 0.465
const RAIL_HALF_THICKNESS: float = 0.04
const EXTRA_SAFETY_MARGIN: float = 0.075
const RAIL_CENTER_CLEARANCE: float = PLAYER_HALF_WIDTH + RAIL_HALF_THICKNESS + EXTRA_SAFETY_MARGIN

var _input_vector: Vector2 = Vector2.ZERO


func _ready() -> void:
    var visual := PLAYER_VISUAL_SCENE.instantiate() as Node3D
    if visual != null:
        add_child(visual)


func set_input(value: Vector2) -> void:
    _input_vector = value.limit_length(1.0)


func step(delta: float, camera_yaw: float, boat_basis: Basis) -> void:
    if _input_vector.length_squared() <= 0.0064:
        return
    var world_dir: Vector3 = Vector3(-_input_vector.x, 0.0, -_input_vector.y).rotated(Vector3.UP, camera_yaw)
    var local_dir: Vector3 = boat_basis.inverse() * world_dir
    local_dir.y = 0.0
    if local_dir.length_squared() <= 0.001:
        return
    var move_dir: Vector3 = local_dir.normalized()
    position += move_dir * WALK_SPEED * _input_vector.length() * delta
    position.z = clampf(position.z, DECK_MIN_Z, DECK_MAX_Z)
    var max_x: float = safe_half_width_at(position.z)
    position.x = clampf(position.x, -max_x, max_x)
    var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
    rotation.y = lerp_angle(rotation.y, target_yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))


func safe_half_width_at(z: float) -> float:
    return maxf(0.0, ShipHullBuilder.hull_half_width_at(z) - ShipDeckBuilder.RAIL_INSET - RAIL_CENTER_CLEARANCE)
