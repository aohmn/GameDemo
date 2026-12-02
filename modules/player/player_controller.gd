extends CharacterBody3D

const MOVE_SPEED: float = 5.0

@export var gravity: float = 9.8
@onready var camera_rig: Node3D = get_node("CameraRig") as Node3D
@onready var model_animation: AnimationPlayer = get_node("Mesh/AnimationPlayer") as AnimationPlayer

func _ready() -> void:
    Registry.register(&"player", self)

func _physics_process(delta: float) -> void:
    var input_vector: Vector3 = InputRouter.get_move_vector()
    var direction: Vector3 = Vector3(input_vector.x, 0.0, input_vector.z)
    direction = direction.rotated(Vector3.UP, camera_rig.global_rotation.y)
    var is_moving: bool = direction.length_squared() > 0.001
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
    _update_model_animation(is_moving)
    if is_moving:
        EventBus.player_moved.emit(global_position)

func _update_model_animation(is_moving: bool) -> void:
    var animation_name: StringName = &"Walk" if is_moving else &"Idle"
    if model_animation.current_animation != animation_name:
        model_animation.play(animation_name)
