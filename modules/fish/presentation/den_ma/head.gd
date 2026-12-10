extends RefCounted
class_name DenMaHead

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var head := Node3D.new()
    head.name = "HeadAndMouth"
    parent.add_child(head)
    var stone = Builder.new()
    stone.name = "BrowAndCheeks"
    head.add_child(stone)
    _add_brow(stone)
    _add_eyes(stone)
    stone.finish()
    var jaw := Node3D.new()
    jaw.name = "HingedLowerLip"
    jaw.position = Vector3(3.75, 1.85, 0.0)
    head.add_child(jaw)
    var jaw_mesh = Builder.new()
    jaw_mesh.name = "JawVoxelwork"
    jaw.add_child(jaw_mesh)
    jaw_mesh.add_voxel(0, Vector3(0.0, -0.22, 0.0), Vector3(2.2, 0.65, 3.5))
    jaw_mesh.add_voxel(6, Vector3(0.0, 0.08, 0.0), Vector3(1.8, 0.24, 3.1))
    _tusks(jaw_mesh)
    jaw_mesh.finish()
    var cavity = Builder.new()
    cavity.name = "DarkThroatAndTongue"
    head.add_child(cavity)
    cavity.add_voxel(5, Vector3(3.95, 2.42, 0.0), Vector3(1.8, 0.12, 3.25))
    cavity.add_voxel(6, Vector3(4.25, 2.5, 0.0), Vector3(0.75, 0.12, 1.2))
    cavity.finish()
    cavity.visible = false
    return {"root": head, "jaw": jaw, "mouth": cavity}

static func _add_brow(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(0, Vector3(3.7, 2.9, side * 1.65), Vector3(2.0, 0.8, 1.3))
        builder.add_voxel(1, Vector3(4.05, 1.85, side * 1.55), Vector3(1.2, 0.75, 1.0))
        builder.add_voxel(0, Vector3(3.85, 2.58, side * 1.65), Vector3(1.8, 0.38, 0.55))

static func _add_eyes(builder: Node3D) -> void:
    for side in [-1.0, 1.0]:
        builder.add_voxel(1, Vector3(4.05, 2.4, side * 1.95), Vector3(0.55, 0.45, 0.45))
        builder.add_voxel(7, Vector3(4.22, 2.48, side * 2.13), Vector3(0.2, 0.2, 0.2))
        builder.add_voxel(7, Vector3(4.3, 2.48, side * 2.2), Vector3(0.08, 0.12, 0.08))

static func _tusks(builder: Node3D) -> void:
    for i in range(9):
        var z: float = -1.35 + float(i) * 0.34
        var height: float = 0.32 + float(i % 3) * 0.12
        builder.add_voxel(4, Vector3(0.65, 0.34, z), Vector3(0.22, height, 0.22))
        if i % 2 == 0:
            builder.add_voxel(4, Vector3(-0.52, 0.3, z + 0.12), Vector3(0.2, height * 0.8, 0.2))
