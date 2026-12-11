extends Node3D
class_name FishingSession
const FishingApiScript = preload("res://modules/fishing/api/fishing_api.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")
const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
signal session_started
signal session_ended
var _boat: Node3D
var _fish_anchor: Node3D
var _bobber: MeshInstance3D
var _line: MeshInstance3D
var _camera: Camera3D
var _previous_camera: Camera3D
var _fishing_api: FishingAPI
var _hud: FishingHUD
var _cast_origin: Vector3
var _phase: int = 0
var _active: bool = false
var _session_in_progress: bool = false
func setup(boat: Node3D) -> void:
    if _active or boat == null: return
    _boat = boat
    _create_visuals()
    _line.visible = false
    _bobber.visible = false
    var fish_api: FishAPI = FishApiScript.new() as FishAPI
    _fishing_api = FishingApiScript.new() as FishingAPI
    add_child(_fishing_api)
    _fishing_api.initialize(fish_api, _fish_anchor)
    _hud = HudScript.new() as FishingHUD
    add_child(_hud)
    _hud.build()
    _hud.hint_label.visible = false
    _connect_gameplay()
    _active = true
func _create_visuals() -> void:
    _fish_anchor = Node3D.new()
    add_child(_fish_anchor)
    _bobber = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.16
    sphere.height = 0.32
    _bobber.mesh = sphere
    var bobber_material := StandardMaterial3D.new()
    bobber_material.albedo_color = Color(1.0, 0.32, 0.08)
    _bobber.material_override = bobber_material
    add_child(_bobber)
    _line = MeshInstance3D.new()
    var rope := CylinderMesh.new()
    rope.top_radius = 0.012
    rope.bottom_radius = 0.012
    rope.height = 1.0
    _line.mesh = rope
    var line_material := StandardMaterial3D.new()
    line_material.albedo_color = Color(0.08, 0.1, 0.12)
    _line.material_override = line_material
    add_child(_line)
    _camera = Camera3D.new()
    _camera.position = Vector3(0.0, -1.8, -4.0)
    _camera.fov = 62.0
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.015, 0.12, 0.19)
    env.fog_enabled = true
    env.fog_light_color = Color(0.025, 0.2, 0.29)
    env.fog_density = 0.035
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.6, 0.85, 0.9)
    env.ambient_light_energy = 1.2
    _camera.environment = env
    add_child(_camera)
func _connect_gameplay() -> void:
    _hud.action_button.pressed.connect(_on_action_pressed)
    _hud.action_button.button_down.connect(_fishing_api.set_reeling.bind(true))
    _hud.action_button.button_up.connect(_fishing_api.set_reeling.bind(false))
    _hud.continue_pressed.connect(_fishing_api.continue_after_result)
    _fishing_api.phase_changed.connect(_on_phase_changed)
    _fishing_api.cast_started.connect(_on_cast_started)
    _fishing_api.cast_reset.connect(_on_cast_reset)
    _fishing_api.fight_values_changed.connect(_hud.update_values)
    _fishing_api.warning_changed.connect(_hud.set_warning)
    _fishing_api.bite_signaled.connect(_hud.show_bite)
    _fishing_api.result_ready.connect(_hud.show_result)
    _fishing_api.underwater_requested.connect(_set_underwater)
func _on_phase_changed(phase: int, label_text: String) -> void:
    _phase = phase
    _hud.set_phase(phase, label_text)
    var show_cast_visuals: bool = phase != 0 and phase != 5
    _line.visible = show_cast_visuals
    _bobber.visible = show_cast_visuals
    _hud.hint_label.visible = false
    _hud.action_button.visible = phase == 0 or phase == 3 or phase == 4
    _hud.action_button.disabled = phase != 0 and phase != 3 and phase != 4
    _hud.action_button.text = "Thả câu" if phase == 0 else "Giật" if phase == 3 else "Giữ kéo" if phase == 4 else _hud.action_button.text
    if phase == 0 and _session_in_progress:
        _session_in_progress = false
        session_ended.emit()
func _on_action_pressed() -> void:
    if not _active: return
    if _phase == 0:
        _cast_from_boat()
    elif _phase == 3: _fishing_api.action_tap()
func _cast_from_boat() -> void:
    _cast_origin = _boat.global_position + Vector3.UP * 2.2
    var forward: Vector3 = _boat.global_basis * Vector3(0.0, 0.0, 1.0)
    var point: Vector3 = _boat.global_position + forward.normalized() * 8.0
    point.y = -0.85
    _fishing_api.cast_at(point)
func _on_cast_started(target: Vector3) -> void:
    if not _session_in_progress:
        _session_in_progress = true
        session_started.emit()
    _line.scale = Vector3(1.0, 0.0, 1.0)
    _bobber.global_position = _cast_origin
    _fish_anchor.global_position = target + Vector3(0.0, -2.5, -1.2)
    var tween := create_tween()
    tween.tween_property(_bobber, "global_position", target, 0.58)
func _on_cast_reset() -> void: _bobber.global_position = _cast_origin
func _set_underwater(active: bool) -> void:
    if active:
        _previous_camera = get_viewport().get_camera_3d()
        _camera.global_position = _bobber.global_position + Vector3(0.0, -1.4, -3.2)
        _camera.look_at(_fish_anchor.global_position, Vector3.UP)
        _camera.make_current()
    elif is_instance_valid(_previous_camera):
        _previous_camera.make_current()
func end_session() -> void:
    if not _active: return
    _active = false
    _line.visible = false
    _bobber.visible = false
    if is_instance_valid(_previous_camera): _previous_camera.make_current()
    if _session_in_progress:
        _session_in_progress = false
        session_ended.emit()
func _process(_delta: float) -> void:
    if _camera.current and is_instance_valid(_fish_anchor): _camera.look_at(_fish_anchor.global_position, Vector3.UP)
    if not is_instance_valid(_line) or not is_instance_valid(_bobber): return
    var direction: Vector3 = _bobber.global_position - _cast_origin
    _line.global_position = (_cast_origin + _bobber.global_position) * 0.5
    if direction.length() > 0.05:
        _line.global_basis = Basis(Quaternion(Vector3.UP, direction.normalized()))
        _line.scale = Vector3(1.0, direction.length(), 1.0)
    else:
        _line.scale = Vector3(1.0, 0.0, 1.0)
func _exit_tree() -> void:
    if is_instance_valid(_previous_camera): _previous_camera.make_current()
    if _session_in_progress: session_ended.emit()
