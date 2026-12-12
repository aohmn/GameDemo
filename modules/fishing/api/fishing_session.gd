extends Node3D
class_name FishingSession
const FishingApiScript = preload("res://modules/fishing/api/fishing_api.gd")
const ShipSourceScript = preload("res://modules/fishing/api/ship_fishing_angler_source.gd")
const FishApiScript = preload("res://modules/fish/api/fish_api.gd")
const RodApiScript = preload("res://modules/rod/api/rod_api.gd")
const BuilderScript = preload("res://modules/fishing/presentation/fishing_session_builder.gd")
const Config = preload("res://modules/fishing/config/fishing_config.gd")
signal session_started
signal session_ended
signal phase_changed(phase: int, action_label: String)
signal cast_started(position: Vector3)
signal bite_signaled
signal fish_selected(fish_id: String)
signal fish_position_changed(position: Vector3)
signal fight_values_changed(progress: float, force: float)
signal warning_changed(active: bool)
signal result_ready(caught: bool, title: String, size_cm: float)
signal cast_reset
signal cast_charge_changed(ratio: float)
signal bobber_landed(position: Vector3)
var _source: FishingAnglerSource
var _fish_anchor: Node3D
var _bobber: MeshInstance3D
var _rope: FishingVerletRope
var _surface_shadow: FishingSurfaceShadow
var _fishing_api: FishingAPI
var _fish_api: FishAPI
var _hud: FishingHUD
var _cast_origin := Vector3.ZERO
var _cast_target := Vector3.ZERO
var _cast_velocity := Vector3.ZERO
var _cast_speed: float = 0.0
var _bobber_velocity := Vector3.ZERO
var _bobber_wave_clock: float = 0.0
var _charge_time: float = 0.0
var _charge_active: bool = false
var _cast_airborne: bool = false
var _tension: float = 0.0
var _phase: int = 0
var _active: bool = false
var _session_in_progress: bool = false
func setup(boat: ShipVessel) -> void:
	if _active or boat == null: return
	_setup_source(ShipSourceScript.new(boat) as FishingAnglerSource)
func setup_with_source(source: FishingAnglerSource) -> void:
	if _active or source == null: return
	_setup_source(source)
func _setup_source(source: FishingAnglerSource) -> void:
	if source == null or not source.is_available(): return
	_source = source
	var visuals: Dictionary = BuilderScript.build(self)
	_fish_anchor = visuals["fish_anchor"] as Node3D; _bobber = visuals["bobber"] as MeshInstance3D
	_rope = visuals["rope"] as FishingVerletRope; _surface_shadow = visuals["shadow"] as FishingSurfaceShadow; _hud = visuals["hud"] as FishingHUD
	_fish_api = FishApiScript.new() as FishAPI; var rod_api := RodApiScript.new() as RodAPI
	if rod_api == null or not rod_api.initialize(): return
	_fishing_api = FishingApiScript.new() as FishingAPI; add_child(_fishing_api)
	if not _fishing_api.initialize(_fish_api, rod_api, _fish_anchor): return
	_hud.set_fish_api(_fish_api); _connect_gameplay(); _active = true
func _connect_gameplay() -> void:
	_hud.action_button.pressed.connect(_on_action_pressed); _hud.action_down.connect(_on_action_down); _hud.action_up.connect(_on_action_up); _hud.continue_pressed.connect(_fishing_api.continue_after_result)
	_fishing_api.phase_changed.connect(_on_phase_changed); _fishing_api.cast_started.connect(_on_cast_started); _fishing_api.cast_reset.connect(_on_cast_reset)
	_fishing_api.fish_selected.connect(_surface_shadow.set_species); _fishing_api.fish_selected.connect(_hud.set_fish_species)
	_fishing_api.fish_position_changed.connect(_on_fish_position_changed); _fishing_api.fight_values_changed.connect(_on_fight_values)
	_fishing_api.warning_changed.connect(_hud.set_warning); _fishing_api.bite_signaled.connect(_hud.show_bite); _fishing_api.result_ready.connect(_hud.show_result)
	_fishing_api.bite_signaled.connect(func() -> void: bite_signaled.emit())
	_fishing_api.fish_selected.connect(func(fish_id: String) -> void: fish_selected.emit(fish_id))
	_fishing_api.warning_changed.connect(func(active: bool) -> void: warning_changed.emit(active))
	_fishing_api.result_ready.connect(func(caught: bool, title: String, size_cm: float) -> void: result_ready.emit(caught, title, size_cm))
func _on_phase_changed(phase: int, label_text: String) -> void:
	_phase = phase; _hud.set_phase(phase, label_text); _hud.hint_label.visible = false; phase_changed.emit(phase, label_text)
	var visible_cast: bool = phase != 0 and phase != 5
	_bobber.visible = visible_cast; _rope.visible = visible_cast; _surface_shadow.visible = phase == 4
	if phase != 4: _source.set_tension(Config.FISH_TIMER_ZERO)
	_hud.action_button.visible = phase == 0 or phase == 3 or phase == 4; _hud.action_button.disabled = phase == 1 or phase == 2 or phase == 5
	if phase == 0 and _session_in_progress: _session_in_progress = false; session_ended.emit()
func _on_action_pressed() -> void: _fishing_api.action_tap()
func _on_action_down() -> void:
	if _phase == 0: _charge_active = true; _charge_time = 0.0
	elif _phase == 4: _fishing_api.set_reeling(true)
func _on_action_up() -> void:
	if _phase == 0 and _charge_active: _charge_active = false; cast_charge_changed.emit(clampf(_charge_time / Config.CAST_CHARGE_SECONDS, 0.0, 1.0)); _cast_from_source()
	elif _phase == 4:
		_fishing_api.set_reeling(false)
func _cast_from_source() -> void:
	if _source == null or not _source.is_available(): return
	var forward: Vector3 = _source.get_facing_direction()
	forward.y = 0.0
	if forward.length_squared() <= 0.0001: return
	_cast_origin = _source.get_rod_tip_position()
	var ratio: float = clampf(_charge_time / Config.CAST_CHARGE_SECONDS, Config.CAST_CHARGE_MIN_RATIO, Config.CAST_CHARGE_MAX_RATIO)
	var distance: float = lerpf(Config.CAST_MIN_DISTANCE, Config.CAST_MAX_DISTANCE, ratio)
	_cast_speed = lerpf(Config.CAST_MIN_SPEED, Config.CAST_MAX_SPEED, ratio)
	_cast_target = _cast_origin + forward.normalized() * distance
	_cast_target.y = Config.CAST_SURFACE_Y
	_fishing_api.cast_at(_cast_target)
func _on_cast_started(target: Vector3) -> void:
	cast_started.emit(target)
	if not _session_in_progress: _session_in_progress = true; session_started.emit()
	_bobber.global_position = _cast_origin
	var duration: float = maxf(_cast_origin.distance_to(target) / _cast_speed + Config.CAST_FLIGHT_BASE_TIME, Config.CAST_MIN_FLIGHT_TIME)
	_cast_velocity = (target - _cast_origin + Vector3.UP * Config.CAST_GRAVITY_HALF_FACTOR * Config.CAST_GRAVITY * duration * duration) / duration
	_cast_airborne = true
	_rope.reset(_cast_origin, _cast_origin)
func _on_fish_position_changed(position: Vector3) -> void:
	_fish_anchor.global_position = position
	fish_position_changed.emit(position)
	if _phase == 4: _bobber.global_position.x = lerpf(_bobber.global_position.x, position.x, Config.BOBBER_DRIFT_FACTOR); _bobber.global_position.z = lerpf(_bobber.global_position.z, position.z, Config.BOBBER_DRIFT_FACTOR)
func _on_fight_values(progress: float, force: float) -> void:
	_tension = force; _source.set_tension(force); _hud.update_values(progress, force); fight_values_changed.emit(progress, force)
func _on_cast_reset() -> void:
	_bobber.global_position = _cast_origin; _bobber_velocity = Vector3.ZERO; _rope.visible = false; cast_reset.emit()
func _physics_process(delta: float) -> void:
	if not _active: return
	if _charge_active:
		_charge_time = minf(_charge_time + delta, Config.CAST_CHARGE_SECONDS)
		cast_charge_changed.emit(clampf(_charge_time / Config.CAST_CHARGE_SECONDS, 0.0, 1.0))
	if _cast_airborne:
		_cast_velocity.y -= Config.CAST_GRAVITY * delta
		_bobber.global_position += _cast_velocity * delta
		if _bobber.global_position.y <= _cast_target.y + Config.BOBBER_LAND_EPSILON:
			_bobber.global_position = _cast_target; _cast_airborne = false; _bobber_velocity = Vector3.ZERO
			bobber_landed.emit(_bobber.global_position)
	elif _bobber.visible:
		_bobber_wave_clock += delta
		var displacement: float = Config.CAST_SURFACE_Y + sin(_bobber_wave_clock * Config.BOBBER_WAVE_SPEED) * Config.BOBBER_WAVE_AMPLITUDE - _bobber.global_position.y
		_bobber_velocity.y += displacement * Config.BOBBER_SPRING * delta
		_bobber_velocity.y *= exp(-Config.BOBBER_DAMPING * delta)
		_bobber.global_position.y += _bobber_velocity.y * delta
	if _source == null or not _source.is_available(): return
	var rod_tip: Vector3 = _source.get_rod_tip_position()
	_fishing_api.set_source_position(Vector3(rod_tip.x, Config.CAST_SURFACE_Y, rod_tip.z))
	if _rope.visible: _rope.simulate(rod_tip, _bobber.global_position, _tension, delta)
func _process(_delta: float) -> void:
	if is_instance_valid(_bobber):
		var shadow_target: Vector3 = _fish_anchor.global_position if _phase == 4 and is_instance_valid(_fish_anchor) else _bobber.global_position
		_surface_shadow.follow_position(shadow_target); _hud.update_bobber_marker(get_viewport().get_camera_3d(), _bobber)
func end_session() -> void:
	if not _active: return
	_active = false; _rope.visible = false; _bobber.visible = false; _surface_shadow.visible = false
	_source.set_tension(0.0)
	if _session_in_progress:
		_session_in_progress = false
		session_ended.emit()
func _exit_tree() -> void:
	if _source != null: _source.set_tension(Config.FISH_TIMER_ZERO)
	if _session_in_progress: session_ended.emit()