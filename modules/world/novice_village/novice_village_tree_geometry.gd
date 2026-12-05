class_name NoviceVillageTreeGeometry
extends RefCounted

const VARIANT_COUNT: int = 4
const RADIAL_SEGMENTS: int = 8
const BRANCH_SEEDS: Array[Array] = [
	[143, 811, 2901, 61], [277, 941, 3023, 79],
	[389, 1061, 3187, 97], [503, 1187, 3301, 113]
]
const TREE_HEIGHTS: Array[float] = [5.2, 5.0, 5.8, 5.1]
const LEAF_COLORS: Array[Color] = [
	Color(0.22, 0.43, 0.16), Color(0.38, 0.58, 0.27),
	Color(0.12, 0.31, 0.16), Color(0.78, 0.31, 0.48)
]

func trunk_mesh(variant: int, far: bool, cache: Dictionary) -> ArrayMesh:
	var key := StringName("tree_bark_%d_%s" % [variant, str(far)])
	if cache.has(key):
		return cache[key] as ArrayMesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var height: float = TREE_HEIGHTS[variant]
	var trunk_rng := RandomNumberGenerator.new()
	trunk_rng.seed = BRANCH_SEEDS[variant][0]
	var bend := Vector3(trunk_rng.randf_range(-0.18, 0.18), 0.0, trunk_rng.randf_range(-0.18, 0.18))
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	var rings: int = 4 if far else 7
	for index: int in range(rings):
		var t: float = float(index) / float(rings - 1)
		points.append(Vector3(bend.x * t * t, height * t, bend.z * t * t))
		var radius: float = lerpf(0.31, 0.075, t)
		if t < 0.4:
			radius *= lerpf(1.8, 1.0, t / 0.4)
		radii.append(radius)
	_append_tube(surface, points, radii, RADIAL_SEGMENTS)
	var branch_rng := RandomNumberGenerator.new()
	branch_rng.seed = BRANCH_SEEDS[variant][1]
	var leaf_rng := RandomNumberGenerator.new()
	leaf_rng.seed = BRANCH_SEEDS[variant][2]
	var color_rng := RandomNumberGenerator.new()
	color_rng.seed = BRANCH_SEEDS[variant][3]
	var leaf_tips: Array[Vector3] = []
	var branch_count: int = 3 if variant == 2 else 4
	var levels: int = 1 if far else 3
	for index: int in range(branch_count):
		var angle: float = TAU * float(index) / float(branch_count) + branch_rng.randf_range(-0.3, 0.3)
		var t: float = lerpf(0.36, 0.78, float(index) / float(maxi(branch_count - 1, 1)))
		var start := Vector3(bend.x * t * t, height * t, bend.z * t * t)
		var spread: float = 0.45 if variant == 2 else 0.78
		var direction := Vector3(cos(angle) * spread, 0.82, sin(angle) * spread).normalized()
		_grow_branch(surface, start, direction, height * 0.34, 0.105, 1, levels, variant, branch_rng, leaf_tips, far)
	for tip: Vector3 in leaf_tips:
		_add_leaf_cluster(surface, tip, variant, leaf_rng, color_rng, 4 if far else 10)
	surface.generate_normals()
	var mesh := surface.commit() as ArrayMesh
	cache[key] = mesh
	return mesh

func leaf_mesh(variant: int, far: bool, cache: Dictionary) -> ArrayMesh:
	var key := StringName("tree_leaves_%d_%s" % [variant, str(far)])
	if cache.has(key):
		return cache[key] as ArrayMesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var branch_rng := RandomNumberGenerator.new()
	branch_rng.seed = BRANCH_SEEDS[variant][1]
	var leaf_rng := RandomNumberGenerator.new()
	leaf_rng.seed = BRANCH_SEEDS[variant][2]
	var color_rng := RandomNumberGenerator.new()
	color_rng.seed = BRANCH_SEEDS[variant][3]
	var tips: Array[Vector3] = []
	var dummy := SurfaceTool.new()
	dummy.begin(Mesh.PRIMITIVE_TRIANGLES)
	var height: float = TREE_HEIGHTS[variant]
	var count: int = 3 if variant == 2 else 4
	for index: int in range(count):
		var angle: float = TAU * float(index) / float(count)
		var t: float = 0.42 + float(index) * 0.1
		var start := Vector3(cos(angle) * 0.18, height * t, sin(angle) * 0.18)
		var direction := Vector3(cos(angle) * 0.65, 0.8, sin(angle) * 0.65).normalized()
		_collect_tips(start, direction, height * 0.34, 1, 1 if far else 3, variant, branch_rng, tips)
	for tip: Vector3 in tips:
		_add_leaf_cluster(surface, tip, variant, leaf_rng, color_rng, 4 if far else 10)
	var mesh := surface.commit() as ArrayMesh
	cache[key] = mesh
	return mesh

func _grow_branch(surface: SurfaceTool, start: Vector3, direction: Vector3, length: float, radius: float, level: int, max_levels: int, variant: int, rng: RandomNumberGenerator, tips: Array[Vector3], far: bool) -> void:
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	var bend := Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.025, 0.08), rng.randf_range(-0.12, 0.12)) * length
	var segments: int = 2 if far else 4
	for index: int in range(segments + 1):
		var t: float = float(index) / float(segments)
		points.append(start + direction * length * t + bend * t * t)
		radii.append(radius * lerpf(1.0, 0.22, t))
	_append_tube(surface, points, radii, RADIAL_SEGMENTS)
	var finish: Vector3 = points.back()
	if level >= max_levels:
		tips.append(finish)
		return
	var child_count: int = 2
	for child: int in range(child_count):
		var angle: float = rng.randf_range(0.52, 1.05)
		var around: float = TAU * float(child) / float(child_count) + rng.randf_range(-0.5, 0.5)
		var side := Vector3(cos(around), 0.0, sin(around))
		var child_direction := (direction * cos(angle) + side * sin(angle)).normalized()
		if variant == 1:
			child_direction.y -= 0.24 * float(level)
		elif variant == 2:
			child_direction.y = maxf(child_direction.y, 0.82)
		_grow_branch(surface, finish, child_direction.normalized(), length * 0.67, radius * 0.62, level + 1, max_levels, variant, rng, tips, far)

func _collect_tips(start: Vector3, direction: Vector3, length: float, level: int, max_levels: int, variant: int, rng: RandomNumberGenerator, tips: Array[Vector3]) -> void:
	var bend := Vector3(rng.randf_range(-0.1, 0.1), 0.0, rng.randf_range(-0.1, 0.1)) * length
	var finish: Vector3 = start + direction * length + bend
	if level >= max_levels:
		tips.append(finish)
		return
	for child: int in range(2):
		var angle: float = TAU * float(child) * 0.5 + rng.randf_range(-0.5, 0.5)
		var side := Vector3(cos(angle), 0.0, sin(angle))
		var next_direction := (direction * 0.78 + side * 0.62).normalized()
		if variant == 1:
			next_direction.y -= 0.18
		_collect_tips(finish, next_direction.normalized(), length * 0.67, level + 1, max_levels, variant, rng, tips)

func _append_tube(surface: SurfaceTool, points: Array[Vector3], radii: Array[float], sides: int) -> void:
	var base_index: int = surface.get_vertex_count()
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
	for ring: int in range(points.size() - 1):
		for side: int in range(sides):
			var a: int = base_index + ring * sides + side
			var b: int = base_index + ring * sides + (side + 1) % sides
			var c: int = base_index + (ring + 1) * sides + side
			var d: int = base_index + (ring + 1) * sides + (side + 1) % sides
			surface.add_index(a)
			surface.add_index(c)
			surface.add_index(b)
			surface.add_index(b)
			surface.add_index(c)
			surface.add_index(d)

func _add_leaf_cluster(surface: SurfaceTool, center: Vector3, variant: int, leaf_rng: RandomNumberGenerator, color_rng: RandomNumberGenerator, count: int) -> void:
	for index: int in range(count):
		var direction := Vector3(leaf_rng.randf_range(-1.0, 1.0), leaf_rng.randf_range(-0.5, 0.9), leaf_rng.randf_range(-1.0, 1.0)).normalized()
		var length: float = leaf_rng.randf_range(0.25, 0.4)
		var width: float = length * 0.34
		var side := direction.cross(Vector3.UP).normalized()
		if side.length_squared() < 0.01:
			side = Vector3.RIGHT
		var mid := center + direction * length * 0.5 + Vector3.UP * 0.035
		var tip := center + direction * length
		var base := center - direction * length * 0.5
		var tint: Color = LEAF_COLORS[variant].lerp(Color.WHITE, color_rng.randf_range(0.0, 0.18))
		var normal := (center - Vector3(0.0, 2.5, 0.0)).normalized()
		_add_leaf_vertex(surface, base, Vector2(0.5, 0.0), normal, tint)
		_add_leaf_vertex(surface, mid - side * width, Vector2(0.0, 0.5), normal, tint)
		_add_leaf_vertex(surface, tip, Vector2(0.5, 1.0), normal, tint)
		_add_leaf_vertex(surface, mid + side * width, Vector2(1.0, 0.5), normal, tint)
		var base_index: int = surface.get_vertex_count() - 4
		surface.add_index(base_index)
		surface.add_index(base_index + 1)
		surface.add_index(base_index + 2)
		surface.add_index(base_index)
		surface.add_index(base_index + 2)
		surface.add_index(base_index + 3)

func _add_leaf_vertex(surface: SurfaceTool, point: Vector3, uv: Vector2, normal: Vector3, tint: Color) -> void:
	surface.set_uv(uv)
	surface.set_normal(normal)
	surface.set_color(tint)
	surface.add_vertex(point)
