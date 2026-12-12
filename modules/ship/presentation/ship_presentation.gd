extends Node3D
class_name ShipPresentation

const RodScript = preload("res://modules/ship/presentation/ship_rod_presentation.gd")
const PLAYER_VISUAL_SCENE: PackedScene = preload("res://modules/player/api/player_visual.tscn")
const DECK_Y: float = ShipPalette.DECK_Y
const ANGLER_PLACEHOLDER: bool = false

var _clock: float = 0.0
var _vessel: CharacterBody3D
var _rod: ShipRodPresentation

func _ready() -> void:
    _vessel = get_parent() as CharacterBody3D
    var emitter := ShipMeshEmitter.new()
    ShipHullBuilder.build(emitter)
    ShipDeckBuilder.build(emitter)
    ShipCabinBuilder.build(emitter)
    ShipPropsBuilder.build(emitter, ANGLER_PLACEHOLDER)
    emitter.commit_meshes(self)
    ShipStandPoints.create_markers(self)
    var stand_point := get_node_or_null("StandPoint_0") as Marker3D
    if stand_point != null:
        var player_visual := PLAYER_VISUAL_SCENE.instantiate() as Node3D
        if player_visual != null:
            stand_point.add_child(player_visual)
    _rod = RodScript.new() as ShipRodPresentation
    _rod.position = Vector3(0.0, DECK_Y + 0.9, 7.25)
    add_child(_rod)

func _process(delta: float) -> void:
    _clock += delta
    var speed: float = clampf(_vessel.velocity.length() / 8.0, 0.0, 1.0)
    position.y = sin(_clock * 1.4) * 0.06
    rotation.z = sin(_clock * 1.05) * deg_to_rad(1.4)
    rotation.x = -speed * deg_to_rad(1.1)

func get_rod_tip_position() -> Vector3:
    return _rod.get_tip_position()

func set_rod_tension(tension: float) -> void:
    _rod.set_tension(tension)
