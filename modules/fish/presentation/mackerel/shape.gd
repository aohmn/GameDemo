class_name MackerelShape

const SLICES: Array[Vector2i] = [
    Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 4), Vector2i(5, 4),
    Vector2i(6, 5), Vector2i(6, 5), Vector2i(6, 5), Vector2i(6, 5), Vector2i(5, 5),
    Vector2i(5, 4), Vector2i(5, 4), Vector2i(4, 4), Vector2i(4, 3), Vector2i(3, 3),
    Vector2i(3, 3), Vector2i(2, 2), Vector2i(2, 2), Vector2i(2, 2), Vector2i(2, 2)
]

static func col_x(col: int) -> int:
    return 9 - col

static func fill_body_segment(voxels: Dictionary, col_start: int, col_end: int) -> void:
    for col in range(col_start, col_end + 1):
        var dims: Vector2i = SLICES[col]
        var h: int = dims.x
        var w: int = dims.y
        var cx: int = col_x(col)
        var has_stripe: bool = col >= 3 and col <= 16 and (col - 3) % 2 == 0
        var stripe_depth: int = 3 if ((col - 3) / 2) % 2 == 0 else 2
        for iy in range(h):
            for iz in range(w):
                if w >= 4 and (iy == 0 or iy == h - 1) and (iz == 0 or iz == w - 1):
                    continue
                if col == 0 and iy == 0:
                    continue
                var cy: int = iy - h / 2
                var cz: int = iz - w / 2
                var color: Color = _pick_color(col, iy, iz, h, w, has_stripe, stripe_depth)
                voxels[Vector3i(cx, cy, cz)] = color

static func _pick_color(col: int, iy: int, iz: int, h: int, w: int, has_stripe: bool, stripe_depth: int) -> Color:
    if col == 0 and iy == 1:
        return MackerelPalette.STRIPE
    if has_stripe and iy >= h - stripe_depth:
        return MackerelPalette.STRIPE
    if iy >= h - 2:
        return MackerelPalette.BACK
    if iy < 2:
        return MackerelPalette.BELLY
    if col == 4 and (iz == 0 or iz == w - 1) and iy >= 1 and iy <= h - 2:
        return MackerelPalette.GILL_EDGE
    return MackerelPalette.FLANK

static func add_head_details(voxels: Dictionary) -> void:
    var eye_x: int = col_x(2)
    var eye_y: int = 0
    for side in [-1, 1]:
        voxels[Vector3i(eye_x, eye_y, side * 2)] = MackerelPalette.EYE_GOLD
        voxels[Vector3i(eye_x, eye_y, side * 3)] = MackerelPalette.EYE_PUPIL
