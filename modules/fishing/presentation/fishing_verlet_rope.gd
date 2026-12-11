extends Node3D
class_name FishingVerletRope

const Config = preload("res://modules/fishing/config/fishing_config.gd")
var _points: PackedVector3Array = PackedVector3Array()
var _previous: PackedVector3Array = PackedVector3Array()
var _segments: Array[MeshInstance3D] = []

func _ready() -> void:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#f5fbff")
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for _index: int in range(Config.ROPE_SEGMENTS):
        var mesh := CylinderMesh.new()
        mesh.top_radius = Config.LINE_RADIUS
        mesh.bottom_radius = Config.LINE_RADIUS
        mesh.height = 1.0
        var part := MeshInstance3D.new()
        part.mesh = mesh
        part.material_override = material
        add_child(part)
        _segments.append(part)

func reset(start: Vector3, finish: Vector3) -> void:
    _points.resize(Config.ROPE_SEGMENTS + 1)
    _previous.resize(Config.ROPE_SEGMENTS + 1)
    for index: int in range(Config.ROPE_SEGMENTS + 1):
        var point: Vector3 = start.lerp(finish, float(index) / float(Config.ROPE_SEGMENTS))
        _points[index] = point
        _previous[index] = point

func simulate(start: Vector3, finish: Vector3, tension: float, delta: float) -> void:
    if _points.size() != Config.ROPE_SEGMENTS + 1:
        reset(start, finish)
    var distance: float = start.distance_to(finish)
    var rest_length: float = distance * Config.ROPE_SLACK
    var tight: bool = tension >= Config.IDEAL_FORCE_MIN
    _points[0] = start
    _points[Config.ROPE_SEGMENTS] = finish
    for index: int in range(1, Config.ROPE_SEGMENTS):
        var current: Vector3 = _points[index]
        var velocity: Vector3 = current - _previous[index]
        _previous[index] = current
        var sag: float = Config.ROPE_TIGHT_SAG if tight else Config.ROPE_GRAVITY
        _points[index] = current + velocity + Vector3.DOWN * sag * delta * delta
    for _iteration: int in range(Config.ROPE_ITERATIONS):
        _points[0] = start
        _points[Config.ROPE_SEGMENTS] = finish
        for index: int in range(Config.ROPE_SEGMENTS):
            var offset: Vector3 = _points[index + 1] - _points[index]
            var length: float = offset.length()
            if length <= Config.ROPE_EPSILON: continue
            var target: float = distance / float(Config.ROPE_SEGMENTS) if tight else rest_length / float(Config.ROPE_SEGMENTS)
            var correction: Vector3 = offset * ((length - target) / length)
            if index > 0: _points[index] += correction * Config.ROPE_HALF_CORRECTION
            if index + 1 < Config.ROPE_SEGMENTS: _points[index + 1] -= correction * Config.ROPE_HALF_CORRECTION
    for index: int in range(Config.ROPE_SEGMENTS):
        var midpoint: Vector3 = (_points[index] + _points[index + 1]) * Config.ROPE_HALF_CORRECTION
        var direction: Vector3 = _points[index + 1] - _points[index]
        if direction.length() <= Config.ROPE_EPSILON: direction = Vector3.DOWN
        var part: MeshInstance3D = _segments[index]
        part.global_position = midpoint
        part.global_basis = Basis(Quaternion(Vector3.UP, direction.normalized()))
        (part.mesh as CylinderMesh).height = maxf(direction.length(), Config.ROPE_MIN_RENDER_LENGTH)
