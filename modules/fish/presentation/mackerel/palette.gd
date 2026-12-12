class_name MackerelPalette

const VOXEL: float = 0.08
const BACK: Color = Color("#1F5C6B")
const FLANK: Color = Color("#9FC3CC")
const BELLY: Color = Color("#E8EEF0")
const STRIPE: Color = Color("#0C2630")
const FIN: Color = Color("#17414D")
const EYE_GOLD: Color = Color("#E8C45A")
const EYE_PUPIL: Color = Color("#0A0A0A")
const GILL_EDGE: Color = Color("#B5D4DC")

static var _shared_material: StandardMaterial3D

static func get_material() -> StandardMaterial3D:
    if _shared_material == null:
        _shared_material = StandardMaterial3D.new()
        _shared_material.vertex_color_use_as_albedo = true
        _shared_material.roughness = 0.65
    return _shared_material

static func bake_voxels(voxels: Dictionary, origin: Vector3) -> ArrayMesh:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var dirs: Array[Vector3i] = [
        Vector3i(1, 0, 0), Vector3i(-1, 0, 0),
        Vector3i(0, 1, 0), Vector3i(0, -1, 0),
        Vector3i(0, 0, 1), Vector3i(0, 0, -1)
    ]
    var face_verts: Array[Array] = [
        [Vector3(0.5, -0.5, -0.5), Vector3(0.5, 0.5, -0.5), Vector3(0.5, 0.5, 0.5), Vector3(0.5, -0.5, 0.5)],
        [Vector3(-0.5, -0.5, 0.5), Vector3(-0.5, 0.5, 0.5), Vector3(-0.5, 0.5, -0.5), Vector3(-0.5, -0.5, -0.5)],
        [Vector3(-0.5, 0.5, -0.5), Vector3(-0.5, 0.5, 0.5), Vector3(0.5, 0.5, 0.5), Vector3(0.5, 0.5, -0.5)],
        [Vector3(-0.5, -0.5, 0.5), Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(0.5, -0.5, 0.5)],
        [Vector3(-0.5, -0.5, 0.5), Vector3(0.5, -0.5, 0.5), Vector3(0.5, 0.5, 0.5), Vector3(-0.5, 0.5, 0.5)],
        [Vector3(0.5, -0.5, -0.5), Vector3(-0.5, -0.5, -0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5)]
    ]
    for cell_var in voxels.keys():
        var cell: Vector3i = cell_var
        var color: Color = voxels[cell]
        var center: Vector3 = Vector3(cell) * VOXEL - origin
        for d_idx in range(6):
            var dir: Vector3i = dirs[d_idx]
            if voxels.has(cell + dir):
                continue
            var normal: Vector3 = Vector3(dir)
            var quad: Array = face_verts[d_idx]
            st.set_normal(normal)
            st.set_color(color)
            for idx in [0, 1, 2, 0, 2, 3]:
                st.add_vertex(center + (quad[idx] as Vector3) * VOXEL)
    var mesh: ArrayMesh = st.commit()
    mesh.surface_set_material(0, get_material())
    return mesh
