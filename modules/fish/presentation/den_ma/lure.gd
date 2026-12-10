extends RefCounted
class_name DenMaLure

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var root := Node3D.new()
    root.name = "ForkedLanternLure"
    root.position = Vector3(2.7, 2.7, 0.0)
    parent.add_child(root)
    var stalk = Builder.new()
    root.add_child(stalk)
    stalk.add_voxel(6, Vector3(0.0, 0.6, 0.0), Vector3(0.3, 1.5, 0.3))
    stalk.add_voxel(6, Vector3(0.0, 1.35, -0.42), Vector3(0.22, 1.1, 0.22))
    stalk.add_voxel(6, Vector3(0.0, 1.35, 0.42), Vector3(0.22, 1.1, 0.22))
    stalk.add_voxel(2, Vector3(0.0, 1.9, 0.0), Vector3(0.25, 0.25, 0.9))
    stalk.finish()
    var pivots: Array[Node3D] = []
    var lights: Array[OmniLight3D] = []
    for i in range(3):
        var pivot := Node3D.new()
        pivot.position = Vector3(0.0, 1.95 + (0.12 if i == 0 else 0.0), float(i - 1) * 0.48)
        root.add_child(pivot)
        var lantern = Builder.new()
        pivot.add_child(lantern)
        lantern.add_voxel(7, Vector3(0.0, -0.2, 0.0), Vector3(0.42, 0.48, 0.42))
        lantern.add_voxel(4, Vector3(0.0, 0.08, 0.0), Vector3(0.25, 0.12, 0.25))
        lantern.finish()
        var light := OmniLight3D.new()
        light.light_color = Color("#FF9A2E")
        light.light_energy = 0.0
        light.omni_range = 4.5
        light.shadow_enabled = true
        light.position = Vector3(0.0, -0.12, 0.0)
        light.visible = false
        pivot.add_child(light)
        pivots.append(pivot)
        lights.append(light)
    return {"root": root, "pivots": pivots, "lights": lights}
