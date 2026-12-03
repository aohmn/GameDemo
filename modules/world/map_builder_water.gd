class_name MapBuilderWater
extends RefCounted

const PIER_ANGLE: float = 2.03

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
    var material := MapBuilderTerrain._material(_materials, &"stone_path", Color(0.39, 0.37, 0.32))
    var mesh := MapBuilderTerrain._box_mesh(_meshes, &"stone_path_tile", Vector3(1.15, 0.12, 0.82))
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 17.0), 1.9, 12, mesh, material, 11)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(-14.0, 0.0, 18.0), 1.65, 14, mesh, material, 23)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(14.0, 0.0, 18.0), 1.65, 14, mesh, material, 37)
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 3.0), 1.8, 7, mesh, material, 49)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(-8.0, 0.0, 2.2), 1.5, 9, mesh, material, 61)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(8.0, 0.0, 2.2), 1.5, 9, mesh, material, 73)
    if not _data.ponds.is_empty():
        var pond: Rect2 = _data.ponds[0]
        _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(pond.get_center().x - 4.0, 0.0, pond.position.y + pond.size.y + 0.3), 1.45, 9, mesh, material, 89)

func _add_path_segment(start: Vector3, finish: Vector3, width: float, steps: int, mesh: Mesh, material: Material, seed: int) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = seed
    var direction := start.direction_to(finish)
    for index: int in range(steps):
        var point := start.lerp(finish, (float(index) + 0.5) / float(steps))
        point.x += rng.randf_range(-0.16, 0.16)
        point.z += rng.randf_range(-0.16, 0.16)
        var tile := MapBuilderTerrain._mesh_node(mesh, material, Vector3(point.x, 0.06, point.z))
        tile.scale = Vector3(width * rng.randf_range(0.82, 1.08), 1.0, rng.randf_range(0.78, 1.12))
        tile.rotation.y = atan2(direction.x, direction.z)
        _root.add_child(tile)

func _add_ponds() -> void:
    for pond: Rect2 in _data.ponds:
        var center := Vector3(pond.get_center().x, 0.0, pond.get_center().y)
        _add_pond_bank(pond, center)
        var basin := _make_oval_mesh(pond, true)
        var bed_material := StandardMaterial3D.new()
        bed_material.vertex_color_use_as_albedo = true
        bed_material.roughness = 0.96
        MapBuilderTerrain._add_mesh(_root, basin, bed_material, center)
        var water := _make_oval_mesh(pond, false)
        var water_name := &"water_pond" if _data.id == &"novice_village" else StringName("water_%s" % _data.id)
        var water_material := WorldShaderLibrary.get_material(_data.id, water_name)
        if water_material != null:
            MapBuilderTerrain._add_shader_mesh(_root, _materials, water, _data.id, water_name, center, &"water", _data.water_color, {&"wave_phase": 0.0})
        else:
            MapBuilderTerrain._add_mesh(_root, water, MapBuilderTerrain._material(_materials, &"water", _data.water_color), center)
        _add_pond_plants(pond, center)
        _add_pond_collision(pond, center)
        if _data.id == &"novice_village":
            _add_pier(pond, center)

func _make_oval_mesh(pond: Rect2, bowl: bool) -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments: int = 64
    var rings: int = 7
    var radii: Vector2 = pond.size * 0.5
    for segment: int in range(segments):
        var a0: float = TAU * float(segment) / float(segments)
        var a1: float = TAU * float(segment + 1) / float(segments)
        var edge0 := _pond_vertex(radii, a0, 1.0 / float(rings), bowl)
        var edge1 := _pond_vertex(radii, a1, 1.0 / float(rings), bowl)
        var middle := Vector3(0.0, 0.02 if bowl else 0.42, 0.0)
        _add_pond_triangle(tool, middle, edge1, edge0, pond, bowl)
        for ring: int in range(1, rings):
            var inner: float = float(ring) / float(rings)
            var outer: float = float(ring + 1) / float(rings)
            var q0 := _pond_vertex(radii, a0, inner, bowl)
            var q1 := _pond_vertex(radii, a1, inner, bowl)
            var r0 := _pond_vertex(radii, a0, outer, bowl)
            var r1 := _pond_vertex(radii, a1, outer, bowl)
            _add_pond_triangle(tool, q0, q1, r1, pond, bowl)
            _add_pond_triangle(tool, q0, r1, r0, pond, bowl)
    tool.generate_normals()
    return tool.commit()

func _pond_vertex(radii: Vector2, angle: float, radius: float, bowl: bool) -> Vector3:
    var wobble: float = _edge_wobble(angle)
    var y: float = 0.02 + 0.36 * radius * radius if bowl else 0.42
    return Vector3(cos(angle) * radii.x * radius * wobble, y, sin(angle) * radii.y * radius * wobble)

func _edge_wobble(angle: float) -> float:
    return 1.0 + sin(angle * 3.0 + 0.4) * 0.026 + sin(angle * 7.0 + 1.7) * 0.014 + cos(angle * 11.0 - 0.8) * 0.008

func _add_pond_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, pond: Rect2, bowl: bool) -> void:
    for vertex: Vector3 in [a, b, c]:
        tool.set_uv(Vector2(vertex.x / pond.size.x + 0.5, vertex.z / pond.size.y + 0.5))
        if bowl:
            var depth: float = clamp(Vector2(vertex.x / (pond.size.x * 0.5), vertex.z / (pond.size.y * 0.5)).length(), 0.0, 1.0)
            tool.set_color(Color(0.20, 0.31, 0.29).lerp(Color(0.39, 0.48, 0.31), smoothstep(0.55, 1.0, depth)))
        tool.add_vertex(vertex)

func _add_pond_bank(pond: Rect2, center: Vector3) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 31.0 + pond.position.y * 17.0 + pond.size.x * 7.0))
    var radii: Vector2 = pond.size * 0.5
    var dirt_mesh := SphereMesh.new()
    dirt_mesh.radial_segments = 10
    dirt_mesh.rings = 6
    var dirt_transforms: Array[Transform3D] = []
    var dirt_colors: Array[Color] = []
    for index: int in range(96):
        var angle: float = TAU * float(index) / 96.0
        var point := Vector3(center.x + cos(angle) * (radii.x * _edge_wobble(angle) + 0.48), 0.025, center.z + sin(angle) * (radii.y * _edge_wobble(angle) + 0.48))
        var scale := Vector3(rng.randf_range(0.55, 1.15), rng.randf_range(0.035, 0.075), rng.randf_range(0.38, 0.78))
        dirt_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, angle, 0.0)).scaled(scale), point))
        dirt_colors.append(Color(0.39, 0.29, 0.18).lerp(Color(0.58, 0.43, 0.27), rng.randf()))
    _add_multimesh(dirt_mesh, _vertex_material(0.42), dirt_transforms, dirt_colors)

    var rock_mesh := SphereMesh.new()
    rock_mesh.radial_segments = 12
    rock_mesh.rings = 8
    var rock_transforms: Array[Transform3D] = []
    var rock_colors: Array[Color] = []
    for index: int in range(54):
        var angle: float = TAU * (float(index) + rng.randf_range(-0.28, 0.28)) / 54.0
        if absf(wrapf(angle - PIER_ANGLE, -PI, PI)) < 0.24:
            continue
        var point := Vector3(center.x + cos(angle) * (radii.x * _edge_wobble(angle) + 0.30), 0.20, center.z + sin(angle) * (radii.y * _edge_wobble(angle) + 0.30))
        var size: float = rng.randf_range(0.22, 0.52)
        var scale := Vector3(size * rng.randf_range(1.1, 1.8), size * rng.randf_range(0.48, 0.82), size)
        var rotation := Vector3(rng.randf_range(-0.25, 0.25), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))
        rock_transforms.append(Transform3D(Basis.from_euler(rotation).scaled(scale), point))
        rock_colors.append(Color(0.31, 0.34, 0.32).lerp(Color(0.62, 0.60, 0.51), rng.randf()))
    _add_multimesh(rock_mesh, _vertex_material(0.9), rock_transforms, rock_colors)

func _add_pond_plants(pond: Rect2, center: Vector3) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 19.0 + pond.position.y * 13.0 + pond.size.y * 5.0))
    var radii: Vector2 = pond.size * 0.5
    var reed_transforms: Array[Transform3D] = []
    var reed_colors: Array[Color] = []
    for index: int in range(20):
        var angle: float = TAU * float(index) / 20.0 + rng.randf_range(-0.12, 0.12)
        if absf(wrapf(angle - PIER_ANGLE, -PI, PI)) < 0.28:
            continue
        var distance: float = rng.randf_range(0.88, 1.06) * _edge_wobble(angle)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.04, center.z + sin(angle) * radii.y * distance)
        var scale := Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(0.8, 1.25), rng.randf_range(0.8, 1.2))
        reed_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(scale), point))
        reed_colors.append(Color(0.75, 0.83, 0.61).lerp(Color(0.91, 0.72, 0.43), rng.randf() * 0.35))
    var reeds := _add_shader_multimesh(_make_blade_mesh(7, 0.72, 0.055), reed_transforms, reed_colors, &"foliage_bush", {&"sway_height": 1.05, &"sway_strength": 0.085, &"wind_phase": 0.8}, Color(0.20, 0.38, 0.16))
    reeds.name = "PondReedsCattails"

    var grass_transforms: Array[Transform3D] = []
    var grass_colors: Array[Color] = []
    for index: int in range(34):
        var angle: float = TAU * (float(index) + rng.randf_range(-0.4, 0.4)) / 34.0
        var distance: float = rng.randf_range(1.12, 1.42) * _edge_wobble(angle)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.02, center.z + sin(angle) * radii.y * distance)
        var scale := Vector3(rng.randf_range(0.7, 1.2), rng.randf_range(0.75, 1.3), rng.randf_range(0.7, 1.2))
        grass_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(scale), point))
        grass_colors.append(Color(0.72, 0.86, 0.62).lerp(Color(0.78, 0.69, 0.42), rng.randf() * 0.24))
    var grass := _add_shader_multimesh(_make_blade_mesh(6, 0.65, 0.075), grass_transforms, grass_colors, &"foliage_grass", {&"blade_height": 0.82, &"bend_strength": 0.32, &"wind_phase": 0.3}, Color(0.23, 0.43, 0.17))
    grass.name = "PondGrassTufts"

    var pad_transforms: Array[Transform3D] = []
    var pad_colors: Array[Color] = []
    var flower_transforms: Array[Transform3D] = []
    var flower_colors: Array[Color] = []
    for index: int in range(14):
        var angle: float = rng.randf_range(0.0, TAU)
        var distance: float = rng.randf_range(0.16, 0.76)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.46, center.z + sin(angle) * radii.y * distance)
        var scale := Vector3(rng.randf_range(0.72, 1.18), 1.0, rng.randf_range(0.72, 1.18))
        pad_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(scale), point))
        pad_colors.append(Color(0.16, 0.43, 0.18).lerp(Color(0.35, 0.58, 0.22), rng.randf()))
        if index % 3 == 0:
            flower_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.72, 0.95)), point + Vector3(0.0, 0.10, 0.0)))
            flower_colors.append(Color.WHITE)
    var float_shader := WorldShaderLibrary.get_material(_data.id, &"pond_floating")
    if float_shader != null:
        var pads := _add_multimesh(_make_lily_mesh(), float_shader, pad_transforms, pad_colors)
        WorldShaderLibrary.apply_instance_parameters(pads, {&"bob_amplitude": 0.035, &"bob_speed": 0.62, &"sway_strength": 0.012})
        pads.name = "LilyPads"
        var flowers := _add_multimesh(_make_lotus_mesh(), float_shader, flower_transforms, flower_colors)
        WorldShaderLibrary.apply_instance_parameters(flowers, {&"bob_amplitude": 0.055, &"bob_speed": 0.62, &"sway_strength": 0.025})
        flowers.name = "PinkLotusFlowers"

func _add_pond_collision(pond: Rect2, center: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = center
    var radii: Vector2 = pond.size * 0.5
    for index: int in range(32):
        var angle: float = TAU * float(index) / 32.0
        if absf(wrapf(angle - PIER_ANGLE, -PI, PI)) < 0.20:
            continue
        var tangent := Vector3(-sin(angle) * radii.x, 0.0, cos(angle) * radii.y)
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.1, 0.8, 0.7)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        collision.position = Vector3(cos(angle) * (radii.x * _edge_wobble(angle) + 0.12), 0.4, sin(angle) * (radii.y * _edge_wobble(angle) + 0.12))
        collision.rotation.y = atan2(tangent.x, tangent.z)
        body.add_child(collision)
    _root.add_child(body)

func _add_pier(pond: Rect2, center: Vector3) -> void:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var x: float = center.x - 4.0
    var shore: float = pond.position.y + pond.size.y + 0.12
    var end: float = shore - 7.0
    for index: int in range(13):
        var z: float = shore - 0.25 - float(index) * 0.55
        _add_box(tool, Vector3(x, 0.62, z), Vector3(2.75, 0.15, 0.52), Color(0.34, 0.22, 0.13).lerp(Color(0.55, 0.38, 0.22), float(index % 4) / 5.0))
    for side: float in [-1.0, 1.0]:
        _add_box(tool, Vector3(x + side * 1.12, 0.38, (shore + end) * 0.5), Vector3(0.22, 0.22, 7.4), Color(0.25, 0.16, 0.10))
        for z: float in [shore - 0.35, shore - 3.55, end + 0.3]:
            _cylinder(tool, Vector3(x + side * 1.1, -0.32, z), Vector3(x + side * 1.1, 0.63, z), 0.12, Color(0.25, 0.16, 0.10), 8)
    var rail_x: float = x - 1.28
    for z: float in [shore - 0.35, shore - 2.5, shore - 4.7, end + 0.15]:
        _cylinder(tool, Vector3(rail_x, 0.67, z), Vector3(rail_x, 1.72, z), 0.075, Color(0.36, 0.29, 0.15), 8)
    _cylinder(tool, Vector3(rail_x, 1.18, shore - 0.35), Vector3(rail_x, 1.18, end + 0.15), 0.07, Color(0.48, 0.39, 0.21), 8)
    _cylinder(tool, Vector3(rail_x, 1.58, shore - 0.35), Vector3(rail_x, 1.58, end + 0.15), 0.07, Color(0.48, 0.39, 0.21), 8)
    var base_z: float = shore + 0.28
    var chair_x: float = x + 1.75
    _add_box(tool, Vector3(chair_x, 0.48, base_z), Vector3(0.78, 0.13, 0.72), Color(0.46, 0.30, 0.17))
    for dx: float in [-0.29, 0.29]:
        for dz: float in [-0.25, 0.25]:
            _add_box(tool, Vector3(chair_x + dx, 0.25, base_z + dz), Vector3(0.09, 0.48, 0.09), Color(0.34, 0.22, 0.13))
    _add_box(tool, Vector3(chair_x, 0.88, base_z - 0.28), Vector3(0.78, 0.78, 0.11), Color(0.43, 0.28, 0.15))
    _jar(tool, Vector3(x - 1.72, 0.0, base_z + 0.05))
    var crate := Vector3(x + 1.55, 0.35, base_z - 0.72)
    _add_box(tool, crate, Vector3(0.76, 0.68, 0.72), Color(0.42, 0.28, 0.16))
    for dx: float in [-0.31, 0.31]:
        _add_box(tool, crate + Vector3(dx, 0.0, 0.0), Vector3(0.08, 0.74, 0.78), Color(0.56, 0.38, 0.20))
    for dz: float in [-0.3, 0.3]:
        _add_box(tool, crate + Vector3(0.0, 0.0, dz), Vector3(0.78, 0.74, 0.08), Color(0.52, 0.35, 0.18))
    tool.generate_normals()
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.92
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    var pier := MapBuilderTerrain._mesh_node(tool.commit(), material, Vector3.ZERO)
    pier.name = "PondWoodenPier"
    _root.add_child(pier)

func _jar(tool: SurfaceTool, center: Vector3) -> void:
    var profile: Array[Vector2] = [Vector2(0.13, 0.02), Vector2(0.23, 0.12), Vector2(0.31, 0.42), Vector2(0.28, 0.68), Vector2(0.17, 0.83), Vector2(0.12, 0.91), Vector2(0.17, 0.96)]
    for ring: int in range(profile.size() - 1):
        for index: int in range(10):
            var a0: float = TAU * float(index) / 10.0
            var a1: float = TAU * float(index + 1) / 10.0
            var p0 := center + Vector3(cos(a0) * profile[ring].x, profile[ring].y, sin(a0) * profile[ring].x)
            var p1 := center + Vector3(cos(a1) * profile[ring].x, profile[ring].y, sin(a1) * profile[ring].x)
            var q0 := center + Vector3(cos(a0) * profile[ring + 1].x, profile[ring + 1].y, sin(a0) * profile[ring + 1].x)
            var q1 := center + Vector3(cos(a1) * profile[ring + 1].x, profile[ring + 1].y, sin(a1) * profile[ring + 1].x)
            _quad(tool, p0, p1, q1, q0, Color(0.47, 0.17, 0.09).lerp(Color(0.67, 0.29, 0.14), float(index % 3) * 0.08))
    _cylinder(tool, center + Vector3(0.0, 0.89, 0.0), center + Vector3(0.0, 0.97, 0.0), 0.17, Color(0.32, 0.12, 0.07), 10)

func _add_box(tool: SurfaceTool, center: Vector3, size: Vector3, color: Color) -> void:
    var x: float = size.x * 0.5
    var y: float = size.y * 0.5
    var z: float = size.z * 0.5
    var p000 := center + Vector3(-x, -y, -z)
    var p100 := center + Vector3(x, -y, -z)
    var p110 := center + Vector3(x, y, -z)
    var p010 := center + Vector3(-x, y, -z)
    var p001 := center + Vector3(-x, -y, z)
    var p101 := center + Vector3(x, -y, z)
    var p111 := center + Vector3(x, y, z)
    var p011 := center + Vector3(-x, y, z)
    _quad(tool, p000, p010, p110, p100, color)
    _quad(tool, p001, p101, p111, p011, color)
    _quad(tool, p000, p001, p011, p010, color)
    _quad(tool, p100, p110, p111, p101, color)
    _quad(tool, p000, p100, p101, p001, color)
    _quad(tool, p010, p011, p111, p110, color)

func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
    for vertex: Vector3 in [a, b, c, a, c, d]:
        tool.set_color(color)
        tool.add_vertex(vertex)

func _cylinder(tool: SurfaceTool, start: Vector3, finish: Vector3, radius: float, color: Color, segments: int) -> void:
    var direction := (finish - start).normalized()
    var reference := Vector3.UP if absf(direction.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
    var axis_x := direction.cross(reference).normalized()
    var axis_z := direction.cross(axis_x).normalized()
    for index: int in range(segments):
        var a0: float = TAU * float(index) / float(segments)
        var a1: float = TAU * float(index + 1) / float(segments)
        var offset0 := (axis_x * cos(a0) + axis_z * sin(a0)) * radius
        var offset1 := (axis_x * cos(a1) + axis_z * sin(a1)) * radius
        _quad(tool, start + offset0, start + offset1, finish + offset1, finish + offset0, color)

func _make_blade_mesh(count: int, height: float, width: float) -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(count):
        var angle: float = TAU * float(index) / float(count)
        var base := Vector3(cos(angle) * 0.06, 0.0, sin(angle) * 0.06)
        var side := Vector3(-sin(angle), 0.0, cos(angle)) * width
        var tip := base + Vector3(cos(angle + 0.9) * 0.18, height * (0.78 + float(index % 3) * 0.11), sin(angle + 0.9) * 0.18)
        _quad(tool, base - side, base + side, tip + side * 0.1, tip - side * 0.1, Color.WHITE)
    if count == 7:
        for index: int in range(2):
            var angle: float = float(index) * PI + 0.55
            var base := Vector3(cos(angle) * 0.13, 0.0, sin(angle) * 0.13)
            var top := base + Vector3(cos(angle) * 0.1, height + 0.18, sin(angle) * 0.1)
            _cylinder(tool, base, top, 0.025, Color(0.58, 0.55, 0.29), 5)
            _cylinder(tool, top - Vector3(0.0, 0.13, 0.0), top + Vector3(0.0, 0.13, 0.0), 0.065, Color(0.43, 0.23, 0.12), 7)
    tool.generate_normals()
    return tool.commit()

func _make_lily_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(12):
        var a0: float = 0.42 + (TAU - 0.84) * float(index) / 12.0
        var a1: float = 0.42 + (TAU - 0.84) * float(index + 1) / 12.0
        _triangle(tool, Vector3.ZERO, Vector3(cos(a1) * 0.5, 0.0, sin(a1) * 0.5), Vector3(cos(a0) * 0.5, 0.0, sin(a0) * 0.5))
    tool.generate_normals()
    return tool.commit()

func _make_lotus_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(7):
        var angle: float = TAU * float(index) / 7.0
        var direction := Vector3(cos(angle), 0.0, sin(angle))
        var side := Vector3(-sin(angle), 0.0, cos(angle)) * 0.075
        var base := direction * 0.035 + Vector3(0.0, 0.035, 0.0)
        var tip := direction * 0.25 + Vector3(0.0, 0.13, 0.0)
        _quad(tool, base - side, base + side, tip + side * 0.18, tip - side * 0.18, Color(0.91, 0.42, 0.59))
    for index: int in range(7):
        var a0: float = TAU * float(index) / 7.0
        var a1: float = TAU * float(index + 1) / 7.0
        _triangle_color(tool, Vector3(0.0, 0.18, 0.0), Vector3(cos(a1) * 0.09, 0.12, sin(a1) * 0.09), Vector3(cos(a0) * 0.09, 0.12, sin(a0) * 0.09), Color(0.96, 0.75, 0.31))
    tool.generate_normals()
    return tool.commit()

func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
    for vertex: Vector3 in [a, b, c]:
        tool.add_vertex(vertex)

func _triangle_color(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
    for vertex: Vector3 in [a, b, c]:
        tool.set_color(color)
        tool.add_vertex(vertex)

func _add_shader_multimesh(mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color], shader_name: StringName, parameters: Dictionary, fallback_color: Color) -> MultiMeshInstance3D:
    var shader_material := WorldShaderLibrary.get_material(_data.id, shader_name)
    var material: Material = shader_material if shader_material != null else _vertex_material(1.0, fallback_color)
    var instance := _add_multimesh(mesh, material, transforms, colors)
    if shader_material != null:
        WorldShaderLibrary.apply_instance_parameters(instance, parameters)
    return instance

func _add_multimesh(mesh: Mesh, material: Material, transforms: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.color_format = MultiMesh.COLOR_8BIT
    multimesh.use_colors = true
    multimesh.mesh = mesh
    multimesh.instance_count = transforms.size()
    for index: int in range(transforms.size()):
        multimesh.set_instance_transform(index, transforms[index])
        multimesh.set_instance_color(index, colors[index])
    var instance := MultiMeshInstance3D.new()
    instance.multimesh = multimesh
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _root.add_child(instance)
    return instance

func _vertex_material(roughness: float, color: Color = Color.WHITE) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.vertex_color_use_as_albedo = true
    material.roughness = roughness
    return material
