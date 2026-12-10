extends RefCounted
class_name DenMaFins

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var left: Node3D = _pectoral(parent, -1.0)
    var right: Node3D = _pectoral(parent, 1.0)
    var ridge = Builder.new()
    ridge.name = "JaggedDorsalRidge"
    parent.add_child(ridge)
    for i in range(13):
        var x: float = -3.7 + float(i) * 0.62
        var h: float = 0.45 + float((i * 7) % 5) * 0.13
        ridge.add_voxel(0, Vector3(x, 2.55 + h * 0.45, 0.0), Vector3(0.55, h, 0.7))
        ridge.add_voxel(6, Vector3(x, 2.55 + h, 0.0), Vector3(0.28, 0.22, 0.38))
    ridge.finish()
    var tail := Node3D.new()
    tail.name = "ExtendedStoneTail"
    tail.position = Vector3(-5.45, -0.1, 0.0)
    parent.add_child(tail)
    var tail_mesh = Builder.new()
    tail.add_child(tail_mesh)
    tail_mesh.add_voxel(0, Vector3(-1.45, 0.0, 0.0), Vector3(3.0, 1.8, 1.6))
    tail_mesh.add_voxel(2, Vector3(-2.35, 0.72, 0.0), Vector3(1.8, 1.15, 1.25))
    tail_mesh.add_voxel(2, Vector3(-2.35, -0.72, 0.0), Vector3(1.8, 1.15, 1.25))
    tail_mesh.finish()
    return {"left": left, "right": right, "tail": tail}

static func _pectoral(parent: Node3D, side: float) -> Node3D:
    var fin := Node3D.new()
    fin.name = "PectoralFinLeft" if side < 0.0 else "PectoralFinRight"
    fin.position = Vector3(-0.5, -0.35, side * 3.2)
    parent.add_child(fin)
    var mesh = Builder.new()
    fin.add_child(mesh)
    for layer in range(4):
        var length: float = 3.5 - float(layer) * 0.48
        mesh.add_voxel(0 if layer % 2 == 0 else 1, Vector3(-0.45, -0.12 * float(layer), side * length * 0.48), Vector3(2.8 - layer * 0.25, 0.24, length))
        mesh.add_voxel(6, Vector3(0.45, -0.18 * float(layer), side * length * 0.82), Vector3(0.65, 0.2, 0.38))
    mesh.finish()
    return fin
