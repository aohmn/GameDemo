class_name MapBuilderPondMeshes
extends RefCounted

func make_blade_mesh(count: int, height: float, width: float) -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(count):
        var angle: float = TAU * float(index) / float(count)
        var base := Vector3(cos(angle) * 0.06, 0.0, sin(angle) * 0.06)
        var side := Vector3(-sin(angle), 0.0, cos(angle)) * width
        var tip := base + Vector3(cos(angle + 0.9) * 0.18, height * (0.78 + float(index % 3) * 0.11), sin(angle + 0.9) * 0.18)
        _quad(tool, base - side, base + side, tip + side * 0.1, tip - side * 0.1, Color.WHITE)
    if count == 7:
        for index: int in range(3):
            var angle: float = float(index) * TAU / 3.0 + 0.35
            var base := Vector3(cos(angle) * 0.13, 0.0, sin(angle) * 0.13)
            var top := base + Vector3(cos(angle) * 0.1, height + 0.18, sin(angle) * 0.1)
            _cylinder(tool, base, top, 0.025, Color(0.49, 0.47, 0.24), 5)
            _cylinder(tool, top - Vector3(0.0, 0.13, 0.0), top + Vector3(0.0, 0.13, 0.0), 0.065, Color(0.48, 0.27, 0.13), 7)
    tool.generate_normals()
    return tool.commit()

func make_lily_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments: int = 16
    var rings: int = 4
    var start_angle: float = 0.48
    var angle_span: float = TAU - start_angle * 2.0
    for ring: int in range(rings):
        var inner_radius: float = float(ring) / float(rings) * 0.5
        var outer_radius: float = float(ring + 1) / float(rings) * 0.5
        for segment: int in range(segments):
            var a0: float = start_angle + angle_span * float(segment) / float(segments)
            var a1: float = start_angle + angle_span * float(segment + 1) / float(segments)
            var inner0 := _lily_vertex(inner_radius, a0)
            var inner1 := _lily_vertex(inner_radius, a1)
            var outer0 := _lily_vertex(outer_radius, a0)
            var outer1 := _lily_vertex(outer_radius, a1)
            var shade := Color(0.16, 0.39, 0.16).lerp(Color(0.31, 0.53, 0.20), float((segment + ring) % 4) / 3.0)
            _triangle_color(tool, inner0, outer1, outer0, shade)
            _triangle_color(tool, inner0, inner1, outer1, shade.lightened(0.035))
    for index: int in range(7):
        var angle: float = start_angle + 0.12 + (angle_span - 0.24) * float(index) / 6.0
        var end := _lily_vertex(0.43, angle)
        var side := Vector3(-sin(angle), 0.0, cos(angle)) * 0.008
        var center := Vector3(0.0, 0.018, 0.0)
        _quad(tool, center - side, center + side, end + side * 0.35, end - side * 0.35, Color(0.48, 0.64, 0.29))
    tool.generate_normals()
    return tool.commit()

func _lily_vertex(radius: float, angle: float) -> Vector3:
    var height: float = 0.012 + sin(angle * 3.0) * radius * 0.008
    return Vector3(cos(angle) * radius, height, sin(angle) * radius)

func make_lotus_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(9):
        var angle: float = TAU * float(index) / 9.0
        var direction := Vector3(cos(angle), 0.0, sin(angle))
        var side := Vector3(-sin(angle), 0.0, cos(angle)) * 0.065
        var base := direction * 0.035 + Vector3(0.0, 0.035, 0.0)
        var tip := direction * 0.25 + Vector3(0.0, 0.14, 0.0)
        _quad(tool, base - side, base + side, tip + side * 0.18, tip - side * 0.18, Color(0.91, 0.39, 0.57))
    for index: int in range(9):
        var a0: float = TAU * float(index) / 9.0
        var a1: float = TAU * float(index + 1) / 9.0
        var center := Vector3(0.0, 0.19, 0.0)
        var first := Vector3(cos(a1) * 0.095, 0.13, sin(a1) * 0.095)
        var second := Vector3(cos(a0) * 0.095, 0.13, sin(a0) * 0.095)
        _triangle_color(tool, center, first, second, Color(0.96, 0.72, 0.30))
    tool.generate_normals()
    return tool.commit()

func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
    for vertex: Vector3 in [a, b, c, a, c, d]:
        tool.set_color(color)
        tool.add_vertex(vertex)

func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
    for vertex: Vector3 in [a, b, c]:
        tool.add_vertex(vertex)

func _triangle_color(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
    for vertex: Vector3 in [a, b, c]:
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
