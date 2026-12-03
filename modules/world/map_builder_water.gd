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
    var path_material := MapBuilderTerrain._material(_materials, &"stone_path", Color(0.39, 0.37, 0.32))
    var path_mesh := MapBuilderTerrain._box_mesh(_meshes, &"stone_path_tile", Vector3(1.15, 0.12, 0.82))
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
        var tile := MapBuilderTerrain._mesh_node(mesh, material, Vector3(point.x, 0.06, point.z))
        tile.scale = Vector3(width * rng.randf_range(0.82, 1.08), 1.0, rng.randf_range(0.78, 1.12))
        tile.rotation = tile_rotation
        _root.add_child(tile)

func _add_ponds() -> void:
    for pond: Rect2 in _data.ponds:
        var center := Vector3(pond.get_center().x, 0.0, pond.get_center().y)
        _add_pond_bank(pond, center)
        var basin := _make_oval_mesh(pond, true)
        var basin_material := MapBuilderTerrain._material(_materials, &"pond_bed", Color(0.31, 0.34, 0.25))
        MapBuilderTerrain._add_mesh(_root, basin, basin_material, center)
        var water := _make_oval_mesh(pond, false)
        var water_name := &"water_pond" if _data.id == &"novice_village" else StringName("water_%s" % _data.id)
        var water_material := WorldShaderLibrary.get_material(_data.id, water_name)
        if water_material != null:
            MapBuilderTerrain._add_shader_mesh(_root, _materials, water, _data.id, water_name, center, &"water", _data.water_color, {&"wave_phase": 0.0})
        else:
            MapBuilderTerrain._add_mesh(_root, water, MapBuilderTerrain._material(_materials, &"water", _data.water_color), center)
        _add_pond_plants(pond, center)
        _add_pond_collision(pond, center)

func _make_oval_mesh(pond: Rect2, bowl: bool) -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments := 32
    var rings := 6
    var radii := pond.size * 0.5
    for segment: int in range(segments):
        var a0 := TAU * float(segment) / float(segments)
        var a1 := TAU * float(segment + 1) / float(segments)
        var p0 := Vector2(cos(a0), sin(a0))
        var p1 := Vector2(cos(a1), sin(a1))
        var center := Vector3(0.0, 0.02 if bowl else 0.42, 0.0)
        var edge_y := 0.38 - (1.0 - 1.0 / float(rings * rings)) * 0.36 if bowl else 0.42
        var edge0 := Vector3(p0.x * radii.x / float(rings), edge_y, p0.y * radii.y / float(rings))
        var edge1 := Vector3(p1.x * radii.x / float(rings), edge_y, p1.y * radii.y / float(rings))
        tool.set_uv(Vector2(0.5, 0.5))
        tool.add_vertex(center)
        tool.set_uv(Vector2(p1.x * 0.5 + 0.5, p1.y * 0.5 + 0.5))
        tool.add_vertex(edge1)
        tool.set_uv(Vector2(p0.x * 0.5 + 0.5, p0.y * 0.5 + 0.5))
        tool.add_vertex(edge0)
        for ring: int in range(1, rings):
            var inner := float(ring) / float(rings)
            var outer := float(ring + 1) / float(rings)
            var y0 := 0.38 - (1.0 - inner * inner) * 0.36 if bowl else 0.42
            var y1 := 0.38 - (1.0 - outer * outer) * 0.36 if bowl else 0.42
            var q0 := Vector3(p0.x * radii.x * inner, y0, p0.y * radii.y * inner)
            var q1 := Vector3(p1.x * radii.x * inner, y0, p1.y * radii.y * inner)
            var r0 := Vector3(p0.x * radii.x * outer, y1, p0.y * radii.y * outer)
            var r1 := Vector3(p1.x * radii.x * outer, y1, p1.y * radii.y * outer)
            for vertex: Vector3 in [q0, q1, r1, q0, r1, r0]:
                tool.set_uv(Vector2(vertex.x / pond.size.x + 0.5, vertex.z / pond.size.y + 0.5))
                tool.add_vertex(vertex)
    tool.generate_normals()
    return tool.commit()

func _add_pond_bank(pond: Rect2, center: Vector3) -> void:
    var stone_mesh := MapBuilderTerrain._sphere_mesh(_meshes, &"shore_stone")
    var stone_material := MapBuilderTerrain._material(_materials, &"shore_stone", Color(0.43, 0.42, 0.36))
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 31.0 + pond.position.y * 17.0 + pond.size.x * 7.0))
    for index: int in range(40):
        var angle := TAU * float(index) / 40.0
        var radius := Vector2(pond.size.x * 0.5 + 0.45, pond.size.y * 0.5 + 0.45)
        var point := Vector3(center.x + cos(angle) * radius.x, 0.34, center.z + sin(angle) * radius.y)
        point.x += rng.randf_range(-0.28, 0.28)
        point.z += rng.randf_range(-0.28, 0.28)
        var scale := rng.randf_range(0.2, 0.48)
        var stone := MapBuilderTerrain._mesh_node(stone_mesh, stone_material, point)
        stone.scale = Vector3(scale * 1.5, scale * 0.55, scale)
        _root.add_child(stone)

func _add_pond_plants(pond: Rect2, center: Vector3) -> void:
    var mesh := MapBuilderTerrain._sphere_mesh(_meshes, &"lily_pad")
    var material := MapBuilderTerrain._material(_materials, &"lily_pad", Color(0.16, 0.42, 0.18))
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 19.0 + pond.position.y * 13.0 + pond.size.y * 5.0))
    for index: int in range(8):
        var angle := rng.randf_range(0.0, TAU)
        var radius := rng.randf_range(0.18, 0.72)
        var point := Vector3(center.x + cos(angle) * pond.size.x * 0.5 * radius, 0.45, center.z + sin(angle) * pond.size.y * 0.5 * radius)
        var pad := MapBuilderTerrain._mesh_node(mesh, material, point)
        pad.scale = Vector3(rng.randf_range(0.35, 0.65), 0.035, rng.randf_range(0.28, 0.5))
        pad.rotation.y = angle
        _root.add_child(pad)

func _add_pond_collision(pond: Rect2, center: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = center
    var radii := pond.size * 0.5
    for index: int in range(32):
        var angle := TAU * float(index) / 32.0
        var tangent := Vector3(-sin(angle) * radii.x, 0.0, cos(angle) * radii.y)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.1, 0.8, 0.7)
        collision.shape = shape
        collision.position = Vector3(cos(angle) * (radii.x + 0.15), 0.4, sin(angle) * (radii.y + 0.15))
        collision.rotation.y = atan2(tangent.x, tangent.z)
        body.add_child(collision)
    _root.add_child(body)
