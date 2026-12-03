class_name MapBuilderPondGeometry
extends RefCounted

func make_oval_mesh(pond: Rect2, bowl: bool) -> ArrayMesh:
    var tool := SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rings: int = 7
    var radii: Vector2 = pond.size * 0.5
    for segment: int in range(64):
        var a0: float = TAU * float(segment) / 64.0
        var a1: float = TAU * float(segment + 1) / 64.0
        var edge0 := _vertex(radii, a0, 1.0 / float(rings), bowl)
        var edge1 := _vertex(radii, a1, 1.0 / float(rings), bowl)
        var center := Vector3(0.0, 0.02 if bowl else 0.42, 0.0)
        _triangle(tool, center, edge1, edge0, pond, bowl)
        for ring: int in range(1, rings):
            var inner: float = float(ring) / float(rings)
            var outer: float = float(ring + 1) / float(rings)
            var q0 := _vertex(radii, a0, inner, bowl)
            var q1 := _vertex(radii, a1, inner, bowl)
            var r0 := _vertex(radii, a0, outer, bowl)
            var r1 := _vertex(radii, a1, outer, bowl)
            _triangle(tool, q0, q1, r1, pond, bowl)
            _triangle(tool, q0, r1, r0, pond, bowl)
    tool.generate_normals()
    return tool.commit()

func edge_wobble(angle: float) -> float:
    return 1.0 + sin(angle * 3.0 + 0.4) * 0.026 + sin(angle * 7.0 + 1.7) * 0.014 + cos(angle * 11.0 - 0.8) * 0.008

func _vertex(radii: Vector2, angle: float, radius: float, bowl: bool) -> Vector3:
    var y: float = 0.02 + 0.36 * radius * radius if bowl else 0.42
    var distance: float = radius * edge_wobble(angle)
    return Vector3(cos(angle) * radii.x * distance, y, sin(angle) * radii.y * distance)

func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, pond: Rect2, bowl: bool) -> void:
    for vertex: Vector3 in [a, b, c]:
        tool.set_uv(Vector2(vertex.x / pond.size.x + 0.5, vertex.z / pond.size.y + 0.5))
        if bowl:
            var radial: Vector2 = Vector2(vertex.x / (pond.size.x * 0.5), vertex.z / (pond.size.y * 0.5))
            var depth: float = clamp(radial.length(), 0.0, 1.0)
            var color := Color(0.20, 0.31, 0.29).lerp(Color(0.39, 0.48, 0.31), smoothstep(0.55, 1.0, depth))
            tool.set_color(color)
        tool.add_vertex(vertex)
