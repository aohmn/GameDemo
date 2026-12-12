extends Node3D
class_name FishingGame
const WorldScript = preload("res://modules/fishing/presentation/fishing_world.gd")
const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
const FishingApiScript = preload("res://modules/fishing/api/fishing_api.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")
const RodApiScript = preload("res://modules/rod/api/rod_api.gd")
var _world: FishingWorld
var _hud: FishingHUD
var _fishing_api: FishingAPI
var _fish_api: FishAPI
var _rod_api: RodAPI
func _ready() -> void:
    _world = WorldScript.new() as FishingWorld
    add_child(_world)
    _world.build()
    _fish_api = FishApiScript.new() as FishAPI
    _fishing_api = FishingApiScript.new() as FishingAPI
    add_child(_fishing_api)
    _hud = HudScript.new() as FishingHUD
    add_child(_hud)
    _hud.build()
    _hud.set_fish_api(_fish_api)
    _rod_api = RodApiScript.new() as RodAPI
    if _rod_api == null or not _rod_api.initialize():
        push_error("FishingGame: failed to initialize RodAPI.")
        return
    if not _fishing_api.initialize(_fish_api, _rod_api, _world.fish_anchor):
        push_error("FishingGame: failed to initialize FishingAPI.")
        return
    _connect_gameplay()
func _connect_gameplay() -> void:
    _world.water_point_selected.connect(_fishing_api.cast_at)
    _fishing_api.phase_changed.connect(_on_phase_changed)
    _hud.action_pressed.connect(_fishing_api.action_tap)
    _hud.action_down.connect(func() -> void: _fishing_api.set_reeling(true))
    _hud.action_up.connect(func() -> void: _fishing_api.set_reeling(false))
    _hud.continue_pressed.connect(_fishing_api.continue_after_result)
    _fishing_api.phase_changed.connect(_hud.set_phase)
    _fishing_api.cast_started.connect(_world.cast_bobber)
    _fishing_api.cast_reset.connect(_world.reset_bobber)
    _fishing_api.fish_selected.connect(_world.set_fish_species)
    _fishing_api.fish_selected.connect(_hud.set_fish_species)
    _fishing_api.bite_signaled.connect(_world.bite_bobber)
    _fishing_api.bite_signaled.connect(_hud.show_bite)
    _fishing_api.fight_values_changed.connect(_hud.update_values)
    _fishing_api.warning_changed.connect(_hud.set_warning)
    _fishing_api.result_ready.connect(_hud.show_result)
func _on_phase_changed(phase: int, _label: String) -> void:
    _world.set_point_selection_enabled(phase == 0)
    _world.set_fight_active(phase == 4)
func _process(_delta: float) -> void:
    if _hud != null and _world != null:
        _hud.update_bobber_marker(_world.camera, _world.bobber)
