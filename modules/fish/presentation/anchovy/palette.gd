class_name AnchovyPalette
extends RefCounted
## Bảng màu bạc-xanh, kích thước voxel nhỏ và hàm bake ArrayMesh cho Cá cơm.

const VOXEL: float = 0.045
const BACK: Color = Color(0.14, 0.28, 0.48)
const STRIPE: Color = Color(0.76, 0.86, 0.94)
const BODY: Color = Color(0.56, 0.70, 0.82)
const BELLY: Color = Color(0.84, 0.89, 0.93)
const FIN: Color = Color(0.45, 0.58, 0.70)
const EYE: Color = Color(0.95, 0.92, 0.78)
const MOUTH: Color = Color(0.12, 0.16, 0.24)

const DIRS: Array[Vector3i] = [
    Vector3i(1, 0, 0), Vector3i(-1, 0, 0),
    Vector3i(0, 1, 0), Vector3i(0, -1, 0),
    Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]
const FACE_VERTS: Array = [
    [Vector3(0.5, -0.5, 0.5), Vector3(0.5, 0.5, 0.5), Vector3(0.5, 0.5, -0.5), Vector3(0.5, -0.5, -0.5)],
    [Vector3(-0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(-0.5, 0.5, 0.5), Vector3(-0.5, -0.5, 0.5)],
    [Vector3(-0.5, 0.5, 0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(0.5, 0.5, 0.5)],
    [Vector3(-0.5, -0.5, -0.5), Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(0.5, -0.5, -0.5)],
    [Vector3(-0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5), Vector3(0.5, -0.5, 0.5)],
    [Vector3(0.5, -0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(-0.5, -0.5, -0.5)],
]
const FACE_NORMALS: Array[Vector3] = [
    Vector3(1, 0, 0), Vector3(-1, 0, 0),
    Vector3(0, 1, 0), Vector3(0, -1, 0),
    Vector3(0, 0, 1), Vector3(0, 0, -1),
]


static var _material: StandardMaterial3D


static func get_material() -> StandardMaterial3D:
    if _material == null:
        _material = StandardMaterial3D.new()
        _material.vertex_color_use_as_albedo = true
        _material.metallic = 0.25
        _material.roughness = 0.55
    return _material


static func bake_voxels(voxels: Dictionary, pivot_offset: Vector3) -> ArrayMesh:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for pos in voxels.keys():
        var cell: Vector3i = pos
        var col: Color = voxels[cell]
        var center := Vector3(cell) * VOXEL - pivot_offset
        for d in range(6):
            if voxels.has(cell + DIRS[d]):
                continue
            var q: Array = FACE_VERTS[d]
            var n: Vector3 = FACE_NORMALS[d]
            for idx in [0, 1, 2, 0, 2, 3]:
                st.set_normal(n)
                st.set_color(col)
                st.add_vertex(center + q[idx] * VOXEL)
    return st.commit()
