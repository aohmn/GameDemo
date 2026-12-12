extends Node
class_name FishingController

enum Phase { READY, CASTING, WAITING, BITE, FIGHT, RESULT }
signal phase_changed(phase: int, action_label: String)
signal cast_started(position: Vector3)
signal bite_signaled
signal fish_selected(fish_id: String)
signal fight_values_changed(progress: float, force: float)
signal warning_changed(active: bool)
signal result_ready(caught: bool, title: String, size_cm: float)
signal cast_reset
signal fish_position_changed(position: Vector3)

const Config = preload("res://modules/fishing/config/fishing_config.gd")
const FightPhysicsScript = preload("res://modules/fishing/core/fishing_fight_physics.gd")
var _fish_api: FishAPI
var _visual_root: Node3D
var _control_power: float = 1.0
var _drag_force: float = 1.0
var _retrieve_speed: float = 1.0
var _break_threshold: float = Config.SNAP_TENSION
var _bait_target_groups: Array[StringName] = []
var _attraction_bonus: float = 1.0
var _fight_physics: FishingFightPhysics
var _rng := RandomNumberGenerator.new()
var _fish: Dictionary = {}
var _phase: Phase = Phase.READY
var _force: float = Config.FIGHT_START_TENSION
var _progress: float = 0.0
var _fish_size: float = 0.0
var _holding: bool = false
var _cast_position := Vector3.ZERO
var _source_position := Vector3.ZERO
var _fight_elapsed: float = 0.0
var _snap_elapsed: float = 0.0
var _slip_elapsed: float = 0.0

func configure(
    fish_api: FishAPI,
    visual_root: Node3D,
    control_power: float = 1.0,
    drag_force: float = 1.0,
    retrieve_speed: float = 1.0,
    break_threshold: float = Config.SNAP_TENSION,
    bait_target_groups: Array[StringName] = [],
    attraction_bonus: float = 1.0
) -> void:
    _fish_api = fish_api
    _visual_root = visual_root
    _control_power = control_power
    _drag_force = drag_force
    _retrieve_speed = retrieve_speed
    _break_threshold = break_threshold if is_finite(break_threshold) and break_threshold > 0.0 else Config.SNAP_TENSION
    _bait_target_groups = bait_target_groups.duplicate()
    _attraction_bonus = attraction_bonus
    _fight_physics = FightPhysicsScript.new() as FishingFightPhysics
    _rng.randomize()
    _set_phase(Phase.READY, "GIỮ ĐỂ NÉM")

func set_source_position(position: Vector3) -> void:
    _source_position = position

func action_tap() -> void:
    if _phase == Phase.BITE: _hook_fish()

func cast_at(position: Vector3) -> void:
    if _phase != Phase.READY: return
    _cast_position = position
    _cast_sequence()

func set_reeling(active: bool) -> void:
    if _phase != Phase.FIGHT: return
    _holding = active
    _fish_api.set_struggling(active)

func continue_after_result() -> void:
    if _phase != Phase.RESULT: return
    _fish.clear()
    _holding = false
    _force = Config.FIGHT_START_TENSION
    _progress = Config.FISH_TIMER_ZERO
    cast_reset.emit()
    fight_values_changed.emit(_progress, _force)
    _set_phase(Phase.READY, "Thả câu")

func _cast_sequence() -> void:
    _set_phase(Phase.CASTING, "Đang ném phao")
    cast_started.emit(_cast_position)
    await get_tree().create_timer(Config.CAST_DURATION).timeout
    if _phase != Phase.CASTING: return
    _set_phase(Phase.WAITING, "Chờ phao chìm")
    await get_tree().create_timer(_rng.randf_range(Config.BITE_WAIT_MIN, Config.BITE_WAIT_MAX)).timeout
    if _phase != Phase.WAITING: return
    _fish = _fish_api.roll_fish(_bait_target_groups, _attraction_bonus)
    _fish_api.mount_visual(_visual_root, str(_fish.get("id", "")))
    fish_selected.emit(str(_fish.get("id", "")))
    bite_signaled.emit()
    Input.vibrate_handheld(Config.BITE_VIBRATION_MS)
    _set_phase(Phase.BITE, "GIẬT CÂU!")
    await get_tree().create_timer(Config.HOOK_WINDOW).timeout
    if _phase == Phase.BITE: _finish(false, "Cá đã nhả mồi", Config.FISH_TIMER_ZERO)

func _hook_fish() -> void:
    _fish_size = _rng.randf_range(float(_fish.get("min_cm", Config.FISH_SIZE_FALLBACK_MIN)), float(_fish.get("max_cm", Config.FISH_SIZE_FALLBACK_MAX)))
    _fight_physics.start_fight(_fish, _fish_size, _source_position, _cast_position)
    _force = Config.FIGHT_START_TENSION
    _progress = Config.FISH_TIMER_ZERO
    _holding = false
    _fight_elapsed = Config.FISH_TIMER_ZERO
    _snap_elapsed = Config.FISH_TIMER_ZERO
    _slip_elapsed = Config.FISH_TIMER_ZERO
    _fish_api.set_struggling(false)
    _set_phase(Phase.FIGHT, "GIỮ ĐỂ THU DÂY")
    fight_values_changed.emit(_progress, _force)

func _physics_process(delta: float) -> void:
    if _phase != Phase.FIGHT: return
    _fight_elapsed += delta
    var state: Dictionary = _fight_physics.simulate(delta, _holding, _source_position, _force, _control_power, _drag_force, _retrieve_speed)
    _force = float(state["force"])
    _progress = float(state["progress"])
    fish_position_changed.emit(state["position"])
    fight_values_changed.emit(_progress, _force)
    _snap_elapsed = _snap_elapsed + delta if _force >= _break_threshold else Config.FISH_TIMER_ZERO
    _slip_elapsed = _slip_elapsed + delta if _force < Config.SLIP_TENSION else Config.FISH_TIMER_ZERO
    if float(state["distance"]) <= Config.CATCH_DISTANCE:
        _finish(true, str(_fish.get("name", "Cá")), _fish_size)
    elif _snap_elapsed >= Config.SNAP_SECONDS:
        _finish(false, "Đứt dây câu!", Config.FISH_TIMER_ZERO)
    elif _slip_elapsed >= Config.SLIP_SECONDS:
        _finish(false, "Cá tuột lưỡi!", Config.FISH_TIMER_ZERO)
    elif _fight_elapsed >= _fight_physics.fight_duration:
        _finish(false, "Cá thoát mất rồi!", Config.FISH_TIMER_ZERO)

func _finish(caught: bool, title: String, size_cm: float) -> void:
    _holding = false
    _fish_api.set_struggling(false)
    _fish_api.clear_visual()
    warning_changed.emit(false)
    result_ready.emit(caught, title, size_cm)
    _set_phase(Phase.RESULT, "Tiếp tục")

func _set_phase(next_phase: Phase, label: String) -> void:
    _phase = next_phase
    phase_changed.emit(int(_phase), label)
