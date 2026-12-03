class_name MapBuilderWater
extends RefCounted

var _data: MapData
var _root: Node3D
var _meshes: Dictionary
var _materials: Dictionary

func build(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
    _data = data
    _root = root
    _meshes = meshes
    _materials = materials
    _add_stone_paths()
    _add_ponds()

func _add_stone_paths() -> void:
    var path_material := _material(&"stone_path", Color(0.39, 0.37, 0.32))
    var path_mesh := _box_mesh(&"stone_path_tile", Vector3(1.15, 0.12, 0.82))
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 17.0), 1.9, 12, path_mesh, path_material, 11)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(-14.0, 0.0, 18.0), 1.65, 14, path_mesh, path_material, 23)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(14.0, 0.0, 18.0), 1.65, 14, path_mesh, path_material, 37)
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 3.0), 1.8, 7, path_mesh, path_material, 49)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(-8.0, 0.0, 2.2), 1.5, 9, path_mesh, path_material, 61)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(8.0, 0.0, 2.2), 1.5, 9, path_mesh, path_material, 73)

func _add_path_segment(start: Vector3, finish: Vector3, width: float, steps: int, mesh: Mesh, material: Material, seed: int) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = seed
    var direction := start.direction_to(finish)
    var tile_rotation := Vector3(0.0, atan2(direction.x, direction.z), 0.0)
    for index: int in range(steps):
        var ratio := (float(index) + 0.5) / float(steps)
        var point := start.lerp(finish, ratio)
        point.x += rng.randf_range(-0.16, 0.16)
        point.z += rng.randf_range(-0.16, 0.16)
        var tile := _mesh_node(mesh, material, Vector3(point.x, 0.06, point.z))
        tile.scale = Vector3(width * rng.randf_range(0.82, 1.08), 1.0, rng.randf_range(0.78, 1.12))
        tile.rotation = tile_rotation
        _root.add_child(tile)

func _add_ponds() -> void:
    for pond: Rect2 in _data.ponds:
        var center := Vector3(
            pond.position.x + pond.size.x * 0.5,
            0.02,
            pond.position.y + pond.size.y * 0.5
        )
        _add_pond_bank(pond, center)
        var water_mesh := PlaneMesh.new()
        water_mesh.size = pond.size
        if _is_novice_village():
            water_mesh.subdivide_width = 24
            water_mesh.subdivide_depth = 24
            _add_shader_mesh(
                water_mesh,
                &"water/water_pond",
                center,
                &"water",
                _data.water_color,
                {&"wave_phase": 0.0}
            )
        else:
            _add_mesh(water_mesh, _material(&"water", _data.water_color), center)
        var body := StaticBody3D.new()
        body.position = Vector3(center.x, 0.75, center.z)
        var shape := BoxShape3D.new()
        shape.size = Vector3(pond.size.x, 2.0, pond.size.y)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        body.add_child(collision)
        _root.add_child(body)

func _add_pond_bank(pond: Rect2, center: Vector3) -> void:
    var bank_mesh := PlaneMesh.new()
    bank_mesh.size = pond.size + Vector2(2.2, 2.2)
    _add_mesh(
        bank_mesh,
        _material(&"pond_bank", Color(0.34, 0.3, 0.22)),
        Vector3(center.x, 0.005, center.z)
    )
    var stone_mesh := _sphere_mesh(&"shore_stone")
    var stone_material := _material(&"shore_stone", Color(0.43, 0.42, 0.36))
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 31.0 + pond.position.y * 17.0 + pond.size.x * 7.0))
    for side: int in range(4):
        for segment: int in range(9):
            var ratio := float(segment) / 8.0
            var point := Vector3.ZERO
            if side == 0:
                point = Vector3(lerpf(pond.position.x, pond.end.x, ratio), 0.1, pond.position.y)
            elif side == 1:
                point = Vector3(pond.end.x, 0.1, lerpf(pond.position.y, pond.end.y, ratio))
            elif side == 2:
                point = Vector3(lerpf(pond.end.x, pond.position.x, ratio), 0.1, pond.end.y)
            else:
                point = Vector3(pond.position.x, 0.1, lerpf(pond.end.y, pond.position.y, ratio))
            point.x += rng.randf_range(-0.22, 0.22)
            point.z += rng.randf_range(-0.22, 0.22)
            var scale := rng.randf_range(0.22, 0.48)
            var stone := _mesh_node(stone_mesh, stone_material, point)
            stone.scale = Vector3(scale * 1.5, scale * 0.42, scale)
            _root.add_child(stone)

func _add_mesh(mesh: Mesh, material: Material, at: Vector3) -> void:
    _root.add_child(_mesh_node(mesh, material, at))

func _mesh_node(mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = at
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return instance

func _box_mesh(key: StringName, size: Vector3) -> BoxMesh:
    if not _meshes.has(key):
        var mesh := BoxMesh.new()
        mesh.size = size
        _meshes[key] = mesh
    return _meshes[key] as BoxMesh

func _material(key: StringName, color: Color) -> StandardMaterial3D:
    if not _materials.has(key):
        var material := StandardMaterial3D.new()
        material.albedo_color = color
        material.roughness = 0.88
        if String(key).begins_with("portal_"):
            material.emission_enabled = true
            material.emission = color
            material.emission_energy_multiplier = 0.55
        _materials[key] = material
    return _materials[key] as StandardMaterial3D
