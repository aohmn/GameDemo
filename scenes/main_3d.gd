extends Node3D

const FISHING_MODULE_SCRIPT: Script = preload("res://modules/fishing/fishing_module.gd")
const FISHING_SPOT_SCENE: PackedScene = preload("res://modules/fishing/fishing_spot.tscn")
const CULTIVATION_MODULE_SCRIPT: Script = preload("res://modules/cultivation/cultivation_module.gd")
const TIMING_BAR_SCRIPT: Script = preload("res://modules/ui/timing_bar.gd")
const CULTIVATION_HUD_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_hud.gd")

var _world_service: WorldService
var _map_container: Node3D

func _ready() -> void:
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.08, 0.12, 0.2, 1.0)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.68, 0.72)
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.48, 0.62, 0.66)
    environment.fog_density = 0.004
    var world_environment := get_node("WorldEnvironment") as WorldEnvironment
    world_environment.environment = environment

    _map_container = get_node("MapContainer") as Node3D
    _world_service = WorldService.new()
    Registry.register_service(&"world", _world_service)
    EventBus.map_changed.connect(_on_map_changed)
    _world_service.initialize()

    var fishing_module: Node = FISHING_MODULE_SCRIPT.new()
    fishing_module.name = "FishingModule"
    add_child(fishing_module)

    var debug_panel := DebugPanel.new()
    debug_panel.position = Vector2(720, 16)
    var ui_layer := get_node("UILayer") as CanvasLayer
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
    _on_map_changed(_world_service.get_current_map_id())

func _on_map_changed(map_id: StringName) -> void:
    var map_data: MapData = _world_service.get_map(map_id)
    if map_data == null or map_data.scene_path.is_empty():
        return
    var packed_scene: PackedScene = load(map_data.scene_path) as PackedScene
    if packed_scene == null:
        push_error("World map scene could not be loaded: " + map_data.scene_path)
        return
    var map_instance: Node3D = packed_scene.instantiate() as Node3D
    if map_instance == null:
        push_error("World map scene root must be Node3D: " + map_data.scene_path)
        return
    for child: Node in _map_container.get_children():
        _map_container.remove_child(child)
        child.queue_free()
    _map_container.add_child(map_instance)
    var spot_ids: Array[StringName] = _world_service.get_spot_ids(map_id)
    var spot_positions: Array[Vector3] = _world_service.get_spot_positions(map_id)
    var spot_count: int = mini(spot_ids.size(), spot_positions.size())
    for index: int in range(spot_count):
        var spot := FISHING_SPOT_SCENE.instantiate() as Node3D
        spot.name = spot_ids[index]
        spot.position = spot_positions[index]
        map_instance.add_child(spot)
