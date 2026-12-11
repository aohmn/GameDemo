extends Node3D
class_name ShipPresentation

const RodScript = preload("res://modules/ship/presentation/ship_rod_presentation.gd")
const VOXEL: float = 0.2
const PALETTE: Array[Color] = [
    Color("#123f49"), Color("#b88750"), Color("#f0e1c0"),
    Color("#263e40"), Color("#e7a05d")
]
var _tools: Array[SurfaceTool] = []
var _clock: float = 0.0
var _vessel: CharacterBody3D
var _rod: ShipRodPresentation

func _ready() -> void:
    _vessel = get_parent() as CharacterBody3D
    for _index: int in range(PALETTE.size()):
        var tool := SurfaceTool.new()
        tool.begin(Mesh.PRIMITIVE_TRIANGLES)
        _tools.append(tool)
    _build_hull()
    _build_deck()
    _build_cabin()
    _build_equipment()
    _build_angler()
    _rod = RodScript.new() as ShipRodPresentation
    _rod.position = Vector3(0.19, 1.64, 1.62)
    add_child(_rod)
    _commit_meshes()

func _process(delta: float) -> void:
    _clock += delta
    var speed: float = clampf(_vessel.velocity.length() / 8.0, 0.0, 1.0)
    position.y = sin(_clock * 1.7) * 0.08
    rotation.z = sin(_clock * 1.25) * deg_to_rad(2.0)
    rotation.x = -speed * deg_to_rad(1.5)

func get_rod_tip_position() -> Vector3:
    return _rod.get_tip_position()

func set_rod_tension(tension: float) -> void:
    _rod.set_tension(tension)

func _add_box(group: int, center: Vector3, size: Vector3, color: Color) -> void:
    var half: Vector3 = size * 0.5
    var points: Array[Vector3] = [
        center + Vector3(-half.x, -half.y, -half.z),
        center + Vector3(half.x, -half.y, -half.z),
        center + Vector3(half.x, half.y, -half.z),
        center + Vector3(-half.x, half.y, -half.z),
        center + Vector3(-half.x, -half.y, half.z),
        center + Vector3(half.x, -half.y, half.z),
        center + Vector3(half.x, half.y, half.z),
        center + Vector3(-half.x, half.y, half.z)
    ]
    var faces: Array = [
        [0, 2, 1, 0, 3, 2], [4, 5, 6, 4, 6, 7],
        [0, 4, 7, 0, 7, 3], [1, 2, 6, 1, 6, 5],
        [3, 7, 6, 3, 6, 2], [0, 1, 5, 0, 5, 4]
    ]
    var tool: SurfaceTool = _tools[group]
    tool.set_color(color)
    for face: Array in faces:
        for index: int in face:
            tool.add_vertex(points[index])

func _build_hull() -> void:
    var levels: Array[float] = [0.42, 0.68, 0.88, 1.0]
    for zi: int in range(29):
        var z: float = -2.8 + float(zi) * VOXEL
        var bow_taper: float = clampf((28.0 - float(zi)) / 8.0, 0.12, 1.0)
        var stern_shape: float = clampf(float(zi + 4) / 8.0, 0.72, 1.0)
        var taper: float = minf(bow_taper, stern_shape)
        for yi: int in range(4):
            var y: float = -0.6 + float(yi) * VOXEL
            var width: float = 1.2 * taper * levels[yi] * 2.0
            var color: Color = Color("#b83d35") if yi == 3 else Color("#164b54")
            _add_box(0, Vector3(0.0, y, z), Vector3(width, VOXEL, VOXEL), color)
        _add_box(2, Vector3(0.0, 0.09, z), Vector3(2.12 * taper, VOXEL * 0.5, VOXEL), PALETTE[2])

func _build_deck() -> void:
    for zi: int in range(29):
        var z: float = -2.8 + float(zi) * VOXEL
        var bow_taper: float = clampf((28.0 - float(zi)) / 8.0, 0.18, 1.0)
        var stern_shape: float = clampf(float(zi + 4) / 8.0, 0.72, 1.0)
        var taper: float = minf(bow_taper, stern_shape)
        var width: float = 2.28 * taper
        var plank: Color = Color("#c99a63") if zi % 2 == 0 else Color("#b88750")
        _add_box(1, Vector3(0.0, 0.19, z), Vector3(width, VOXEL * 0.55, VOXEL * 0.92), plank)
    for side: float in [-1.0, 1.0]:
        for zi: int in range(20):
            var z: float = -1.8 + float(zi) * VOXEL
            _add_box(3, Vector3(side * 1.1, 0.53, z), Vector3(VOXEL * 0.55, 0.58, VOXEL * 0.55), PALETTE[3])
        _add_box(2, Vector3(side * 1.1, 0.82, 0.12), Vector3(VOXEL * 0.55, VOXEL * 0.55, 3.95), PALETTE[2])
    for zi: int in range(5):
        var z: float = 1.95 + float(zi) * VOXEL * 0.7
        var width: float = 0.9 - float(zi) * 0.13
        _add_box(1, Vector3(0.0, 0.39 + float(zi) * 0.07, z), Vector3(width, VOXEL, VOXEL), PALETTE[1])

func _build_cabin() -> void:
    _add_box(3, Vector3(0.0, 0.82, -0.92), Vector3(1.38, 1.0, 1.25), Color("#e7d3a9"))
    _add_box(2, Vector3(0.0, 1.39, -0.92), Vector3(1.62, 0.18, 1.48), PALETTE[2])
    for side: float in [-1.0, 1.0]:
        _add_box(4, Vector3(side * 0.704, 0.91, -0.92), Vector3(0.035, 0.43, 0.72), Color("#4b9ba5"))
        _add_box(2, Vector3(side * 0.73, 0.91, -0.92), Vector3(0.04, 0.49, 0.78), PALETTE[2])
    _add_box(4, Vector3(0.0, 1.0, -0.275), Vector3(0.92, 0.42, 0.04), Color("#4b9ba5"))
    _add_box(3, Vector3(0.0, 0.35, -2.55), Vector3(0.72, 0.78, 0.24), Color("#303b3d"))
    _add_box(3, Vector3(0.0, -0.18, -2.68), Vector3(0.12, 0.48, 0.12), Color("#59686a"))
    _add_box(2, Vector3(-0.2, -0.36, -2.7), Vector3(0.42, 0.08, 0.08), PALETTE[2])
    _add_box(2, Vector3(0.2, -0.36, -2.7), Vector3(0.08, 0.08, 0.42), PALETTE[2])
    _add_box(1, Vector3(0.82, 0.25, -0.2), Vector3(0.08, 0.08, 0.9), PALETTE[1])
    _add_box(2, Vector3(0.0, 0.77, -2.55), Vector3(0.82, 0.12, 0.3), PALETTE[2])

func _build_equipment() -> void:
    _add_box(3, Vector3(-0.65, 0.48, -1.9), Vector3(0.72, 0.48, 0.62), Color("#9b7046"))
    for side: float in [-1.0, 1.0]:
        _add_box(2, Vector3(-0.65 + side * 0.3, 0.5, -1.9), Vector3(0.08, 0.55, 0.68), PALETTE[2])
    for yi: int in range(4):
        for angle: int in range(8):
            var a: float = TAU * float(angle) / 8.0
            var radius: float = 0.18 - float(yi) * 0.008
            _add_box(3, Vector3(0.66 + cos(a) * radius, 0.34 + float(yi) * 0.16, -1.78 + sin(a) * radius), Vector3(0.15, 0.16, 0.15), Color("#a87543"))
    for angle: int in range(8):
        var a: float = TAU * float(angle) / 8.0
        var ring_color: Color = Color("#e34b43") if angle % 2 == 0 else PALETTE[2]
        _add_box(2, Vector3(-0.9 + cos(a) * 0.22, 0.37, 0.45 + sin(a) * 0.22), Vector3(0.16, 0.16, 0.16), ring_color)
        _add_box(2, Vector3(0.62 + cos(a) * 0.25, 0.28, -0.9 + sin(a) * 0.25), Vector3(0.14, 0.12, 0.14), PALETTE[2])
    _add_box(3, Vector3(0.88, 0.72, -0.35), Vector3(0.18, 0.3, 0.18), Color("#d59a42"))
    _add_box(2, Vector3(0.88, 0.91, -0.35), Vector3(0.28, 0.08, 0.28), PALETTE[2])
    _add_box(3, Vector3(0.0, 2.0, -0.8), Vector3(0.06, 1.0, 0.06), PALETTE[3])
    _add_box(2, Vector3(0.28, 2.22, -0.8), Vector3(0.5, 0.32, 0.06), Color("#e5a34d"))

func _build_angler() -> void:
    _add_box(4, Vector3(-0.2, 0.58, 1.28), Vector3(0.28, 0.62, 0.3), Color("#304b58"))
    _add_box(4, Vector3(-0.2, 1.05, 1.28), Vector3(0.52, 0.58, 0.34), Color("#e36f35"))
    _add_box(2, Vector3(-0.2, 1.42, 1.28), Vector3(0.34, 0.34, 0.34), Color("#dca77c"))
    _add_box(4, Vector3(-0.2, 1.62, 1.28), Vector3(0.72, 0.12, 0.72), Color("#d7b66e"))
    _add_box(4, Vector3(-0.2, 1.72, 1.28), Vector3(0.48, 0.1, 0.48), Color("#c39b54"))
    _add_box(4, Vector3(0.1, 1.05, 1.48), Vector3(0.14, 0.48, 0.14), Color("#dca77c"))
    _add_box(4, Vector3(0.16, 1.28, 1.62), Vector3(0.12, 0.12, 0.12), Color("#dca77c"))

func _commit_meshes() -> void:
    for index: int in range(_tools.size()):
        var tool: SurfaceTool = _tools[index]
        tool.generate_normals()
        var mesh: ArrayMesh = tool.commit()
        if mesh.get_surface_count() == 0: continue
        var instance := MeshInstance3D.new()
        instance.mesh = mesh
        var material := StandardMaterial3D.new()
        material.vertex_color_use_as_albedo = true
        material.roughness = 0.82
        instance.material_override = material
        add_child(instance)
