extends Node3D

var _fish_shadows: Array[Dictionary] = []

func _ready() -> void:
    _build_fish_shadows()

func _process(delta: float) -> void:
    for entry in _fish_shadows:
        entry["angle"] = float(entry["angle"]) + float(entry["speed"]) * delta
        var a: float = float(entry["angle"])
        var r: float = float(entry["radius"]) + sin(a * 2.0) * 1.4
        var node: MeshInstance3D = entry["node"]
        var depth: float = -4.45 - maxf(0.0, r - 18.5) * 0.11
        node.position = Vector3(cos(a) * r, depth + 0.08, sin(a) * r)
        node.rotation.y = -a + (PI * 0.5 if float(entry["speed"]) > 0.0 else -PI * 0.5)

func _build_fish_shadows() -> void:
    var shadow_mesh := QuadMesh.new()
    shadow_mesh.size = Vector2(1.3, 0.55)
    shadow_mesh.orientation = PlaneMesh.FACE_Y
    var shadow_mat := StandardMaterial3D.new()
    shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    shadow_mat.albedo_color = Color(0.04, 0.14, 0.20, 0.24)
    shadow_mat.roughness = 1.0
    for i in range(10):
        var node := MeshInstance3D.new()
        node.mesh = shadow_mesh
        node.material_override = shadow_mat
        var s: float = 0.7 + float(i % 4) * 0.28
        node.scale = Vector3(s, 1.0, s)
        add_child(node)
        _fish_shadows.append({
            "node": node,
            "angle": float(i) * 0.63,
            "radius": 20.5 + float(i % 5) * 3.4,
            "speed": (0.09 + float(i % 3) * 0.04) * (1.0 if i % 2 == 0 else -1.0)
        })
