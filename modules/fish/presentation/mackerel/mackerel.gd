extends Node3D
class_name MackerelModel

var _animator := MackerelAnimator.new()

func _ready() -> void:
    var front := Node3D.new()
    front.name = "FrontBody"
    add_child(front)
    var front_voxels: Dictionary = {}
    MackerelShape.fill_body_segment(front_voxels, 0, 8)
    MackerelShape.add_head_details(front_voxels)
    MackerelFins.add_front_fins(front_voxels)
    _add_mesh_child(front, MackerelPalette.bake_voxels(front_voxels, Vector3.ZERO))

    var pivot9_x: float = float(MackerelShape.col_x(9)) * MackerelPalette.VOXEL
    var mid := Node3D.new()
    mid.name = "MidBody"
    mid.position = Vector3(pivot9_x, 0.0, 0.0)
    front.add_child(mid)
    var mid_voxels: Dictionary = {}
    MackerelShape.fill_body_segment(mid_voxels, 9, 15)
    MackerelFins.add_mid_fins(mid_voxels)
    _add_mesh_child(mid, MackerelPalette.bake_voxels(mid_voxels, Vector3(pivot9_x, 0.0, 0.0)))

    var pivot16_x: float = float(MackerelShape.col_x(16)) * MackerelPalette.VOXEL
    var tail := Node3D.new()
    tail.name = "TailBody"
    tail.position = Vector3(pivot16_x - pivot9_x, 0.0, 0.0)
    mid.add_child(tail)
    var tail_voxels: Dictionary = {}
    MackerelShape.fill_body_segment(tail_voxels, 16, 19)
    MackerelFins.add_tail_fins(tail_voxels)
    _add_mesh_child(tail, MackerelPalette.bake_voxels(tail_voxels, Vector3(pivot16_x, 0.0, 0.0)))

    var pec_x: float = float(MackerelShape.col_x(6)) * MackerelPalette.VOXEL
    var pec_y: float = -1.0 * MackerelPalette.VOXEL
    var pec_z: float = 2.5 * MackerelPalette.VOXEL
    var pec_mesh: ArrayMesh = MackerelPalette.bake_voxels(MackerelFins.build_pectoral_voxels(), Vector3.ZERO)
    var pec_l := _add_pectoral(front, "PectoralL", Vector3(pec_x, pec_y, pec_z), pec_mesh)
    var pec_r := _add_pectoral(front, "PectoralR", Vector3(pec_x, pec_y, -pec_z), pec_mesh)
    _animator.setup(front, mid, tail, pec_l, pec_r)

func set_struggling(active: bool) -> void:
    _animator.set_struggling(active)

func _process(delta: float) -> void:
    _animator.step(delta)

func _add_mesh_child(parent: Node3D, mesh: ArrayMesh) -> void:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    parent.add_child(mi)

func _add_pectoral(parent: Node3D, node_name: String, pos: Vector3, mesh: ArrayMesh) -> Node3D:
    var pivot := Node3D.new()
    pivot.name = node_name
    pivot.position = pos
    parent.add_child(pivot)
    _add_mesh_child(pivot, mesh)
    return pivot
