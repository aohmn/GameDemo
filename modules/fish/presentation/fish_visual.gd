extends Node3D
class_name FishVisual

var _fish_id: String = "anchovy"
var _tail: Node3D
var _mackerel: MackerelModel
var _grouper: GrouperModel
var _anchovy: AnchovyModel
var _time: float = 0.0
var _struggling: bool = false

func configure(fish_id: String) -> void:
    _fish_id = fish_id
    _build_model()

func set_struggling(active: bool) -> void:
    _struggling = active
    if _mackerel != null:
        _mackerel.set_struggling(active)
    if _grouper != null:
        _grouper.set_struggling(active)
    if _anchovy != null:
        _anchovy.set_struggling(active)

func _ready() -> void:
    if get_child_count() == 0:
        _build_model()

func _build_model() -> void:
    for child in get_children():
        child.queue_free()
    _tail = null
    _mackerel = null
    _grouper = null
    _anchovy = null
    if _fish_id == "anchovy":
        _anchovy = AnchovyModel.new()
        _anchovy.set_struggling(_struggling)
        add_child(_anchovy)
        return
    if _fish_id == "mackerel":
        _mackerel = MackerelModel.new()
        _mackerel.set_struggling(_struggling)
        add_child(_mackerel)
        return
    if _fish_id == "grouper":
        _grouper = GrouperModel.new()
        _grouper.set_struggling(_struggling)
        add_child(_grouper)
        return
    var body_color: Color = Color(0.48, 0.68, 0.72)
    var dark_color: Color = Color(0.12, 0.28, 0.38)
    var body_size: Vector3 = Vector3(1.35, 0.34, 0.42)
    if _fish_id == "grouper":
        body_color = Color(0.63, 0.39, 0.2)
        dark_color = Color(0.25, 0.18, 0.13)
        body_size = Vector3(1.8, 0.78, 0.76)
    _add_box(self, body_size, Vector3.ZERO, body_color)
    _add_box(self, Vector3(0.55, 0.13, 0.34), Vector3(0.0, body_size.y * 0.52, 0.0), dark_color)
    _add_box(self, Vector3(0.48, 0.18, 0.12), Vector3(0.05, -body_size.y * 0.52, 0.0), body_color.darkened(0.2))
    _tail = Node3D.new()
    _tail.position = Vector3(-body_size.x * 0.48, 0.0, 0.0)
    add_child(_tail)
    _add_box(_tail, Vector3(0.42, body_size.y * 1.7, 0.14), Vector3(-0.2, 0.0, 0.0), dark_color)
    _add_box(self, Vector3(0.42, 0.22, 0.14), Vector3(-0.1, body_size.y * 0.64, 0.0), body_color)
    _add_box(self, Vector3(0.34, 0.2, 0.12), Vector3(0.0, -body_size.y * 0.58, 0.0), dark_color)
    _add_box(self, Vector3(0.13, 0.13, 0.09), Vector3(body_size.x * 0.32, 0.08, body_size.z * 0.52), Color(0.96, 0.88, 0.62))
    _add_box(self, Vector3(0.07, 0.07, 0.05), Vector3(body_size.x * 0.34, 0.08, body_size.z * 0.62), Color(0.04, 0.05, 0.06))
    if _fish_id == "grouper":
        for i in range(5):
            _add_box(self, Vector3(0.12, 0.12, 0.08), Vector3(0.48 - float(i % 3) * 0.34, float(i / 3) * 0.28, body_size.z * 0.49), dark_color)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.72
    part.material_override = material
    parent.add_child(part)
    return part

func _process(delta: float) -> void:
    _time += delta
    if _mackerel != null:
        return
    if _tail != null:
        var speed: float = 15.0 if _struggling else 5.5
        var amplitude: float = 0.62 if _struggling else 0.28
        _tail.rotation.y = sin(_time * speed) * amplitude
    rotation.z = sin(_time * (8.0 if _struggling else 2.0)) * (0.2 if _struggling else 0.035)
    position.x = sin(_time * 0.8) * 0.18
