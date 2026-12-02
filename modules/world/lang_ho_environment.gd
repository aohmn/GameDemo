extends Node3D

const WATER_SHADER: Shader = preload("res://modules/world/spiritual_water.gdshader")

func _ready() -> void:
    _build_ground()
    _build_water()
    _build_mountains()
    _build_shore_details()
    _build_dock()
    _build_pavilion()
    _build_paths()
    _build_waterfall()
    _build_fishing_markers()

func _build_ground() -> void:
    var ground := PlaneMesh.new()
    ground.size = Vector2(110.0, 110.0)
    _add_mesh(ground, _material(Color(0.19, 0.32, 0.19)), Vector3(0.0, -0.35, -10.0))

func _build_water() -> void:
    var lake := PlaneMesh.new()
    lake.size = Vector2(38.0, 29.0)
    var water := ShaderMaterial.new()
    water.shader = WATER_SHADER
    _add_mesh(lake, water, Vector3(0.0, 0.04, -13.0))

func _build_mountains() -> void:
    _add_mountain(Vector3(-27.0, -0.2, -24.0), Vector3(17.0, 25.0, 15.0), Color(0.13, 0.22, 0.25))
    _add_mountain(Vector3(-10.0, -0.2, -31.0), Vector3(15.0, 21.0, 13.0), Color(0.17, 0.29, 0.30))
    _add_mountain(Vector3(10.0, -0.2, -32.0), Vector3(18.0, 28.0, 15.0), Color(0.12, 0.23, 0.27))
    _add_mountain(Vector3(29.0, -0.2, -23.0), Vector3(17.0, 24.0, 16.0), Color(0.16, 0.27, 0.28))
    _add_mountain(Vector3(-31.0, -0.2, -5.0), Vector3(13.0, 18.0, 14.0), Color(0.22, 0.34, 0.25))
    _add_mountain(Vector3(31.0, -0.2, -7.0), Vector3(14.0, 20.0, 15.0), Color(0.20, 0.32, 0.24))
    _add_mountain(Vector3(-22.0, -0.2, -29.0), Vector3(13.0, 18.0, 12.0), Color(0.23, 0.36, 0.31))
    _add_mountain(Vector3(22.0, -0.2, -30.0), Vector3(14.0, 19.0, 12.0), Color(0.21, 0.34, 0.30))

func _build_shore_details() -> void:
    var rock_mat := _material(Color(0.31, 0.36, 0.34))
    var rock := SphereMesh.new()
    var rocks: Array[Vector3] = [
        Vector3(-17.0, 0.0, -3.0), Vector3(-19.0, 0.0, -8.0),
        Vector3(18.0, 0.0, -4.0), Vector3(19.0, 0.0, -12.0),
        Vector3(-12.0, 0.0, -27.0), Vector3(11.0, 0.0, -27.0),
        Vector3(5.0, 0.0, -27.0), Vector3(-5.0, 0.0, -27.0)
    ]
    for index: int in range(rocks.size()):
        _add_mesh(rock, rock_mat, rocks[index], Vector3(1.4, 0.7, 1.1))
    var grass := _cylinder(0.8, 0.25, 0.01)
    var grass_mat := _material(Color(0.28, 0.43, 0.22))
    var grass_positions: Array[Vector3] = [
        Vector3(-18.0, 0.0, -1.0), Vector3(-21.0, 0.0, -7.0),
        Vector3(-14.0, 0.0, -29.0), Vector3(-8.0, 0.0, -30.0),
        Vector3(8.0, 0.0, -29.0), Vector3(14.0, 0.0, -28.0),
        Vector3(20.0, 0.0, -2.0), Vector3(25.0, 0.0, -14.0)
    ]
    for point: Vector3 in grass_positions:
        _add_mesh(grass, grass_mat, point + Vector3(0.0, 0.4, 0.0), Vector3(0.65, 1.0, 0.65))
    _add_tree(Vector3(-23.0, 0.0, -3.0), 1.0)
    _add_tree(Vector3(-25.0, 0.0, -12.0), 1.2)
    _add_tree(Vector3(27.0, 0.0, -9.0), 1.1)
    _add_tree(Vector3(26.0, 0.0, -17.0), 1.3)
    _add_tree(Vector3(-16.0, 0.0, -31.0), 0.9)
    _add_tree(Vector3(17.0, 0.0, -32.0), 1.0)

func _build_dock() -> void:
    var wood := _material(Color(0.30, 0.18, 0.10))
    var plank := BoxMesh.new()
    plank.size = Vector3(3.6, 0.22, 1.05)
    for index: int in range(9):
        _add_mesh(plank, wood, Vector3(0.0, 0.12, -1.2 - float(index) * 1.0))
    var post := _cylinder(1.4, 0.14)
    for side: float in [-1.0, 1.0]:
        for end: float in [-1.0, 1.0]:
            _add_mesh(post, wood, Vector3(side * 1.65, -0.45, -1.0 + end * 7.8))

func _build_pavilion() -> void:
    var wood := _material(Color(0.30, 0.17, 0.09))
    var roof_mat := _material(Color(0.19, 0.29, 0.30))
    var pillar := _cylinder(3.0, 0.16)
    for x: float in [-2.0, 2.0]:
        for z: float in [-1.6, 1.6]:
            _add_mesh(pillar, wood, Vector3(22.0 + x, 1.5, -4.0 + z))
    var roof := BoxMesh.new()
    roof.size = Vector3(3.3, 0.24, 4.8)
    _add_mesh(roof, roof_mat, Vector3(20.45, 3.15, -4.0), Vector3.ONE, Vector3(0.0, 0.0, 12.0))
    _add_mesh(roof, roof_mat, Vector3(23.55, 3.15, -4.0), Vector3.ONE, Vector3(0.0, 0.0, -12.0))
    var ridge := BoxMesh.new()
    ridge.size = Vector3(0.25, 0.3, 5.0)
    _add_mesh(ridge, wood, Vector3(22.0, 3.55, -4.0))

func _build_paths() -> void:
    var stone := _material(Color(0.43, 0.46, 0.40))
    var slab := BoxMesh.new()
    slab.size = Vector3(1.3, 0.16, 1.1)
    for index: int in range(12):
        var ratio := float(index) / 11.0
        var point := Vector3(0.0, 0.02, 0.5).lerp(Vector3(21.0, 0.02, -4.0), ratio)
        _add_mesh(slab, stone, point, Vector3.ONE, Vector3(0.0, float(index % 3) * 7.0, 0.0))

func _build_waterfall() -> void:
    var fall := PlaneMesh.new()
    fall.size = Vector2(4.0, 8.0)
    var water := _material(Color(0.17, 0.55, 0.63), 0.25)
    _add_mesh(fall, water, Vector3(0.0, 4.0, -28.0), Vector3.ONE, Vector3(90.0, 0.0, 0.0))

func _build_fishing_markers() -> void:
    var marker := _cylinder(0.5, 0.42)
    var cap := SphereMesh.new()
    var marker_mat := _material(Color(0.72, 0.66, 0.36), 0.45)
    var spots: Array[Vector3] = [Vector3(-15.0, 0.0, -5.0), Vector3(15.0, 0.0, -10.0), Vector3(0.0, 0.0, -25.0)]
    for point: Vector3 in spots:
        _add_mesh(marker, marker_mat, point + Vector3(0.0, 0.25, 0.0))
        _add_mesh(cap, marker_mat, point + Vector3(0.0, 0.72, 0.0), Vector3(0.25, 0.25, 0.25))

func _add_tree(at: Vector3, size: float) -> void:
    var trunk := _cylinder(2.2 * size, 0.22 * size)
    var leaves := SphereMesh.new()
    _add_mesh(trunk, _material(Color(0.25, 0.17, 0.11)), at + Vector3(0.0, 1.1 * size, 0.0))
    _add_mesh(leaves, _material(Color(0.16, 0.31, 0.22)), at + Vector3(0.0, 2.5 * size, 0.0), Vector3(1.5, 1.9, 1.5) * size)

func _add_mountain(at: Vector3, size: Vector3, color: Color) -> void:
    var peak := _cylinder(1.0, 1.0, 0.04)
    _add_mesh(peak, _material(color), at + Vector3(0.0, size.y * 0.5, 0.0), size)

func _add_mesh(mesh: Mesh, material: Material, at: Vector3, scale: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = at
    instance.scale = scale
    instance.rotation_degrees = rotation
    add_child(instance)
    return instance

func _material(color: Color, roughness: float = 1.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _cylinder(height: float, radius: float, top_radius: float = -1.0) -> CylinderMesh:
    var mesh := CylinderMesh.new()
    mesh.height = height
    mesh.bottom_radius = radius
    mesh.top_radius = radius if top_radius < 0.0 else top_radius
    mesh.radial_segments = 8
    return mesh
