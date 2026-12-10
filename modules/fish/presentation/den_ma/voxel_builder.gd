extends Node3D
class_name DenMaVoxelBuilder

const VOXEL: float = 0.25
const PALETTE: Array[Color] = [
    Color("#5A4A32"), Color("#33281C"), Color("#6B7A35"), Color("#B59A6A"),
    Color("#D8D0BC"), Color("#3A1F2B"), Color("#8A5538"), Color("#FF9A2E")
]
var _buckets: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _init() -> void:
    _rng.seed = 440302

func add_voxel(kind: int, position: Vector3, scale: Vector3 = Vector3.ONE) -> void:
    _add_instance(kind, position, scale, false)

func add_stud(position: Vector3, scale: float = 1.0) -> void:
    _add_instance(8, position, Vector3.ONE * scale, true)

func _add_instance(kind: int, position: Vector3, scale: Vector3, stud: bool) -> void:
    if not _buckets.has(kind):
        _buckets[kind] = {"transforms": [], "colors": [], "stud": stud}
    var entry: Dictionary = _buckets[kind]
    entry["transforms"].append(Transform3D(Basis.from_scale(scale), position))
    var shade: float = _rng.randf_range(0.92, 1.08)
    var tint: Color = PALETTE[kind] if kind < PALETTE.size() else Color("#C5A85C")
    tint = Color(clampf(tint.r * shade, 0.0, 1.0), clampf(tint.g * shade, 0.0, 1.0), clampf(tint.b * shade, 0.0, 1.0), 1.0)
    entry["colors"].append(tint)

func finish() -> void:
    for raw_kind in _buckets.keys():
        var entry: Dictionary = _buckets[int(raw_kind)]
        var transforms: Array = entry["transforms"]
        var colors: Array = entry["colors"]
        var multi := MultiMesh.new()
        multi.transform_format = MultiMesh.TRANSFORM_3D
        multi.use_colors = true
        multi.mesh = _make_mesh(bool(entry["stud"]))
        multi.instance_count = transforms.size()
        for i in range(transforms.size()):
            multi.set_instance_transform(i, transforms[i])
            multi.set_instance_color(i, colors[i])
        var instance := MultiMeshInstance3D.new()
        instance.multimesh = multi
        add_child(instance)

func _make_mesh(stud: bool) -> Mesh:
    if stud:
        var sphere := SphereMesh.new()
        sphere.radius = 0.13
        sphere.height = 0.12
        sphere.radial_segments = 8
        sphere.rings = 4
        sphere.material = _material()
        return sphere
    var box := BoxMesh.new()
    box.size = Vector3.ONE * VOXEL
    box.material = _material()
    return box

func _material() -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color.WHITE
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.92
    return material
