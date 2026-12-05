class_name MapBuilderTerrainMeshes
extends RefCounted

static func _add_mesh(root: Node3D, mesh: Mesh, material: Material, at: Vector3) -> void:
    root.add_child(MapBuilderTerrainMeshes._mesh_node(mesh, material, at))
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
        MapBuilderTerrainMeshes._add_mesh(root, mesh, MapBuilderTerrainMeshes._material(materials, fallback_key, fallback_color), at)
        return
    var instance := MapBuilderTerrainMeshes._mesh_node(mesh, shader_material, at)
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
