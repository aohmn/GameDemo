extends Node3D

const FISHING_MODULE_SCRIPT: Script = preload("res://modules/fishing/fishing_module.gd")
const CULTIVATION_MODULE_SCRIPT: Script = preload("res://modules/cultivation/cultivation_module.gd")
const TIMING_BAR_SCRIPT: Script = preload("res://modules/ui/timing_bar.gd")
const CULTIVATION_HUD_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_hud.gd")

func _ready() -> void:
    var environment: Environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.08, 0.12, 0.2, 1.0)
    var world_environment: WorldEnvironment = get_node("WorldEnvironment") as WorldEnvironment
    world_environment.environment = environment

    var world: WorldService = WorldService.new()
    Registry.register_service(&"world", world)
    world.initialize()

    var fishing_module: Node = FISHING_MODULE_SCRIPT.new()
    fishing_module.name = "FishingModule"
    add_child(fishing_module)

    var debug_panel: DebugPanel = DebugPanel.new()
    debug_panel.position = Vector2(720, 16)
    var ui_layer: CanvasLayer = get_node("UILayer") as CanvasLayer
    ui_layer.add_child(debug_panel)
    var timing_bar: Control = TIMING_BAR_SCRIPT.new() as Control
    timing_bar.name = "TimingBar"
    ui_layer.add_child(timing_bar)
    var cultivation_hud: Control = CULTIVATION_HUD_SCRIPT.new() as Control
    cultivation_hud.name = "CultivationHUD"
    ui_layer.add_child(cultivation_hud)

    var cultivation_module: Node = CULTIVATION_MODULE_SCRIPT.new()
    cultivation_module.name = "CultivationModule"
    add_child(cultivation_module)
