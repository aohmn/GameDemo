class_name NoviceVillagePropsGeometry
extends RefCounted

const ROCK_VARIANT_COUNT: int = 3
const ROCK_TRIANGLES: int = 80

func rock_mesh(variant: int, meshes: Dictionary) -> ArrayMesh:
    var key := StringName("map_rock_variant_%d" % variant)
    if meshes.has(key):
        return meshes[key] as ArrayMesh
    var vertices: Array[Vector3] = _icosahedron_vertices()
    var faces: Array[Vector3i] = _icosahedron_faces()
    var refined: Array[Vector3i] = []
    for face: Vector3i in faces:
        var a: Vector3 = (vertices[face.x] + vertices[face.y]).normalized()
        var b: Vector3 = (vertices[face.y] + vertices[face.z]).normalized()
        var c: Vector3 = (vertices[face.z] + vertices[face.x]).normalized()
        var offset: int = vertices.size()
        vertices.append_array([a, b, c])
        refined.append_array([
            Vector3i(face.x, offset, offset + 2),
            Vector3i(offset, face.y, offset + 1),
            Vector3i(offset + 2, offset + 1, face.z),
            Vector3i(offset, offset + 1, offset + 2)
        ])
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    for face: Vector3i in refined:
        var a := _displace_rock(vertices[face.x], variant)
        var b := _displace_rock(vertices[face.y], variant)
        var c := _displace_rock(vertices[face.z], variant)
        var normal := (b - a).cross(c - a).normalized()
        if normal.dot((a + b + c) / 3.0) < 0.0:
            var swap := b
            b = c
            c = swap
            normal = -normal
        var moss: float = smoothstep(0.22, 0.86, normal.y) * 0.52
        var tint := Color(0.69, 0.64, 0.55).lerp(Color(0.39, 0.49, 0.29), moss)
        _add_triangle(surface, a, b, c, tint)
    surface.generate_normals()
    var mesh := surface.commit() as ArrayMesh
    meshes[key] = mesh
    return mesh

func _displace_rock(point: Vector3, variant: int) -> Vector3:
    var noise: float = sin(point.x * 5.1 + point.y * 3.7 + float(variant) * 1.9) * cos(point.z * 4.6 - point.y * 2.8 + float(variant) * 2.3)
    return point.normalized() * (1.0 + noise * (0.09 + float(variant) * 0.018))

func _icosahedron_vertices() -> Array[Vector3]:
    var t: float = (1.0 + sqrt(5.0)) * 0.5
    var values: Array[Vector3] = [
        Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
        Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
        Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)
    ]
    for index: int in range(values.size()):
        values[index] = values[index].normalized()
    return values

func _icosahedron_faces() -> Array[Vector3i]:
    var faces: Array[Vector3i] = [
        Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10),
        Vector3i(0, 10, 11), Vector3i(1, 5, 9), Vector3i(5, 11, 4), Vector3i(11, 10, 2),
        Vector3i(10, 7, 6), Vector3i(7, 1, 8), Vector3i(3, 9, 4), Vector3i(3, 4, 2),
        Vector3i(3, 2, 6), Vector3i(3, 6, 8), Vector3i(3, 8, 9), Vector3i(4, 9, 5),
        Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1)
    ]
    return faces

func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
    var normal := (b - a).cross(c - a)
    if normal.dot(a + b + c) < 0.0:
        var swap := b
        b = c
        c = swap
    surface.set_color(tint)
    surface.add_vertex(a)
    surface.set_color(tint)
    surface.add_vertex(b)
    surface.set_color(tint)
    surface.add_vertex(c)
