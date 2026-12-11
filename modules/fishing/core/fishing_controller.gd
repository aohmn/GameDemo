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
var _fish_api: FishAPI
var _visual_root: Node3D
var _rng := RandomNumberGenerator.new()
var _fish: Dictionary = {}
var _phase: Phase = Phase.READY
var _force: float = 50.0
var _progress: float = 0.0
var _holding: bool = false
var _fish_size: float = 0.0
var _cast_position := Vector3.ZERO
var _fish_position := Vector3.ZERO
var _fish_velocity := Vector3.ZERO
var _fish_direction := Vector3.RIGHT
var _mass: float = 1.0
var _line_paid_out: float = 0.0
var _initial_distance: float = 0.0
var _fight_elapsed: float = 0.0
var _snap_elapsed: float = 0.0
var _slip_elapsed: float = 0.0
var _turn_elapsed: float = 0.0
var _burst_elapsed: float = 0.0
var _fight_limit: float = 0.0
var _warning_time: float = 0.0
var _burst_cooldown: float = 0.0
var _boat_position := Vector3.ZERO
var _grouper_dive: bool = true
var _grouper_timer: float = 0.0
func configure(fish_api: FishAPI, visual_root: Node3D) -> void:
    _fish_api = fish_api
    _visual_root = visual_root
    _rng.randomize()
    _set_phase(Phase.READY, "Thả câu")
func set_boat_position(position: Vector3) -> void:
    _boat_position = position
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
    _force = 50.0
    _progress = 0.0
    cast_reset.emit()
    fight_values_changed.emit(0.0, 50.0)
    _set_phase(Phase.READY, "Thả câu")
func _cast_sequence() -> void:
    _set_phase(Phase.CASTING, "Đang ném phao")
    cast_started.emit(_cast_position)
    await get_tree().create_timer(Config.CAST_DURATION).timeout
    if _phase != Phase.CASTING: return
    _set_phase(Phase.WAITING, "Chờ phao chìm")
    await get_tree().create_timer(_rng.randf_range(Config.BITE_WAIT_MIN, Config.BITE_WAIT_MAX)).timeout
    if _phase != Phase.WAITING: return
    _fish = _fish_api.roll_fish()
    _fish_api.mount_visual(_visual_root, str(_fish.get("id", "")))
    fish_selected.emit(str(_fish.get("id", "")))
    bite_signaled.emit()
    Input.vibrate_handheld(65)
    _set_phase(Phase.BITE, "GIẬT CÂU!")
    await get_tree().create_timer(Config.HOOK_WINDOW).timeout
    if _phase == Phase.BITE: _finish(false, "Cá đã nhả mồi", 0.0)
func _hook_fish() -> void:
    _fish_size = _rng.randf_range(float(_fish.get("min_cm", 5.0)), float(_fish.get("max_cm", 15.0)))
    var species: String = str(_fish.get("id", "anchovy"))
    var size_factor: float = clampf(_fish_size / 50.0, Config.FISH_SIZE_FACTOR_MIN, Config.FISH_SIZE_FACTOR_MAX)
    match species:
        "mackerel":
            _mass = lerpf(Config.MACKEREL_MASS_MIN, Config.MACKEREL_MASS_MAX, size_factor / Config.FISH_SIZE_FACTOR_MAX)
            _fight_limit = Config.MACKEREL_FIGHT_SECONDS
        "grouper":
            _mass = lerpf(Config.GROUPER_MASS_MIN, Config.GROUPER_MASS_MAX, size_factor / 1.8)
            _fight_limit = Config.GROUPER_FIGHT_SECONDS
        _:
            _mass = lerpf(Config.ANCHOVY_MASS_MIN, Config.ANCHOVY_MASS_MAX, size_factor / 1.8)
            _fight_limit = Config.ANCHOVY_FIGHT_SECONDS
    _fish_position = _cast_position + Vector3(0.0, -2.0, 0.0)
    _fish_velocity = Vector3.ZERO
    _fish_direction = Vector3.RIGHT
    _line_paid_out = _fish_position.distance_to(_boat_position) + 1.0
    _initial_distance = _fish_position.distance_to(_boat_position)
    _grouper_dive = true
    _grouper_timer = Config.GROUPER_DIVE_SECONDS
    _fight_elapsed = 0.0
    _snap_elapsed = 0.0
    _slip_elapsed = 0.0
    _turn_elapsed = 0.0
    _burst_elapsed = 0.0
    _burst_cooldown = Config.MACKEREL_BURST_START
    _force = 50.0
    _progress = 0.0
    _holding = false
    _fish_api.set_struggling(false)
    _set_phase(Phase.FIGHT, "GIỮ ĐỂ THU DÂY")
    fight_values_changed.emit(_progress, _force)
func _physics_process(delta: float) -> void:
    if _phase != Phase.FIGHT: return
    _fight_elapsed += delta
    _turn_elapsed += delta
    if _turn_elapsed >= Config.FISH_TURN_SECONDS:
        _turn_elapsed = 0.0
        _fish_direction = Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.3, 0.3), _rng.randf_range(-1.0, 1.0)).normalized()
    var species: String = str(_fish.get("id", "anchovy"))
    _burst_cooldown -= delta
    if species == "mackerel" and _burst_elapsed <= 0.0 and _burst_cooldown <= 0.0:
        _burst_elapsed = Config.MACKEREL_BURST_SECONDS
        _burst_cooldown = Config.MACKEREL_BURST_COOLDOWN
    var thrust: float = Config.FISH_THRUST / maxf(_mass, Config.FISH_MASS_FLOOR)
    if species == "mackerel" and _burst_elapsed > 0.0:
        thrust = Config.MACKEREL_BURST_SPEED
        _burst_elapsed -= delta
    if species == "grouper":
        _grouper_timer -= delta
        if _grouper_timer <= 0.0:
            _grouper_dive = not _grouper_dive
            _grouper_timer = Config.GROUPER_DIVE_SECONDS if _grouper_dive else Config.GROUPER_RECOVERY_SECONDS
        _fish_direction.y = -1.0 if _grouper_dive else 0.15
        if _grouper_dive: thrust += Config.FISH_DIVE_SPEED
    _fish_velocity += _fish_direction * thrust * delta
    var pull_to_boat: Vector3 = (_boat_position - _fish_position).normalized()
    _fish_velocity += pull_to_boat * _force * Config.FISH_REEL_PULL / maxf(_mass, Config.FISH_MASS_FLOOR) * delta
    _fish_velocity = _fish_velocity.move_toward(Vector3.ZERO, Config.FISH_WATER_DRAG * delta)
    _fish_position += _fish_velocity * delta
    var distance: float = _fish_position.distance_to(_boat_position)
    if _holding:
        _line_paid_out = maxf(0.0, _line_paid_out - Config.REEL_SPEED * delta)
    else:
        _line_paid_out += Config.DRAG_PAYOUT_SPEED * delta
    var stretch: float = maxf(0.0, distance - _line_paid_out)
    _force = clampf(Config.LINE_BASE_TENSION + stretch * Config.LINE_STRETCH_GAIN + _fish_velocity.length() * _mass * Config.FISH_VELOCITY_PULL, Config.FORCE_MIN, Config.FORCE_MAX)
    if _force >= Config.SNAP_TENSION: _snap_elapsed += delta
    else: _snap_elapsed = 0.0
    if _force < Config.SLIP_TENSION: _slip_elapsed += delta
    else: _slip_elapsed = 0.0
    var closed: float = clampf(1.0 - distance / maxf(_initial_distance, 0.01), 0.0, 1.0)
    _progress = closed * 100.0
    fish_position_changed.emit(_fish_position)
    fight_values_changed.emit(_progress, _force)
    if distance <= Config.CATCH_DISTANCE: _finish(true, str(_fish.get("name", "Cá")), _fish_size)
    elif _snap_elapsed >= Config.SNAP_SECONDS: _finish(false, "Đứt dây câu!", 0.0)
    elif _slip_elapsed >= Config.SLIP_SECONDS: _finish(false, "Cá tuột lưỡi!", 0.0)
    elif _fight_elapsed >= _fight_limit: _finish(false, "Cá thoát mất rồi!", 0.0)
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
