extends RefCounted
class_name DenMaBody

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")
const STEP: float = Builder.VOXEL
const RADIUS_X: float = 5.5
const RADIUS_Y: float = 2.5
const RADIUS_Z: float = 3.75

static func build(parent: Node3D) -> Node3D:
    var builder = Builder.new()
    builder.name = "LivingReefDome"
    parent.add_child(builder)
    var noise := FastNoiseLite.new()
    noise.seed = 4403
    noise.frequency = 0.24
    noise.fractal_octaves = 4
    for ix in range(-22, 23):
        for iy in range(-10, 11):
            for iz in range(-15, 16):
                var x: float = float(ix) * STEP
                var y: float = float(iy) * STEP
                var z: float = float(iz) * STEP
                var edge: float = _field(x, y, z, noise)
                if edge > 1.0 or not _is_surface(x, y, z, noise):
                    continue
                if _is_face_cavity(x, y, z):
                    continue
                var kind: int = _surface_kind(y, edge, ix, iz)
                var pos := Vector3(x, y, z)
                builder.add_voxel(kind, pos)
                if _top_exposed(x, y, z, noise):
                    builder.add_stud(pos + Vector3.UP * 0.15, kind)
    _add_moss(builder, noise)
    builder.finish()
    return builder

static func _field(x: float, y: float, z: float, noise: FastNoiseLite) -> float:
    var ellipsoid: float = (x * x / 30.25) + (y * y / 6.25) + (z * z / 14.0625)
    return ellipsoid + noise.get_noise_3d(x * 0.55, y * 0.7, z * 0.55) * 0.075

static func _is_surface(x: float, y: float, z: float, noise: FastNoiseLite) -> bool:
    return (_field(x + STEP, y, z, noise) > 1.0 or _field(x - STEP, y, z, noise) > 1.0
        or _field(x, y + STEP, z, noise) > 1.0 or _field(x, y - STEP, z, noise) > 1.0
        or _field(x, y, z + STEP, noise) > 1.0 or _field(x, y, z - STEP, noise) > 1.0)

static func _top_exposed(x: float, y: float, z: float, noise: FastNoiseLite) -> bool:
    return y > -0.25 and _field(x, y + STEP, z, noise) > 1.0

static func _is_face_cavity(x: float, y: float, z: float) -> bool:
    return x > 4.35 and y > -1.05 and y < 1.05 and absf(z) < 2.55

static func _surface_kind(y: float, edge: float, x: int, z: int) -> int:
    if y < -1.65:
        return 3 if (x + z) % 3 == 0 else 1
    if edge > 0.94 and (x * 3 + z) % 5 == 0:
        return 2
    if y > 1.35 and (x + z) % 7 == 0:
        return 6
    return 0

static func _add_moss(builder: Node3D, noise: FastNoiseLite) -> void:
    for ix in range(-18, 19, 3):
        for iz in range(-10, 11, 3):
            var x: float = float(ix) * STEP
            var z: float = float(iz) * STEP
            var n: float = noise.get_noise_2d(float(ix) + 71.0, float(iz) - 31.0)
            if n <= 0.25:
                continue
            var dome: float = 1.0 - x * x / 30.25 - z * z / 14.0625
            if dome < 0.08:
                continue
            var y: float = RADIUS_Y * sqrt(dome) + 0.08
            var moss_pos := Vector3(x, y, z)
            builder.add_voxel(2, moss_pos, Vector3(0.28, 0.09, 0.28))
            builder.add_stud(moss_pos + Vector3.UP * 0.075, 2)
