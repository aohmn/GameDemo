extends Node
class_name FishingController

enum Phase { READY, CASTING, WAITING, BITE, FIGHT, RESULT }

signal phase_changed(phase: int, action_label: String)
signal cast_started
signal bite_signaled
signal fish_hp_changed(hp: float, max_hp: float, tension: float)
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
var _fish_hp: float = 0.0
var _fish_max_hp: float = 0.0
var _tension: float = 0.0
var _reeling: bool = false
var _behavior_timer: float = 0.0
var _warning_time: float = 0.0
var _burst_time: float = 0.0
var _fish_size: float = 0.0

func configure(fish_api: FishAPI, visual_root: Node3D) -> void:
    _fish_api = fish_api
    _visual_root = visual_root
    _rng.randomize()
    _set_phase(Phase.READY, "Thả câu")

func action_tap() -> void:
    if _phase == Phase.READY:
        _cast_sequence()
    elif _phase == Phase.BITE:
        _begin_fight()

func set_reeling(active: bool) -> void:
    if _phase != Phase.FIGHT:
        return
    _reeling = active
    _fish_api.set_struggling(active)

func continue_after_result() -> void:
    if _phase != Phase.RESULT:
        return
    _fish.clear()
    _reeling = false
    _tension = 0.0
    _fish_hp = 0.0
    _fish_max_hp = 0.0
    cast_reset.emit()
    fish_hp_changed.emit(0.0, 1.0, 0.0)
    _set_phase(Phase.READY, "Thả câu")

func _cast_sequence() -> void:
    _set_phase(Phase.CASTING, "Đang thả")
    cast_started.emit()
    await get_tree().create_timer(Config.CAST_DURATION).timeout
    if _phase != Phase.CASTING:
        return
    _set_phase(Phase.WAITING, "Chờ cá")
    var wait_time: float = _rng.randf_range(Config.BITE_WAIT_MIN, Config.BITE_WAIT_MAX)
    await get_tree().create_timer(wait_time).timeout
    if _phase != Phase.WAITING:
        return
    _fish = _fish_api.roll_fish()
    _fish_api.mount_visual(_visual_root, str(_fish.get("id", "")))
    bite_signaled.emit()
    Input.vibrate_handheld(65)
    _set_phase(Phase.BITE, "Giật!")
    await get_tree().create_timer(Config.HOOK_WINDOW).timeout
    if _phase == Phase.BITE:
        _finish(false, "Cá đã sổng", 0.0)

func _begin_fight() -> void:
    _phase = Phase.FIGHT
    _fish_max_hp = float(_fish.get("hp", 1.0))
    _fish_hp = _fish_max_hp
    _tension = 0.0
    _reeling = false
    _behavior_timer = Config.RUNNER_CYCLE - Config.BURST_WARNING
    _warning_time = 0.0
    _burst_time = 0.0
    _fish_size = _rng.randf_range(float(_fish.get("min_cm", 5.0)), float(_fish.get("max_cm", 15.0)))
    _fish_api.set_struggling(false)
    underwater_requested.emit(true)
    _set_phase(Phase.FIGHT, "Giữ để kéo")
    fish_hp_changed.emit(_fish_hp, _fish_max_hp, _tension)

func _process(delta: float) -> void:
    if _phase != Phase.FIGHT:
        return
    var behavior: String = str(_fish.get("behavior", "calm"))
    if behavior == "runner":
        _update_runner(delta)
    var pull_multiplier: float = Config.RUNNER_PULL_MULTIPLIER if _burst_time > 0.0 else 1.0
    if _reeling:
        var hp_factor: float = Config.HEAVY_HP_LOSS_MULTIPLIER if behavior == "heavy" else 1.0
        _fish_hp -= Config.HOLD_HP_PER_SECOND * hp_factor * delta
        _tension += float(_fish.get("pull", 12.0)) * pull_multiplier * delta
    else:
        _tension -= Config.RELEASE_TENSION_PER_SECOND * delta
        _fish_hp += _fish_max_hp * Config.RELEASE_HP_RECOVERY_RATIO * delta
    _tension = clampf(_tension, 0.0, Config.LINE_BREAK_TENSION)
    _fish_hp = clampf(_fish_hp, 0.0, _fish_max_hp)
    fish_hp_changed.emit(_fish_hp, _fish_max_hp, _tension)
    if _tension >= Config.LINE_BREAK_TENSION:
        _finish(false, "Đứt dây", 0.0)
    elif _fish_hp <= 0.0:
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
    _reeling = false
    _fish_api.set_struggling(false)
    _fish_api.clear_visual()
    warning_changed.emit(false)
    underwater_requested.emit(false)
    result_ready.emit(caught, title, size_cm)
    _set_phase(Phase.RESULT, "Tiếp tục")

func _set_phase(next_phase: Phase, label: String) -> void:
    _phase = next_phase
    phase_changed.emit(int(_phase), label)
