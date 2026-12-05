class_name FishReelingAI
extends RefCounted

signal skill_warning(text: String)
signal skill_cleared()

const SKILL_DELAY: float = 1.0
const MP_REGEN_PER_SEC: float = 14.0

var _physics: ReelingPhysics
var _base_fish_force: float = 5.0
var _max_mp: float = 100.0
var _current_mp: float = 0.0
var _intellect: float = 0.5
var _personality: StringName = &"normal"
var _aggro_timer: float = 0.0
var _skill_preparing: bool = false
var _skill_timer: float = 0.0


func setup(fish_data: FishData, physics: ReelingPhysics) -> void:
	_physics = physics
	_base_fish_force = physics.fish_force
	_max_mp = fish_data.fish_mp if fish_data != null else 100.0
	_current_mp = 0.0
	_intellect = fish_data.intellect if fish_data != null else 0.5
	_personality = fish_data.personality if fish_data != null else &"normal"
	_aggro_timer = 0.0
	_skill_preparing = false
	_skill_timer = 0.0


func step(delta: float) -> void:
	if _physics == null:
		return
	_update_personality(delta)
	_update_skill(delta)


func _update_personality(delta: float) -> void:
	_aggro_timer += delta
	var force_mult: float = 1.0
	if _personality == &"aggressive":
		if fmod(_aggro_timer, 3.5) >= 2.3:
			force_mult = 2.0
	elif _personality == &"trickster":
		var hp_ratio: float = _physics.fish_hp / maxf(1.0, _physics.fish_max_hp)
		if hp_ratio < 0.35 and _physics.is_holding_reel:
			force_mult = 2.0
	_physics.fish_force = _base_fish_force * force_mult


func _update_skill(delta: float) -> void:
	if _skill_preparing:
		_skill_timer -= delta
		if _skill_timer <= 0.0:
			_execute_skill()
		return
	_current_mp = minf(_max_mp, _current_mp + MP_REGEN_PER_SEC * delta)
	if _current_mp < _max_mp:
		return
	if (
		_intellect >= 0.6
		and (
			not _physics.is_holding_reel
			or _physics.get_tension_ratio() < 0.8
		)
	):
		return
	_skill_preparing = true
	_skill_timer = SKILL_DELAY
	skill_warning.emit("[Water Strike!]")


func _execute_skill() -> void:
	_skill_preparing = false
	_current_mp = 0.0
	if _physics.is_holding_reel:
		_physics.trigger_skill_tension_spike()
	skill_cleared.emit()
