class_name GrouperFins
extends RefCounted
## Vây lưng rộng, vây hậu môn, vây ngực và đuôi quạt tròn cho Cá mú.


static func add_mid_fins(voxels: Dictionary) -> void:
    for col in range(6, 16):
        var cx: int = GrouperShape.col_x(col)
        var top_y: int = GrouperShape.SLICES[col].x - GrouperShape.SLICES[col].x / 2
        voxels[Vector3i(cx, top_y, 0)] = GrouperPalette.FIN
        voxels[Vector3i(cx, top_y + 1, 0)] = GrouperPalette.FIN
    for col in range(11, 16):
        var cx: int = GrouperShape.col_x(col)
        var bot_y: int = -GrouperShape.SLICES[col].x / 2
        voxels[Vector3i(cx, bot_y - 1, 0)] = GrouperPalette.FIN
        voxels[Vector3i(cx, bot_y - 2, 0)] = GrouperPalette.FIN


static func add_tail_fins(voxels: Dictionary) -> void:
    var base_x: int = GrouperShape.col_x(19) - 1
    for step in range(4):
        var cx: int = base_x - step
        var half_h: int = 2 + mini(step, 2)
        if step == 3:
            half_h = 3
        for y in range(-half_h, half_h + 1):
            voxels[Vector3i(cx, y, 0)] = GrouperPalette.FIN


static func build_pectoral_voxels() -> Dictionary:
    var voxels: Dictionary = {}
    voxels[Vector3i(0, 0, 0)] = GrouperPalette.FIN
    voxels[Vector3i(-1, 0, 0)] = GrouperPalette.FIN
    voxels[Vector3i(-1, -1, 0)] = GrouperPalette.FIN
    voxels[Vector3i(-2, -1, 0)] = GrouperPalette.FIN
    return voxels
