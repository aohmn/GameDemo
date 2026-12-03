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
        for index: int in range(2):
            var angle: float = float(index) * PI + 0.55
            var base := Vector3(cos(angle) * 0.13, 0.0, sin(angle) * 0.13)
            var top := base + Vector3(cos(angle) * 0.1, height + 0.18, sin(angle) * 0.1)
            _cylinder(tool, base, top, 0.025, Color(0.58, 0.55, 0.29), 5)
            _cylinder(tool, top - Vector3(0.0, 0.13, 0.0), top + Vector3(0.0, 0.13, 0.0), 0.065, Color(0.43, 0.23, 0.12), 7)
    tool.generate_normals()
    return tool.commit()

func make_lily_mesh() -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for index: int in range(12):
        var a0: float = 0.42 + (TAU - 0.84) * float(index) / 12.0
        var a1: float = 0.42 + (TAU - 0.84) * float(index + 1) / 12.0
        _triangle(tool, Vector3.ZERO, Vector3(cos(a1) * 0.5, 0.0, sin(a1) * 0.5), Vector3(cos(a0) * 0.5, 0.0, sin(a0) * 0.5))
    tool.generate_normals()
    return tool.commit()

func make_lotus_mesh() -> ArrayMesh:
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
        var center := Vector3(0.0, 0.18, 0.0)
        var first := Vector3(cos(a1) * 0.09, 0.12, sin(a1) * 0.09)
        var second := Vector3(cos(a0) * 0.09, 0.12, sin(a0) * 0.09)
        _triangle_color(tool, center, first, second, Color(0.96, 0.75, 0.31))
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
