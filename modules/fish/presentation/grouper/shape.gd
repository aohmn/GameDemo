class_name GrouperShape
extends RefCounted
## Thân cá mú dày hình bầu dục với đầu tù lớn, đốm loang và chi tiết mặt.

const SLICES: Array[Vector2i] = [
    Vector2i(4, 4), Vector2i(6, 5), Vector2i(7, 6), Vector2i(8, 7),
    Vector2i(9, 7), Vector2i(9, 8), Vector2i(9, 8), Vector2i(9, 8),
    Vector2i(9, 7), Vector2i(8, 7), Vector2i(8, 6), Vector2i(7, 6),
    Vector2i(7, 5), Vector2i(6, 5), Vector2i(5, 4), Vector2i(5, 4),
    Vector2i(4, 3), Vector2i(4, 3), Vector2i(3, 2), Vector2i(3, 2),
]


static func col_x(col: int) -> int:
    return 9 - col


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
                if abs(y) == h / 2 and abs(z) == w / 2 and h > 4 and w > 4:
                    continue
                voxels[Vector3i(cx, y, z)] = _body_color(col, y, y_min, z)


static func _body_color(col: int, y: int, y_min: int, z: int) -> Color:
    if y <= y_min + 1:
        return GrouperPalette.BELLY
    var bar: bool = ((col + 1) % 4 == 0) and y > y_min + 1
    var mottle: bool = ((col * 7 + abs(y) * 5 + abs(z) * 3) % 11) < 3
    if bar or mottle:
        return GrouperPalette.SPOT
    return GrouperPalette.BODY


static func add_head_details(voxels: Dictionary) -> void:
    var front_x: int = col_x(0)
    for z in range(-1, 2):
        voxels[Vector3i(front_x + 1, -1, z)] = GrouperPalette.MOUTH
        voxels[Vector3i(front_x, -1, z)] = GrouperPalette.MOUTH
    for side in [-1, 1]:
        voxels[Vector3i(col_x(2), 1, side * 3)] = GrouperPalette.EYE
        voxels[Vector3i(col_x(5), 0, side * 4)] = GrouperPalette.MOUTH
        voxels[Vector3i(col_x(5), -1, side * 4)] = GrouperPalette.MOUTH
