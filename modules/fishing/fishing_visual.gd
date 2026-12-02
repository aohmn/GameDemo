extends Node3D

const CAST_POSE: Vector3 = Vector3(-0.45, 0.0, 0.28)
const FISH_RISE: float = 1.2
const FISH_DURATION: float = 0.9

var _body_mesh: MeshInstance3D
var _active_spot: Area3D

func _ready() -> void:
	var player: Node = get_parent()
	_body_mesh = player.get_node_or_null("Mesh") as MeshInstance3D
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	EventBus.fish_caught.connect(_on_fish_caught)

func _on_fishing_started(spot: Area3D) -> void:
	_active_spot = spot

func _on_fishing_state_changed(state_name: StringName) -> void:
	match state_name:
		&"CASTING":
			_play_cast()
		&"BITE":
			EventBus.camera_shook.emit(0.3)

func _play_cast() -> void:
	if _body_mesh == null:
		return
	var tween: Tween = create_tween()
	tween.tween_property(_body_mesh, "rotation", CAST_POSE, 0.2)
	tween.tween_property(_body_mesh, "rotation", Vector3.ZERO, 0.3)

func _on_fish_caught(_fish_data: FishData) -> void:
	if not is_instance_valid(_active_spot):
		return
	_spawn_fish(_active_spot.global_position + Vector3.UP * 0.2)

func _spawn_fish(spawn_position: Vector3) -> void:
	var fish: Node3D = Node3D.new()
	fish.name = "CaughtFishVisual"
	var body_mesh: SphereMesh = SphereMesh.new()
	body_mesh.radius = 0.16
	body_mesh.height = 0.32
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = body_mesh
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.62, 0.16, 1.0)
	material.roughness = 0.65
	body.material_override = material
	fish.add_child(body)
	var tail_mesh: CylinderMesh = CylinderMesh.new()
	tail_mesh.top_radius = 0.0
	tail_mesh.bottom_radius = 0.09
	tail_mesh.height = 0.18
	var tail: MeshInstance3D = MeshInstance3D.new()
	tail.mesh = tail_mesh
	tail.rotation.z = PI * 0.5
	tail.position.x = -0.2
	tail.material_override = material
	fish.add_child(tail)
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root
	scene_root.add_child(fish)
	fish.global_position = spawn_position
	var tween: Tween = fish.create_tween()
	tween.tween_property(fish, "global_position", spawn_position + Vector3.UP * FISH_RISE, FISH_DURATION)
	tween.parallel().tween_property(fish, "rotation:y", TAU, FISH_DURATION)
	tween.tween_callback(Callable(fish, "queue_free"))
