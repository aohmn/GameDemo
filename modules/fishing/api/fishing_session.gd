extends Node3D
class_name FishingSession
const FishingApiScript = preload("res://modules/fishing/api/fishing_api.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")
const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
const ShadowScript = preload("res://modules/fishing/presentation/fishing_surface_shadow.gd")
signal session_started
signal session_ended
var _boat: ShipVessel
var _fish_anchor: Node3D
var _bobber: MeshInstance3D
var _line: MeshInstance3D
var _surface_shadow: FishingSurfaceShadow
var _fishing_api: FishingAPI
var _hud: FishingHUD
var _cast_origin: Vector3
var _phase: int = 0
var _active: bool = false
var _session_in_progress: bool = false
func setup(boat: ShipVessel) -> void:
    if _active or boat == null: return
    _boat = boat
    _create_visuals()
    _line.visible = false
    _bobber.visible = false
    _surface_shadow.visible = false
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
    sphere.radius = 0.3
    sphere.height = 0.6
    _bobber.mesh = sphere
    var bobber_material := StandardMaterial3D.new()
    bobber_material.albedo_color = Color("#ed3438")
    _bobber.material_override = bobber_material
    add_child(_bobber)
    _line = MeshInstance3D.new()
    var rope := CylinderMesh.new()
    rope.top_radius = 0.03
    rope.bottom_radius = 0.03
    rope.height = 1.0
    _line.mesh = rope
    var line_material := StandardMaterial3D.new()
    line_material.albedo_color = Color("#f5fbff")
    _line.material_override = line_material
    add_child(_line)
    _surface_shadow = ShadowScript.new() as FishingSurfaceShadow
    add_child(_surface_shadow)
func _connect_gameplay() -> void:
    _hud.action_button.pressed.connect(_on_action_pressed)
    _hud.action_button.button_down.connect(_fishing_api.set_reeling.bind(true))
    _hud.action_button.button_up.connect(_fishing_api.set_reeling.bind(false))
    _hud.continue_pressed.connect(_fishing_api.continue_after_result)
    _fishing_api.phase_changed.connect(_on_phase_changed)
    _fishing_api.cast_started.connect(_on_cast_started)
    _fishing_api.cast_reset.connect(_on_cast_reset)
    _fishing_api.fish_selected.connect(_surface_shadow.set_species)
    _fishing_api.fight_values_changed.connect(_hud.update_values)
    _fishing_api.warning_changed.connect(_hud.set_warning)
    _fishing_api.bite_signaled.connect(_hud.show_bite)
    _fishing_api.result_ready.connect(_hud.show_result)
func _on_phase_changed(phase: int, label_text: String) -> void:
    _phase = phase
    _hud.set_phase(phase, label_text)
    var show_cast_visuals: bool = phase != 0 and phase != 5
    _line.visible = show_cast_visuals
    _bobber.visible = show_cast_visuals
    _surface_shadow.visible = phase == 4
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
    _cast_origin = _boat.get_rod_tip_position()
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
func _on_cast_reset() -> void:
    _bobber.global_position = _cast_origin
func end_session() -> void:
    if not _active: return
    _active = false
    _line.visible = false
    _bobber.visible = false
    _surface_shadow.visible = false
    if _session_in_progress:
        _session_in_progress = false
        session_ended.emit()
func _process(_delta: float) -> void:
    if not is_instance_valid(_line) or not is_instance_valid(_bobber): return
    _surface_shadow.follow_position(_bobber.global_position)
    var direction: Vector3 = _bobber.global_position - _cast_origin
    _line.global_position = (_cast_origin + _bobber.global_position) * 0.5
    if direction.length() > 0.05:
        _line.global_basis = Basis(Quaternion(Vector3.UP, direction.normalized()))
        _line.scale = Vector3(1.0, direction.length(), 1.0)
    else:
        _line.scale = Vector3(1.0, 0.0, 1.0)
func _exit_tree() -> void:
    if _session_in_progress: session_ended.emit()
