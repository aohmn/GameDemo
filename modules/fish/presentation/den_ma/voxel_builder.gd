extends Node3D
class_name DenMaVoxelBuilder

const VOXEL: float = 0.25
const PALETTE: Array[Color] = [
    Color("#172D49"), Color("#214B66"), Color("#167B7D"), Color("#2AA6A0"),
    Color("#E5D9B8"), Color("#210F1B"), Color("#07545C"), Color("#35F3E8")
]
var _buckets: Dictionary = {}

func add_voxel(kind: int, position: Vector3, size: Vector3 = Vector3(0.25, 0.25, 0.25)) -> void:
    _add_instance(kind, position, size, false)

func add_stud(position: Vector3, kind: int) -> void:
    _add_instance(100 + kind, position, Vector3.ONE, true)

func _add_instance(kind: int, position: Vector3, size: Vector3, stud: bool) -> void:
    if not _buckets.has(kind):
        _buckets[kind] = {"transforms": [], "colors": [], "stud": stud}
    var entry: Dictionary = _buckets[kind]
    var instance_scale: Vector3 = Vector3.ONE if stud else size / VOXEL
    entry["transforms"].append(Transform3D(Basis.from_scale(instance_scale), position))
    var palette_index: int = kind - 100 if stud else kind
    var tint: Color = PALETTE[palette_index] if palette_index < PALETTE.size() else Color.WHITE
    var cell_x: int = roundi(position.x / VOXEL)
    var cell_z: int = roundi(position.z / VOXEL)
    var variation: int = posmod(abs(cell_x * 7385609 + cell_z * 1934966 + palette_index * 834927), 17)
    var shade: float = 0.94 + float(variation) / 120.0
    tint = Color(tint.r * shade, tint.g * shade, tint.b * shade, 1.0)
    entry["colors"].append(tint)

func finish() -> void:
    for raw_kind in _buckets.keys():
        var entry: Dictionary = _buckets[int(raw_kind)]
        var transforms: Array = entry["transforms"]
        var colors: Array = entry["colors"]
        var multi := MultiMesh.new()
        multi.transform_format = MultiMesh.TRANSFORM_3D
        multi.use_colors = true
        multi.mesh = _make_mesh(bool(entry["stud"]), int(raw_kind))
        multi.instance_count = transforms.size()
        for i in range(transforms.size()):
            multi.set_instance_transform(i, transforms[i])
            multi.set_instance_color(i, colors[i])
        var instance := MultiMeshInstance3D.new()
        instance.multimesh = multi
        add_child(instance)

func _make_mesh(stud: bool, kind: int) -> Mesh:
    if stud:
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.07
        cylinder.bottom_radius = 0.07
        cylinder.height = 0.05
        cylinder.radial_segments = 10
        cylinder.material = _material()
        return cylinder
    var box := BoxMesh.new()
    box.size = Vector3.ONE * VOXEL
    box.material = _material(kind)
    return box

func _material(kind: int = 0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color.WHITE
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.82
    if kind == 7:
        material.emission_enabled = true
        material.emission = Color("#35F3E8")
        material.emission_energy_multiplier = 1.6
    return material
