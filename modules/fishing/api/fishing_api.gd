extends Node
class_name FishingAPI

const ControllerScript = preload("res://modules/fishing/core/fishing_controller.gd")

signal phase_changed(phase: int, action_label: String)
signal cast_started
signal bite_signaled
signal fish_hp_changed(hp: float, max_hp: float, tension: float)
signal warning_changed(active: bool)
signal underwater_requested(active: bool)
signal result_ready(caught: bool, title: String, size_cm: float)
signal cast_reset

var _controller: FishingController

func initialize(fish_api: FishAPI, visual_root: Node3D) -> void:
    if _controller != null:
        return
    _controller = ControllerScript.new() as FishingController
    add_child(_controller)
    _controller.phase_changed.connect(func(p: int, label: String) -> void: phase_changed.emit(p, label))
    _controller.cast_started.connect(func() -> void: cast_started.emit())
    _controller.bite_signaled.connect(func() -> void: bite_signaled.emit())
    _controller.fish_hp_changed.connect(func(hp: float, max_hp: float, tension: float) -> void: fish_hp_changed.emit(hp, max_hp, tension))
    _controller.warning_changed.connect(func(active: bool) -> void: warning_changed.emit(active))
    _controller.underwater_requested.connect(func(active: bool) -> void: underwater_requested.emit(active))
    _controller.result_ready.connect(func(caught: bool, title: String, size: float) -> void: result_ready.emit(caught, title, size))
    _controller.cast_reset.connect(func() -> void: cast_reset.emit())
    _controller.configure(fish_api, visual_root)

func action_tap() -> void:
    if _controller != null:
        _controller.action_tap()

func set_reeling(active: bool) -> void:
    if _controller != null:
        _controller.set_reeling(active)

func continue_after_result() -> void:
    if _controller != null:
        _controller.continue_after_result()
