class_name AnchovyModel
extends Node3D
## Model Cá cơm voxel lắp ráp theo các đốt thân để bơi và vùng vẫy.

var _animator := AnchovyAnimator.new()


func _ready() -> void:
    var v: float = AnchovyPalette.VOXEL
    var pivot8_x: float = AnchovyShape.col_x(8) * v
    var pivot14_x: float = AnchovyShape.col_x(14) * v

    var front := Node3D.new()
    front.name = "FrontBody"
    add_child(front)
    var front_voxels: Dictionary = {}
    AnchovyShape.fill_body_segment(front_voxels, 0, 7)
    AnchovyShape.add_head_details(front_voxels)
    _add_mesh_child(front, AnchovyPalette.bake_voxels(front_voxels, Vector3.ZERO))

    var pec_l := _add_mesh_child(front, AnchovyPalette.bake_voxels(AnchovyFins.build_pectoral_voxels(1), Vector3.ZERO))
    pec_l.name = "PectoralLeft"
    pec_l.position = Vector3(AnchovyShape.col_x(5) * v, -1.0 * v, 2.0 * v)
    var pec_r := _add_mesh_child(front, AnchovyPalette.bake_voxels(AnchovyFins.build_pectoral_voxels(-1), Vector3.ZERO))
    pec_r.name = "PectoralRight"
    pec_r.position = Vector3(AnchovyShape.col_x(5) * v, -1.0 * v, -2.0 * v)

    var mid := Node3D.new()
    mid.name = "MidBody"
    mid.position = Vector3(pivot8_x, 0.0, 0.0)
    front.add_child(mid)
    var mid_voxels: Dictionary = {}
    AnchovyShape.fill_body_segment(mid_voxels, 8, 13)
    AnchovyFins.add_mid_fins(mid_voxels)
    _add_mesh_child(mid, AnchovyPalette.bake_voxels(mid_voxels, Vector3(pivot8_x, 0.0, 0.0)))

    var tail := Node3D.new()
    tail.name = "TailBody"
    tail.position = Vector3(pivot14_x - pivot8_x, 0.0, 0.0)
    mid.add_child(tail)
    var tail_voxels: Dictionary = {}
    AnchovyShape.fill_body_segment(tail_voxels, 14, 17)
    AnchovyFins.add_tail_fins(tail_voxels)
    _add_mesh_child(tail, AnchovyPalette.bake_voxels(tail_voxels, Vector3(pivot14_x, 0.0, 0.0)))

    _animator.setup(front, mid, tail, pec_l, pec_r)


func set_struggling(active: bool) -> void:
    _animator.set_struggling(active)


func _process(delta: float) -> void:
    _animator.update(delta)


func _add_mesh_child(parent: Node3D, mesh: ArrayMesh) -> MeshInstance3D:
    var inst := MeshInstance3D.new()
    inst.mesh = mesh
    inst.material_override = AnchovyPalette.get_material()
    parent.add_child(inst)
    return inst
