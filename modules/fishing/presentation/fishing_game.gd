extends Node3D
class_name FishingGame

const WorldScript = preload("res://modules/fishing/presentation/fishing_world.gd")
const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
const ControllerScript = preload("res://modules/fishing/core/fishing_controller.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")

var _world: FishingWorld
var _hud: FishingHUD
var _controller: FishingController
var _fish_api: FishAPI

func _ready() -> void:
    _world = WorldScript.new() as FishingWorld
    add_child(_world)
    _world.build()
    _fish_api = FishApiScript.new() as FishAPI
    _controller = ControllerScript.new() as FishingController
    add_child(_controller)
    _hud = HudScript.new() as FishingHUD
    add_child(_hud)
    _hud.build()
    _connect_gameplay()
    _controller.configure(_fish_api, _world.fish_anchor)

func _connect_gameplay() -> void:
    _hud.action_pressed.connect(_controller.action_tap)
    _hud.action_down.connect(func() -> void: _controller.set_reeling(true))
    _hud.action_up.connect(func() -> void: _controller.set_reeling(false))
    _hud.continue_pressed.connect(_controller.continue_after_result)
    _controller.phase_changed.connect(_hud.set_phase)
    _controller.cast_started.connect(_world.cast_bobber)
    _controller.cast_reset.connect(_world.reset_bobber)
    _controller.bite_signaled.connect(_world.bite_bobber)
    _controller.bite_signaled.connect(_hud.show_bite)
    _controller.fish_hp_changed.connect(_hud.update_values)
    _controller.warning_changed.connect(_hud.set_warning)
    _controller.underwater_requested.connect(_world.set_underwater)
    _controller.result_ready.connect(_hud.show_result)
