extends RefCounted
class_name DenMaBody

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")
const SIZE_X: int = 44
const SIZE_Z: int = 30
const BOTTOM: int = -10

static func build(parent: Node3D) -> Node3D:
    var builder = Builder.new()
    builder.name = "LivingReefBody"
    parent.add_child(builder)
    var noise := FastNoiseLite.new()
    noise.seed = 4403
    noise.frequency = 0.19
    noise.fractal_octaves = 4
    for x in range(-22, 22):
        for z in range(-15, 15):
            var nx: float = float(x) / 22.0
            var nz: float = float(z) / 15.0
            var n: float = noise.get_noise_2d(float(x), float(z))
            var edge: float = sqrt(nx * nx * 0.86 + nz * nz * 1.14) + n * 0.16
            if edge > 1.04:
                continue
            var top: int = clampi(roundi(8.0 + n * 2.8 + (1.0 - edge) * 2.0), 5, 10)
            for y in range(BOTTOM, top + 1):
                builder.add_voxel(_surface_kind(y, top, n, x, z), Vector3(float(x), float(y), float(z)) * Builder.VOXEL)
            builder.add_stud(Vector3(float(x), float(top) + 0.56, float(z)) * Builder.VOXEL, 0.9)
    _add_moss(builder, noise)
    builder.finish()
    return builder

static func _surface_kind(y: int, top: int, noise: float, x: int, z: int) -> int:
    if y <= -8:
        return 3 if noise > 0.1 else 1
    if y == top:
        return 2 if noise > 0.22 and (x + z) % 4 == 0 else 0
    if y > top - 2 and noise > 0.48:
        return 2
    if y < -4 and noise < -0.25:
        return 1
    return 0

static func _add_moss(builder: Node3D, noise: FastNoiseLite) -> void:
    for x in range(-19, 20, 3):
        for z in range(-12, 13, 3):
            var n: float = noise.get_noise_2d(float(x) + 71.0, float(z) - 31.0)
            if n > 0.25:
                var moss_pos := Vector3(float(x), 2.25 + n * 0.5, float(z)) * Builder.VOXEL
                builder.add_voxel(2, moss_pos, Vector3(0.8, 0.18, 0.8))
                builder.add_stud(moss_pos + Vector3(0.0, 0.06, 0.0), 0.65)
