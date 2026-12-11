extends Node
class_name FishingController
enum Phase { READY, CASTING, WAITING, BITE, FIGHT, RESULT }
signal phase_changed(phase: int, action_label: String)
signal cast_started(position: Vector3)
signal bite_signaled
signal fight_values_changed(progress: float, force: float)
signal warning_changed(active: bool)
signal underwater_requested(active: bool)
signal result_ready(caught: bool, title: String, size_cm: float)
signal cast_reset
const Config = preload("res://modules/fishing/config/fishing_config.gd")
var _fish_api: FishAPI
var _visual_root: Node3D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _fish: Dictionary = {}
var _phase: Phase = Phase.READY
var _force: float = 50.0
var _progress: float = 0.0
var _holding: bool = false
var _fight_clock: float = 0.0
var _behavior_timer: float = 0.0
var _warning_time: float = 0.0
var _burst_time: float = 0.0
var _fish_size: float = 0.0
var _cast_position: Vector3 = Vector3.ZERO
func configure(fish_api: FishAPI, visual_root: Node3D) -> void:
    _fish_api = fish_api
    _visual_root = visual_root
    _rng.randomize()
    _set_phase(Phase.READY, "Thả câu")
func action_tap() -> void:
    if _phase == Phase.BITE:
        _hook_fish()
func cast_at(position: Vector3) -> void:
    if _phase != Phase.READY:
        return
    _cast_position = position
    _cast_sequence()
func set_reeling(active: bool) -> void:
    if _phase != Phase.FIGHT:
        return
    _holding = active
    _fish_api.set_struggling(active)
func continue_after_result() -> void:
    if _phase != Phase.RESULT:
        return
    _fish.clear()
    _holding = false
    _force = 50.0
    _progress = 0.0
    cast_reset.emit()
    fight_values_changed.emit(0.0, 50.0)
    _set_phase(Phase.READY, "Thả câu")
func _cast_sequence() -> void:
    _set_phase(Phase.CASTING, "Đang thả")
    cast_started.emit(_cast_position)
    await get_tree().create_timer(Config.CAST_DURATION).timeout
    if _phase != Phase.CASTING:
        return
    _set_phase(Phase.WAITING, "Chờ phao chìm")
    await get_tree().create_timer(_rng.randf_range(Config.BITE_WAIT_MIN, Config.BITE_WAIT_MAX)).timeout
    if _phase != Phase.WAITING:
        return
    _fish = _fish_api.roll_fish()
    _fish_api.mount_visual(_visual_root, str(_fish.get("id", "")))
    bite_signaled.emit()
    Input.vibrate_handheld(65)
    _set_phase(Phase.BITE, "GIẬT CÂU!")
    await get_tree().create_timer(Config.HOOK_WINDOW).timeout
    if _phase == Phase.BITE:
        _finish(false, "Cá đã nhả mồi", 0.0)
func _hook_fish() -> void:
    _fish_size = _rng.randf_range(float(_fish.get("min_cm", 5.0)), float(_fish.get("max_cm", 15.0)))
    _force = 50.0
    _progress = 0.0
    _holding = false
    _fight_clock = 0.0
    _behavior_timer = Config.RUNNER_CYCLE - Config.BURST_WARNING
    _warning_time = 0.0
    _burst_time = 0.0
    _fish_api.set_struggling(false)
    underwater_requested.emit(true)
    _set_phase(Phase.FIGHT, "GIỮ / NHẢ LỰC")
    fight_values_changed.emit(_progress, _force)
func _process(delta: float) -> void:
    if _phase != Phase.FIGHT:
        return
    _fight_clock += delta
    var behavior: String = str(_fish.get("behavior", "calm"))
    if behavior == "runner":
        _update_runner(delta)
    var pull_amplitude: float = Config.FISH_PULL_AMPLITUDE
    var catch_rate: float = Config.CATCH_PROGRESS_PER_SECOND
    if behavior == "calm":
        pull_amplitude = Config.CALM_FISH_PULL_AMPLITUDE
        catch_rate = Config.CALM_CATCH_PROGRESS_PER_SECOND
    var pull: float = sin(_fight_clock * 2.4) * pull_amplitude
    if _burst_time > 0.0:
        pull *= Config.RUNNER_PULL_MULTIPLIER
    var control: float = Config.HOLD_FORCE_PER_SECOND if _holding else -Config.RELEASE_FORCE_PER_SECOND
    _force = clampf(_force + (control + pull) * delta, Config.FORCE_MIN, Config.FORCE_MAX)
    if _force > Config.PERFECT_MIN and _force < Config.PERFECT_MAX:
        _progress = minf(100.0, _progress + catch_rate * delta)
    fight_values_changed.emit(_progress, _force)
    if _force <= Config.FORCE_MIN or _force >= Config.FORCE_MAX:
        _finish(false, "Đứt dây câu!", 0.0)
    elif _progress >= 100.0:
        _finish(true, str(_fish.get("name", "Cá")), _fish_size)
func _update_runner(delta: float) -> void:
    if _warning_time > 0.0:
        _warning_time -= delta
        if _warning_time <= 0.0:
            _warning_time = 0.0
            _burst_time = Config.BURST_DURATION
            warning_changed.emit(false)
    elif _burst_time > 0.0:
        _burst_time -= delta
        if _burst_time <= 0.0:
            _burst_time = 0.0
            _behavior_timer = Config.RUNNER_CYCLE - Config.BURST_WARNING - Config.BURST_DURATION
    else:
        _behavior_timer -= delta
        if _behavior_timer <= 0.0:
            _warning_time = Config.BURST_WARNING
            warning_changed.emit(true)
func _finish(caught: bool, title: String, size_cm: float) -> void:
    _holding = false
    _fish_api.set_struggling(false)
    _fish_api.clear_visual()
    warning_changed.emit(false)
    underwater_requested.emit(false)
    result_ready.emit(caught, title, size_cm)
    _set_phase(Phase.RESULT, "Tiếp tục")
func _set_phase(next_phase: Phase, label: String) -> void:
    _phase = next_phase
    phase_changed.emit(int(_phase), label)
