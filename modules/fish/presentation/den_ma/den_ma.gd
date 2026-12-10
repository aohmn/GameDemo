extends Node3D
class_name DenMaBossFish

const Body = preload("res://modules/fish/presentation/den_ma/body.gd")
const Head = preload("res://modules/fish/presentation/den_ma/head.gd")
const Fins = preload("res://modules/fish/presentation/den_ma/fins.gd")
const Lure = preload("res://modules/fish/presentation/den_ma/lure.gd")
const Animator = preload("res://modules/fish/presentation/den_ma/animator.gd")
const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

var _animator: Node3D
var _attack: bool = false

func _ready() -> void:
    _build()

func set_attack(active: bool) -> void:
    _attack = active
    if is_instance_valid(_animator):
        _animator.call("set_attack", active)

func is_attacking() -> bool:
    return _attack

func _build() -> void:
    var body: Node3D = Body.build(self)
    var head_data: Dictionary = Head.build(self)
    var jaw: Node3D = head_data["jaw"] as Node3D
    var mouth: Node3D = head_data["mouth"] as Node3D
    var fin_data: Dictionary = Fins.build(self)
    var fin_parts: Array[Node3D] = [fin_data["left"] as Node3D, fin_data["right"] as Node3D, fin_data["tail"] as Node3D]
    var lure_data: Dictionary = Lure.build(self)
    var animator: Node3D = Animator.new()
    animator.name = "DenMaAnimator"
    add_child(animator)
    animator.call("configure", self, body, jaw, mouth, fin_parts, lure_data["pivots"], lure_data["lights"])
    _animator = animator
    _add_back_growth()

func _add_back_growth() -> void:
    var builder = Builder.new()
    builder.name = "BarnaclesMossAndCoral"
    add_child(builder)
    for i in range(28):
        var x: float = -4.8 + float((i * 13) % 41) * 0.24
        var z: float = float((i * 7) % 13 - 6) * 0.24
        var y: float = 2.4 + float((i * 5) % 4) * 0.13
        builder.add_voxel(4, Vector3(x, y, z), Vector3(0.3, 0.24, 0.3))
        if i % 3 == 0:
            builder.add_voxel(2, Vector3(x + 0.18, y + 0.16, z + 0.12), Vector3(0.4, 0.16, 0.28))
        if i % 5 == 0:
            builder.add_voxel(6, Vector3(x, y + 0.45, z), Vector3(0.18, 0.7, 0.18))
            builder.add_voxel(6, Vector3(x + 0.24, y + 0.7, z), Vector3(0.7, 0.16, 0.16))
            builder.add_voxel(6, Vector3(x + 0.12, y + 0.82, z + 0.18), Vector3(0.16, 0.5, 0.16))
    builder.finish()
