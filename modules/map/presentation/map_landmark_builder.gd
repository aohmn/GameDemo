extends RefCounted

static func build(location: MapLocationSnapshot, parent: Node3D) -> void:
    var origin: Vector3 = location.world_position
    match location.id:
        "harbor":
            _box(parent, origin + Vector3(18.0, 0.0, 8.0), Vector3(18.0, 1.0, 24.0), Color(0.39, 0.25, 0.14))
            _box(parent, origin + Vector3(11.0, 1.0, 2.0), Vector3(2.0, 2.0, 2.0), Color(0.65, 0.43, 0.22))
            _box(parent, origin + Vector3(7.0, 1.0, 4.0), Vector3(2.0, 2.0, 2.0), Color(0.65, 0.43, 0.22))
            _cylinder(parent, origin + Vector3(-16.0, 5.0, 0.0), 3.0, 10.0, Color(0.92, 0.86, 0.67))
        "lagoon":
            _cylinder(parent, origin, 16.0, 0.35, Color(0.12, 0.58, 0.62))
            for i: int in range(5):
                var x: float = float(i - 2) * 5.0
                _cylinder(parent, origin + Vector3(x, 2.0, 8.0), 0.45, 4.0, Color(0.24, 0.48, 0.25))
        "coral":
            _coral_cluster(parent, origin + Vector3(-5.0, 0.0, 0.0), Color(0.92, 0.34, 0.28))
            _coral_cluster(parent, origin + Vector3(4.0, 0.0, -4.0), Color(0.95, 0.62, 0.28))
            _coral_cluster(parent, origin + Vector3(5.0, 0.0, 5.0), Color(0.65, 0.38, 0.78))
        "kelp":
            for i: int in range(6):
                var x: float = float(i - 3) * 4.0
                _cylinder(parent, origin + Vector3(x, 7.0, 0.0), 0.35, 14.0, Color(0.16, 0.39, 0.24))
                _box(parent, origin + Vector3(x + 1.2, 5.0, 0.0), Vector3(2.4, 0.45, 0.8), Color(0.25, 0.55, 0.29))
                _box(parent, origin + Vector3(x - 1.0, 9.0, 0.0), Vector3(2.0, 0.45, 0.8), Color(0.25, 0.55, 0.29))
        "rocks":
            _rock(parent, origin + Vector3(-7.0, 2.0, 0.0), Vector3(8.0, 5.0, 7.0))
            _rock(parent, origin + Vector3(3.0, 3.0, -5.0), Vector3(10.0, 7.0, 8.0))
            _rock(parent, origin + Vector3(8.0, 1.5, 6.0), Vector3(6.0, 4.0, 6.0))
        "drift":
            _box(parent, origin + Vector3(-4.0, 1.0, 0.0), Vector3(4.0, 2.0, 4.0), Color(0.47, 0.31, 0.18))
            _box(parent, origin + Vector3(3.0, 1.0, -3.0), Vector3(3.0, 2.0, 3.0), Color(0.58, 0.39, 0.22))
            _cylinder(parent, origin + Vector3(5.0, 1.5, 4.0), 1.4, 3.0, Color(0.48, 0.34, 0.2))
        "wreck":
            _box(parent, origin, Vector3(20.0, 2.0, 7.0), Color(0.28, 0.2, 0.14), 0.22)
            _box(parent, origin + Vector3(0.0, 5.0, 0.0), Vector3(1.0, 10.0, 1.0), Color(0.35, 0.24, 0.16))
            _box(parent, origin + Vector3(4.0, 3.0, 0.0), Vector3(8.0, 1.0, 2.0), Color(0.4, 0.27, 0.17), -0.35)
        "abyss":
            _cylinder(parent, origin + Vector3(0.0, -0.4, 0.0), 26.0, 0.4, Color(0.015, 0.07, 0.12))
            _cylinder(parent, origin + Vector3(-8.0, 5.0, 2.0), 2.0, 10.0, Color(0.12, 0.19, 0.23))
            _cylinder(parent, origin + Vector3(7.0, 7.0, -3.0), 2.5, 14.0, Color(0.1, 0.16, 0.2))


static func _coral_cluster(parent: Node3D, at: Vector3, color: Color) -> void:
    _cylinder(parent, at + Vector3(0.0, 2.0, 0.0), 1.0, 4.0, color)
    _cylinder(parent, at + Vector3(-1.5, 1.5, 0.0), 0.7, 3.0, color)
    _cylinder(parent, at + Vector3(1.5, 2.5, 0.0), 0.7, 5.0, color)


static func _rock(parent: Node3D, at: Vector3, size: Vector3) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.height = size.y
    mesh.radius = size.x * 0.5
    mesh_instance.mesh = mesh
    mesh_instance.scale.z = size.z / size.x
    mesh_instance.position = at
    mesh_instance.material_override = _material(Color(0.31, 0.35, 0.34))
    parent.add_child(mesh_instance)


static func _box(parent: Node3D, at: Vector3, size: Vector3, color: Color, yaw: float = 0.0) -> void:
    var instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    instance.position = at
    instance.rotation.y = yaw
    instance.material_override = _material(color)
    parent.add_child(instance)


static func _cylinder(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> void:
    var instance := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    instance.mesh = mesh
    instance.position = at
    instance.material_override = _material(color)
    parent.add_child(instance)


static func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.95
    return material
