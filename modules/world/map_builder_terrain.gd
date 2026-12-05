class_name MapBuilderTerrain
extends RefCounted

const RIDGES_SCRIPT: Script = preload("res://modules/world/map_builder_terrain_ridges.gd")
const CIRCULAR_BOUNDARY_SEGMENT_COUNT: int = 64
const CIRCULAR_BOUNDARY_WALL_THICKNESS: float = 3.0
const CIRCULAR_BOUNDARY_WALL_HEIGHT: float = 12.0
const CIRCULAR_BOUNDARY_OVERLAP: float = 0.3

var _data: MapData
var _root: Node3D
var _meshes: Dictionary
var _materials: Dictionary
var _profile: MapProfile

func build(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
    _data = data
    _root = root
    _meshes = meshes
    _materials = materials
    _profile = WorldMapProfileLibrary.get_profile(data.id)
    _add_ground()
    _add_ground_cover()
    _add_terrain_ridges()
    _add_boundary_collisions()

func _add_ground() -> void:
    var collision_size := Vector3(_data.ground_size.x, 0.5, _data.ground_size.y)
    var body := StaticBody3D.new()
    body.position.y = -0.25
    var shape := BoxShape3D.new()
    shape.size = collision_size
    var collision := CollisionShape3D.new()
    collision.shape = shape
    body.add_child(collision)
    _root.add_child(body)
    var visual_size_2d: Vector2 = _profile.get_ground_visual_size(_data)
    var visual_size := Vector3(visual_size_2d.x, 0.5, visual_size_2d.y)
    MapBuilderTerrain._add_shader_mesh(_root, _materials,
        MapBuilderTerrain._box_mesh(_meshes, &"ground", visual_size),
        _data.id,
        &"ground_grass_dirt_rock",
        Vector3(0.0, -0.25, 0.0),
        &"ground",
        _data.ground_color,
        {&"terrain_variation": 0.12, &"horizon_fade_color": _data.fog_color, &"horizon_fade_strength": 0.7, &"horizon_fade_start": 70.0, &"horizon_fade_end": 135.0}
    )

func _add_ground_cover() -> void:
    _profile.build_ground_cover(_data, _root)

func _add_terrain_ridges() -> void:
    if not _profile.build_rolling_hills(_data, _root, _meshes, _materials):
        var ridges: MapBuilderTerrainRidges = RIDGES_SCRIPT.new()
        ridges.build_legacy_ridges(_data, _root, _meshes, _materials)

func _add_boundary_collisions() -> void:
    var boundary_radius: float = _profile.get_boundary_collision_radius(_data)
    if boundary_radius > 0.0:
        _add_circular_boundary_collisions(boundary_radius)
        return
    var half_width: float = _data.ground_size.x * 0.5
    var half_depth: float = _data.ground_size.y * 0.5
    var wall_height := 12.0
    var wall_sizes: Array[Vector3] = [
        Vector3(3.0, wall_height, _data.ground_size.y),
        Vector3(3.0, wall_height, _data.ground_size.y),
        Vector3(_data.ground_size.x, wall_height, 3.0),
        Vector3(_data.ground_size.x, wall_height, 3.0)
    ]
    var wall_positions: Array[Vector3] = [
        Vector3(-half_width + 1.5, wall_height * 0.5, 0.0),
        Vector3(half_width - 1.5, wall_height * 0.5, 0.0),
        Vector3(0.0, wall_height * 0.5, -half_depth + 1.5),
        Vector3(0.0, wall_height * 0.5, half_depth - 1.5)
    ]
    for index: int in range(wall_sizes.size()):
        var body := StaticBody3D.new()
        body.position = wall_positions[index]
        body.collision_layer = 1
        var shape := BoxShape3D.new()
        shape.size = wall_sizes[index]
        var collision := CollisionShape3D.new()
        collision.shape = shape
        body.add_child(collision)
        _root.add_child(body)

func _add_circular_boundary_collisions(inner_radius: float) -> void:
    var center_radius: float = inner_radius + CIRCULAR_BOUNDARY_WALL_THICKNESS * 0.5
    var segment_length: float = TAU * center_radius / float(CIRCULAR_BOUNDARY_SEGMENT_COUNT) + CIRCULAR_BOUNDARY_OVERLAP
    for index: int in range(CIRCULAR_BOUNDARY_SEGMENT_COUNT):
        var angle: float = TAU * float(index) / float(CIRCULAR_BOUNDARY_SEGMENT_COUNT)
        var body := StaticBody3D.new()
        body.position = Vector3(cos(angle) * center_radius, CIRCULAR_BOUNDARY_WALL_HEIGHT * 0.5, sin(angle) * center_radius)
        body.collision_layer = 1
        body.collision_mask = 1
        body.rotation.y = -angle
        var shape := BoxShape3D.new()
        shape.size = Vector3(CIRCULAR_BOUNDARY_WALL_THICKNESS, CIRCULAR_BOUNDARY_WALL_HEIGHT, segment_length)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        body.add_child(collision)
        _root.add_child(body)

static func _add_mesh(root: Node3D, mesh: Mesh, material: Material, at: Vector3) -> void:
    root.add_child(MapBuilderTerrain._mesh_node(mesh, material, at))
static func _add_shader_mesh(
    root: Node3D,
    materials: Dictionary,
    mesh: Mesh,
    map_id: StringName,
    shader_name: StringName,
    at: Vector3,
    fallback_key: StringName,
    fallback_color: Color,
    instance_parameters: Dictionary
) -> void:
    var shader_material := WorldShaderLibrary.get_material(map_id, shader_name)
    if shader_material == null:
        MapBuilderTerrain._add_mesh(root, mesh, MapBuilderTerrain._material(materials, fallback_key, fallback_color), at)
        return
    var instance := MapBuilderTerrain._mesh_node(mesh, shader_material, at)
    WorldShaderLibrary.apply_instance_parameters(instance, instance_parameters)
    root.add_child(instance)
static func _mesh_node(mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = at
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return instance
static func _box_mesh(meshes: Dictionary, key: StringName, size: Vector3) -> BoxMesh:
    if not meshes.has(key):
        var mesh := BoxMesh.new()
        mesh.size = size
        meshes[key] = mesh
    return meshes[key] as BoxMesh
static func _sphere_mesh(meshes: Dictionary, key: StringName) -> SphereMesh:
    if not meshes.has(key):
        var mesh := SphereMesh.new()
        mesh.radial_segments = 48
        mesh.rings = 32
        meshes[key] = mesh
    return meshes[key] as SphereMesh
static func _material(materials: Dictionary, key: StringName, color: Color) -> StandardMaterial3D:
    if not materials.has(key):
        var material := StandardMaterial3D.new()
        material.albedo_color = color
        material.roughness = 0.88
        if String(key).begins_with("portal_"):
            material.emission_enabled = true
            material.emission = color
            material.emission_energy_multiplier = 0.55
        materials[key] = material
    return materials[key] as StandardMaterial3D
