extends Node3D

const JoystickScript = preload("res://modules/map/presentation/touch_joystick.gd")
const MapApiScript = preload("res://modules/map/api/map_api.gd")
const BOAT_SPEED: float = 8.0

var _map_api: MapAPI
var _boat: Node3D
var _direction: Vector2 = Vector2.ZERO
var _status_label: Label

func _ready() -> void:
    _map_api = MapApiScript.new()
    _build_ocean()
    _build_island()
    _build_boat()
    _build_locations()
    _build_camera()
    _build_touch_ui()

func _physics_process(delta: float) -> void:
    if _boat == null:
        return
    var movement := Vector3(_direction.x, 0.0, -_direction.y)
    _boat.position += movement * BOAT_SPEED * delta
    _boat.position.x = clampf(_boat.position.x, -188.0, 188.0)
    _boat.position.z = clampf(_boat.position.z, -188.0, 188.0)
    if movement.length_squared() > 0.01:
        _boat.rotation.y = atan2(-movement.x, -movement.z)

func _build_ocean() -> void:
    var sea := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(400.0, 400.0)
    sea.mesh = mesh
    sea.position.y = -1.0
    sea.material_override = _material(Color(0.025, 0.22, 0.31))
    add_child(sea)

func _build_island() -> void:
    _add_cylinder(Vector3.ZERO, Vector3(120.0, 5.0, 120.0), Color(0.27, 0.39, 0.28))
    _add_cylinder(Vector3(0.0, 3.0, 0.0), Vector3(88.0, 3.0, 88.0), Color(0.43, 0.49, 0.31))
    _add_box(Vector3(0.0, 5.0, 0.0), Vector3(28.0, 8.0, 18.0), Color(0.72, 0.68, 0.48))

func _build_boat() -> void:
    _boat = Node3D.new()
    _boat.position = Vector3(0.0, 1.0, 155.0)
    add_child(_boat)
    _add_box(Vector3.ZERO, Vector3(5.0, 1.4, 10.0), Color(0.83, 0.39, 0.16), _boat)
    _add_box(Vector3(0.0, 1.2, -0.8), Vector3(2.8, 2.0, 3.0), Color(0.88, 0.84, 0.68), _boat)

func _build_locations() -> void:
    for location: MapLocationSnapshot in _map_api.get_locations():
        var marker := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 2.8
        mesh.bottom_radius = 2.8
        mesh.height = 1.0
        marker.mesh = mesh
        marker.position = location.world_position + Vector3(0.0, 0.4, 0.0)
        marker.material_override = _material(Color(0.95, 0.72, 0.27))
        add_child(marker)
        var label := Label3D.new()
        label.text = location.display_name
        label.position = location.world_position + Vector3(0.0, 3.0, 0.0)
        label.font_size = 48
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        add_child(label)

func _build_camera() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(0.0, 260.0, 300.0)
    camera.look_at(Vector3.ZERO)
    camera.current = true
    add_child(camera)

func _build_touch_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var joystick: MapTouchJoystick = JoystickScript.new()
    joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.position = Vector2(30.0, -190.0)
    layer.add_child(joystick)
    joystick.direction_changed.connect(_on_direction_changed)
    _status_label = Label.new()
    _status_label.text = "ĐẢO NẮNG  •  CHẠM JOYSTICK ĐỂ LÁI THUYỀN"
    _status_label.position = Vector2(24.0, 20.0)
    _status_label.add_theme_font_size_override("font_size", 22)
    layer.add_child(_status_label)

func _on_direction_changed(value: Vector2) -> void:
    _direction = value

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

func _add_box(at: Vector3, dimensions: Vector3, color: Color, parent: Node3D = null) -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    body.mesh = mesh
    body.position = at
    body.material_override = _material(color)
    if parent == null:
        add_child(body)
    else:
        parent.add_child(body)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.92
    return material
