class_name MapBuilderPondBank
extends RefCounted

func build(pond: Rect2, center: Vector3, root: Node3D) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = int(round(pond.position.x * 31.0 + pond.position.y * 17.0 + pond.size.x * 7.0))
    var radii: Vector2 = pond.size * 0.5
    var dirt_mesh := SphereMesh.new()
    dirt_mesh.radial_segments = 10
    dirt_mesh.rings = 6
    var dirt_transforms: Array[Transform3D] = []
    var dirt_colors: Array[Color] = []
    for index: int in range(96):
        var angle: float = TAU * float(index) / 96.0
        if absf(wrapf(angle - 2.03, -PI, PI)) < 0.20:
            continue
        var edge: float = MapBuilderPondGeometry.new().edge_wobble(angle)
        var point := Vector3(
            center.x + cos(angle) * (radii.x * edge + 0.48), 0.025,
            center.z + sin(angle) * (radii.y * edge + 0.48)
        )
        var scale := Vector3(rng.randf_range(0.55, 1.15), rng.randf_range(0.035, 0.075), rng.randf_range(0.38, 0.78))
        dirt_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, angle, 0.0)).scaled(scale), point))
        dirt_colors.append(Color(0.39, 0.29, 0.18).lerp(Color(0.58, 0.43, 0.27), rng.randf()))
    _add_multimesh(root, dirt_mesh, dirt_transforms, dirt_colors, 0.42)

    var mud_mesh := SphereMesh.new()
    mud_mesh.radial_segments = 10
    mud_mesh.rings = 5
    var mud_transforms: Array[Transform3D] = []
    var mud_colors: Array[Color] = []
    for index: int in range(72):
        var angle: float = TAU * (float(index) + rng.randf_range(-0.22, 0.22)) / 72.0
        if absf(wrapf(angle - 2.03, -PI, PI)) < 0.24:
            continue
        var edge: float = MapBuilderPondGeometry.new().edge_wobble(angle)
        var point := Vector3(
            center.x + cos(angle) * (radii.x * edge + 0.10), 0.045,
            center.z + sin(angle) * (radii.y * edge + 0.10)
        )
        var size := rng.randf_range(0.34, 0.68)
        var scale := Vector3(size, rng.randf_range(0.025, 0.045), size * rng.randf_range(0.55, 0.9))
        mud_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, angle + rng.randf_range(-0.3, 0.3), 0.0)).scaled(scale), point))
        mud_colors.append(Color(0.20, 0.19, 0.13).lerp(Color(0.39, 0.32, 0.21), rng.randf()))
    _add_multimesh(root, mud_mesh, mud_transforms, mud_colors, 1.0)

    var rock_mesh := SphereMesh.new()
    rock_mesh.radial_segments = 12
    rock_mesh.rings = 8
    var rock_transforms: Array[Transform3D] = []
    var rock_colors: Array[Color] = []
    for index: int in range(54):
        var angle: float = TAU * (float(index) + rng.randf_range(-0.28, 0.28)) / 54.0
        if absf(wrapf(angle - 2.03, -PI, PI)) < 0.24:
            continue
        var edge: float = MapBuilderPondGeometry.new().edge_wobble(angle)
        var point := Vector3(
            center.x + cos(angle) * (radii.x * edge + 0.30), 0.20,
            center.z + sin(angle) * (radii.y * edge + 0.30)
        )
        var size: float = rng.randf_range(0.22, 0.52)
        var scale := Vector3(size * rng.randf_range(1.1, 1.8), size * rng.randf_range(0.48, 0.82), size)
        var rotation := Vector3(rng.randf_range(-0.25, 0.25), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))
        rock_transforms.append(Transform3D(Basis.from_euler(rotation).scaled(scale), point))
        rock_colors.append(Color(0.31, 0.34, 0.32).lerp(Color(0.62, 0.60, 0.51), rng.randf()))
    _add_multimesh(root, rock_mesh, rock_transforms, rock_colors, 0.9)

func _add_multimesh(root: Node3D, mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color], roughness: float) -> void:
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = roughness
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
