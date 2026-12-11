extends Node3D
class_name FishingSession

const FishingApiScript = preload("res://modules/fishing/api/fishing_api.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")
const HudScript = preload("res://modules/fishing/presentation/fishing_hud.gd")
const ShadowScript = preload("res://modules/fishing/presentation/fishing_surface_shadow.gd")
const RopeScript = preload("res://modules/fishing/presentation/fishing_verlet_rope.gd")
const Config = preload("res://modules/fishing/config/fishing_config.gd")
signal session_started
signal session_ended
var _boat: ShipVessel
var _fish_anchor: Node3D
var _bobber: MeshInstance3D
var _rope: FishingVerletRope
var _surface_shadow: FishingSurfaceShadow
var _fishing_api: FishingAPI
var _hud: FishingHUD
var _cast_origin := Vector3.ZERO
var _cast_target := Vector3.ZERO
var _cast_velocity := Vector3.ZERO
var _bobber_velocity := Vector3.ZERO
var _charge_time: float = 0.0
var _charge_active: bool = false
var _cast_airborne: bool = false
var _tension: float = 0.0
var _phase: int = 0
var _active: bool = false
var _session_in_progress: bool = false

func setup(boat: ShipVessel) -> void:
    if _active or boat == null: return
    _boat = boat
    _fish_anchor = Node3D.new()
    add_child(_fish_anchor)
    _bobber = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = Config.BOBBER_RADIUS
    sphere.height = Config.BOBBER_RADIUS * 2.0
    _bobber.mesh = sphere
    var bobber_material := StandardMaterial3D.new()
    bobber_material.albedo_color = Color("#ed3438")
    _bobber.material_override = bobber_material
    add_child(_bobber)
    _rope = RopeScript.new() as FishingVerletRope
    add_child(_rope)
    _surface_shadow = ShadowScript.new() as FishingSurfaceShadow
    add_child(_surface_shadow)
    _rope.visible = false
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

func _connect_gameplay() -> void:
    _hud.action_button.pressed.connect(_on_action_pressed)
    _hud.action_down.connect(_on_action_down)
    _hud.action_up.connect(_on_action_up)
    _hud.continue_pressed.connect(_fishing_api.continue_after_result)
    _fishing_api.phase_changed.connect(_on_phase_changed)
    _fishing_api.cast_started.connect(_on_cast_started)
    _fishing_api.cast_reset.connect(_on_cast_reset)
    _fishing_api.fish_selected.connect(_surface_shadow.set_species)
    _fishing_api.fish_position_changed.connect(_on_fish_position_changed)
    _fishing_api.fight_values_changed.connect(_on_fight_values)
    _fishing_api.warning_changed.connect(_hud.set_warning)
    _fishing_api.bite_signaled.connect(_hud.show_bite)
    _fishing_api.result_ready.connect(_hud.show_result)

func _on_phase_changed(phase: int, label_text: String) -> void:
    _phase = phase
    _hud.set_phase(phase, label_text)
    var visible_cast: bool = phase != 0 and phase != 5
    _bobber.visible = visible_cast
    _rope.visible = visible_cast
    _surface_shadow.visible = phase == 4
    _hud.action_button.visible = phase == 0 or phase == 3 or phase == 4
    _hud.action_button.disabled = phase == 1 or phase == 2 or phase == 5
    if phase == 0 and _session_in_progress:
        _session_in_progress = false
        session_ended.emit()

func _on_action_pressed() -> void:
    if _active and _phase == 3:
        _fishing_api.action_tap()

func _on_action_down() -> void:
    if _phase == 0:
        _charge_active = true
        _charge_time = 0.0
    elif _phase == 4:
        _fishing_api.set_reeling(true)

func _on_action_up() -> void:
    if _phase == 0 and _charge_active:
        _charge_active = false
        _cast_from_boat()
    elif _phase == 4:
        _fishing_api.set_reeling(false)

func _cast_from_boat() -> void:
    _cast_origin = _boat.get_rod_tip_position()
    var forward: Vector3 = _boat.global_basis * Vector3(0.0, 0.0, 1.0)
    var ratio: float = clampf(_charge_time / Config.CAST_CHARGE_SECONDS, 0.0, 1.0)
    var distance: float = lerpf(Config.CAST_MIN_DISTANCE, Config.CAST_MAX_DISTANCE, ratio)
    _cast_target = _boat.global_position + forward.normalized() * distance
    _cast_target.y = Config.CAST_SURFACE_Y
    _fishing_api.cast_at(_cast_target)

func _on_cast_started(target: Vector3) -> void:
    if not _session_in_progress:
        _session_in_progress = true
        session_started.emit()
    _cast_target = target
    _bobber.global_position = _cast_origin
    var duration: float = _cast_origin.distance_to(target) / Config.CAST_MAX_SPEED + Config.CAST_FLIGHT_BASE_TIME
    duration = maxf(duration, Config.CAST_MIN_FLIGHT_TIME)
    _cast_velocity = (target - _cast_origin + Vector3.UP * 0.5 * Config.CAST_GRAVITY * duration * duration) / duration
    _cast_airborne = true
    _rope.reset(_cast_origin, _cast_origin)

func _on_fish_position_changed(position: Vector3) -> void:
    _fish_anchor.global_position = position
    if _phase == 4:
        _bobber.global_position.x = lerpf(_bobber.global_position.x, position.x, Config.BOBBER_DRIFT_FACTOR)
        _bobber.global_position.z = lerpf(_bobber.global_position.z, position.z, Config.BOBBER_DRIFT_FACTOR)

func _on_fight_values(progress: float, force: float) -> void:
    _tension = force
    _boat.set_rod_tension(force)
    _hud.update_values(progress, force)

func _on_cast_reset() -> void:
    _bobber.global_position = _cast_origin
    _bobber_velocity = Vector3.ZERO
    _rope.visible = false

func _physics_process(delta: float) -> void:
    if not _active: return
    if _charge_active:
        _charge_time = minf(_charge_time + delta, Config.CAST_CHARGE_SECONDS)
    if _cast_airborne:
        _cast_velocity.y -= Config.CAST_GRAVITY * delta
        _bobber.global_position += _cast_velocity * delta
        if _bobber.global_position.y <= _cast_target.y:
            _bobber.global_position = _cast_target
            _cast_airborne = false
            _bobber_velocity = Vector3.ZERO
    elif _bobber.visible:
        var displacement: float = Config.CAST_SURFACE_Y - _bobber.global_position.y
        _bobber_velocity.y += displacement * Config.BOBBER_SPRING * delta
        _bobber_velocity.y *= exp(-Config.BOBBER_DAMPING * delta)
        _bobber.global_position.y += _bobber_velocity.y * delta
    _fishing_api.set_boat_position(_boat.get_position_snapshot())
    if _rope.visible:
        _rope.simulate(_boat.get_rod_tip_position(), _bobber.global_position, _tension, delta)

func _process(_delta: float) -> void:
    if is_instance_valid(_bobber):
        _surface_shadow.follow_position(_bobber.global_position)

func end_session() -> void:
    if not _active: return
    _active = false
    _rope.visible = false
    _bobber.visible = false
    _surface_shadow.visible = false
    _boat.set_rod_tension(0.0)
    if _session_in_progress:
        _session_in_progress = false
        session_ended.emit()

func _exit_tree() -> void:
    if _session_in_progress: session_ended.emit()
