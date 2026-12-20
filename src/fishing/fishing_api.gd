class_name FishingAPI
extends Node

enum Phase { IDLE, CHARGING, CASTING, WAITING, BITE, REELING, CAUGHT, ESCAPED }

signal phase_changed(new_phase: int)
signal charge_changed(ratio: float)
signal tension_changed(ratio: float, warning: bool)
signal progress_changed(ratio: float)
signal fish_caught(fish_id: StringName, weight_g: int)
signal fish_escaped(reason: StringName)

const WARNING_THRESHOLD: float = 0.78
const OVERLOAD_LIMIT_SEC: float = 1.1
const BITE_WINDOW_SEC: float = 1.8

var _player_api: Node
var _bobber: BobberVisual
var _resolver: FishBiteResolver = FishBiteResolver.new()
var _rod: RodData
var _bait: BaitData
var _phase: Phase = Phase.IDLE
var _charge: float = 0.0
var _reeling: bool = false
var _timer: float = 0.0
var _tension: float = 0.0
var _overload_timer: float = 0.0
var _progress: float = 0.0
var _hooked_stats: Dictionary = {}
var _hooked_weight_g: int = 0


func setup(player_api: Node, bobber: BobberVisual, rod: RodData, bait: BaitData) -> void:
	_player_api = player_api
	_bobber = bobber
	_rod = rod
	_bait = bait


func start_charge() -> bool:
	if _phase != Phase.IDLE:
		return false
	_charge = 0.0
	_set_phase(Phase.CHARGING)
	if _player_api != null: _player_api.call("set_locked", true)
	charge_changed.emit(0.0)
	return true


func release_cast() -> bool:
	if _phase != Phase.CHARGING:
		return false
	var dist: float = (_rod.cast_range_m if _rod != null else 6.0) * maxf(_charge, 0.25)
	var origin: Vector3 = _player_api.call("get_world_position") if _player_api != null else Vector3.ZERO
	var facing: Vector3 = _player_api.call("get_facing_dir") if _player_api != null else Vector3.RIGHT
	var target: Vector3 = origin + facing.normalized() * dist
	target.y = WorldAPI.get_water_height_at(target)
	if _bobber != null:
		_bobber.set_active(true)
		_bobber.set_bobber_world_pos(target)
	_timer = maxf(randf_range(1.6, 3.8) / (_bait.bite_speed_mult if _bait != null else 1.0), 0.5)
	_set_phase(Phase.WAITING)
	if _player_api != null: _player_api.call("play_action_anim", &"fishing_idle")
	return true


func set_reeling(active: bool) -> void:
	_reeling = active
	if _phase == Phase.BITE and active:
		_tension = 20.0; _progress = 0.15; _overload_timer = 0.0
		if _bobber != null: _bobber.set_bite_telegraph(false)
		_set_phase(Phase.REELING)
		Haptics.pulse(30)


func cancel_cast() -> void:
	_reeling = false; _tension = 0.0; _progress = 0.0; _overload_timer = 0.0
	if _bobber != null: _bobber.set_active(false)
	if _player_api != null:
		_player_api.call("set_locked", false)
		_player_api.call("play_action_anim", &"idle")
	_set_phase(Phase.IDLE)


func get_phase() -> Phase: return _phase
func get_tension_ratio() -> float: return clampf(_tension / maxf(_rod.max_tension if _rod != null else 100.0, 1.0), 0.0, 1.0)
func get_fish_progress() -> float: return clampf(_progress, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	# Cap delta to 50ms to protect mobile frame spikes; excess time is intentionally dropped.
	var dt: float = minf(delta, 0.05)
	if _bobber != null and _player_api != null:
		_bobber.update_line(_player_api.call("get_rod_tip_world_pos"), dt)
	match _phase:
		Phase.CHARGING:
			_charge = minf(_charge + dt * 1.15, 1.0)
			charge_changed.emit(_charge)
		Phase.WAITING:
			_timer -= dt
			if _timer <= 0.0: _trigger_bite()
		Phase.BITE:
			_timer -= dt
			if _timer <= 0.0: _finish_escape(&"missed_bite")
		Phase.REELING:
			_step_reeling(dt)


func _trigger_bite() -> void:
	var spot_id: StringName = WorldAPI.query_fishing_spot_at(_bobber.global_position if _bobber != null else Vector3.ZERO)
	var biome_id: StringName = &"pond_morning" if spot_id == &"" else StringName(WorldAPI.get_spot_info(spot_id).get("biome_id", &"pond_morning"))
	_hooked_stats = _resolver.pick_fish(biome_id, _bait)
	_hooked_weight_g = _resolver.roll_weight_g(_hooked_stats)
	_timer = BITE_WINDOW_SEC
	if _bobber != null: _bobber.set_bite_telegraph(true)
	Haptics.pulse(35)
	_set_phase(Phase.BITE)


func _step_reeling(dt: float) -> void:
	var max_t: float = _rod.max_tension if _rod != null else 100.0
	var pull: float = float(_hooked_stats.get("pull_force", 1.0))
	var reel_power: float = _rod.reel_power if _rod != null else 28.0
	if _reeling:
		_tension = minf(_tension + (reel_power * 0.85 + pull * 16.0) * dt, max_t)
		_progress = minf(_progress + (0.28 / maxf(pull, 0.5)) * dt, 1.0)
	else:
		_tension = maxf(_tension - (_rod.tension_cool_rate if _rod != null else 34.0) * dt, 0.0)
		_progress = maxf(_progress - 0.07 * dt, 0.0)
	var ratio: float = get_tension_ratio()
	tension_changed.emit(ratio, ratio >= WARNING_THRESHOLD)
	progress_changed.emit(_progress)
	_overload_timer = _overload_timer + dt if ratio >= 0.99 else maxf(_overload_timer - dt, 0.0)
	if _overload_timer >= OVERLOAD_LIMIT_SEC:
		_finish_escape(&"line_snap")
	elif _progress >= 1.0:
		var fid: StringName = StringName(_hooked_stats.get("fish_id", &""))
		InventoryAPI.record_catch(fid, _hooked_weight_g)
		fish_caught.emit(fid, _hooked_weight_g)
		_set_phase(Phase.CAUGHT)
		cancel_cast()


func _finish_escape(reason: StringName) -> void:
	fish_escaped.emit(reason)
	_set_phase(Phase.ESCAPED)
	cancel_cast()


func _set_phase(new_phase: Phase) -> void:
	if _phase != new_phase:
		_phase = new_phase
		phase_changed.emit(int(_phase))
