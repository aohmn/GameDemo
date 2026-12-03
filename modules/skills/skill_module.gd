class_name SkillModule
extends Node

const SKILL_KIND: StringName = &"skills"

var _rank: int = 0
var _active_remaining: Dictionary = {}
var _cooldown_remaining: Dictionary = {}
var _reported_remaining: Dictionary = {}

func _ready() -> void:
	EventBus.skill_requested.connect(_on_skill_requested)
	EventBus.realm_changed.connect(_on_realm_changed)
	for skill_id: StringName in Registry.list_ids(SKILL_KIND):
		_emit_skill_state(skill_id)

func _process(delta: float) -> void:
	for skill_id: StringName in Registry.list_ids(SKILL_KIND):
		var active: float = float(_active_remaining.get(skill_id, 0.0))
		var cooldown: float = float(_cooldown_remaining.get(skill_id, 0.0))
		if active > 0.0:
			active = maxf(active - delta, 0.0)
			_active_remaining[skill_id] = active
			cooldown = maxf(cooldown - delta, 0.0)
			_cooldown_remaining[skill_id] = cooldown
			if active <= 0.0:
				var skill: SkillData = _get_skill(skill_id)
				if skill != null:
					Stats.set_modifier(_modifier_source(skill_id), skill.stat_key, 0.0)
				_emit_skill_state(skill_id)
			else:
				_emit_skill_state_if_second_changed(skill_id, active)
		elif cooldown > 0.0:
			cooldown = maxf(cooldown - delta, 0.0)
			_cooldown_remaining[skill_id] = cooldown
			_emit_skill_state_if_second_changed(skill_id, cooldown)
		elif _reported_remaining.has(skill_id):
			_emit_skill_state(skill_id)

func _on_skill_requested(skill_id: StringName) -> void:
	var skill: SkillData = _get_skill(skill_id)
	if skill == null:
		return
	if _rank < skill.min_rank:
		_emit_skill_state(skill_id)
		return
	if float(_cooldown_remaining.get(skill_id, 0.0)) > 0.0:
		_emit_skill_state(skill_id)
		return
	if skill.duration <= 0.0 or skill.cooldown < skill.duration:
		return
	_active_remaining[skill_id] = skill.duration
	_cooldown_remaining[skill_id] = skill.cooldown
	Stats.set_modifier(_modifier_source(skill_id), skill.stat_key, skill.modifier_value)
	_emit_skill_state(skill_id)

func _on_realm_changed(_realm_id: StringName, rank: int) -> void:
	_rank = maxi(rank, 0)
	for skill_id: StringName in Registry.list_ids(SKILL_KIND):
		_emit_skill_state(skill_id)

func _get_skill(skill_id: StringName) -> SkillData:
	return Registry.get_data(SKILL_KIND, skill_id) as SkillData

func _modifier_source(skill_id: StringName) -> StringName:
	return StringName("skill.%s" % skill_id)

func _emit_skill_state_if_second_changed(skill_id: StringName, remaining: float) -> void:
	var rounded_remaining: int = ceili(remaining)
	if int(_reported_remaining.get(skill_id, -1)) != rounded_remaining:
		_emit_skill_state(skill_id)

func _emit_skill_state(skill_id: StringName) -> void:
	var skill: SkillData = _get_skill(skill_id)
	if skill == null:
		return
	var active: float = float(_active_remaining.get(skill_id, 0.0))
	var cooldown: float = float(_cooldown_remaining.get(skill_id, 0.0))
	var state: StringName = &"ready"
	var remaining: float = 0.0
	if _rank < skill.min_rank:
		state = &"locked"
	elif active > 0.0:
		state = &"active"
		remaining = active
	elif cooldown > 0.0:
		state = &"cooldown"
		remaining = cooldown
	_reported_remaining[skill_id] = ceili(remaining)
	EventBus.skill_state_changed.emit(skill_id, state, remaining)
