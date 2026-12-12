class_name MapFishingPose
extends RefCounted
## Kết nối sự kiện công khai từ FishingSession tới trình diễn nhân vật trên ShipVessel.

var _ship: ShipVessel = null
var _session: FishingSession = null


func setup(ship: ShipVessel, session: FishingSession) -> void:
    _disconnect_signals()
    _ship = ship
    _session = session
    if _session != null and is_instance_valid(_session):
        _session.cast_charge_changed.connect(_on_cast_charge_changed)
        _session.cast_started.connect(_on_cast_started)
        _session.bobber_landed.connect(_on_bobber_landed)
        _session.bite_signaled.connect(_on_bite_signaled)
        _session.fight_values_changed.connect(_on_fight_values_changed)
        _session.result_ready.connect(_on_result_ready)
        _session.session_ended.connect(_on_session_ended)
    reset_pose()


func cleanup() -> void:
    _disconnect_signals()
    reset_pose()
    _ship = null
    _session = null


func reset_pose() -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.set_player_pose(&"idle")
    _ship.set_player_charge(0.0)
    _ship.set_player_tension(0.0)
    _ship.clear_player_look()


func _disconnect_signals() -> void:
    if _session == null or not is_instance_valid(_session):
        return
    if _session.cast_charge_changed.is_connected(_on_cast_charge_changed):
        _session.cast_charge_changed.disconnect(_on_cast_charge_changed)
    if _session.cast_started.is_connected(_on_cast_started):
        _session.cast_started.disconnect(_on_cast_started)
    if _session.bobber_landed.is_connected(_on_bobber_landed):
        _session.bobber_landed.disconnect(_on_bobber_landed)
    if _session.bite_signaled.is_connected(_on_bite_signaled):
        _session.bite_signaled.disconnect(_on_bite_signaled)
    if _session.fight_values_changed.is_connected(_on_fight_values_changed):
        _session.fight_values_changed.disconnect(_on_fight_values_changed)
    if _session.result_ready.is_connected(_on_result_ready):
        _session.result_ready.disconnect(_on_result_ready)
    if _session.session_ended.is_connected(_on_session_ended):
        _session.session_ended.disconnect(_on_session_ended)


func _on_cast_charge_changed(ratio: float) -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.set_player_pose(&"charge")
    _ship.set_player_charge(ratio)


func _on_cast_started(_position: Vector3) -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.play_player_once(&"cast")


func _on_bobber_landed(position: Vector3) -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.set_player_pose(&"wait")
    _ship.set_player_look_at(position)


func _on_bite_signaled() -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.play_player_once(&"bite")


func _on_fight_values_changed(_progress: float, force: float) -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.set_player_pose(&"reel")
    _ship.set_player_tension(force)


func _on_result_ready(caught: bool, _title: String, _size_cm: float) -> void:
    if _ship == null or not is_instance_valid(_ship):
        return
    _ship.play_player_once(&"victory" if caught else &"fail")


func _on_session_ended() -> void:
    reset_pose()
