extends MultiMeshInstance3D
class_name WorldVoxelClouds

var _positions: Array[Vector3] = []
var _scales: Array[Vector3] = []


func _ready() -> void:
    cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var rng := RandomNumberGenerator.new()
    rng.seed = 42019
    for _c: int in range(WorldSkyConfig.CLOUD_COUNT):
        var angle: float = rng.randf_range(0.0, TAU)
        var radius: float = rng.randf_range(WorldSkyConfig.CLOUD_MIN_RADIUS, WorldSkyConfig.CLOUD_MAX_RADIUS)
        var base_pos := Vector3(cos(angle) * radius, rng.randf_range(WorldSkyConfig.CLOUD_MIN_Y, WorldSkyConfig.CLOUD_MAX_Y), sin(angle) * radius)
        var count: int = rng.randi_range(WorldSkyConfig.CLOUD_MIN_CUBES, WorldSkyConfig.CLOUD_MAX_CUBES)
        for _i: int in range(count):
            if _positions.size() >= WorldSkyConfig.MAX_CLOUD_INSTANCES:
                break
            var sx: float = rng.randf_range(WorldSkyConfig.CUBE_MIN_SIZE, WorldSkyConfig.CUBE_MAX_SIZE)
            var sy: float = rng.randf_range(WorldSkyConfig.CUBE_MIN_SIZE * 0.6, WorldSkyConfig.CUBE_MAX_SIZE * 0.7)
            var sz: float = rng.randf_range(WorldSkyConfig.CUBE_MIN_SIZE, WorldSkyConfig.CUBE_MAX_SIZE)
            var offset := Vector3(rng.randf_range(-10.0, 10.0), rng.randf_range(0.0, 2.5), rng.randf_range(-7.0, 7.0))
            _positions.append(base_pos + offset)
            _scales.append(Vector3(sx, sy, sz))
    _build_multimesh()


func _build_multimesh() -> void:
    var box := BoxMesh.new()
    box.size = Vector3.ONE
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.vertex_color_use_as_albedo = true
    box.material = mat
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_colors = true
    mm.mesh = box
    mm.instance_count = _positions.size()
    for i: int in range(_positions.size()):
        mm.set_instance_transform(i, Transform3D(Basis.from_scale(_scales[i]), _positions[i]))
        var t: float = clampf((_positions[i].y - WorldSkyConfig.CLOUD_MIN_Y) / 40.0, 0.0, 1.0)
        mm.set_instance_color(i, WorldSkyConfig.CLOUD_BOTTOM_COLOR.lerp(WorldSkyConfig.CLOUD_TOP_COLOR, t))
    multimesh = mm


func _process(delta: float) -> void:
    if multimesh == null:
        return
    var limit: float = WorldSkyConfig.CLOUD_MAX_RADIUS
    for i: int in range(_positions.size()):
        _positions[i].x += WorldSkyConfig.CLOUD_DRIFT_SPEED * delta
        if _positions[i].x > limit:
            _positions[i].x = -limit
        multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(_scales[i]), _positions[i]))
