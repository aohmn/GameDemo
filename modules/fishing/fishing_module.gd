class_name FishingModule
extends Node

# gdlint: disable=max-file-lines

signal state_changed(state_name: StringName)
signal cast_power_updated(power: float, is_charging: bool)
signal minigame_updated(
	marker_position: float,
	zone_start: float,
	zone_width: float,
	hits: int,
	hits_required: int
)
signal reeling_tension_updated(ratio: float)
signal reeling_skill_warning_shown(text: String)
signal reeling_skill_warning_cleared()

const MIN_CAST_DISTANCE: float = 3.0
const MAX_CAST_DISTANCE: float = 14.0
const CHARGE_TRAVEL_TIME: float = 1.2
const CAST_RAY_HEIGHT: float = 100.0
const CAST_DURATION: float = 0.5
const AIMING_DURATION: float = 10.0
const NIBBLE_DURATION: float = 0.8
const BITE_DURATION: float = 0.5
const HOOKSET_DURATION: float = 0.35
const REELING_TIMEOUT: float = 25.0
const RESULT_DURATION: float = 0.8
const ZONE_WIDTH_EASY: float = 0.35
const ZONE_WIDTH_HARD: float = 0.12
const MARKER_SPEED_MIN: float = 0.8
const MARKER_SPEED_MAX: float = 1.6
const TOAST_NO_FISH: String = "Không có cá ở đây"
const TOAST_MISSED_WATER: String = "Chưa trúng nước, thử lại"
const TOAST_BITE_MISSED: String = "Cá chạy mất!"
const TOAST_FISH_ESCAPED: String = "Cá thoát!"
const TOAST_CAUGHT_FORMAT: String = "Câu được %s!"
const TOAST_ROD_BROKEN: String = "Cần, dây hoặc lưỡi đã hỏng!"

const STATE_DURATIONS: Dictionary = {
	FishingStateMachine.State.AIMING: AIMING_DURATION,
	FishingStateMachine.State.CASTING: CAST_DURATION,
	FishingStateMachine.State.NIBBLE: NIBBLE_DURATION,
	FishingStateMachine.State.BITE: BITE_DURATION,
	FishingStateMachine.State.HOOKSET: HOOKSET_DURATION,
	FishingStateMachine.State.REELING: REELING_TIMEOUT,
	FishingStateMachine.State.CAUGHT: RESULT_DURATION,
	FishingStateMachine.State.ESCAPED: RESULT_DURATION,
}

var equipped_rod_id: StringName = &"rod_bamboo"
var _active_rod: FishingRod
var _reeling_physics: ReelingPhysics = ReelingPhysics.new()
var _fish_ai: FishReelingAI = FishReelingAI.new()
var _machine: FishingStateMachine = FishingStateMachine.new()
var _elapsed: float = 0.0
var _wait_duration: float = 0.0
var _fish_data: FishData
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _marker_position: float = 0.0
var _marker_direction: float = 1.0
var _marker_speed: float = MARKER_SPEED_MIN
var _zone_start: float = 0.0
var _zone_width: float = ZONE_WIDTH_EASY
var _hits: int = 0
var _hits_required: int = 1
var _player_position: Vector3 = Vector3.ZERO
var _player_facing: Vector3 = Vector3.FORWARD
var _has_player_position: bool = false
var _charge_touch_pressed: bool = false
var _charge_touch_dragged: bool = false
var _charge_mouse_pressed: bool = false
var _charge_mouse_dragged: bool = false
var _charge_power: float = 0.0
var _charge_direction: float = 1.0


func _ready() -> void:
	_rng.randomize()
	_machine.state_changed.connect(_on_state_changed)
	_fish_ai.skill_warning.connect(_on_fish_skill_warning)
	_fish_ai.skill_cleared.connect(_on_fish_skill_cleared)
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.context_action_pressed.connect(_on_context_action_pressed)
	EventBus.player_moved.connect(_on_player_moved)
	var saved_data: Dictionary = Save.load_module(&"fishing")
	var saved_rod_id: StringName = StringName(str(saved_data.get("equipped_rod_id", "rod_bamboo")))
	if not set_rod(saved_rod_id):
		set_rod(&"rod_bamboo")


func register_rod(rod: FishingRod) -> void:
	_active_rod = rod
	if _active_rod != null:
		var rod_data: RodData = Registry.get_data(&"rods", equipped_rod_id) as RodData
		_active_rod.configure(equipped_rod_id, rod_data)
		_load_equipment_state()


func save_equipment() -> void:
	var data: Dictionary = {
		"equipped_rod_id": String(equipped_rod_id),
	}
	if _active_rod != null:
		data["equipped_line_id"] = String(_active_rod.get_equipped_line_id())
		data["equipped_hook_id"] = String(_active_rod.get_equipped_hook_id())
		data["equipped_bobber_id"] = String(_active_rod.get_equipped_bobber_id())
		if _active_rod.get("durability") != null:
			data["rod_durability"] = float(_active_rod.get("durability"))
		var line_node: FishingLine = _active_rod.get_line()
		if line_node != null:
			data["line_durability"] = line_node.durability
		var hook_node: FishingHook = _active_rod.get_hook()
		if hook_node != null:
			data["hook_durability"] = hook_node.durability
	Save.save_module(&"fishing", data)


func _load_equipment_state() -> void:
	if _active_rod == null:
		return
	var saved: Dictionary = Save.load_module(&"fishing")
	var line_id := StringName(str(saved.get("equipped_line_id", "")))
	var line_data: LineData = Registry.get_data(&"lines", line_id) as LineData if line_id != &"" else null
	if line_data != null:
		_active_rod.equip_line(line_id, line_data)
	var hook_id := StringName(str(saved.get("equipped_hook_id", "")))
	var hook_data: HookData = Registry.get_data(&"hooks", hook_id) as HookData if hook_id != &"" else null
	if hook_data != null:
		_active_rod.equip_hook(hook_id, hook_data)
	var bobber_id := StringName(str(saved.get("equipped_bobber_id", "")))
	var bobber_data: BobberData = Registry.get_data(&"bobbers", bobber_id) as BobberData if bobber_id != &"" else null
	if bobber_data != null:
		_active_rod.equip_bobber(bobber_id, bobber_data)
	if saved.has("rod_durability") and _active_rod.get("durability") != null:
		_active_rod.set("durability", maxf(0.0, float(saved["rod_durability"])))
	var line_node: FishingLine = _active_rod.get_line()
	if line_node != null and saved.has("line_durability"):
		line_node.durability = clampf(float(saved["line_durability"]), 0.0, line_node.max_durability)
	var hook_node: FishingHook = _active_rod.get_hook()
	if hook_node != null and saved.has("hook_durability"):
		hook_node.durability = clampf(float(saved["hook_durability"]), 0.0, hook_node.max_durability)


func get_rod() -> FishingRod:
	return _active_rod


func set_rod(rod_id: StringName) -> bool:
	var rod_data: RodData = Registry.get_data(&"rods", rod_id) as RodData
	if rod_data == null:
		return false
	equipped_rod_id = rod_id
	if _active_rod != null:
		_active_rod.configure(rod_id, rod_data)
	Stats.set_modifier(&"fishing_rod", &"fishing.zone_width", rod_data.zone_width_bonus)
	Stats.set_modifier(
		&"fishing_rod",
		&"fishing.bite_time_mult",
		rod_data.bite_time_mult - 1.0
	)
	Save.save_module(&"fishing", {"equipped_rod_id": String(equipped_rod_id)})
	save_equipment()
	return true


func _process(delta: float) -> void:
	if _machine.current_state == FishingStateMachine.State.CHARGING:
		_update_charging(delta)
		return
	if _machine.current_state == FishingStateMachine.State.IDLE:
		return
	_elapsed += delta
	if _machine.current_state == FishingStateMachine.State.REELING:
		_update_reeling(delta)
		if _elapsed >= REELING_TIMEOUT:
			_elapsed = 0.0
			_finish(false, "reeling_timeout")
		return
	if _elapsed < _current_duration():
		return
	_elapsed = 0.0
	match _machine.current_state:
		FishingStateMachine.State.AIMING:
			_finish(false, "aiming_timeout")
		FishingStateMachine.State.CASTING:
			_begin_waiting()
		FishingStateMachine.State.WAITING:
			_machine.transition_to(FishingStateMachine.State.NIBBLE)
		FishingStateMachine.State.NIBBLE:
			_machine.transition_to(FishingStateMachine.State.BITE)
			EventBus.fish_hooked.emit(_fish_data)
		FishingStateMachine.State.BITE:
			_finish(false, "bite_missed")
		FishingStateMachine.State.HOOKSET:
			_finish(false, "hookset_late")
		FishingStateMachine.State.CAUGHT, FishingStateMachine.State.ESCAPED:
			_reset_session()


func submit_tap() -> void:
	match _machine.current_state:
		FishingStateMachine.State.AIMING:
			_elapsed = 0.0
			_machine.transition_to(FishingStateMachine.State.CHARGING)
		FishingStateMachine.State.CHARGING:
			_lock_cast()
		FishingStateMachine.State.NIBBLE:
			_evaluate_hookset("Early")
		FishingStateMachine.State.BITE:
			var timing: String = "Perfect" if _elapsed <= BITE_DURATION * 0.5 else "Good"
			_evaluate_hookset(timing)
		FishingStateMachine.State.REELING:
			_evaluate_minigame_hit()


func _evaluate_hookset(quality: String) -> void:
	_elapsed = 0.0
	_machine.transition_to(FishingStateMachine.State.HOOKSET)
	if quality == "Perfect" or quality == "Good":
		_start_reeling()
	else:
		_finish(false, "hookset_" + quality.to_lower())


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch
		if _machine.current_state == FishingStateMachine.State.CHARGING:
			if touch_event.pressed:
				_charge_touch_pressed = true
				_charge_touch_dragged = false
			elif _charge_touch_pressed:
				if not _charge_touch_dragged:
					submit_tap()
				_charge_touch_pressed = false
				_charge_touch_dragged = false
		elif touch_event.pressed:
			submit_tap()
	elif event is InputEventScreenDrag:
		if _charge_touch_pressed:
			_charge_touch_dragged = true
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if _machine.current_state == FishingStateMachine.State.CHARGING:
			if mouse_event.pressed:
				_charge_mouse_pressed = true
				_charge_mouse_dragged = false
			elif _charge_mouse_pressed:
				if not _charge_mouse_dragged:
					submit_tap()
				_charge_mouse_pressed = false
				_charge_mouse_dragged = false
		elif mouse_event.pressed:
			submit_tap()
	elif event is InputEventMouseMotion:
		var motion_event: InputEventMouseMotion = event as InputEventMouseMotion
		if _charge_mouse_pressed and (
			motion_event.button_mask & MOUSE_BUTTON_MASK_LEFT
		) != 0:
			_charge_mouse_dragged = true

func _start_reeling() -> void:
	if _machine.current_state != FishingStateMachine.State.HOOKSET or _fish_data == null:
		return
	_setup_reeling_combat()
	_elapsed = 0.0
	var difficulty: float = clampf(_fish_data.difficulty, 0.0, 1.0)
	_zone_width = clampf(
		lerpf(ZONE_WIDTH_EASY, ZONE_WIDTH_HARD, difficulty)
		+ Stats.get_value(&"fishing.zone_width"),
		0.05,
		0.95
	)
	var resistance_bonus: float = clampf(_fish_data.reel_resistance, 0.0, 1.0) * 0.35
	_marker_speed = lerpf(MARKER_SPEED_MIN, MARKER_SPEED_MAX, difficulty)
	_marker_speed *= 1.0 + resistance_bonus
	_hits_required = _hits_for_rarity(_fish_data.rarity)
	_hits = 0
	_marker_position = 0.0
	_marker_direction = 1.0
	_roll_zone()
	_machine.transition_to(FishingStateMachine.State.REELING)
	_emit_minigame_updated()


func set_reel_held(is_held: bool) -> void:
	_reeling_physics.is_holding_reel = is_held


func _setup_reeling_combat() -> void:
	var difficulty: float = clampf(_fish_data.difficulty, 0.0, 1.0)
	var fish_force: float = lerpf(4.0, 10.0, difficulty)
	fish_force += clampf(_fish_data.reel_resistance, 0.0, 1.0) * 3.0
	var pull_force: float = 8.0
	var line_capacity: float = 12.0
	var hook_node: FishingHook
	if _active_rod != null:
		var line_node: FishingLine = _active_rod.get_line()
		if line_node != null:
			line_capacity = maxf(1.0, line_node.strength * line_node.tension_resistance)
		hook_node = _active_rod.get_hook()
	if hook_node != null:
		pull_force *= maxf(0.1, hook_node.get_hooking_strength())
	_reeling_physics.setup(
		fish_force,
		pull_force,
		3.0,
		line_capacity,
		18.0,
		_fish_data.fish_hp
	)
	_fish_ai.setup(_fish_data, _reeling_physics)


func get_reeling_physics() -> ReelingPhysics:
	return _reeling_physics


func _update_reeling(delta: float) -> void:
	if _fish_data == null:
		_finish(false, "fish_data_lost")
		return
	_fish_ai.step(delta)
	var outcome: StringName = _reeling_physics.step(delta)
	if _active_rod != null and not _active_rod.apply_reel_tension(
		_reeling_physics.current_tension, delta
	):
		outcome = &"line_break"
	reeling_tension_updated.emit(_reeling_physics.get_tension_ratio())
	if outcome == &"line_break" or outcome == &"rod_break":
		if _active_rod != null:
			_active_rod.consume_catch_durability(5.0, 5.0)
			_active_rod.retract()
		save_equipment()
		_finish(false, String(outcome))
		return
	if outcome == &"caught":
		if _active_rod != null:
			_active_rod.play_animation(&"catch")
			_active_rod.consume_catch_durability(1.0, 1.0)
		save_equipment()
		_finish(true, "")
		return
	_marker_position += _marker_direction * _marker_speed * delta
	if _marker_position >= 1.0:
		_marker_position = 1.0
		_marker_direction = -1.0
	elif _marker_position <= 0.0:
		_marker_position = 0.0
		_marker_direction = 1.0
	_emit_minigame_updated()


func _evaluate_minigame_hit() -> void:
	if _marker_position < _zone_start or _marker_position > _zone_start + _zone_width:
		_finish(false, "fish_escaped")
		return
	_hits += 1
	if _hits >= _hits_required:
		_finish(true, "")
		return
	_roll_zone()
	_emit_minigame_updated()


func _hits_for_rarity(rarity: StringName) -> int:
	match rarity:
		&"rare":
			return 2
		&"legendary":
			return 3
		_:
			return 1


func _roll_zone() -> void:
	_zone_start = _rng.randf_range(0.0, 1.0 - _zone_width)


func _emit_minigame_updated() -> void:
	minigame_updated.emit(
		_marker_position,
		_zone_start,
		_zone_width,
		_hits,
		_hits_required
	)


func _on_context_action_pressed(action_id: StringName, source: Node) -> void:
	if action_id != &"fish":
		return
	var spot: Area3D = source as Area3D
	if spot == null:
		return
	EventBus.fishing_started.emit(spot)


func _on_fishing_started(_spot: Area3D) -> void:
	if _machine.current_state != FishingStateMachine.State.IDLE:
		return
	if _active_rod != null and not _active_rod.is_equipment_usable():
		EventBus.toast_requested.emit(TOAST_ROD_BROKEN)
		EventBus.fishing_failed.emit("equipment_broken")
		return
	_fish_data = _choose_fish()
	if _fish_data == null:
		EventBus.toast_requested.emit(TOAST_NO_FISH)
		EventBus.fishing_failed.emit("empty_fish_pool")
		return
	_elapsed = 0.0
	_wait_duration = 0.0
	_charge_power = 0.0
	_charge_direction = 1.0
	_machine.transition_to(FishingStateMachine.State.AIMING)


func _update_charging(delta: float) -> void:
	_charge_power += _charge_direction * delta / CHARGE_TRAVEL_TIME
	if _charge_power >= 1.0:
		_charge_power = 1.0
		_charge_direction = -1.0
	elif _charge_power <= 0.0:
		_charge_power = 0.0
		_charge_direction = 1.0
	cast_power_updated.emit(_charge_power, true)


func _lock_cast() -> void:
	cast_power_updated.emit(_charge_power, false)
	var cast_direction: Vector3 = _get_cast_direction()
	var cast_distance: float = lerpf(MIN_CAST_DISTANCE, MAX_CAST_DISTANCE, _charge_power)
	var space_state: PhysicsDirectSpaceState3D = get_viewport().world_3d.direct_space_state
	var hit: Dictionary = {}
	var probe_distance: float = cast_distance
	while probe_distance >= MIN_CAST_DISTANCE:
		var cast_point: Vector3 = _player_position + cast_direction * probe_distance
		var ray_origin: Vector3 = cast_point + Vector3.UP * CAST_RAY_HEIGHT
		var ray_end: Vector3 = cast_point - Vector3.UP * CAST_RAY_HEIGHT
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			ray_origin, ray_end, 1 << 1
		)
		query.collide_with_areas = true
		hit = space_state.intersect_ray(query)
		if not hit.is_empty():
			break
		probe_distance -= 0.5
	if hit.is_empty():
		_fish_data = null
		EventBus.toast_requested.emit(TOAST_MISSED_WATER)
		_machine.transition_to(FishingStateMachine.State.IDLE)
		return
	var hit_position: Vector3 = hit.get("position", _player_position + cast_direction * probe_distance)
	hit_position -= cast_direction * 0.4
	if _active_rod != null:
		_active_rod.cast_to(hit_position)
	EventBus.fishing_cast_requested.emit(hit_position)
	_elapsed = 0.0
	_machine.transition_to(FishingStateMachine.State.CASTING)


func _on_player_moved(player_position: Vector3) -> void:
	if _has_player_position:
		var movement: Vector3 = player_position - _player_position
		movement.y = 0.0
		if movement.length_squared() > 0.001:
			_player_facing = movement.normalized()
	else:
		_has_player_position = true
	_player_position = player_position


func _get_cast_direction() -> Vector3:
	var direction: Vector3 = Vector3.ZERO
	var active_camera: Camera3D = get_viewport().get_camera_3d()
	if active_camera != null:
		direction = -active_camera.global_basis.z
	direction.y = 0.0
	if direction.length_squared() < 0.001:
		direction = _player_facing
	if direction.length_squared() < 0.001:
		direction = Vector3.FORWARD
	return direction.normalized()


func _begin_waiting() -> void:
	var bite_time_scale: float = maxf(0.1, 1.0 + Stats.get_value(&"fishing.bite_time_mult"))
	_wait_duration = _rng.randf_range(2.0, 5.0) * bite_time_scale
	_machine.transition_to(FishingStateMachine.State.WAITING)


func _choose_fish() -> FishData:
	var world_service: Object = Registry.service(&"world") as Object
	if world_service == null:
		return null
	var fish_ids: Array = world_service.call("get_fish_pool") as Array
	var candidates: Array[FishData] = []
	var total_weight: float = 0.0
	for fish_id: Variant in fish_ids:
		var id: StringName = StringName(str(fish_id))
		var fish: FishData = Registry.get_data(&"fish", id) as FishData
		if fish == null or fish.spawn_weight <= 0.0:
			continue
		candidates.append(fish)
		total_weight += fish.spawn_weight
	if candidates.is_empty() or total_weight <= 0.0:
		return null
	var roll: float = _rng.randf_range(0.0, total_weight)
	var selected_species: FishData = candidates.back()
	for fish: FishData in candidates:
		roll -= fish.spawn_weight
		if roll <= 0.0:
			selected_species = fish
			break
	var selected_rank: FishRankData = _choose_rank(selected_species)
	if selected_rank == null:
		return null
	var caught_fish: FishData = selected_species.duplicate(true) as FishData
	if caught_fish == null:
		return null
	caught_fish.selected_rank = selected_rank
	caught_fish.weight_kg = _rng.randf_range(selected_rank.min_weight_kg, selected_rank.max_weight_kg)
	caught_fish.reel_resistance = selected_rank.reel_resistance
	caught_fish.cultivation_yield = selected_rank.cultivation_yield
	caught_fish.difficulty = selected_rank.difficulty
	caught_fish.catch_offset = selected_rank.catch_offset
	if selected_rank.personality_id != &"":
		caught_fish.personality = selected_rank.personality_id
	return caught_fish


func _choose_rank(fish: FishData) -> FishRankData:
	var candidates: Array[FishRankData] = []
	var total_weight: float = 0.0
	for rank: FishRankData in fish.ranks:
		if rank == null:
			continue
		if rank.spawn_weight <= 0.0 or rank.min_weight_kg < 0.0:
			continue
		if rank.max_weight_kg < rank.min_weight_kg:
			continue
		candidates.append(rank)
		total_weight += rank.spawn_weight
	if candidates.is_empty() or total_weight <= 0.0:
		return null
	var roll: float = _rng.randf_range(0.0, total_weight)
	for rank: FishRankData in candidates:
		roll -= rank.spawn_weight
		if roll <= 0.0:
			return rank
	return candidates.back()

func _finish(caught: bool, reason: String) -> void:
	_machine.transition_to(FishingStateMachine.State.CAUGHT if caught else FishingStateMachine.State.ESCAPED)
	if caught and _fish_data != null:
		if _active_rod != null:
			_active_rod.consume_catch_durability()
			save_equipment()
		EventBus.toast_requested.emit(TOAST_CAUGHT_FORMAT % _fish_data.display_name)
		EventBus.fish_caught.emit(_fish_data)
	else:
		if reason == "bite_missed":
			EventBus.toast_requested.emit(TOAST_BITE_MISSED)
		elif reason == "fish_escaped":
			EventBus.toast_requested.emit(TOAST_FISH_ESCAPED)
		EventBus.fishing_failed.emit(reason if not reason.is_empty() else "catch_failed")


func _reset_session() -> void:
	set_reel_held(false)
	reeling_tension_updated.emit(0.0)
	reeling_skill_warning_cleared.emit()
	_machine.transition_to(FishingStateMachine.State.IDLE)
	_fish_data = null
	_wait_duration = 0.0
	_elapsed = 0.0
	_marker_position = 0.0
	_zone_start = 0.0
	_hits = 0
	_hits_required = 1


func _current_duration() -> float:
	if _machine.current_state == FishingStateMachine.State.WAITING:
		return _wait_duration
	return float(STATE_DURATIONS.get(_machine.current_state, 0.0))


func _on_fish_skill_warning(message: String) -> void:
	reeling_skill_warning_shown.emit(message)


func _on_fish_skill_cleared() -> void:
	reeling_skill_warning_cleared.emit()


func _on_state_changed(_state: FishingStateMachine.State) -> void:
	var state_name: StringName = _machine.get_state_name()
	state_changed.emit(state_name)
	EventBus.fishing_state_changed.emit(state_name)
