extends RefCounted
class_name DenMaBody

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")
const STEP: float = Builder.VOXEL

static func build(parent: Node3D) -> Node3D:
    var builder = Builder.new()
    builder.name = "StreamlinedAbyssalBody"
    parent.add_child(builder)
    var noise := FastNoiseLite.new()
    noise.seed = 7819
    noise.frequency = 0.32
    noise.fractal_octaves = 3
    for ix in range(-22, 23):
        for iy in range(-12, 13):
            for iz in range(-13, 14):
                var p := Vector3(float(ix), float(iy), float(iz)) * STEP
                if not _inside(p, noise) or not _surface(p, noise):
                    continue
                if _face_cavity(p):
                    continue
                var kind: int = _surface_kind(p, ix, iz)
                builder.add_voxel(kind, p)
                if _top(p, noise):
                    builder.add_stud(p + Vector3.UP * 0.15, kind)
    builder.finish()
    return builder

static func _radii(x: float) -> Vector2:
    var u: float = clampf(x / 5.5, -1.0, 1.0)
    var profile: float = sqrt(maxf(0.0, 1.0 - u * u))
    var head_fullness: float = 1.0 + maxf(0.0, u) * 0.18
    var tail_taper: float = 0.42 + (u + 1.0) * 0.58
    return Vector2(2.15 * profile * head_fullness, 2.65 * profile * tail_taper)

static func _inside(p: Vector3, noise: FastNoiseLite) -> bool:
    var radii: Vector2 = _radii(p.x)
    if radii.x < STEP or radii.y < STEP:
        return false
    var field: float = p.y * p.y / (radii.x * radii.x) + p.z * p.z / (radii.y * radii.y)
    var lump: float = noise.get_noise_3d(p.x * 0.8, p.y, p.z) * 0.075
    return field < 1.0 + lump

static func _surface(p: Vector3, noise: FastNoiseLite) -> bool:
    return (not _inside(p + Vector3(STEP, 0, 0), noise)
        or not _inside(p - Vector3(STEP, 0, 0), noise)
        or not _inside(p + Vector3(0, STEP, 0), noise)
        or not _inside(p - Vector3(0, STEP, 0), noise)
        or not _inside(p + Vector3(0, 0, STEP), noise)
        or not _inside(p - Vector3(0, 0, STEP), noise))

static func _face_cavity(p: Vector3) -> bool:
    return p.x > 3.75 and p.y > -0.95 and p.y < 1.35 and absf(p.z) < 1.85

static func _top(p: Vector3, noise: FastNoiseLite) -> bool:
    return p.y > 0.2 and not _inside(p + Vector3.UP * STEP, noise)

static func _surface_kind(p: Vector3, x: int, z: int) -> int:
    if p.y < -0.9:
        return 1
    if p.y > 1.2 and (x + z) % 5 == 0:
        return 2
    if (x * 3 + z) % 11 == 0:
        return 3
    return 0
