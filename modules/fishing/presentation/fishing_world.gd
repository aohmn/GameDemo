extends Node3D
class_name FishingWorld

signal water_point_selected(position: Vector3)

const BuilderScript = preload("res://modules/fishing/presentation/fishing_world_builder.gd")

var fish_anchor: Node3D
var camera: Camera3D
var bobber: Node3D
var _builder: FishingWorldBuilder
var _camera_tween: Tween
var _elapsed: float = 0.0
var _underwater: bool = false
var _point_selection_enabled: bool = false

func build() -> void:
    _builder = BuilderScript.new() as FishingWorldBuilder
    _builder.build(self)
    fish_anchor = _builder.fish_anchor
    camera = _builder.camera
    bobber = _builder.bobber

func set_point_selection_enabled(active: bool) -> void:
    _point_selection_enabled = active

func _unhandled_input(event: InputEvent) -> void:
    if not _point_selection_enabled or not (event is InputEventScreenTouch):
        return
    var touch: InputEventScreenTouch = event as InputEventScreenTouch
    if not touch.pressed:
        return
    var ray_origin: Vector3 = camera.project_ray_origin(touch.position)
    var ray_direction: Vector3 = camera.project_ray_normal(touch.position)
    if absf(ray_direction.y) < 0.001:
        return
    var distance: float = -ray_origin.y / ray_direction.y
    if distance <= 0.0:
        return
    var point: Vector3 = ray_origin + ray_direction * distance
    if absf(point.x) > 38.0 or absf(point.z) > 38.0:
        return
    if point.x > -5.1 and point.x < 0.1 and point.z > -1.4 and point.z < 1.4:
        return
    point.y = 0.16
    water_point_selected.emit(point)
    get_viewport().set_input_as_handled()

func cast_bobber(target: Vector3) -> void:
    target.y = 0.16
    bobber.position = _builder.rod_tip
    fish_anchor.position = target + Vector3(0.0, -3.0, -0.7)
    var tween := create_tween()
    tween.tween_property(bobber, "position", target, 0.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func bite_bobber() -> void:
    var tween := create_tween()
    tween.tween_property(bobber, "position:y", -0.02, 0.1)
    tween.tween_property(bobber, "position:y", 0.16, 0.1)
    tween.tween_property(bobber, "position:y", -0.12, 0.1)
    tween.tween_property(bobber, "position:y", 0.16, 0.1)
    tween.tween_property(bobber, "position:y", -0.55, 0.18)

func reset_bobber() -> void:
    var tween := create_tween()
    tween.tween_property(bobber, "position", _builder.rod_tip, 0.45)

func set_underwater(active: bool) -> void:
    if _camera_tween != null and _camera_tween.is_running():
        _camera_tween.kill()
    _underwater = active
    for ray in _builder.rays:
        ray.visible = active
    var target: Vector3 = Vector3(0.0, -1.2, 1.5) if active else Vector3(0.0, 7.0, 14.0)
    _builder.environment.fog_light_color = Color(0.04, 0.22, 0.32) if active else Color(0.68, 0.79, 0.82)
    _builder.environment.fog_density = 0.035 if active else 0.003
    _camera_tween = create_tween()
    _camera_tween.tween_property(camera, "position", target, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _process(delta: float) -> void:
    _elapsed += delta
    for i in range(_builder.waves.size()):
        _builder.waves[i].position.z = -7.0 + float(i % 3) * 4.0 + sin(_elapsed * 0.7 + float(i)) * 0.6
    var look_target: Vector3 = fish_anchor.position if _underwater else Vector3(0.0, 0.0, -2.0)
    camera.look_at(look_target, Vector3.UP)
    var direction: Vector3 = bobber.position - _builder.rod_tip
    _builder.line.position = (_builder.rod_tip + bobber.position) * 0.5
    if direction.length() > 0.05:
        _builder.line.quaternion = Quaternion(Vector3.UP, direction.normalized())
        _builder.line.scale = Vector3(1.0, direction.length(), 1.0)
