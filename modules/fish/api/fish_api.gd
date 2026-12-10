extends RefCounted
class_name FishAPI

const FishVisualScript = preload("res://modules/fish/presentation/fish_visual.gd")
const PROFILES: Dictionary = {
    "anchovy": {"id": "anchovy", "name": "Cá cơm", "weight": 60, "hp": 20.0, "pull": 12.0, "behavior": "calm", "min_cm": 5.0, "max_cm": 15.0},
    "mackerel": {"id": "mackerel", "name": "Cá thu", "weight": 30, "hp": 60.0, "pull": 25.0, "behavior": "runner", "min_cm": 30.0, "max_cm": 50.0},
    "grouper": {"id": "grouper", "name": "Cá mú", "weight": 10, "hp": 120.0, "pull": 32.0, "behavior": "heavy", "min_cm": 40.0, "max_cm": 90.0}
}

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _visual: Node3D

func _init() -> void:
    _rng.randomize()

func roll_fish() -> Dictionary:
    var roll: int = _rng.randi_range(1, 100)
    var fish_id: String = "anchovy"
    if roll > 60 and roll <= 90:
        fish_id = "mackerel"
    elif roll > 90:
        fish_id = "grouper"
    return get_profile(fish_id)

func get_profile(fish_id: String) -> Dictionary:
    if not PROFILES.has(fish_id):
        return {}
    var profile: Dictionary = PROFILES[fish_id]
    return profile.duplicate(true)

func mount_visual(parent: Node3D, fish_id: String) -> bool:
    if parent == null or not PROFILES.has(fish_id):
        return false
    clear_visual()
    var visual: Node3D = FishVisualScript.new() as Node3D
    if visual == null:
        return false
    _visual = visual
    _visual.call("configure", fish_id)
    parent.add_child(_visual)
    return true

func set_struggling(active: bool) -> void:
    if is_instance_valid(_visual):
        _visual.call("set_struggling", active)

func clear_visual() -> void:
    if is_instance_valid(_visual):
        _visual.queue_free()
    _visual = null
