extends Node3D

func _ready() -> void:
    var environment: Environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.08, 0.12, 0.2, 1.0)
    var world_environment: WorldEnvironment = get_node("WorldEnvironment") as WorldEnvironment
    world_environment.environment = environment

    var world: WorldService = WorldService.new()
    Registry.register_service(&"world", world)
    world.initialize()

    var debug_panel: DebugPanel = DebugPanel.new()
    debug_panel.position = Vector2(16, 56)
    var ui_layer: CanvasLayer = get_node("UILayer") as CanvasLayer
    ui_layer.add_child(debug_panel)
