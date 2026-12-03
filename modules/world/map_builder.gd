class_name MapBuilder
extends RefCounted

const FISHING_SPOT_SCENE: PackedScene = preload("res://modules/fishing/fishing_spot.tscn")
const PORTAL_SCRIPT: Script = preload("res://modules/world/portal.gd")
const INTERACTABLE_SCRIPT: Script = preload("res://modules/world/interactable.gd")
const PROPS_SCRIPT: Script = preload("res://modules/world/map_builder_props.gd")

var _data: MapData
var _root: Node3D
var _meshes: Dictionary = {}
var _materials: Dictionary = {}

func build(map_data: MapData) -> Node3D:
    _data = map_data
    _root = Node3D.new()
    _root.name = String(map_data.id)
    _meshes.clear()
    _materials.clear()
    _add_ground()
    _add_terrain_ridges()
    _add_stone_paths()
    _add_ponds()
    _add_fishing_spots()
    _add_portals()
    _add_interactables()
    var props: MapBuilderProps = PROPS_SCRIPT.new()
    props.scatter(_data, _root, _meshes, _materials)
    return _root

func _add_ground() -> void:
    var size := Vector3(_data.ground_size.x, 0.5, _data.ground_size.y)
    var body := StaticBody3D.new()
    body.position.y = -0.25
    var shape := BoxShape3D.new()
    shape.size = size
    var collision := CollisionShape3D.new()
    collision.shape = shape
    body.add_child(collision)
    _root.add_child(body)
    if _is_novice_village():
        _add_shader_mesh(
            _box_mesh(&"ground", size),
            &"ground/ground_grass_dirt_rock",
            Vector3(0.0, -0.25, 0.0),
            &"ground",
            _data.ground_color,
            {&"terrain_variation": 0.12}
        )
    else:
        _add_mesh(
            _box_mesh(&"ground", size),
            _material(&"ground", _data.ground_color),
            Vector3(0.0, -0.25, 0.0)
        )

func _add_terrain_ridges() -> void:
    var hill_mesh := _sphere_mesh(&"terrain_ridge")
    var hill_material := _material(&"terrain_ridge", _data.ground_color.darkened(0.16))
    var half_width: float = _data.ground_size.x * 0.5
    var half_depth: float = _data.ground_size.y * 0.5
    var placements: Array[Vector3] = [
        Vector3(-half_width * 0.78, 1.15, -half_depth * 0.82),
        Vector3(-half_width * 0.34, 0.75, -half_depth * 0.91),
        Vector3(half_width * 0.28, 0.9, -half_depth * 0.88),
        Vector3(half_width * 0.8, 1.35, -half_depth * 0.72),
        Vector3(-half_width * 0.88, 1.0, half_depth * 0.38),
        Vector3(half_width * 0.9, 1.1, half_depth * 0.3),
        Vector3(-half_width * 0.72, 0.85, half_depth * 0.86),
        Vector3(half_width * 0.68, 1.0, half_depth * 0.88)
    ]
    var scales: Array[Vector3] = [
        Vector3(8.0, 2.8, 5.5),
        Vector3(7.0, 2.1, 4.2),
        Vector3(8.5, 2.5, 4.8),
        Vector3(9.0, 3.2, 5.6),
        Vector3(5.5, 2.4, 7.0),
        Vector3(5.8, 2.6, 7.5),
        Vector3(8.0, 2.3, 5.0),
        Vector3(8.5, 2.7, 5.2)
    ]
    for index: int in range(placements.size()):
        var ridge_position: Vector3 = placements[index]
        if _is_novice_village():
            _add_shader_mesh(
                hill_mesh,
                &"rock/rock_stone",
                ridge_position,
                &"terrain_ridge",
                _data.ground_color.darkened(0.16),
                {&"instance_variation": float(index) * 0.035}
            )
        else:
            var ridge := _mesh_node(hill_mesh, hill_material, ridge_position)
            _root.add_child(ridge)
        var ridge_node := _root.get_child(_root.get_child_count() - 1) as MeshInstance3D
        ridge_node.scale = scales[index]

func _add_stone_paths() -> void:
    var path_material := _material(&"stone_path", Color(0.39, 0.37, 0.32))
    var path_mesh := _box_mesh(&"stone_path_tile", Vector3(1.15, 0.12, 0.82))
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 17.0), 1.9, 12, path_mesh, path_material, 11)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(-14.0, 0.0, 18.0), 1.65, 14, path_mesh, path_material, 23)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(14.0, 0.0, 18.0), 1.65, 14, path_mesh, path_material, 37)
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 3.0), 1.8, 7, path_mesh, path_material, 49)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(-8.0, 0.0, 2.2), 1.5, 9, path_mesh, path_material, 61)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(8.0, 0.0, 2.2), 1.5, 9, path_mesh, path_material, 73)

func _add_path_segment(start: Vector3, finish: Vector3, width: float, steps: int, mesh: Mesh, material: Material, seed: int) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = seed
    var direction := start.direction_to(finish)
    var tile_rotation := Vector3(0.0, atan2(direction.x, direction.z), 0.0)
    for index: int in range(steps):
        var ratio := (float(index) + 0.5) / float(steps)
        var point := start.lerp(finish, ratio)
        point.x += rng.randf_range(-0.16, 0.16)
        point.z += rng.randf_range(-0.16, 0.16)
        var tile := _mesh_node(mesh, material, Vector3(point.x, 0.06, point.z))
        tile.scale = Vector3(width * rng.randf_range(0.82, 1.08), 1.0, rng.randf_range(0.78, 1.12))
        tile.rotation = tile_rotation
        _root.add_child(tile)

func _add_ponds() -> void:
    for pond: Rect2 in _data.ponds:
        var center := Vector3(
            pond.position.x + pond.size.x * 0.5,
            0.02,
            pond.position.y + pond.size.y * 0.5
        )
        _add_pond_bank(pond, center)
        var water_mesh := PlaneMesh.new()
        water_mesh.size = pond.size
        if _is_novice_village():
            water_mesh.subdivide_width = 24
            water_mesh.subdivide_depth = 24
            _add_shader_mesh(
                water_mesh,
                &"water/water_pond",
                center,
                &"water",
                _data.water_color,
                {&"wave_phase": 0.0}
            )
        else:
            _add_mesh(water_mesh, _material(&"water", _data.water_color), center)
        var body := StaticBody3D.new()
        body.position = Vector3(center.x, 0.75, center.z)
        var shape := BoxShape3D.new()
        shape.size = Vector3(pond.size.x, 2.0, pond.size.y)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        body.add_child(collision)
        _root.add_child(body)

func _add_pond_bank(pond: Rect2, center: Vector3) -> void:
    var bank_mesh := PlaneMesh.new()
    bank_mesh.size = pond.size + Vector2(2.2, 2.2)
    _add_mesh(
        bank_mesh,
        _material(&"pond_bank", Color(0.34, 0.3, 0.22)),
        Vector3(center.x, 0.005, center.z)
    )
    var stone_mesh := _sphere_mesh(&"shore_stone")
    var stone_material := _material(&"shore_stone", Color(0.43, 0.42, 0.36))
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 31.0 + pond.position.y * 17.0 + pond.size.x * 7.0))
    for side: int in range(4):
        for segment: int in range(9):
            var ratio := float(segment) / 8.0
            var point := Vector3.ZERO
            if side == 0:
                point = Vector3(lerpf(pond.position.x, pond.end.x, ratio), 0.1, pond.position.y)
            elif side == 1:
                point = Vector3(pond.end.x, 0.1, lerpf(pond.position.y, pond.end.y, ratio))
            elif side == 2:
                point = Vector3(lerpf(pond.end.x, pond.position.x, ratio), 0.1, pond.end.y)
            else:
                point = Vector3(pond.position.x, 0.1, lerpf(pond.end.y, pond.position.y, ratio))
            point.x += rng.randf_range(-0.22, 0.22)
            point.z += rng.randf_range(-0.22, 0.22)
            var scale := rng.randf_range(0.22, 0.48)
            var stone := _mesh_node(stone_mesh, stone_material, point)
            stone.scale = Vector3(scale * 1.5, scale * 0.42, scale)
            _root.add_child(stone)

func _add_fishing_spots() -> void:
    for index: int in range(_data.fishing_spots.size()):
        var spot := FISHING_SPOT_SCENE.instantiate() as Node3D
        spot.name = "FishingSpot_%02d" % index
        spot.position = _data.fishing_spots[index]
        _root.add_child(spot)

func _add_portals() -> void:
    var world: WorldService = Registry.service(&"world") as WorldService
    var count: int = mini(_data.portal_targets.size(), _data.portal_positions.size())
    for index: int in range(count):
        var target_id: StringName = _data.portal_targets[index]
        var target: MapData = Registry.get_data(&"maps", target_id) as MapData
        var unlocked: bool = world != null and world.is_unlocked(target_id)
        var jade := _material(&"portal_open", Color(0.18, 0.82, 0.52))
        var red := _material(&"portal_locked", Color(0.82, 0.16, 0.12))
        var gate_material: Material = jade if unlocked else red
        var at: Vector3 = _data.portal_positions[index]
        var post := _box_mesh(&"gate_post", Vector3(0.28, 3.0, 0.3))
        var top := _box_mesh(&"gate_top", Vector3(2.5, 0.3, 0.4))
        var portal := Area3D.new()
        portal.set_script(PORTAL_SCRIPT)
        portal.set("target_map_id", target_id)
        portal.set("required_rank", target.required_rank if target != null else 0)
        portal.set("unlocked_material", jade)
        portal.set("locked_material", red)
        portal.position = at
        portal.add_child(_mesh_node(post, gate_material, Vector3(-1.1, 1.5, 0.0)))
        portal.add_child(_mesh_node(post, gate_material, Vector3(1.1, 1.5, 0.0)))
        portal.add_child(_mesh_node(top, gate_material, Vector3(0.0, 3.0, 0.0)))
        _root.add_child(portal)

func _add_interactables() -> void:
    var count: int = mini(_data.interact_ids.size(), _data.interact_positions.size())
    for index: int in range(count):
        var interactable := Area3D.new()
        interactable.set_script(INTERACTABLE_SCRIPT)
        interactable.set("interact_id", _data.interact_ids[index])
        var label: String = _data.interact_labels[index] if index < _data.interact_labels.size() else String(_data.interact_ids[index])
        interactable.set("action_label", label)
        interactable.position = _data.interact_positions[index]
        MapBuilderArchitecture.build_pavilion(interactable, Vector3.ZERO, _meshes, _materials)
        _root.add_child(interactable)

func _add_mesh(mesh: Mesh, material: Material, at: Vector3) -> void:
    _root.add_child(_mesh_node(mesh, material, at))

func _add_shader_mesh(
    mesh: Mesh,
    shader_id: StringName,
    at: Vector3,
    fallback_key: StringName,
    fallback_color: Color,
    instance_parameters: Dictionary
) -> void:
    var shader_material := WorldShaderLibrary.get_material(shader_id)
    if shader_material == null:
        _add_mesh(mesh, _material(fallback_key, fallback_color), at)
        return
    var instance := _mesh_node(mesh, shader_material, at)
    WorldShaderLibrary.apply_instance_parameters(instance, instance_parameters)
    _root.add_child(instance)

func _is_novice_village() -> bool:
    return _data.id == &"novice_village"

func _mesh_node(mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = at
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return instance

func _box_mesh(key: StringName, size: Vector3) -> BoxMesh:
    if not _meshes.has(key):
        var mesh := BoxMesh.new()
        mesh.size = size
        _meshes[key] = mesh
    return _meshes[key] as BoxMesh

func _sphere_mesh(key: StringName) -> SphereMesh:
    if not _meshes.has(key):
        var mesh := SphereMesh.new()
        mesh.radial_segments = 24
        mesh.rings = 16
        _meshes[key] = mesh
    return _meshes[key] as SphereMesh

func _material(key: StringName, color: Color) -> StandardMaterial3D:
    if not _materials.has(key):
        var material := StandardMaterial3D.new()
        material.albedo_color = color
        material.roughness = 0.88
        if String(key).begins_with("portal_"):
            material.emission_enabled = true
            material.emission = color
            material.emission_energy_multiplier = 0.55
        _materials[key] = material
    return _materials[key] as StandardMaterial3D
