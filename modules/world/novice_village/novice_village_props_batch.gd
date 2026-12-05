class_name NoviceVillagePropsBatch
extends RefCounted

const RESOURCES_SCRIPT: Script = preload("res://modules/world/map_builder_props_resources.gd")
const FLOWER_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_flower_patch.gd")
const GEOMETRY_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_props_geometry.gd")
const TREES_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_trees.gd")
const HILLS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_terrain_hills.gd")
const NOVICE_PROP_COUNT: int = 70
const TREE_VARIANT_COUNT: int = 4
const ROCK_VARIANT_COUNT: int = 3
const TREE_INSTANCE_CAP: int = 60
const MAX_PLAYABLE_RADIUS: float = 36.0

const FLOWER_PALETTES: Array[Color] = [
    Color(1.0, 0.94, 0.88), Color(1.0, 0.55, 0.72),
    Color(1.0, 0.82, 0.30), Color(0.76, 0.66, 1.0)
]

var _resources: MapBuilderPropsResources
var _flowers: NoviceVillageFlowerPatch
func scatter(data: MapData, root: Node3D, meshes: Dictionary) -> void:
    _resources = RESOURCES_SCRIPT.new()
    _flowers = FLOWER_SCRIPT.new()
    var rng := RandomNumberGenerator.new()
    rng.seed = data.prop_seed
    var geometry: NoviceVillagePropsGeometry = GEOMETRY_SCRIPT.new()
    var groups: Dictionary = {}
    for key: StringName in [&"bamboo", &"lantern", &"bush", &"flower", &"stump"]:
        groups[key] = []
    var tree_entries: Array[Dictionary] = []
    for variant: int in range(ROCK_VARIANT_COUNT):
        groups[StringName("rock_%d" % variant)] = []
    var sphere := _resources.sphere(&"map_prop_low_sphere", meshes)
    var bamboo_mesh := _resources.cylinder(&"map_prop_bamboo", 2.8, 0.055, meshes)
    var lantern_mesh := _resources.box(&"map_prop_lantern", Vector3(0.36, 0.58, 0.36), meshes)
    var stump_mesh := _resources.cylinder(&"map_prop_stump", 0.7, 0.28, meshes)
    var flower_mesh := _flowers.flower_mesh(meshes)
    var target_count: int = mini(data.prop_count, NOVICE_PROP_COUNT)
    var placed: int = 0
    var tree_count: int = 0
    var attempts: int = 0
    while placed < target_count and attempts < target_count * 16:
        attempts += 1
        var point := Vector3(rng.randf_range(-37.0, 37.0), 0.0, rng.randf_range(-37.0, 37.0))
        if Vector2(point.x, point.z).length() > MAX_PLAYABLE_RADIUS or HILLS_SCRIPT.is_beyond_crest(point.x, point.z) or _is_blocked(data, point):
            continue
        var kind: StringName = data.prop_kinds[rng.randi_range(0, data.prop_kinds.size() - 1)]
        if kind == &"tree" and tree_count >= TREE_INSTANCE_CAP:
            kind = &"rock"
        var scale: float = rng.randf_range(0.8, 1.25)
        if kind == &"tree":
            tree_count += 1
            var variant: int = _tree_variant(data, point, rng)
            var yaw: float = rng.randf_range(0.0, TAU)
            var tint := Vector3(rng.randf_range(0.88, 1.0), rng.randf_range(0.9, 1.0), rng.randf_range(0.86, 1.0))
            var custom := Color(rng.randf(), tint.x, tint.y, tint.z)
            point.y = HILLS_SCRIPT.height_at(point.x, point.z)
            var tree_transform := Transform3D(Basis.IDENTITY.rotated(Vector3.UP, yaw).scaled(Vector3.ONE * scale), point)
            tree_entries.append({"variant": variant, "transform": tree_transform, "custom": custom})
        elif kind == &"bamboo":
            for stalk: int in range(3):
                var offset := Vector3(float(stalk - 1) * 0.22 * scale, 1.4 * scale, float(stalk % 2) * 0.16 * scale)
                _add(groups, &"bamboo", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + offset))
        elif kind == &"lantern":
            _add(groups, &"lantern", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + Vector3.UP * 0.55 * scale))
        elif kind == &"bush":
            var green := Color(0.82 + rng.randf() * 0.18, 0.9 + rng.randf() * 0.1, 0.78 + rng.randf() * 0.2)
            _add(groups, &"bush", Transform3D(Basis.IDENTITY.scaled(Vector3(0.9, 0.72, 0.9) * scale), point + Vector3.UP * 0.45 * scale), green)
        elif kind == &"flower_patch":
            var palette: Color = FLOWER_PALETTES[rng.randi_range(0, FLOWER_PALETTES.size() - 1)]
            _add(groups, &"flower", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point), palette)
        elif kind != &"tree_stump":
            var variant: int = rng.randi_range(0, ROCK_VARIANT_COUNT - 1)
            var yaw: float = rng.randf_range(0.0, TAU)
            var rock_scale := Vector3(0.85, 0.55, 0.78) * scale
            var rock_height: float = 0.4125 * scale
            if kind == &"small_rock":
                rock_scale = Vector3(0.42, 0.22, 0.38) * scale
                rock_height = 0.165 * scale
            var rock_tint := Color(rng.randf_range(0.9, 1.08), rng.randf_range(0.9, 1.06), rng.randf_range(0.88, 1.04))
            var rock_transform := Transform3D(Basis.IDENTITY.rotated(Vector3.UP, yaw).scaled(rock_scale), point + Vector3.UP * rock_height)
            _add(groups, StringName("rock_%d" % variant), rock_transform, rock_tint)
        else:
            _add(groups, &"stump", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), point + Vector3.UP * 0.35 * scale))
        placed += 1
    var rock := _resources.shader(data.id, &"rock_stone", Color(0.38, 0.4, 0.38))
    var bush := _resources.shader(data.id, &"foliage_bush", Color(0.2, 0.4, 0.16))
    var tree_builder: NoviceVillageTrees = TREES_SCRIPT.new()
    tree_builder.add_near_far(root, tree_entries, meshes)
    for variant: int in range(ROCK_VARIANT_COUNT):
        var rock_key := StringName("rock_%d" % variant)
        _add_group(root, geometry.rock_mesh(variant, meshes), rock, groups[rock_key])
    _add_group(root, bamboo_mesh, _resources.standard(Color(0.28, 0.48, 0.22)), groups[&"bamboo"])
    _add_group(root, lantern_mesh, _resources.standard(Color(0.85, 0.58, 0.2)), groups[&"lantern"])
    _add_group(root, sphere, bush, groups[&"bush"])
    _add_group(root, flower_mesh, _flowers.flower_material(), groups[&"flower"])
    _add_group(root, stump_mesh, _resources.shader(data.id, &"trunk_bark", Color(0.3, 0.19, 0.1)), groups[&"stump"])

func _tree_variant(data: MapData, point: Vector3, rng: RandomNumberGenerator) -> int:
    for pond: Rect2 in data.ponds:
        if pond.grow(8.0).has_point(Vector2(point.x, point.z)):
            return NoviceVillageTrees.VARIANT_WILLOW
    var choices: Array[int] = [NoviceVillageTrees.VARIANT_BROADLEAF, NoviceVillageTrees.VARIANT_CYPRESS, TREE_VARIANT_COUNT - 1]
    return choices[rng.randi_range(0, choices.size() - 1)]
func _is_blocked(data: MapData, point: Vector3) -> bool:
    if Vector2(point.x - data.spawn.x, point.z - data.spawn.z).length() < 5.0:
        return true
    for pond: Rect2 in data.ponds:
        if pond.grow(1.5).has_point(Vector2(point.x, point.z)):
            return true
    for portal: Vector3 in data.portal_positions:
        if Vector2(point.x - portal.x, point.z - portal.z).length() < 7.5:
            return true
    return _path_distance(Vector2(point.x, point.z)) < 2.0
func _path_distance(point: Vector2) -> float:
    var starts: Array[Vector2] = [Vector2(0, 8), Vector2(0, 17), Vector2(0, 17), Vector2(0, 8), Vector2(0, 3), Vector2(0, 3)]
    var ends: Array[Vector2] = [Vector2(0, 17), Vector2(-14, 18), Vector2(14, 18), Vector2(0, 3), Vector2(-8, 2.2), Vector2(8, 2.2)]
    var minimum: float = INF
    for index: int in range(starts.size()):
        var segment: Vector2 = ends[index] - starts[index]
        var along: float = clampf((point - starts[index]).dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
        minimum = minf(minimum, point.distance_to(starts[index] + segment * along))
    return minimum
func _add(groups: Dictionary, key: StringName, transform: Transform3D, tint: Color = Color.WHITE, custom: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
    var group: Array = groups[key]
    group.append({"transform": transform, "color": tint, "custom": custom})

func _add_group(root: Node3D, mesh: Mesh, material: Material, entries: Array, use_custom_data: bool = false) -> void:
    if entries.is_empty():
        return
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.use_colors = true
    multi.use_custom_data = use_custom_data
    multi.mesh = mesh
    multi.instance_count = entries.size()
    for index: int in range(entries.size()):
        var entry: Dictionary = entries[index]
        var transform: Transform3D = entry["transform"]
        var tint: Color = entry["color"]
        multi.set_instance_transform(index, transform)
        multi.set_instance_color(index, tint)
        if use_custom_data:
            var custom: Color = entry["custom"]
            multi.set_instance_custom_data(index, custom)
    var instance := MultiMeshInstance3D.new()
    instance.multimesh = multi
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(instance)
