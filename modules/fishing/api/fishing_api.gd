extends Node
class_name FishingAPI
const ControllerScript = preload("res://modules/fishing/core/fishing_controller.gd")
signal phase_changed(phase: int, action_label: String)
signal cast_started(position: Vector3)
signal bite_signaled
signal fish_selected(fish_id: String)
signal fish_position_changed(position: Vector3)
signal fight_values_changed(progress: float, force: float)
signal warning_changed(active: bool)
signal result_ready(caught: bool, title: String, size_cm: float)
signal cast_reset
var _controller: FishingController
func initialize(fish_api: FishAPI, rod_api: RodAPI, visual_root: Node3D) -> bool:
    if _controller != null: return true
    if rod_api == null or not rod_api.is_initialized():
        push_error("FishingAPI.initialize: RodAPI must be non-null and initialized.")
        return false
    _controller = ControllerScript.new() as FishingController
    add_child(_controller)
    _controller.phase_changed.connect(func(p: int, label: String) -> void: phase_changed.emit(p, label))
    _controller.cast_started.connect(func(position: Vector3) -> void: cast_started.emit(position))
    _controller.bite_signaled.connect(func() -> void: bite_signaled.emit())
    _controller.fish_selected.connect(func(fish_id: String) -> void: fish_selected.emit(fish_id))
    _controller.fish_position_changed.connect(func(position: Vector3) -> void: fish_position_changed.emit(position))
    _controller.fight_values_changed.connect(func(progress: float, force: float) -> void: fight_values_changed.emit(progress, force))
    _controller.warning_changed.connect(func(active: bool) -> void: warning_changed.emit(active))
    _controller.result_ready.connect(func(caught: bool, title: String, size: float) -> void: result_ready.emit(caught, title, size))
    _controller.cast_reset.connect(func() -> void: cast_reset.emit())
    _controller.configure(
        fish_api,
        visual_root,
        rod_api.get_control_power(),
        rod_api.get_drag_force(),
        rod_api.get_retrieve_speed(),
        rod_api.get_effective_break_threshold(),
        rod_api.get_target_fish_groups(),
        rod_api.get_attraction_bonus()
    )
    return true
func set_source_position(position: Vector3) -> void:
    if _controller != null: _controller.set_source_position(position)
func set_boat_position(position: Vector3) -> void:
    set_source_position(position)
func cast_at(position: Vector3) -> void:
    if _controller != null: _controller.cast_at(position)
func action_tap() -> void:
    if _controller != null: _controller.action_tap()
func set_reeling(active: bool) -> void:
    if _controller != null: _controller.set_reeling(active)
func continue_after_result() -> void:
    if _controller != null: _controller.continue_after_result()
