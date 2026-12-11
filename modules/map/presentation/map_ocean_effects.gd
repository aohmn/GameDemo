extends Node3D
class_name MapOceanEffects

const FOAM_COUNT: int = 192
const FOAM_RADIUS: float = 60.5
const FISH_COUNT: int = 10

var _ship: ShipVessel
var _foam: MultiMeshInstance3D
var _fish: Array[Node3D] = []
var _fish_anchors: Array[Vector3] = []
var _fish_phase: Array[float] = []
var _fish_radius: Array[float] = []
var _fish_speed: Array[float] = []
var _wake_meshes: Array[MeshInstance3D] = []
var _wake_life: Array[float] = []
var _last_boat_position: Vector3 = Vector3.ZERO
var _wake_clock: float = 0.0
var _clock: float = 0.0


func setup(locations: Array[MapLocationSnapshot], ship: ShipVessel) -> void:
    _ship = ship
    if is_instance_valid(ship):
        _last_boat_position = ship.get_position_snapshot()
    _build_foam()
    _build_fish(locations)

func _process(delta: float) -> void:
    _clock += delta
    _animate_foam()
    _animate_fish()
    _update_wake(delta)

func _build_foam() -> void:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(1.5, 0.14, 0.9)
    var multimesh := MultiMesh.new()
    multimesh.transform_format = MultiMesh.TRANSFORM_3D
    multimesh.mesh = mesh
    multimesh.instance_count = FOAM_COUNT
    for i: int in range(FOAM_COUNT):
        var angle: float = TAU * float(i) / float(FOAM_COUNT)
        var at := Vector3(cos(angle) * FOAM_RADIUS, -0.72, sin(angle) * FOAM_RADIUS)
        multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, angle), at))
    _foam = MultiMeshInstance3D.new()
    _foam.multimesh = multimesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#eafaff")
    material.roughness = 1.0
    _foam.material_override = material
    add_child(_foam)

func _animate_foam() -> void:
    for i: int in range(FOAM_COUNT):
        var angle: float = TAU * float(i) / float(FOAM_COUNT)
        angle += sin(_clock * 0.55 + float(i)) * 0.025
        var at := Vector3(
            cos(angle) * FOAM_RADIUS,
            -0.72 + sin(_clock * 1.8 + float(i) * 0.4) * 0.025,
            sin(angle) * FOAM_RADIUS
        )
        _foam.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, angle), at))

func _build_fish(locations: Array[MapLocationSnapshot]) -> void:
    if locations.is_empty():
        return
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#102c35")
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for i: int in range(FISH_COUNT):
        var location: MapLocationSnapshot = locations[(i + 1) % locations.size()]
        var fish := Node3D.new()
        for part: Vector3 in [
            Vector3(0.0, 0.0, 0.0),
            Vector3(0.0, 0.0, -0.72),
            Vector3(0.0, 0.04, 0.12)
        ]:
            var box := _fish_box(part)
            box.material_override = material
            fish.add_child(box)
        add_child(fish)
        _fish.append(fish)
        _fish_anchors.append(location.world_position)
        _fish_phase.append(float(i) * 2.1)
        _fish_radius.append(4.0 + float(i % 4) * 2.0)
        _fish_speed.append(0.16 + float(i % 3) * 0.035)

func _fish_box(at: Vector3) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.48, 0.07, 1.25)
    if at.z < -0.5:
        mesh.size = Vector3(0.42, 0.06, 0.12)
    elif at.z > 0.0:
        mesh.size = Vector3(0.12, 0.06, 0.42)
    instance.mesh = mesh
    instance.position = at
    return instance

func _animate_fish() -> void:
    for i: int in range(_fish.size()):
        var angle: float = _clock * _fish_speed[i] + _fish_phase[i]
        var radius: float = _fish_radius[i]
        _fish[i].position = _fish_anchors[i] + Vector3(
            cos(angle) * radius, -0.91, sin(angle) * radius
        )
        _fish[i].rotation.y = atan2(-sin(angle), cos(angle))

func _update_wake(delta: float) -> void:
    if not is_instance_valid(_ship):
        return
    _wake_clock += delta
    var boat_position: Vector3 = _ship.get_position_snapshot()
    if boat_position.distance_to(_last_boat_position) > 0.18 and _wake_clock >= 0.12:
        _spawn_wake(boat_position)
        _last_boat_position = boat_position
        _wake_clock = 0.0
    for i: int in range(_wake_meshes.size() - 1, -1, -1):
        _wake_life[i] -= delta
        if _wake_life[i] <= 0.0:
            _wake_meshes[i].queue_free()
            _wake_meshes.remove_at(i)
            _wake_life.remove_at(i)
        else:
            var material := _wake_meshes[i].material_override as StandardMaterial3D
            var color: Color = material.albedo_color
            color.a = 0.85 * _wake_life[i] / 1.5
            material.albedo_color = color

func _spawn_wake(boat_position: Vector3) -> void:
    var yaw: float = deg_to_rad(_ship.get_heading_degrees())
    var behind := Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, yaw)
    var side := Vector3.RIGHT.rotated(Vector3.UP, yaw)
    for i: int in range(2):
        var particle := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(0.22, 0.08, 0.22)
        particle.mesh = mesh
        particle.position = boat_position + behind * 1.9 + side * (float(i) - 0.5) * 0.42
        particle.position.y = -0.82
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.88, 0.97, 1.0, 0.85)
        material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        particle.material_override = material
        add_child(particle)
        _wake_meshes.append(particle)
        _wake_life.append(1.5)
