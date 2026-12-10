extends RefCounted
class_name DenMaFins

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var left: Node3D = _pectoral(parent, -1.0)
    var right: Node3D = _pectoral(parent, 1.0)
    var dorsal = Builder.new()
    dorsal.name = "SpinedDorsalFin"
    parent.add_child(dorsal)
    for i in range(11):
        var x: float = -3.8 + float(i) * 0.65
        var h: float = 0.7 + float(i % 4) * 0.2
        dorsal.add_voxel(1, Vector3(x, 1.85 + h * 0.5, 0.0), Vector3(0.38, h, 0.48))
        dorsal.add_voxel(2, Vector3(x + 0.08, 2.35 + h, 0.0), Vector3(0.2, 0.42, 0.24))
    dorsal.finish()
    var tail := Node3D.new()
    tail.name = "ForkedCaudalFin"
    tail.position = Vector3(-5.0, 0.0, 0.0)
    parent.add_child(tail)
    var tail_mesh = Builder.new()
    tail.add_child(tail_mesh)
    tail_mesh.add_voxel(1, Vector3(-1.1, 0.0, 0.0), Vector3(2.5, 0.75, 1.0))
    tail_mesh.add_voxel(2, Vector3(-2.1, 0.95, 0.0), Vector3(1.65, 1.35, 0.62))
    tail_mesh.add_voxel(2, Vector3(-2.1, -0.95, 0.0), Vector3(1.65, 1.35, 0.62))
    tail_mesh.finish()
    return {"left": left, "right": right, "tail": tail}

static func _pectoral(parent: Node3D, side: float) -> Node3D:
    var fin := Node3D.new()
    fin.name = "PectoralFinLeft" if side < 0.0 else "PectoralFinRight"
    fin.position = Vector3(1.0, -0.25, side * 2.15)
    parent.add_child(fin)
    var mesh = Builder.new()
    fin.add_child(mesh)
    for layer in range(5):
        var length: float = 3.5 - float(layer) * 0.48
        var z: float = side * (0.35 + length * 0.48)
        mesh.add_voxel(2 if layer % 2 == 0 else 1, Vector3(-0.35, -0.12 * float(layer), z), Vector3(1.65 - layer * 0.12, 0.22, length))
        mesh.add_voxel(3, Vector3(0.35, -0.16 * float(layer), z + side * 0.8), Vector3(0.75, 0.16, 0.28))
    mesh.finish()
    return fin
