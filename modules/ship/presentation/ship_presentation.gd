extends Node3D
class_name ShipPresentation

const WalkerScript = preload("res://modules/ship/presentation/ship_deck_walker.gd")
const DECK_Y: float = ShipPalette.DECK_Y
const ANGLER_PLACEHOLDER: bool = false

var _clock: float = 0.0
var _vessel: CharacterBody3D
var _walker: ShipDeckWalker

func _ready() -> void:
    _vessel = get_parent() as CharacterBody3D
    var emitter := ShipMeshEmitter.new()
    ShipHullBuilder.build(emitter)
    ShipDeckBuilder.build(emitter)
    ShipCabinBuilder.build(emitter)
    ShipPropsBuilder.build(emitter, ANGLER_PLACEHOLDER)
    emitter.commit_meshes(self)
    ShipStandPoints.create_markers(self)
    _walker = WalkerScript.new() as ShipDeckWalker
    var stand_point := get_node_or_null("StandPoint_0") as Marker3D
    if stand_point != null:
        _walker.position = stand_point.position
        var max_x: float = _walker.safe_half_width_at(_walker.position.z)
        _walker.position.x = clampf(_walker.position.x, -max_x, max_x)
        _walker.rotation = stand_point.rotation
    add_child(_walker)

func _process(delta: float) -> void:
    _clock += delta
    var speed: float = clampf(_vessel.velocity.length() / 8.0, 0.0, 1.0)
    position.y = sin(_clock * 1.4) * 0.06
    rotation.z = sin(_clock * 1.05) * deg_to_rad(1.4)
    rotation.x = -speed * deg_to_rad(1.1)

func has_rod_tip() -> bool:
    return _walker != null and _walker.has_rod_tip()


func get_rod_tip_position() -> Vector3:
    if _walker != null and _walker.has_rod_tip():
        return _walker.get_rod_tip_position()
    push_error("ShipPresentation: walker or rod visual unavailable for get_rod_tip_position().")
    return Vector3.ZERO

func set_rod_tension(tension: float) -> void:
    if _walker != null:
        _walker.set_rod_tension(tension)


func set_player_pose(pose: StringName) -> void:
    if _walker != null:
        _walker.set_player_pose(pose)


func set_player_charge(ratio: float) -> void:
    if _walker != null:
        _walker.set_player_charge(ratio)


func set_player_tension(value: float) -> void:
    if _walker != null:
        _walker.set_player_tension(value)


func play_player_once(anim_name: StringName) -> void:
    if _walker != null:
        _walker.play_player_once(anim_name)


func set_player_look_at(world_point: Vector3) -> void:
    if _walker != null:
        _walker.set_player_look_at(world_point)


func clear_player_look() -> void:
    if _walker != null:
        _walker.clear_player_look()


func set_walk_input(value: Vector2) -> void:
    if _walker != null:
        _walker.set_input(value)


func step_walker(delta: float, camera_yaw: float, boat_basis: Basis) -> void:
    if _walker != null:
        _walker.step(delta, camera_yaw, boat_basis)


func get_player_facing_direction() -> Vector3:
    if _walker != null and is_instance_valid(_walker):
        var forward: Vector3 = -_walker.global_basis.z
        if forward.length_squared() > 0.0001:
            return forward.normalized()
    var fallback: Vector3 = -global_basis.z
    return fallback.normalized() if fallback.length_squared() > 0.0001 else Vector3.FORWARD

func get_boarding_world_position() -> Vector3:
    return _walker.global_position if _walker != null and is_instance_valid(_walker) else Vector3.ZERO
