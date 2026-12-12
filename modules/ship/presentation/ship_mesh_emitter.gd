class_name ShipMeshEmitter

var _tool: SurfaceTool

func _init() -> void:
    _tool = SurfaceTool.new()
    _tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func add_box(center: Vector3, size: Vector3, color: Color) -> void:
    var half: Vector3 = size * 0.5
    var points: Array[Vector3] = [
        center + Vector3(-half.x, -half.y, -half.z),
        center + Vector3(half.x, -half.y, -half.z),
        center + Vector3(half.x, half.y, -half.z),
        center + Vector3(-half.x, half.y, -half.z),
        center + Vector3(-half.x, -half.y, half.z),
        center + Vector3(half.x, -half.y, half.z),
        center + Vector3(half.x, half.y, half.z),
        center + Vector3(-half.x, half.y, half.z)
    ]
    var faces: Array = [
        [0, 2, 1, 0, 3, 2], [4, 5, 6, 4, 6, 7],
        [0, 4, 7, 0, 7, 3], [1, 2, 6, 1, 6, 5],
        [3, 7, 6, 3, 6, 2], [0, 1, 5, 0, 5, 4]
    ]
    _tool.set_color(color)
    for face: Array in faces:
        for index: int in face:
            _tool.add_vertex(points[index])

func commit_meshes(parent: Node3D) -> void:
    _tool.generate_normals()
    var mesh: ArrayMesh = _tool.commit()
    if mesh.get_surface_count() == 0:
        return
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.82
    instance.material_override = material
    parent.add_child(instance)
