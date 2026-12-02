extends Control

func _ready() -> void:
    var world: WorldService = WorldService.new()
    Registry.register_service(&"world", world)
    world.initialize()

    var map_host: MapHost = MapHost.new()
    map_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(map_host)

    var debug_panel: DebugPanel = DebugPanel.new()
    debug_panel.position = Vector2(16, 56)
    add_child(debug_panel)
