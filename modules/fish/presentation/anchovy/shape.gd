class_name AnchovyShape
extends RefCounted
## Thân cá cơm thon dài, đầu nhọn, sọc bạc bên hông và mắt lớn hai bên.

const SLICES: Array[Vector2i] = [
    Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 3), Vector2i(4, 3),
    Vector2i(5, 4), Vector2i(5, 4), Vector2i(5, 4), Vector2i(5, 4),
    Vector2i(4, 3), Vector2i(4, 3), Vector2i(4, 3), Vector2i(3, 3),
    Vector2i(3, 2), Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 2),
    Vector2i(2, 1), Vector2i(2, 1),
]


static func col_x(col: int) -> int:
    return 8 - col


static func fill_body_segment(voxels: Dictionary, col_start: int, col_end: int) -> void:
    for col in range(col_start, col_end + 1):
        var cx: int = col_x(col)
        var h: int = SLICES[col].x
        var w: int = SLICES[col].y
        var y_min: int = -h / 2
        var y_max: int = y_min + h - 1
        var z_min: int = -w / 2
        var z_max: int = z_min + w - 1
        for y in range(y_min, y_max + 1):
            for z in range(z_min, z_max + 1):
                if abs(y) == h / 2 and abs(z) == w / 2 and h > 3 and w > 3:
                    continue
                voxels[Vector3i(cx, y, z)] = _body_color(y, y_min, y_max)


static func _body_color(y: int, y_min: int, y_max: int) -> Color:
    if y == y_max:
        return AnchovyPalette.BACK
    if y == 0:
        return AnchovyPalette.STRIPE
    if y == y_min:
        return AnchovyPalette.BELLY
    return AnchovyPalette.BODY


static func add_head_details(voxels: Dictionary) -> void:
    voxels[Vector3i(col_x(0) + 1, 0, 0)] = AnchovyPalette.MOUTH
    for side in [-1, 1]:
        voxels[Vector3i(col_x(2), 0, side * 2)] = AnchovyPalette.EYE
