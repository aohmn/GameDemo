extends Node3D
class_name FishingSurfaceShadow

func _ready() -> void:
    _build()

func _build() -> void:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.012, 0.025, 0.035)
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _add_voxel(Vector3(0.28, 0.035, 0.72), Vector3.ZERO, material)
    _add_voxel(Vector3(0.22, 0.035, 0.28), Vector3(0.0, 0.0, 0.43), material)
    _add_voxel(Vector3(0.14, 0.035, 0.34), Vector3(0.0, 0.0, -0.52), material)
    _add_voxel(Vector3(0.3, 0.025, 0.22), Vector3(0.23, 0.0, -0.08), material)
    _add_voxel(Vector3(0.3, 0.025, 0.22), Vector3(-0.23, 0.0, -0.08), material)

func _add_voxel(size: Vector3, offset: Vector3, material: Material) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = offset
    part.material_override = material
    add_child(part)

func set_species(fish_id: String) -> void:
    var length_scale: float = 1.0
    match fish_id:
        "anchovy":
            length_scale = 0.8
        "mackerel":
            length_scale = 1.45
        "grouper":
            length_scale = 2.1
    scale = Vector3(1.0, 1.0, length_scale)

func follow_position(position: Vector3) -> void:
    global_position = Vector3(position.x, 0.035, position.z)
