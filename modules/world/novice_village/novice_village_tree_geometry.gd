class_name NoviceVillageTreeGeometry
extends RefCounted

const LEAVES_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_tree_leaves.gd")
const VARIANT_WILLOW: int = 1
const VARIANT_CYPRESS: int = 2
const RADIAL_SEGMENTS: int = 8
const VARIANT_BRANCH_COUNTS: Array[int] = [4, 4, 3, 4]
const NEAR_BRANCH_LEVELS: int = 3
const FAR_BRANCH_LEVELS: int = 1
const NEAR_BRANCH_SEGMENTS: int = 3
const FAR_BRANCH_SEGMENTS: int = 2
const BRANCH_CHILD_COUNT: int = 2
const ROOT_FLARE_HEIGHT: float = 0.4
const ROOT_FLARE_SCALE: float = 1.8
const TRUNK_BASE_RADIUS: float = 0.31
const TRUNK_TIP_RADIUS: float = 0.075
const BRANCH_BASE_RADIUS: float = 0.105
const BRANCH_ANGLE_MIN: float = 0.52
const BRANCH_ANGLE_MAX: float = 1.05
const BRANCH_SEEDS: Array = [
    [143, 811, 2901, 61], [277, 941, 3023, 79],
    [389, 1061, 3187, 97], [503, 1187, 3301, 113]
]
const TREE_HEIGHTS: Array[float] = [5.2, 5.0, 5.8, 5.1]

var _vertex_count: int = 0

func trunk_mesh(variant: int, far: bool, cache: Dictionary) -> ArrayMesh:
    var key := StringName("tree_bark_%d_%s" % [variant, str(far)])
    if cache.has(key):
        return cache[key] as ArrayMesh
    _vertex_count = 0
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var height: float = TREE_HEIGHTS[variant]
    var trunk_rng := RandomNumberGenerator.new()
    trunk_rng.seed = int(BRANCH_SEEDS[variant][0])
    var bend := Vector3(trunk_rng.randf_range(-0.18, 0.18), 0.0, trunk_rng.randf_range(-0.18, 0.18))
    var points: Array[Vector3] = []
    var radii: Array[float] = []
    var rings: int = 4 if far else 7
    for index: int in range(rings):
        var t: float = float(index) / float(rings - 1)
        points.append(Vector3(bend.x * t * t, height * t, bend.z * t * t))
        var radius: float = lerpf(TRUNK_BASE_RADIUS, TRUNK_TIP_RADIUS, t)
        if t < ROOT_FLARE_HEIGHT:
            radius *= lerpf(ROOT_FLARE_SCALE, 1.0, t / ROOT_FLARE_HEIGHT)
        radii.append(radius)
    _append_tube(surface, points, radii, RADIAL_SEGMENTS)
    var branch_rng := RandomNumberGenerator.new()
    branch_rng.seed = int(BRANCH_SEEDS[variant][1])
    var leaf_tips: Array[Vector3] = []
    var branch_count: int = VARIANT_BRANCH_COUNTS[variant]
    var levels: int = FAR_BRANCH_LEVELS if far else NEAR_BRANCH_LEVELS
    var branch_state: Dictionary = {"surface": surface, "max_levels": levels, "variant": variant,
        "rng": branch_rng, "tips": leaf_tips, "far": far}
    for index: int in range(branch_count):
        var angle: float = TAU * float(index) / float(branch_count) + branch_rng.randf_range(-0.3, 0.3)
        var t: float = lerpf(0.36, 0.78, float(index) / float(maxi(branch_count - 1, 1)))
        var start := Vector3(bend.x * t * t, height * t, bend.z * t * t)
        var spread: float = 0.45 if variant == VARIANT_CYPRESS else 0.78
        var direction := Vector3(cos(angle) * spread, 0.82, sin(angle) * spread).normalized()
        _grow_branch(branch_state, start, direction, height * 0.34, BRANCH_BASE_RADIUS, 1)
    cache[StringName("%s_tips" % key)] = leaf_tips
    surface.generate_normals()
    var mesh := surface.commit() as ArrayMesh
    cache[key] = mesh
    return mesh

func leaf_mesh(variant: int, far: bool, cache: Dictionary) -> ArrayMesh:
    var key := StringName("tree_leaves_%d_%s" % [variant, str(far)])
    if cache.has(key):
        return cache[key] as ArrayMesh
    var bark_key := StringName("tree_bark_%d_%s" % [variant, str(far)])
    if not cache.has(bark_key):
        trunk_mesh(variant, far, cache)
    var tips: Array[Vector3] = cache[StringName("%s_tips" % bark_key)]
    var leaf_builder: NoviceVillageTreeLeaves = LEAVES_SCRIPT.new()
    var mesh: ArrayMesh = leaf_builder.build(tips, variant, far, PackedInt32Array(BRANCH_SEEDS[variant]))
    cache[key] = mesh
    return mesh

func _grow_branch(state: Dictionary, start: Vector3, direction: Vector3, length: float, radius: float, level: int) -> void:
    var surface: SurfaceTool = state["surface"]
    var max_levels: int = state["max_levels"]
    var variant: int = state["variant"]
    var rng: RandomNumberGenerator = state["rng"]
    var tips: Array[Vector3] = state["tips"]
    var far: bool = state["far"]
    var points: Array[Vector3] = []
    var radii: Array[float] = []
    var bend := Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.025, 0.08), rng.randf_range(-0.12, 0.12)) * length
    var segments: int = FAR_BRANCH_SEGMENTS if far else NEAR_BRANCH_SEGMENTS
    for index: int in range(segments + 1):
        var t: float = float(index) / float(segments)
        points.append(start + direction * length * t + bend * t * t)
        radii.append(radius * lerpf(1.0, 0.22, t))
    _append_tube(surface, points, radii, RADIAL_SEGMENTS)
    var finish: Vector3 = points.back()
    if level >= max_levels:
        tips.append(finish)
        return
    var child_count: int = BRANCH_CHILD_COUNT
    for child: int in range(child_count):
        var angle: float = rng.randf_range(BRANCH_ANGLE_MIN, BRANCH_ANGLE_MAX)
        var around: float = TAU * float(child) / float(child_count) + rng.randf_range(-0.5, 0.5)
        var side := Vector3(cos(around), 0.0, sin(around))
        var child_direction := (direction * cos(angle) + side * sin(angle)).normalized()
        if variant == VARIANT_WILLOW:
            child_direction.y -= 0.45 * float(level)
        elif variant == 2:
            child_direction.y = maxf(child_direction.y, 0.82)
        _grow_branch(state, finish, child_direction.normalized(), length * 0.67, radius * 0.62, level + 1)

func _append_tube(surface: SurfaceTool, points: Array[Vector3], radii: Array[float], sides: int) -> void:
    var base_index: int = _vertex_count
    for ring: int in range(points.size()):
        var tangent: Vector3 = (points[mini(ring + 1, points.size() - 1)] - points[maxi(ring - 1, 0)]).normalized()
        var axis_x := tangent.cross(Vector3.UP).normalized()
        if axis_x.length_squared() < 0.001:
            axis_x = Vector3.RIGHT
        var axis_z := tangent.cross(axis_x).normalized()
        for side: int in range(sides):
            var angle: float = TAU * float(side) / float(sides)
            var radial := axis_x * cos(angle) + axis_z * sin(angle)
            surface.set_uv(Vector2(float(side) / float(sides), float(ring) / float(points.size() - 1)))
            surface.add_vertex(points[ring] + radial * radii[ring])
    _vertex_count += points.size() * sides
    var vertex_end: int = base_index + points.size() * sides
    assert(base_index >= 0 and vertex_end == _vertex_count)
    for ring: int in range(points.size() - 1):
        for side: int in range(sides):
            var a: int = base_index + ring * sides + side
            var b: int = base_index + ring * sides + (side + 1) % sides
            var c: int = base_index + (ring + 1) * sides + side
            var d: int = base_index + (ring + 1) * sides + (side + 1) % sides
            surface.add_index(a)
            surface.add_index(b)
            surface.add_index(c)
            surface.add_index(b)
            surface.add_index(d)
            surface.add_index(c)

