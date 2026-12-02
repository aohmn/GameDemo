extends Control

func _ready() -> void:
    var world: WorldService = WorldService.new()
    Registry.register_service(&"world", world)
    world.initialize()

    var map_view: MapView = MapView.new()
    map_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    map_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(map_view)
    EventBus.map_changed.connect(_on_map_changed.bind(map_view))
    _on_map_changed(world.current_map_id, map_view)

    var debug_panel: DebugPanel = DebugPanel.new()
    debug_panel.position = Vector2(16, 56)
    add_child(debug_panel)

func _on_map_changed(map_id: StringName, map_view: MapView) -> void:
    var map_data: MapData = Registry.get_data(&"maps", map_id) as MapData
    map_view.set_map(map_data)
