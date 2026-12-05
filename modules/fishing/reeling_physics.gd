class_name ReelingPhysics
extends RefCounted

var fish_force: float = 5.0
var player_pull_force: float = 8.0
var player_power_multiplier: float = 1.0
var rod_elasticity: float = 3.0
var line_capacity: float = 12.0
var rod_limit: float = 18.0
var fish_max_hp: float = 40.0
var fish_hp: float = 40.0
var current_tension: float = 0.0
var is_holding_reel: bool = false
var _skill_tension_spike_pending: bool = false


func setup(
	p_fish_force: float,
	p_player_pull: float,
	p_rod_elasticity: float,
	p_line_capacity: float,
	p_rod_limit: float,
	p_fish_hp: float,
	p_player_power_multiplier: float = 1.0
) -> void:
	fish_force = p_fish_force
	player_pull_force = p_player_pull
	player_power_multiplier = maxf(0.1, p_player_power_multiplier)
	rod_elasticity = p_rod_elasticity
	line_capacity = p_line_capacity
	rod_limit = p_rod_limit
	fish_max_hp = maxf(1.0, p_fish_hp)
	fish_hp = fish_max_hp
	current_tension = 0.0
	is_holding_reel = false
	_skill_tension_spike_pending = false


func trigger_skill_tension_spike() -> void:
	_skill_tension_spike_pending = true


func step(delta: float) -> StringName:
	var active_pull: float = player_pull_force if is_holding_reel else 0.0
	current_tension = (fish_force + active_pull) - rod_elasticity
	if _skill_tension_spike_pending:
		current_tension = maxf(line_capacity, rod_limit) + 1.0
		_skill_tension_spike_pending = false
	if current_tension > line_capacity:
		return &"line_break"
	if current_tension > rod_limit:
		return &"rod_break"
	if is_holding_reel:
		fish_hp = maxf(0.0, fish_hp - active_pull * player_power_multiplier * delta)
		if fish_hp <= 0.0:
			return &"caught"
	else:
		fish_hp = minf(fish_max_hp, fish_hp + fish_force * 0.2 * delta)
	return &"continue"


func get_tension_ratio() -> float:
	var limit: float = minf(line_capacity, rod_limit)
	if limit <= 0.0:
		return 1.0
	return clampf(current_tension / limit, 0.0, 1.0)
