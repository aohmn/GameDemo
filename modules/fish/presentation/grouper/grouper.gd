class_name GrouperModel
extends Node3D
## Model Cá mú voxel lắp ráp theo các đốt thân để bơi và vùng vẫy.

var _animator := GrouperAnimator.new()


func _ready() -> void:
    var v: float = GrouperPalette.VOXEL
    var pivot9_x: float = GrouperShape.col_x(9) * v
    var pivot16_x: float = GrouperShape.col_x(16) * v

    var front := Node3D.new()
    front.name = "FrontBody"
    add_child(front)
    var front_voxels: Dictionary = {}
    GrouperShape.fill_body_segment(front_voxels, 0, 8)
    GrouperShape.add_head_details(front_voxels)
    _add_mesh_child(front, GrouperPalette.bake_voxels(front_voxels, Vector3.ZERO))

    var pec_mesh: ArrayMesh = GrouperPalette.bake_voxels(GrouperFins.build_pectoral_voxels(), Vector3.ZERO)
    var pec_l := _add_mesh_child(front, pec_mesh)
    pec_l.name = "PectoralLeft"
    pec_l.position = Vector3(GrouperShape.col_x(6) * v, -1.5 * v, 4.0 * v)
    var pec_r := _add_mesh_child(front, pec_mesh)
    pec_r.name = "PectoralRight"
    pec_r.position = Vector3(GrouperShape.col_x(6) * v, -1.5 * v, -4.0 * v)

    var mid := Node3D.new()
    mid.name = "MidBody"
    mid.position = Vector3(pivot9_x, 0.0, 0.0)
    front.add_child(mid)
    var mid_voxels: Dictionary = {}
    GrouperShape.fill_body_segment(mid_voxels, 9, 15)
    GrouperFins.add_mid_fins(mid_voxels)
    _add_mesh_child(mid, GrouperPalette.bake_voxels(mid_voxels, Vector3(pivot9_x, 0.0, 0.0)))

    var tail := Node3D.new()
    tail.name = "TailBody"
    tail.position = Vector3(pivot16_x - pivot9_x, 0.0, 0.0)
    mid.add_child(tail)
    var tail_voxels: Dictionary = {}
    GrouperShape.fill_body_segment(tail_voxels, 16, 19)
    GrouperFins.add_tail_fins(tail_voxels)
    _add_mesh_child(tail, GrouperPalette.bake_voxels(tail_voxels, Vector3(pivot16_x, 0.0, 0.0)))

    _animator.setup(front, mid, tail, pec_l, pec_r)


func set_struggling(active: bool) -> void:
    _animator.set_struggling(active)


func _process(delta: float) -> void:
    _animator.update(delta)


func _add_mesh_child(parent: Node3D, mesh: ArrayMesh) -> MeshInstance3D:
    var inst := MeshInstance3D.new()
    inst.mesh = mesh
    inst.material_override = GrouperPalette.get_material()
    parent.add_child(inst)
    return inst
