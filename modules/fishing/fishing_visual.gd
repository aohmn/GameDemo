# gdlint: disable=max-file-lines
extends Node3D

const CAST_POSE: Vector3 = Vector3(-0.45, 0.0, 0.28)
const FISH_RISE: float = 1.2
const FISH_DURATION: float = 0.9
const BOBBER_HEIGHT: float = 0.16
const BOBBER_AMPLITUDE: float = 0.055
const BOBBER_SPEED: float = 2.4
const BITE_DIP: float = 0.22
const BITE_DIP_SPEED: float = 12.0
const BITE_FISH_APPROACH_DISTANCE: float = 3.5
const BITE_FISH_SWIM_DEPTH: float = 0.18
const BITE_FISH_APPROACH_TIME: float = 0.95

var _body_mesh: MeshInstance3D
var _active_spot: Area3D
var _cast_target_position: Vector3 = Vector3.ZERO
var _has_cast_target: bool = false
var _rod_tip: Node3D
var _bobber: MeshInstance3D
var _fishing_line: MeshInstance3D
var _splash: CPUParticles3D
var _bobber_time: float = 0.0
var _bite_active: bool = false
var _cast_generation: int = 0
var _bite_fish: Node3D
var _bite_shadow: Node3D

func _ready() -> void:
	var player: Node = get_parent()
	_body_mesh = player.get_node_or_null("Mesh") as MeshInstance3D
	_build_rod_visuals()
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.fishing_cast_requested.connect(_on_fishing_cast_requested)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	EventBus.fish_hooked.connect(_on_fish_hooked)
	EventBus.fish_caught.connect(_on_fish_caught)

func _process(delta: float) -> void:
	if _bobber == null or not _has_cast_target or not is_instance_valid(_active_spot):
		return
	_bobber_time += delta
	var dip: float = BITE_DIP * absf(sin(_bobber_time * BITE_DIP_SPEED)) if _bite_active else 0.0
	var wave: float = sin(_bobber_time * BOBBER_SPEED) * BOBBER_AMPLITUDE
	_bobber.global_position = _cast_target_position + Vector3.UP * (BOBBER_HEIGHT + wave - dip)
	_update_fishing_line()

func _build_rod_visuals() -> void:
	if _body_mesh != null:
		var rod_material: StandardMaterial3D = StandardMaterial3D.new()
		rod_material.albedo_color = Color(0.34, 0.19, 0.09, 1.0)
		rod_material.roughness = 0.78
		var rod_mesh: CylinderMesh = CylinderMesh.new()
		rod_mesh.top_radius = 0.012
		rod_mesh.bottom_radius = 0.025
		rod_mesh.height = 1.0
		var rod: MeshInstance3D = MeshInstance3D.new()
		rod.name = "FishingRod"
		rod.mesh = rod_mesh
		rod.material_override = rod_material
		rod.position = Vector3(0.34, 0.9, 0.16)
		rod.rotation.z = -0.58
		_body_mesh.add_child(rod)
		_rod_tip = Node3D.new()
		_rod_tip.name = "RodTip"
		_rod_tip.position = Vector3(0.0, 0.53, 0.0)
		rod.add_child(_rod_tip)

	var line_mesh: CylinderMesh = CylinderMesh.new()
	line_mesh.top_radius = 0.004
	line_mesh.bottom_radius = 0.004
	line_mesh.height = 1.0
	_fishing_line = MeshInstance3D.new()
	_fishing_line.name = "FishingLine"
	_fishing_line.mesh = line_mesh
	var line_material: StandardMaterial3D = StandardMaterial3D.new()
	line_material.albedo_color = Color(0.88, 0.91, 0.86, 0.9)
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fishing_line.material_override = line_material
	add_child(_fishing_line)
	_fishing_line.visible = false

	var bobber_mesh: SphereMesh = SphereMesh.new()
	bobber_mesh.radius = 0.075
	bobber_mesh.height = 0.15
	_bobber = MeshInstance3D.new()
	_bobber.name = "FishingBobber"
	_bobber.mesh = bobber_mesh
	var bobber_material: StandardMaterial3D = StandardMaterial3D.new()
	bobber_material.albedo_color = Color(0.94, 0.27, 0.12, 1.0)
	bobber_material.roughness = 0.3
	_bobber.material_override = bobber_material
	add_child(_bobber)
	_bobber.visible = false

	_splash = CPUParticles3D.new()
	_splash.name = "FishingSplash"
	_splash.amount = 18
	_splash.lifetime = 0.55
	_splash.one_shot = true
	_splash.explosiveness = 1.0
	_splash.emitting = false
	_splash.direction = Vector3.UP
	_splash.spread = 48.0
	_splash.initial_velocity_min = 0.7
	_splash.initial_velocity_max = 1.8
	_splash.gravity = Vector3(0.0, -4.5, 0.0)
	var splash_mesh: SphereMesh = SphereMesh.new()
	splash_mesh.radius = 0.025
	splash_mesh.height = 0.05
	_splash.mesh = splash_mesh
	var splash_material: StandardMaterial3D = StandardMaterial3D.new()
	splash_material.albedo_color = Color(0.55, 0.86, 1.0, 0.9)
	splash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_splash.material_override = splash_material
	add_child(_splash)

func _on_fishing_started(spot: Area3D) -> void:
	_active_spot = spot
	_bobber_time = 0.0
	_bite_active = false
	_has_cast_target = false
	if _bobber != null:
		_bobber.visible = false
		_fishing_line.visible = false


func _on_fishing_cast_requested(target_position: Vector3) -> void:
	_cast_target_position = target_position
	_has_cast_target = true
	if _bobber == null:
		return
	_bobber.global_position = _cast_target_position + Vector3.UP * BOBBER_HEIGHT

func _on_fishing_state_changed(state_name: StringName) -> void:
	match state_name:
		&"CASTING":
			if _bobber != null:
				_bobber.visible = true
				_fishing_line.visible = true
			_play_cast()
			_schedule_cast_splash()
		&"WAITING":
			_bite_active = false
		&"BITE":
			_bite_active = true
			_play_splash()
			EventBus.camera_shook.emit(0.3)
		&"REELING", &"RESULT", &"IDLE":
			_bite_active = false
			_clear_bite_fish()
			if state_name == &"IDLE":
				if _bobber != null:
					_bobber.visible = false
				_fishing_line.visible = false


func _on_fish_hooked(fish_data: FishData) -> void:
	if fish_data == null or not is_instance_valid(_active_spot):
		return
	_clear_bite_fish()
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root
	var away_direction: Vector3 = global_position.direction_to(_cast_target_position)
	away_direction.y = 0.0
	if away_direction.length_squared() < 0.001:
		away_direction = Vector3.FORWARD
	away_direction = away_direction.normalized()
	var bobber_position: Vector3 = _cast_target_position + Vector3.UP * BOBBER_HEIGHT
	var approach_start: Vector3 = bobber_position + away_direction * BITE_FISH_APPROACH_DISTANCE
	var fish_instance: Node3D = _build_rank_ball(fish_data)
	_bite_fish = fish_instance
	_bite_fish.name = "BitingFish"
	scene_root.add_child(_bite_fish)
	_bite_fish.global_position = approach_start - Vector3.UP * BITE_FISH_SWIM_DEPTH
	_bite_fish.look_at(bobber_position - Vector3.UP * BITE_FISH_SWIM_DEPTH, Vector3.UP)
	var shadow_root: Node3D = _build_fish_shadow()
	_bite_shadow = shadow_root
	shadow_root.name = "BitingFishShadow"
	scene_root.add_child(shadow_root)
	shadow_root.global_position = approach_start + Vector3.UP * 0.025
	shadow_root.look_at(bobber_position + Vector3.UP * 0.025, Vector3.UP)
	var fish_tween: Tween = create_tween()
	fish_tween.set_parallel(true)
	fish_tween.tween_property(
		_bite_fish,
		"global_position",
		bobber_position - Vector3.UP * BITE_FISH_SWIM_DEPTH,
		BITE_FISH_APPROACH_TIME
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fish_tween.tween_property(
		shadow_root,
		"global_position",
		bobber_position + Vector3.UP * 0.025,
		BITE_FISH_APPROACH_TIME
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _build_fish_shadow() -> Node3D:
	var shadow_root: Node3D = Node3D.new()
	var shadow_material: StandardMaterial3D = StandardMaterial3D.new()
	shadow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_material.albedo_color = Color(0.015, 0.025, 0.035, 0.48)
	shadow_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var shadow_mesh: SphereMesh = SphereMesh.new()
	shadow_mesh.radius = 0.28
	shadow_mesh.height = 0.12
	var shadow: MeshInstance3D = MeshInstance3D.new()
	shadow.mesh = shadow_mesh
	shadow.material_override = shadow_material
	shadow.scale = Vector3(1.0, 0.35, 1.0)
	shadow_root.add_child(shadow)
	return shadow_root


func _clear_bite_fish() -> void:
	if is_instance_valid(_bite_fish):
		_bite_fish.queue_free()
	_bite_fish = null
	if is_instance_valid(_bite_shadow):
		_bite_shadow.queue_free()
	_bite_shadow = null

func _schedule_cast_splash() -> void:
	_cast_generation += 1
	var generation: int = _cast_generation
	var tween: Tween = create_tween()
	tween.tween_interval(0.35)
	tween.tween_callback(func() -> void:
		if generation == _cast_generation and is_instance_valid(_active_spot):
			_play_splash()
	)

func _play_splash() -> void:
	if _splash == null or _bobber == null:
		return
	_splash.global_position = _bobber.global_position
	_splash.restart()
	_splash.emitting = true

func _update_fishing_line() -> void:
	if _rod_tip == null or _bobber == null or not _fishing_line.visible:
		return
	var start: Vector3 = _rod_tip.global_position
	var finish: Vector3 = _bobber.global_position
	var difference: Vector3 = finish - start
	var distance: float = difference.length()
	if distance <= 0.001:
		return
	_fishing_line.global_position = (start + finish) * 0.5
	_fishing_line.global_basis = Basis(Quaternion(Vector3.UP, difference / distance))
	_fishing_line.scale = Vector3(1.0, distance, 1.0)

func _play_cast() -> void:
	if _body_mesh == null:
		return
	var tween: Tween = create_tween()
	tween.tween_property(_body_mesh, "rotation", CAST_POSE, 0.2)
	tween.tween_property(_body_mesh, "rotation", Vector3.ZERO, 0.3)

func _on_fish_caught(fish_data: FishData) -> void:
	if not is_instance_valid(_active_spot) or fish_data == null:
		return
	var spawn_position: Vector3 = _cast_target_position + fish_data.catch_offset
	_spawn_fish(fish_data, spawn_position)

func _spawn_fish(fish_data: FishData, catch_position: Vector3) -> void:
	var fish: Node3D = _build_rank_ball(fish_data)
	fish.name = "CaughtFishVisual"
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root
	scene_root.add_child(fish)
	var start_position: Vector3 = _cast_target_position + Vector3.UP * 0.15
	var arc_position: Vector3 = (start_position + catch_position) * 0.5 + Vector3.UP * FISH_RISE
	fish.global_position = start_position
	_apply_rarity_glow(fish, fish_data.rarity)
	var tween: Tween = fish.create_tween()
	tween.tween_property(fish, "global_position", arc_position, FISH_DURATION * 0.5)
	tween.tween_property(fish, "global_position", catch_position, FISH_DURATION * 0.5)
	tween.parallel().tween_property(fish, "rotation:y", TAU, FISH_DURATION)
	tween.tween_callback(Callable(fish, "queue_free"))

func _apply_rarity_glow(fish: Node3D, rarity: StringName) -> void:
	if rarity != &"rare" and rarity != &"legendary":
		return
	var glow_color: Color = Color(0.22, 0.55, 1.0, 1.0) if rarity == &"rare" else Color(1.0, 0.72, 0.18, 1.0)
	var glow_material: StandardMaterial3D = StandardMaterial3D.new()
	glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_material.albedo_color = glow_color
	glow_material.emission_enabled = true
	glow_material.emission = glow_color
	glow_material.emission_energy_multiplier = 1.8
	var mesh_nodes: Array[Node] = fish.find_children("*", "MeshInstance3D", true, false)
	for node: Node in mesh_nodes:
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		if mesh_instance != null:
			mesh_instance.material_overlay = glow_material

func _build_rank_ball(fish_data: FishData) -> Node3D:
	var rank: FishRankData = fish_data.selected_rank
	var visual_scale: float = 1.0
	if rank != null:
		var weight_range: float = rank.max_weight_kg - rank.min_weight_kg
		var weight_ratio: float = 0.0
		if weight_range > 0.0:
			weight_ratio = clampf(
				(fish_data.weight_kg - rank.min_weight_kg) / weight_range,
				0.0,
				1.0
			)
		visual_scale = lerpf(rank.min_visual_scale, rank.max_visual_scale, weight_ratio)

	if rank != null and rank.model_3d != null:
		var model: Node3D = rank.model_3d.instantiate() as Node3D
		if model != null:
			model.scale = Vector3.ONE * visual_scale
			if model.has_method("set_rank_style"):
				model.call("set_rank_style", rank.order, rank.is_boss)
			return model

	var fallback: Node3D = Node3D.new()
	var ball_mesh: SphereMesh = SphereMesh.new()
	ball_mesh.radius = 0.2
	ball_mesh.height = 0.4
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = ball_mesh
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.55, 0.2, 1.0) if (
		rank != null and rank.is_boss
	) else Color(0.35, 0.65, 0.9, 1.0)
	material.roughness = 0.45
	body.material_override = material
	fallback.add_child(body)
	fallback.scale = Vector3.ONE * visual_scale
	return fallback
