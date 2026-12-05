class_name NoviceVillageTerrainHills
extends RefCounted

const INNER_RADIUS: float = 37.5
const OUTER_RADIUS: float = 112.0
const FADE_START_RADIUS: float = 96.0
const ANGULAR_STEPS: int = 96
const RADIAL_STEPS: int = 24
const NORMAL_SAMPLE_DISTANCE: float = 0.25
const CREST_SAMPLE_STEP: float = 0.5
const CREST_LIP_OFFSET: float = 8.0
const LIP_HEIGHT: float = -6.0

func build_rolling_hills(data: MapData, root: Node3D, _meshes: Dictionary, _materials: Dictionary) -> void:
    var mesh := _build_heightfield()
    var material: Material = WorldShaderLibrary.get_material(data.id, &"ground_grass_dirt_rock")
    if material is ShaderMaterial:
        var faded := (material as ShaderMaterial).duplicate() as ShaderMaterial
        faded.set_shader_parameter("horizon_fade_color", data.fog_color)
        faded.set_shader_parameter("horizon_fade_strength", 0.7)
        faded.set_shader_parameter("horizon_fade_start", 70.0)
        faded.set_shader_parameter("horizon_fade_end", 135.0)
        material = faded
    else:
        var fallback := StandardMaterial3D.new()
        fallback.albedo_color = data.ground_color.lerp(data.fog_color, 0.55)
        fallback.roughness = 1.0
        material = fallback
    var instance := MeshInstance3D.new()
    instance.name = "RollingTerrainHeightfield"
    instance.mesh = mesh
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.add_child(instance)

static func height_at(x: float, z: float) -> float:
    var radius: float = Vector2(x, z).length()
    var inner_blend: float = smoothstep(INNER_RADIUS, 47.0, radius)
    var outer_blend: float = 1.0 - smoothstep(FADE_START_RADIUS, OUTER_RADIUS, radius)
    var broad_noise: float = sin(x * 0.052 + cos(z * 0.031) * 1.7) * 0.52
    broad_noise += cos(z * 0.047 - x * 0.021) * 0.31
    broad_noise += sin((x + z) * 0.028) * 0.17
    var peak_height: float = clampf(11.0 + broad_noise * 5.0, 6.0, 16.0)
    return peak_height * inner_blend * outer_blend

static func crest_radius(angle: float) -> float:
    var maximum_height: float = -INF
    var maximum_radius: float = INNER_RADIUS
    var sample_count: int = int(ceil((OUTER_RADIUS - INNER_RADIUS) / CREST_SAMPLE_STEP))
    for sample_index: int in range(sample_count + 1):
        var radius: float = minf(
            INNER_RADIUS + float(sample_index) * CREST_SAMPLE_STEP,
            OUTER_RADIUS
        )
        var x: float = cos(angle) * radius
        var z: float = sin(angle) * radius
        var sample_height: float = height_at(x, z)
        if sample_height > maximum_height:
            maximum_height = sample_height
            maximum_radius = radius
    return maximum_radius

static func is_beyond_crest(x: float, z: float) -> bool:
    var radius: float = Vector2(x, z).length()
    if radius <= INNER_RADIUS:
        return false
    return radius > crest_radius(atan2(z, x))

func _build_heightfield() -> ArrayMesh:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var vertices: Array[Vector3] = []
    var crest_radii: Array[float] = []
    for angular_index: int in range(ANGULAR_STEPS + 1):
        var crest_angle: float = TAU * float(angular_index) / float(ANGULAR_STEPS)
        crest_radii.append(crest_radius(crest_angle))
    for radial_index: int in range(RADIAL_STEPS + 1):
        var radial_ratio: float = float(radial_index) / float(RADIAL_STEPS)
        for angular_index: int in range(ANGULAR_STEPS + 1):
            var angle: float = TAU * float(angular_index) / float(ANGULAR_STEPS)
            var rim_radius: float = minf(OUTER_RADIUS, crest_radii[angular_index] + CREST_LIP_OFFSET)
            var radius: float = lerpf(INNER_RADIUS, rim_radius, radial_ratio)
            var x: float = cos(angle) * radius
            var z: float = sin(angle) * radius
            var at_lip: bool = radial_index == RADIAL_STEPS
            var vertex_height: float = LIP_HEIGHT if at_lip else height_at(x, z)
            var vertex := Vector3(x, vertex_height, z)
            vertices.append(vertex)
            surface.set_uv(Vector2(float(angular_index) / float(ANGULAR_STEPS), radial_ratio))
            var normal: Vector3 = Vector3(cos(angle), -0.25, sin(angle)).normalized() if at_lip else _surface_normal(x, z)
            surface.set_normal(normal)
            surface.add_vertex(vertex)
    var row_width: int = ANGULAR_STEPS + 1
    for radial_index: int in range(RADIAL_STEPS):
        for angular_index: int in range(ANGULAR_STEPS):
            var inner_index: int = radial_index * row_width + angular_index
            var outer_index: int = inner_index + row_width
            _add_upward_triangle(surface, inner_index, inner_index + 1, outer_index, vertices)
            _add_upward_triangle(surface, inner_index + 1, outer_index + 1, outer_index, vertices)
    return surface.commit()

func _surface_normal(x: float, z: float) -> Vector3:
    var sample: float = NORMAL_SAMPLE_DISTANCE
    var normal := Vector3(
        height_at(x - sample, z) - height_at(x + sample, z),
        sample * 2.0,
        height_at(x, z - sample) - height_at(x, z + sample)
    )
    return normal.normalized()

func _add_upward_triangle(surface: SurfaceTool, a: int, b: int, c: int, vertices: Array[Vector3]) -> void:
    var normal: Vector3 = (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a])
    # Godot uses clockwise front-face winding for generated surface normals.
    if normal.y > 0.0:
        var swap: int = b
        b = c
        c = swap
    surface.add_index(a)
    surface.add_index(b)
    surface.add_index(c)
