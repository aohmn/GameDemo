extends RefCounted
class_name DenMaLure

const Builder = preload("res://modules/fish/presentation/den_ma/voxel_builder.gd")

static func build(parent: Node3D) -> Dictionary:
    var root := Node3D.new()
    root.name = "ArchedBioluminescentLure"
    root.position = Vector3(2.1, 2.25, 0.0)
    parent.add_child(root)
    var stalk = Builder.new()
    stalk.name = "CurvedTealStalk"
    root.add_child(stalk)
    stalk.add_voxel(2, Vector3(0.0, 0.45, 0.0), Vector3(0.3, 1.1, 0.3))
    stalk.add_voxel(2, Vector3(-0.12, 1.25, 0.0), Vector3(0.28, 0.9, 0.28))
    stalk.add_voxel(2, Vector3(-0.42, 1.92, 0.0), Vector3(0.28, 0.72, 0.28))
    stalk.add_voxel(2, Vector3(-0.88, 2.28, 0.0), Vector3(0.85, 0.25, 0.28))
    stalk.finish()
    var pivots: Array[Node3D] = []
    var lights: Array[OmniLight3D] = []
    for i in range(3):
        var pivot := Node3D.new()
        pivot.position = Vector3(-1.15 + float(i) * 0.28, 2.38, float(i - 1) * 0.32)
        root.add_child(pivot)
        var bulb := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.275
        sphere.height = 0.55
        sphere.radial_segments = 12
        sphere.rings = 6
        var glow := StandardMaterial3D.new()
        glow.albedo_color = Color("#DFFFFF")
        glow.emission_enabled = true
        glow.emission = Color("#35F3E8")
        glow.emission_energy_multiplier = 2.8
        glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        sphere.material = glow
        bulb.mesh = sphere
        pivot.add_child(bulb)
        var light := OmniLight3D.new()
        light.light_color = Color("#35F3E8")
        light.light_energy = 0.0
        light.omni_range = 3.6
        light.shadow_enabled = false
        light.visible = false
        pivot.add_child(light)
        pivots.append(pivot)
        lights.append(light)
    return {"root": root, "pivots": pivots, "lights": lights}
