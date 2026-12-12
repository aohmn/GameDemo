class_name AnchovyFins
extends RefCounted
## Vây lưng nhỏ, vây hậu môn, vây ngực và đuôi chẻ cho Cá cơm.


static func add_mid_fins(voxels: Dictionary) -> void:
    for col in [7, 8, 9]:
        var cx: int = AnchovyShape.col_x(col)
        var top_y: int = AnchovyShape.SLICES[col].x - AnchovyShape.SLICES[col].x / 2
        voxels[Vector3i(cx, top_y, 0)] = AnchovyPalette.FIN
    for col in [11, 12]:
        var cx: int = AnchovyShape.col_x(col)
        var bot_y: int = -AnchovyShape.SLICES[col].x / 2
        voxels[Vector3i(cx, bot_y - 1, 0)] = AnchovyPalette.FIN


static func add_tail_fins(voxels: Dictionary) -> void:
    var base_x: int = AnchovyShape.col_x(17) - 1
    for step in range(3):
        var cx: int = base_x - step
        var y_off: int = step + 1
        voxels[Vector3i(cx, y_off, 0)] = AnchovyPalette.FIN
        voxels[Vector3i(cx, -y_off - 1, 0)] = AnchovyPalette.FIN
        if step > 0:
            voxels[Vector3i(cx, y_off - 1, 0)] = AnchovyPalette.FIN
            voxels[Vector3i(cx, -y_off, 0)] = AnchovyPalette.FIN
        if step == 0:
            voxels[Vector3i(cx, 0, 0)] = AnchovyPalette.FIN
            voxels[Vector3i(cx, -1, 0)] = AnchovyPalette.FIN


static func build_pectoral_voxels(side: int) -> Dictionary:
    var voxels: Dictionary = {}
    voxels[Vector3i(0, 0, 0)] = AnchovyPalette.FIN
    voxels[Vector3i(0, 0, side)] = AnchovyPalette.FIN
    voxels[Vector3i(-1, 0, side)] = AnchovyPalette.FIN
    voxels[Vector3i(-1, 0, side * 2)] = AnchovyPalette.FIN
    return voxels
