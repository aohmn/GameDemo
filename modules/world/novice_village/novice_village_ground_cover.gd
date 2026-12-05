class_name NoviceVillageGroundCover
extends RefCounted

const INSTANCE_COUNT: int = 760
const TRIANGLES_PER_INSTANCE: int = 15
const HILLS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_terrain_hills.gd")
const MAX_PLAYABLE_RADIUS: float = 36.0
const GRASS_RULES_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_grass.gd")
const TILE_SIZE: float = 20.0
const VISIBILITY_END: float = 45.0
const VISIBILITY_MARGIN: float = 6.0

func scatter(data: MapData, root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = data.prop_seed ^ 0x4D21
	var rules: NoviceVillageGrass = GRASS_RULES_SCRIPT.new()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_cover_cluster(surface)
	surface.generate_normals()
	var mesh := surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	var tiles: Dictionary = {}
	var placed: int = 0
	var attempts: int = 0
	while placed < INSTANCE_COUNT and attempts < INSTANCE_COUNT * 12:
		attempts += 1
		var point := Vector3(
			rng.randf_range(-data.ground_size.x * 0.5 + 2.0, data.ground_size.x * 0.5 - 2.0),
			0.018,
			rng.randf_range(-data.ground_size.y * 0.5 + 2.0, data.ground_size.y * 0.5 - 2.0)
		)
		if Vector2(point.x, point.z).length() > MAX_PLAYABLE_RADIUS or HILLS_SCRIPT.is_beyond_crest(point.x, point.z) or rules._is_blocked(data, point):
			continue
		var scale_value: float = rng.randf_range(0.72, 1.28)
		var basis := Basis.IDENTITY.rotated(Vector3.UP, rng.randf_range(0.0, TAU))
		basis = basis.scaled(Vector3.ONE * scale_value)
		var tile_key := Vector2i(floori(point.x / TILE_SIZE), floori(point.z / TILE_SIZE))
		if not tiles.has(tile_key):
			tiles[tile_key] = []
		(tiles[tile_key] as Array).append(Transform3D(basis, point))
		placed += 1
	if placed == 0:
		return
	for tile_key: Vector2i in tiles.keys():
		var transforms: Array = tiles[tile_key] as Array
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = transforms.size()
		var bounds := AABB()
		for index: int in range(transforms.size()):
			var xform: Transform3D = transforms[index]
			multi.set_instance_transform(index, xform)
			var box := AABB(xform.origin - Vector3(0.4, 0.1, 0.4), Vector3(0.8, 0.4, 0.8))
			bounds = box if index == 0 else bounds.merge(box)
		multi.custom_aabb = bounds
		var instance := MultiMeshInstance3D.new()
		instance.name = "SoilGroundCover_%d_%d" % [tile_key.x, tile_key.y]
		instance.multimesh = multi
		instance.material_override = material
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.visibility_range_end = VISIBILITY_END
		instance.visibility_range_end_margin = VISIBILITY_MARGIN
		instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		root.add_child(instance)

func _add_cover_cluster(surface: SurfaceTool) -> void:
	var top := Vector3(0.0, 0.11, 0.0)
	var east := Vector3(0.10, 0.025, 0.0)
	var west := Vector3(-0.10, 0.025, 0.0)
	var north := Vector3(0.0, 0.025, 0.10)
	var south := Vector3(0.0, 0.025, -0.10)
	var bottom := Vector3(0.0, 0.018, 0.0)
	var stone := Color(0.43, 0.38, 0.29)
	_triangle(surface, top, north, east, stone)
	_triangle(surface, top, west, north, stone.lightened(0.08))
	_triangle(surface, top, south, west, stone)
	_triangle(surface, top, east, south, stone.darkened(0.08))
	_triangle(surface, bottom, east, north, stone.darkened(0.16))
	_triangle(surface, bottom, north, west, stone.darkened(0.12))
	_triangle(surface, bottom, west, south, stone.darkened(0.16))
	_triangle(surface, bottom, south, east, stone.darkened(0.12))
	_quad(
		surface,
		Vector3(-0.24, 0.025, -0.12),
		Vector3(-0.08, 0.025, -0.18),
		Vector3(-0.03, 0.025, -0.03),
		Vector3(-0.19, 0.025, 0.01),
		Color(0.38, 0.25, 0.13)
	)
	_quad(
		surface,
		Vector3(0.10, 0.026, 0.08),
		Vector3(0.25, 0.026, 0.02),
		Vector3(0.28, 0.026, 0.16),
		Vector3(0.13, 0.026, 0.21),
		Color(0.48, 0.34, 0.17)
	)
	_blade(surface, Vector3(-0.12, 0.025, 0.13), Vector3(-0.20, 0.22, 0.17), Color(0.24, 0.39, 0.14))
	_blade(surface, Vector3(0.12, 0.025, -0.12), Vector3(0.18, 0.19, -0.19), Color(0.31, 0.43, 0.16))
	_blade(surface, Vector3(0.03, 0.025, 0.04), Vector3(0.02, 0.24, 0.13), Color(0.36, 0.48, 0.18))

func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_triangle(surface, a, c, b, color)
	_triangle(surface, a, d, c, color.darkened(0.08))

func _blade(surface: SurfaceTool, base: Vector3, tip: Vector3, color: Color) -> void:
	var side := Vector3(tip.z - base.z, 0.0, base.x - tip.x).normalized() * 0.035
	_triangle(surface, base - side, tip, base + side, color)

func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	surface.set_color(color)
	surface.add_vertex(a)
	surface.set_color(color)
	surface.add_vertex(b)
	surface.set_color(color)
	surface.add_vertex(c)
