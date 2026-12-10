extends RefCounted
class_name DenMaHead

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var head := Node3D.new()
    head.name = "ExposedReefFace"
    parent.add_child(head)
    var stone = Builder.new()
    stone.name = "BrowsEyesAndUpperLip"
    head.add_child(stone)
    _add_brow(stone)
    _add_eyes(stone)
    _add_upper_lip(stone)
    stone.finish()
    var jaw := Node3D.new()
    jaw.name = "HingedLowerLip"
    jaw.position = Vector3(5.0, -0.55, 0.0)
    head.add_child(jaw)
    var jaw_mesh = Builder.new()
    jaw_mesh.name = "JawVoxelwork"
    jaw.add_child(jaw_mesh)
    jaw_mesh.add_voxel(0, Vector3(0.35, 0.0, 0.0), Vector3(0.85, 0.42, 5.1))
    jaw_mesh.add_voxel(6, Vector3(0.48, 0.22, 0.0), Vector3(0.35, 0.16, 4.9))
    _tusks(jaw_mesh)
    jaw_mesh.finish()
    var cavity = Builder.new()
    cavity.name = "VisibleMouthCavity"
    head.add_child(cavity)
    cavity.add_voxel(5, Vector3(5.48, -0.18, 0.0), Vector3(0.18, 1.35, 4.9))
    cavity.add_voxel(6, Vector3(5.62, -0.68, 0.0), Vector3(0.2, 0.18, 1.5))
    cavity.finish()
    return {"root": head, "jaw": jaw, "mouth": cavity}

static func _add_brow(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(0, Vector3(3.25, -0.35, side * 2.28), Vector3(4.4, 1.45, 1.05))
        builder.add_voxel(0, Vector3(5.12, 1.22, side * 1.55), Vector3(0.9, 0.7, 1.65))
        builder.add_voxel(1, Vector3(5.38, 0.82, side * 1.72), Vector3(0.55, 0.45, 1.35))
        builder.add_voxel(0, Vector3(5.48, 0.32, side * 1.78), Vector3(0.35, 0.28, 1.25))

static func _add_eyes(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(1, Vector3(5.48, 0.72, side * 2.12), Vector3(0.38, 0.42, 0.48))
        builder.add_voxel(7, Vector3(5.7, 0.76, side * 2.12), Vector3(0.22, 0.24, 0.28))
        builder.add_voxel(4, Vector3(5.82, 0.76, side * 2.13), Vector3(0.08, 0.12, 0.1))

static func _add_upper_lip(builder: Node3D) -> void:
    builder.add_voxel(6, Vector3(5.55, 0.18, 0.0), Vector3(0.42, 0.3, 5.0))
    for side in [-1.0, 1.0]:
        builder.add_voxel(0, Vector3(5.28, -0.2, side * 2.35), Vector3(0.75, 0.75, 0.55))

static func _tusks(builder: Node3D) -> void:
    for i in range(7):
        var z: float = -2.05 + float(i) * 0.68
        var height: float = 0.34 + float(i % 3) * 0.1
        builder.add_voxel(4, Vector3(0.68, 0.25, z), Vector3(0.28, height, 0.24))
        if i % 2 == 0:
            builder.add_voxel(4, Vector3(0.28, 0.24, z + 0.28), Vector3(0.22, height * 0.8, 0.2))
