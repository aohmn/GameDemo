class_name NoviceVillageTreeLeaves
extends RefCounted

const NEAR_LEAF_CARDS_PER_TIP: int = 40
const NEAR_MID_BRANCH_CARDS: int = 16
const FAR_LEAF_CARDS_PER_TIP: int = 4
const LEAF_LENGTH_MIN: float = 0.25
const LEAF_LENGTH_MAX: float = 0.4
const LEAF_WIDTH_RATIO: float = 0.34

const LEAF_COLORS: Array[Color] = [
    Color(0.28, 0.54, 0.18), Color(0.42, 0.65, 0.30),
    Color(0.20, 0.43, 0.18), Color(0.86, 0.42, 0.56)
]

var _vertex_count: int = 0

func build(tips: Array[Vector3], variant: int, far: bool, seeds: PackedInt32Array) -> ArrayMesh:
    _vertex_count = 0
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var leaf_rng := RandomNumberGenerator.new()
    leaf_rng.seed = int(seeds[2])
    var color_rng := RandomNumberGenerator.new()
    color_rng.seed = int(seeds[3])
    var crown_center := Vector3.ZERO
    for tip: Vector3 in tips:
        crown_center += tip
    if not tips.is_empty():
        crown_center /= float(tips.size())
    for tip: Vector3 in tips:
        var card_count: int = FAR_LEAF_CARDS_PER_TIP if far else NEAR_LEAF_CARDS_PER_TIP
        _add_cluster(surface, tip, crown_center, variant, leaf_rng, color_rng, card_count)
        if not far:
            var mid_branch_center := tip.lerp(crown_center, 0.45)
            _add_cluster(surface, mid_branch_center, crown_center, variant, leaf_rng, color_rng, NEAR_MID_BRANCH_CARDS)
    return surface.commit() as ArrayMesh

func _add_cluster(
    surface: SurfaceTool,
    center: Vector3,
    crown_center: Vector3,
    variant: int,
    leaf_rng: RandomNumberGenerator,
    color_rng: RandomNumberGenerator,
    count: int
) -> void:
    for index: int in range(count):
        var direction := Vector3(leaf_rng.randf_range(-1.0, 1.0), leaf_rng.randf_range(-0.5, 0.9), leaf_rng.randf_range(-1.0, 1.0)).normalized()
        var length: float = leaf_rng.randf_range(LEAF_LENGTH_MIN, LEAF_LENGTH_MAX)
        var width: float = length * LEAF_WIDTH_RATIO
        var side := direction.cross(Vector3.UP).normalized()
        if side.length_squared() < 0.01:
            side = Vector3.RIGHT
        var mid := center + direction * length * 0.5 + Vector3.UP * 0.035
        var tip := center + direction * length
        var base := center - direction * length * 0.5
        var tint: Color = LEAF_COLORS[variant].lerp(Color.WHITE, color_rng.randf_range(0.0, 0.18))
        var normal := (mid - crown_center).normalized()
        if normal.length_squared() < 0.001:
            normal = direction
        var first: int = _vertex_count
        _add_vertex(surface, base, Vector2(0.5, 0.0), normal, tint)
        _add_vertex(surface, mid - side * width, Vector2(0.0, 0.5), normal, tint)
        _add_vertex(surface, tip, Vector2(0.5, 1.0), normal, tint)
        _add_vertex(surface, mid + side * width, Vector2(1.0, 0.5), normal, tint)
        _vertex_count += 4
        assert(first >= 0 and first + 3 < _vertex_count)
        surface.add_index(first)
        surface.add_index(first + 1)
        surface.add_index(first + 2)
        surface.add_index(first)
        surface.add_index(first + 2)
        surface.add_index(first + 3)

func _add_vertex(surface: SurfaceTool, point: Vector3, uv: Vector2, normal: Vector3, tint: Color) -> void:
    surface.set_uv(uv)
    surface.set_normal(normal)
    surface.set_color(tint)
    surface.add_vertex(point)
