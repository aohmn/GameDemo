extends Node3D
class_name FishingWorld
signal water_point_selected(position: Vector3)
const BuilderScript = preload("res://modules/fishing/presentation/fishing_world_builder.gd")
const ShadowScript = preload("res://modules/fishing/presentation/fishing_surface_shadow.gd")
var fish_anchor: Node3D
var camera: Camera3D
var bobber: Node3D
var _surface_shadow: FishingSurfaceShadow
var _builder: FishingWorldBuilder
var _elapsed: float = 0.0
var _point_selection_enabled: bool = false
func build() -> void:
    _builder = BuilderScript.new() as FishingWorldBuilder
    _builder.build(self)
    fish_anchor = _builder.fish_anchor
    camera = _builder.camera
    bobber = _builder.bobber
    _surface_shadow = ShadowScript.new() as FishingSurfaceShadow
    add_child(_surface_shadow)
    _surface_shadow.visible = false
func set_point_selection_enabled(active: bool) -> void:
    _point_selection_enabled = active
func set_fight_active(active: bool) -> void:
    _surface_shadow.visible = active
func set_fish_species(fish_id: String) -> void:
    _surface_shadow.set_species(fish_id)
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
func _process(delta: float) -> void:
    _elapsed += delta
    for i in range(_builder.waves.size()):
        _builder.waves[i].position.z = -7.0 + float(i % 3) * 4.0 + sin(_elapsed * 0.7 + float(i)) * 0.6
    camera.look_at(Vector3(0.0, 0.0, -2.0), Vector3.UP)
    _surface_shadow.follow_position(bobber.global_position)
    var direction: Vector3 = bobber.position - _builder.rod_tip
    _builder.line.position = (_builder.rod_tip + bobber.position) * 0.5
    if direction.length() > 0.05:
        _builder.line.quaternion = Quaternion(Vector3.UP, direction.normalized())
        _builder.line.scale = Vector3(1.0, direction.length(), 1.0)
