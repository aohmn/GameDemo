extends Node3D
const MAP_API_SCRIPT = preload("res://modules/map/api/map_api.gd")
const SHIP_SCENE: PackedScene = preload("res://modules/ship/api/ship_vessel.tscn")
const FISHING_SESSION_SCENE: PackedScene = preload("res://modules/fishing/api/fishing_session.tscn")
const LANDMARK_BUILDER = preload("res://modules/map/presentation/map_landmark_builder.gd")
var _map_api: MapAPI
var _ship: ShipVessel
var _status_label: Label
var _return_button: Button
var _fishing_session: FishingSession
func _ready() -> void:
    _map_api = MAP_API_SCRIPT.new()
    _build_environment()
    _build_ocean()
    _build_ocean_bounds()
    _build_island()
    _build_boat()
    _build_locations()
    _build_touch_ui()
    _setup_fishing_session()
func _setup_fishing_session() -> void:
    if _ship == null:
        return
    _fishing_session = FISHING_SESSION_SCENE.instantiate() as FishingSession
    if _fishing_session == null:
        return
    add_child(_fishing_session)
    _fishing_session.session_started.connect(_on_fishing_session_started)
    _fishing_session.session_ended.connect(_on_fishing_session_ended)
    _fishing_session.setup(_ship)
func _on_fishing_session_started() -> void:
    if is_instance_valid(_ship): _ship.set_controls_enabled(false)
    if is_instance_valid(_return_button): _return_button.hide()
func _on_fishing_session_ended() -> void:
    if is_instance_valid(_ship): _ship.set_controls_enabled(true)
    if is_instance_valid(_return_button): _return_button.show()
func _exit_tree() -> void:
    if is_instance_valid(_fishing_session): _fishing_session.end_session()
func _build_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    world_environment.environment = environment
    add_child(world_environment)
    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
    sunlight.shadow_enabled = true
    add_child(sunlight)
func _build_ocean() -> void:
    var sea := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(400.0, 400.0)
    sea.mesh = mesh
    sea.position.y = -1.0
    sea.material_override = _material(Color(0.025, 0.22, 0.31))
    add_child(sea)
func _build_ocean_bounds() -> void:
    _add_ocean_wall(Vector3(0.0, 2.0, -200.0), Vector3(400.0, 8.0, 4.0))
    _add_ocean_wall(Vector3(0.0, 2.0, 200.0), Vector3(400.0, 8.0, 4.0))
    _add_ocean_wall(Vector3(-200.0, 2.0, 0.0), Vector3(4.0, 8.0, 400.0))
    _add_ocean_wall(Vector3(200.0, 2.0, 0.0), Vector3(4.0, 8.0, 400.0))
func _add_ocean_wall(at: Vector3, dimensions: Vector3) -> void:
    var wall := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    wall.position = at
    wall.add_child(collision)
    add_child(wall)
func _build_island() -> void:
    _add_cylinder(Vector3.ZERO, Vector3(120.0, 5.0, 120.0), Color(0.27, 0.39, 0.28))
    _add_cylinder(Vector3(0.0, 3.0, 0.0), Vector3(88.0, 3.0, 88.0), Color(0.43, 0.49, 0.31))
    _add_box(Vector3(0.0, 5.0, 0.0), Vector3(28.0, 8.0, 18.0), Color(0.72, 0.68, 0.48))
    var island := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 60.0
    shape.height = 10.0
    collision.shape = shape
    island.add_child(collision)
    add_child(island)
func _build_boat() -> void:
    _ship = SHIP_SCENE.instantiate() as ShipVessel
    if _ship == null:
        return
    _ship.position = Vector3(0.0, -1.0, 145.0)
    _ship.rotation.y = PI
    add_child(_ship)
func _build_locations() -> void:
    for location: MapLocationSnapshot in _map_api.get_locations():
        LANDMARK_BUILDER.build(location, self)
        var label := Label3D.new()
        label.text = location.display_name
        label.position = location.world_position + Vector3(0.0, 3.0, 0.0)
        label.font_size = 48
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        add_child(label)
func _build_touch_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    _status_label = Label.new()
    _status_label.text = "ĐẢO NẮNG  •  JOYSTICK ĐỂ LÁI THUYỀN"
    _status_label.position = Vector2(24.0, 20.0)
    _status_label.add_theme_font_size_override("font_size", 22)
    layer.add_child(_status_label)
    _return_button = Button.new()
    _return_button.text = "VỀ ĐẢO"
    _return_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    _return_button.position = Vector2(-180.0, 24.0)
    _return_button.custom_minimum_size = Vector2(156.0, 52.0)
    _return_button.pressed.connect(_on_return_pressed)
    layer.add_child(_return_button)
func _on_return_pressed() -> void:
    var scene_error: Error = get_tree().change_scene_to_file("res://modules/base/api/base_island_overview.tscn")
    if scene_error != OK:
        _status_label.text = "Không thể về đảo. Lỗi: " + str(scene_error)
func _add_cylinder(at: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = dimensions.x * 0.5
    mesh.bottom_radius = dimensions.x * 0.5
    mesh.height = dimensions.y
    body.mesh = mesh
    body.position = at
    body.material_override = _material(color)
    add_child(body)
func _add_box(at: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    body.mesh = mesh
    body.position = at
    body.material_override = _material(color)
    add_child(body)
func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.92
    return material
