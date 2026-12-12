extends FishingAnglerSource
class_name ShipFishingAnglerSource

var _ship: ShipVessel

func _init(ship: ShipVessel) -> void:
    _ship = ship

func is_available() -> bool:
    return is_instance_valid(_ship) and _ship.has_rod_tip()

func get_rod_tip_position() -> Vector3:
    if not is_available():
        return Vector3.ZERO
    return _ship.get_rod_tip_position()

func get_facing_direction() -> Vector3:
    if not is_instance_valid(_ship):
        return Vector3.ZERO
    return _ship.get_player_facing_direction()

func set_tension(value: float) -> void:
    if is_instance_valid(_ship):
        _ship.set_rod_tension(clampf(value, 0.0, 100.0))

func set_pose(pose: StringName) -> void:
    if is_instance_valid(_ship):
        _ship.set_player_pose(pose)

func set_charge(ratio: float) -> void:
    if is_instance_valid(_ship):
        _ship.set_player_charge(clampf(ratio, 0.0, 1.0))

func set_look_at(world_point: Vector3) -> void:
    if is_instance_valid(_ship):
        _ship.set_player_look_at(world_point)

func clear_look() -> void:
    if is_instance_valid(_ship):
        _ship.clear_player_look()

func play_once(animation_name: StringName) -> void:
    if is_instance_valid(_ship):
        _ship.play_player_once(animation_name)
