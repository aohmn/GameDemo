class_name MapBuilderPondPlants
extends RefCounted

const MESHES_SCRIPT: Script = preload("res://modules/world/map_builder_pond_meshes.gd")
var _meshes: MapBuilderPondMeshes

func build(pond: Rect2, center: Vector3, root: Node3D, map_id: StringName) -> void:
    _meshes = MESHES_SCRIPT.new()
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 19.0 + pond.position.y * 13.0 + pond.size.y * 5.0))
    var radii: Vector2 = pond.size * 0.5
    var reeds_t: Array[Transform3D] = []
    var reeds_c: Array[Color] = []
    for index: int in range(20):
        var angle: float = TAU * float(index) / 20.0 + rng.randf_range(-0.12, 0.12)
        if absf(wrapf(angle - 2.03, -PI, PI)) < 0.28:
            continue
        var distance: float = rng.randf_range(0.88, 1.06) * MapBuilderPondGeometry.new().edge_wobble(angle)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.04, center.z + sin(angle) * radii.y * distance)
        var scale := Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(0.8, 1.25), rng.randf_range(0.8, 1.2))
        reeds_t.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(scale), point))
        reeds_c.append(Color(0.24, 0.43, 0.18).lerp(Color(0.66, 0.67, 0.34), rng.randf() * 0.55))
    var reed_mesh := _meshes.make_blade_mesh(7, 0.72, 0.055)
    var reeds := _shader_multimesh(
        root, reed_mesh, reeds_t, reeds_c, map_id, &"foliage_bush",
        {&"sway_height": 1.05, &"sway_strength": 0.085, &"wind_phase": 0.8},
        Color(0.20, 0.38, 0.16)
    )
    reeds.name = "PondReedsCattails"

    var grass_t: Array[Transform3D] = []
    var grass_c: Array[Color] = []
    for index: int in range(34):
        var angle: float = TAU * (float(index) + rng.randf_range(-0.4, 0.4)) / 34.0
        var distance: float = rng.randf_range(1.12, 1.42) * MapBuilderPondGeometry.new().edge_wobble(angle)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.02, center.z + sin(angle) * radii.y * distance)
        var scale := Vector3(rng.randf_range(0.7, 1.2), rng.randf_range(0.75, 1.3), rng.randf_range(0.7, 1.2))
        grass_t.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(scale), point))
        grass_c.append(Color(0.25, 0.46, 0.18).lerp(Color(0.68, 0.67, 0.35), rng.randf() * 0.38))
    var grass_mesh := _meshes.make_blade_mesh(6, 0.65, 0.075)
    var grass := _shader_multimesh(
        root, grass_mesh, grass_t, grass_c, map_id, &"foliage_grass",
        {&"blade_height": 0.82, &"bend_strength": 0.32, &"wind_phase": 0.3},
        Color(0.23, 0.43, 0.17)
    )
    grass.name = "PondGrassTufts"

    var pads_t: Array[Transform3D] = []
    var pads_c: Array[Color] = []
    var flowers_t: Array[Transform3D] = []
    var flowers_c: Array[Color] = []
    for index: int in range(14):
        var angle: float = rng.randf_range(0.0, TAU)
        var distance: float = rng.randf_range(0.16, 0.76)
        var point := Vector3(center.x + cos(angle) * radii.x * distance, 0.46, center.z + sin(angle) * radii.y * distance)
        var size := Vector3(rng.randf_range(0.72, 1.18), 1.0, rng.randf_range(0.72, 1.18))
        pads_t.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(size), point))
        pads_c.append(Color(0.16, 0.43, 0.18).lerp(Color(0.35, 0.58, 0.22), rng.randf()))
        if index % 3 == 0:
            flowers_t.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.72, 0.95)), point + Vector3(0.0, 0.10, 0.0)))
            flowers_c.append(Color.WHITE)
    var pads := _shader_multimesh(
        root, _meshes.make_lily_mesh(), pads_t, pads_c, map_id, &"foliage_bush",
        {&"bob_amplitude": 0.025, &"bob_speed": 0.62, &"sway_strength": 0.006, &"bottom_ao_strength": 0.06, &"translucency_strength": 0.12},
        Color(0.20, 0.46, 0.18)
    )
    pads.name = "LilyPads"
    var flowers := _shader_multimesh(
        root, _meshes.make_lotus_mesh(), flowers_t, flowers_c, map_id, &"foliage_bush",
        {&"bob_amplitude": 0.045, &"bob_speed": 0.62, &"sway_strength": 0.018, &"bottom_ao_strength": 0.12},
        Color(0.91, 0.42, 0.59)
    )
    flowers.name = "PinkLotusFlowers"

func _shader_multimesh(
    root: Node3D, mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color],
    map_id: StringName, shader_id: StringName, parameters: Dictionary, fallback: Color
) -> MultiMeshInstance3D:
    var shader_material := WorldShaderLibrary.get_material(map_id, shader_id)
    var material: Material = shader_material if shader_material != null else _vertex_material(fallback)
    var instance := _add_multimesh(root, mesh, transforms, colors, material)
    if shader_material != null:
        WorldShaderLibrary.apply_instance_parameters(instance, parameters)
    return instance

func _add_multimesh(root: Node3D, mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color], material: Material) -> MultiMeshInstance3D:
    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.use_colors = true
    multimesh.mesh = mesh
    multimesh.instance_count = transforms.size()
    var bounds := AABB()
    for index: int in range(transforms.size()):
        var transform: Transform3D = transforms[index]
        var scale: Vector3 = transform.basis.get_scale()
        var radius: float = maxf(scale.x, maxf(scale.y, scale.z)) + 0.12
        var extent := Vector3.ONE * radius
        var instance_bounds := AABB(transform.origin - extent, extent * 2.0)
        bounds = instance_bounds if index == 0 else bounds.merge(instance_bounds)
    multimesh.custom_aabb = bounds
    for index: int in range(transforms.size()):
        multimesh.set_instance_transform(index, transforms[index])
        multimesh.set_instance_color(index, colors[index])
    var instance := MultiMeshInstance3D.new()
    instance.multimesh = multimesh
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(instance)
    return instance

func _vertex_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.vertex_color_use_as_albedo = true
    material.roughness = 1.0
    return material
