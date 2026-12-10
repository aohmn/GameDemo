extends RefCounted
class_name DenMaHead

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var root := Node3D.new()
    root.name = "AnglerfishFace"
    parent.add_child(root)
    var upper = Builder.new()
    upper.name = "CrownAndEyeRidges"
    root.add_child(upper)
    _build_brows(upper)
    _build_eyes(upper)
    _build_upper_lip(upper)
    _teeth(upper, true)
    upper.finish()
    var mouth = Builder.new()
    mouth.name = "DeepBurgundyMouth"
    root.add_child(mouth)
    mouth.add_voxel(5, Vector3(5.05, -0.05, 0.0), Vector3(0.24, 1.65, 3.65))
    mouth.add_voxel(6, Vector3(5.2, -0.72, 0.0), Vector3(0.2, 0.22, 2.9))
    mouth.finish()
    var jaw := Node3D.new()
    jaw.name = "HeavyLowerJaw"
    jaw.position = Vector3(4.45, -0.72, 0.0)
    root.add_child(jaw)
    var lower = Builder.new()
    lower.name = "LowerLipAndNeedleTeeth"
    jaw.add_child(lower)
    lower.add_voxel(2, Vector3(0.55, -0.12, 0.0), Vector3(0.9, 0.48, 3.95))
    lower.add_voxel(3, Vector3(0.72, 0.12, 0.0), Vector3(0.55, 0.16, 3.65))
    _teeth(lower, false)
    lower.finish()
    return {"root": root, "jaw": jaw, "mouth": mouth}

static func _build_brows(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(0, Vector3(4.45, 1.35, side * 1.2), Vector3(1.7, 0.75, 1.35))
        builder.add_voxel(1, Vector3(4.95, 0.82, side * 1.48), Vector3(0.8, 0.35, 0.85))
        builder.add_voxel(2, Vector3(4.8, 1.75, side * 0.9), Vector3(0.65, 0.55, 0.55))

static func _build_eyes(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(1, Vector3(5.05, 0.92, side * 1.22), Vector3(0.42, 0.5, 0.48))
        builder.add_voxel(7, Vector3(5.29, 0.95, side * 1.22), Vector3(0.18, 0.22, 0.25))

static func _build_upper_lip(builder: Node3D) -> void:
    builder.add_voxel(2, Vector3(5.05, 0.72, 0.0), Vector3(0.5, 0.34, 3.7))
    for side in [-1.0, 1.0]:
        builder.add_voxel(0, Vector3(4.9, 0.0, side * 1.82), Vector3(0.7, 1.45, 0.45))

static func _teeth(builder: Node3D, upper: bool) -> void:
    for i in range(9):
        var z: float = -1.55 + float(i) * 0.39
        var h: float = 0.42 + float(i % 3) * 0.16
        var y: float = -0.28 if upper else 0.22
        var x: float = 5.12 if upper else 0.62
        builder.add_voxel(4, Vector3(x, y, z), Vector3(0.2, h, 0.18))
        if i % 2 == 0:
            builder.add_voxel(4, Vector3(x + 0.06, y, z + 0.16), Vector3(0.16, h * 0.72, 0.14))
