extends Node3D
class_name ShipRodPresentation

var _rod_mesh: MeshInstance3D

func _ready() -> void:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.04, 0.04, 1.1)
    _rod_mesh = MeshInstance3D.new()
    _rod_mesh.mesh = mesh
    _rod_mesh.position.z = 0.55
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#493b31")
    _rod_mesh.material_override = material
    add_child(_rod_mesh)

func set_tension(tension: float) -> void:
    rotation.x = lerpf(0.0, deg_to_rad(20.0), clampf(tension / 100.0, 0.0, 1.0))

func get_tip_position() -> Vector3:
    return to_global(Vector3(0.0, 0.0, 1.1))
