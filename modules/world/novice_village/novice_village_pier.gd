class_name NoviceVillagePier
extends RefCounted

func build(pond: Rect2, center: Vector3, root: Node3D) -> void:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var x: float = center.x - 4.0
    var shore: float = pond.position.y + pond.size.y + 0.12
    var end: float = shore - 7.0
    for index: int in range(13):
        var z: float = shore - 0.25 - float(index) * 0.55
        var plank_color := Color(0.34, 0.22, 0.13).lerp(Color(0.55, 0.38, 0.22), float(index % 4) / 5.0)
        _box(tool, Vector3(x, 0.62, z), Vector3(2.75, 0.15, 0.52), plank_color)
    for side: float in [-1.0, 1.0]:
        _box(tool, Vector3(x + side * 1.12, 0.38, (shore + end) * 0.5), Vector3(0.22, 0.22, 7.4), Color(0.25, 0.16, 0.10))
        for z: float in [shore - 0.35, shore - 3.55, end + 0.3]:
            _cylinder(tool, Vector3(x + side * 1.1, -0.32, z), Vector3(x + side * 1.1, 0.63, z), 0.12, Color(0.25, 0.16, 0.10), 8)
    var rail_x: float = x - 1.28
    for z: float in [shore - 0.35, shore - 2.5, shore - 4.7, end + 0.15]:
        _cylinder(tool, Vector3(rail_x, 0.67, z), Vector3(rail_x, 1.72, z), 0.075, Color(0.36, 0.29, 0.15), 8)
    _cylinder(tool, Vector3(rail_x, 1.18, shore - 0.35), Vector3(rail_x, 1.18, end + 0.15), 0.07, Color(0.48, 0.39, 0.21), 8)
    _cylinder(tool, Vector3(rail_x, 1.58, shore - 0.35), Vector3(rail_x, 1.58, end + 0.15), 0.07, Color(0.48, 0.39, 0.21), 8)
    _add_furniture(tool, x, shore)
    _add_ramp_wedge(tool, x, shore)
    tool.generate_normals()
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.92
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    var pier := MapBuilderTerrain._mesh_node(tool.commit(), material, Vector3.ZERO)
    pier.name = "PondWoodenPier"
    root.add_child(pier)

func _add_ramp_wedge(tool: SurfaceTool, x: float, shore: float) -> void:
    var hx: float = 1.375
    var z_top: float = shore
    var z_bot: float = shore + 1.6
    var y_top: float = 0.695
    var color := Color(0.38, 0.25, 0.14)
    var bl_top := Vector3(x - hx, 0.0, z_top)
    var br_top := Vector3(x + hx, 0.0, z_top)
    var tl_top := Vector3(x - hx, y_top, z_top)
    var tr_top := Vector3(x + hx, y_top, z_top)
    var bl_bot := Vector3(x - hx, 0.0, z_bot)
    var br_bot := Vector3(x + hx, 0.0, z_bot)
    _quad(tool, tl_top, tr_top, br_bot, bl_bot, color)
    _quad(tool, bl_top, br_top, tr_top, tl_top, color)
    _quad(tool, bl_top, bl_bot, br_bot, br_top, color)
    for vertex: Vector3 in [bl_top, tl_top, bl_bot, br_top, br_bot, tr_top]:
        tool.set_color(color)
        tool.add_vertex(vertex)

func _add_furniture(tool: SurfaceTool, x: float, shore: float) -> void:
    var base_z: float = shore + 0.28
    var chair_x: float = x + 1.75
    _box(tool, Vector3(chair_x, 0.48, base_z), Vector3(0.78, 0.13, 0.72), Color(0.46, 0.30, 0.17))
    for dx: float in [-0.29, 0.29]:
        for dz: float in [-0.25, 0.25]:
            _box(tool, Vector3(chair_x + dx, 0.25, base_z + dz), Vector3(0.09, 0.48, 0.09), Color(0.34, 0.22, 0.13))
    _box(tool, Vector3(chair_x, 0.88, base_z - 0.28), Vector3(0.78, 0.78, 0.11), Color(0.43, 0.28, 0.15))
    _jar(tool, Vector3(x - 1.72, 0.0, base_z + 0.05))
    var crate := Vector3(x + 1.55, 0.35, base_z - 0.72)
    _box(tool, crate, Vector3(0.76, 0.68, 0.72), Color(0.42, 0.28, 0.16))
    for dx: float in [-0.31, 0.31]:
        _box(tool, crate + Vector3(dx, 0.0, 0.0), Vector3(0.08, 0.74, 0.78), Color(0.56, 0.38, 0.20))
    for dz: float in [-0.3, 0.3]:
        _box(tool, crate + Vector3(0.0, 0.0, dz), Vector3(0.78, 0.74, 0.08), Color(0.52, 0.35, 0.18))

func _jar(tool: SurfaceTool, center: Vector3) -> void:
    var profile: Array[Vector2] = [
        Vector2(0.13, 0.02), Vector2(0.23, 0.12), Vector2(0.31, 0.42),
        Vector2(0.28, 0.68), Vector2(0.17, 0.83), Vector2(0.12, 0.91),
        Vector2(0.17, 0.96)
    ]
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

func _box(tool: SurfaceTool, center: Vector3, size: Vector3, color: Color) -> void:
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
