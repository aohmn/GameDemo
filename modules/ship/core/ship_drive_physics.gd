class_name ShipDrivePhysics
extends RefCounted
## Bước vật lý lái thuyền: tính vận tốc và góc xoay theo input và camera yaw.

const MAX_SPEED: float = 8.0
const ACCELERATION: float = 4.2
const COAST_DECELERATION: float = 1.6
const TURN_RATE: float = 2.4


static func step_drive(body: CharacterBody3D, input_vector: Vector2, camera_yaw: float, delta: float) -> void:
    var local_direction: Vector3 = Vector3(-input_vector.x, 0.0, -input_vector.y)
    var direction: Vector3 = local_direction.rotated(Vector3.UP, camera_yaw)
    var strength: float = minf(direction.length(), 1.0)
    var target_velocity: Vector3 = Vector3.ZERO
    if strength > 0.01:
        target_velocity = direction.normalized() * MAX_SPEED * strength
    var rate: float = ACCELERATION if strength > 0.01 else COAST_DECELERATION
    body.velocity = body.velocity.move_toward(target_velocity, rate * delta)
    body.velocity.y = 0.0
    body.move_and_slide()
    var facing: Vector2 = Vector2(body.velocity.x, body.velocity.z)
    if facing.length_squared() > 0.04:
        var target_angle: float = atan2(facing.x, facing.y)
        body.rotation.y = lerp_angle(body.rotation.y, target_angle, minf(TURN_RATE * delta, 1.0))
