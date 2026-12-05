class_name NoviceVillageHorizon
extends RefCounted

const HILLS_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_terrain_hills.gd")
const TREES_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_trees.gd")
const HORIZON_TREE_COUNT: int = 28
const HORIZON_BAMBOO_COUNT: int = 8

func scatter(data: MapData, root: Node3D, meshes: Dictionary) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = data.prop_seed ^ 0x31A7
    var tree_entries: Array[Dictionary] = []
    var bamboo: Array[Transform3D] = []
    for index: int in range(HORIZON_TREE_COUNT):
        var angle: float = TAU * float(index) / float(HORIZON_TREE_COUNT)
        var radius: float = clampf(
            64.0 + sin(float(index) * 2.399963) * 8.0,
            HILLS_SCRIPT.INNER_RADIUS + 0.5,
            HILLS_SCRIPT.OUTER_RADIUS - 0.5
        )
        var point := _terrain_anchor(cos(angle) * radius, sin(angle) * radius)
        var scale: float = rng.randf_range(1.8, 2.5)
        var yaw: float = rng.randf_range(0.0, TAU)
        var tint := Color(rng.randf_range(0.88, 1.0), rng.randf_range(0.88, 1.0), rng.randf_range(0.86, 1.0))
        var custom := Color(rng.randf(), tint.r, tint.g, tint.b)
        var transform := Transform3D(Basis.IDENTITY.rotated(Vector3.UP, yaw).scaled(Vector3.ONE * scale), point)
        tree_entries.append({"variant": index % 4, "transform": transform, "custom": custom})
    for index: int in range(HORIZON_BAMBOO_COUNT):
        var edge_offset: float = rng.randf_range(3.0, 5.5)
        var edge_point := _perimeter_point(index, HORIZON_BAMBOO_COUNT, edge_offset, data.ground_size * 0.5)
        for stalk: int in range(3):
            var x: float = edge_point.x + float(stalk - 1) * 0.24
            var z: float = edge_point.y + float(stalk % 2) * 0.18
            var base := _terrain_anchor(x, z)
            var stalk_scale: float = rng.randf_range(0.85, 1.15)
            bamboo.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * stalk_scale), base))
    var tree_builder: NoviceVillageTrees = TREES_SCRIPT.new()
    tree_builder.add_far_instances(root, tree_entries, meshes)
    _add(root, _offset_mesh(_cylinder(&"horizon_bamboo_mesh", meshes), Vector3.UP * 1.4), _standard(Color(0.28, 0.48, 0.22)), bamboo)

func _terrain_anchor(x: float, z: float) -> Vector3:
    var point := Vector2(x, z)
    var radius: float = point.length()
    var safe_radius: float = clampf(
        radius,
        HILLS_SCRIPT.INNER_RADIUS + 0.5,
        HILLS_SCRIPT.OUTER_RADIUS - 0.5
    )
    if radius > 0.001:
        point *= safe_radius / radius
    return Vector3(point.x, HILLS_SCRIPT.height_at(point.x, point.y), point.y)

func _perimeter_point(index: int, count: int, offset: float, half_extents: Vector2) -> Vector2:
    var progress: float = float(index) / float(count) * 4.0
    var side: int = mini(int(floor(progress)), 3)
    var along: float = progress - float(side)
    if side == 0:
        return Vector2(lerpf(-half_extents.x, half_extents.x, along), -half_extents.y - offset)
    if side == 1:
        return Vector2(half_extents.x + offset, lerpf(-half_extents.y, half_extents.y, along))
    if side == 2:
        return Vector2(lerpf(half_extents.x, -half_extents.x, along), half_extents.y + offset)
    return Vector2(-half_extents.x - offset, lerpf(half_extents.y, -half_extents.y, along))

func _add(root: Node3D, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
    if transforms.is_empty():
        return
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.mesh = mesh
    multi.instance_count = transforms.size()
    for index: int in range(transforms.size()):
        multi.set_instance_transform(index, transforms[index])
    var instance := MultiMeshInstance3D.new()
    instance.multimesh = multi
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(instance)

func _offset_mesh(source: Mesh, offset: Vector3) -> ArrayMesh:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    surface.append_from(source, 0, Transform3D(Basis.IDENTITY, offset))
    return surface.commit()

func _cylinder(key: StringName, meshes: Dictionary) -> CylinderMesh:
    if not meshes.has(key):
        var mesh := CylinderMesh.new()
        mesh.height = 2.8
        mesh.top_radius = 0.055
        mesh.bottom_radius = 0.06
        mesh.radial_segments = 12
        meshes[key] = mesh
    return meshes[key] as CylinderMesh

func _standard(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    return material
