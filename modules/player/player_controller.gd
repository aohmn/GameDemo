extends CharacterBody3D

const MOVE_SPEED: float = 5.0
const IDLE_STATE: StringName = &"IDLE"
const ANIMATION_BLEND: float = 0.18

@export var gravity: float = 9.8
var _movement_locked: bool = false
@onready var camera_rig: Node3D = get_node("CameraRig") as Node3D
@onready var model_animation: AnimationPlayer = get_node("Mesh/AnimationPlayer") as AnimationPlayer
@onready var dust_particles: CPUParticles3D = get_node("RunDust") as CPUParticles3D

func _ready() -> void:
	add_to_group(&"player")
	Registry.register_service(&"player", self)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)

func teleport_to(position: Vector3) -> void:
	global_position = position
	velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	var input_vector: Vector3 = Vector3.ZERO
	if not _movement_locked:
		input_vector = InputRouter.get_move_vector()
	var direction: Vector3 = Vector3(input_vector.x, 0.0, input_vector.z)
	direction = direction.rotated(Vector3.UP, camera_rig.global_rotation.y)
	var is_moving: bool = direction.length_squared() > 0.001
	var is_running: bool = input_vector.length() > 0.8 and is_moving
	if is_moving:
		direction = direction.normalized()
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
		rotation.y = atan2(-direction.x, -direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0
	move_and_slide()
	_update_model_animation(input_vector.length(), is_moving)
	dust_particles.emitting = is_running and is_on_floor()
	if is_moving:
		EventBus.player_moved.emit(global_position)

func _on_fishing_state_changed(state_name: StringName) -> void:
	_movement_locked = state_name != IDLE_STATE
	_sync_rod_animation(state_name)


func equip_rod(rod_id: StringName) -> bool:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("set_rod"):
		return false
	return bool(fishing_service.call("set_rod", rod_id))


func _sync_rod_animation(state_name: StringName) -> void:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("get_rod"):
		return
	var rod: Object = fishing_service.call("get_rod") as Object
	if rod == null or not rod.has_method("play_animation"):
		return
	match state_name:
		&"IDLE":
			rod.call("play_animation", &"idle")
		&"CASTING":
			rod.call("play_animation", &"cast")
		&"BITE":
			rod.call("play_animation", &"bite")
		&"REELING":
			rod.call("play_animation", &"pull")
		&"RESULT":
			rod.call("play_animation", &"catch")

func _update_model_animation(input_strength: float, is_moving: bool) -> void:
	var animation_name: StringName = &"Idle"
	if is_moving:
		animation_name = &"Run" if input_strength > 0.8 else &"Walk"
	if model_animation.current_animation != animation_name:
		model_animation.play(animation_name, ANIMATION_BLEND)
