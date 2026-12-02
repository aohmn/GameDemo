class_name MapHost
extends Control

var _map_view: MapView

func _ready() -> void:
    _map_view = MapView.new()
    _map_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _map_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_map_view)
    EventBus.map_changed.connect(_on_map_changed)
    var world: WorldService = Registry.service(&"world") as WorldService
    if world != null:
        _on_map_changed(world.current_map_id)

func _on_map_changed(map_id: StringName) -> void:
    var map_data: MapData = Registry.get_data(&"maps", map_id) as MapData
    _map_view.set_map(map_data)
