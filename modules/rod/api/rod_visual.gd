class_name RodVisual
extends Node3D
## Hình ảnh cần câu công khai theo ID cần đang trang bị; gốc tay cầm tại (0, 0, 0), thân hướng -Z.

const TIP_Z: float = -2.2

var _grip: MeshInstance3D
var _shaft: MeshInstance3D
var _accent: MeshInstance3D


func _ready() -> void:
    _ensure_meshes()


func setup(rod_id: StringName) -> void:
    _ensure_meshes()
    if rod_id == &"":
        visible = false
        return
    visible = true
    var grip_color := Color(0.55, 0.38, 0.22, 1.0)
    var shaft_color := Color(0.76, 0.62, 0.34, 1.0)
    var accent_color := Color(0.18, 0.14, 0.1, 1.0)
    if rod_id == &"carbon_rod":
        grip_color = Color(0.12, 0.14, 0.16, 1.0)
        shaft_color = Color(0.22, 0.25, 0.29, 1.0)
        accent_color = Color(0.1, 0.68, 0.78, 1.0)
    elif rod_id == &"reef_rod":
        grip_color = Color(0.1, 0.12, 0.16, 1.0)
        shaft_color = Color(0.14, 0.22, 0.34, 1.0)
        accent_color = Color(0.95, 0.38, 0.08, 1.0)
    (_grip.material_override as StandardMaterial3D).albedo_color = grip_color
    (_shaft.material_override as StandardMaterial3D).albedo_color = shaft_color
    (_accent.material_override as StandardMaterial3D).albedo_color = accent_color


func get_tip_local_position() -> Vector3:
    return Vector3(0.0, 0.0, TIP_Z)


func _ensure_meshes() -> void:
    if _grip != null:
        return
    _grip = _make_box(Vector3(0.045, 0.045, 0.34), Vector3(0.0, 0.0, -0.14))
    _accent = _make_box(Vector3(0.052, 0.052, 0.08), Vector3(0.0, 0.0, -0.34))
    _shaft = _make_box(Vector3(0.028, 0.028, 1.85), Vector3(0.0, 0.0, -1.275))


func _make_box(size: Vector3, pos: Vector3) -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_node.mesh = box
    mesh_node.position = pos
    var mat := StandardMaterial3D.new()
    mat.roughness = 0.7
    mesh_node.material_override = mat
    add_child(mesh_node)
    return mesh_node
