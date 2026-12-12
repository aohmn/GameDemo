class_name MackerelFins

static func add_front_fins(voxels: Dictionary) -> void:
    var dorsal1_heights: Array[int] = [3, 3, 2, 2]
    for i in range(4):
        var col: int = 5 + i
        var top_y: int = MackerelShape.SLICES[col].x / 2
        var cx: int = MackerelShape.col_x(col)
        for dy in range(dorsal1_heights[i]):
            voxels[Vector3i(cx, top_y + dy, 0)] = MackerelPalette.FIN
    var pelvic_x: int = MackerelShape.col_x(7)
    var belly_y: int = -MackerelShape.SLICES[7].x / 2
    for side in [-1, 1]:
        voxels[Vector3i(pelvic_x, belly_y - 1, side)] = MackerelPalette.FIN

static func add_mid_fins(voxels: Dictionary) -> void:
    var d1_end_x: int = MackerelShape.col_x(9)
    var d1_top_y: int = MackerelShape.SLICES[9].x / 2
    voxels[Vector3i(d1_end_x, d1_top_y, 0)] = MackerelPalette.FIN
    for col in [11, 12]:
        var cx: int = MackerelShape.col_x(col)
        var top_y: int = MackerelShape.SLICES[col].x / 2
        var bot_y: int = -MackerelShape.SLICES[col].x / 2
        for dy in range(2):
            voxels[Vector3i(cx, top_y + dy, 0)] = MackerelPalette.FIN
            voxels[Vector3i(cx, bot_y - 1 - dy, 0)] = MackerelPalette.FIN
    for col in [13, 14, 15]:
        var cx: int = MackerelShape.col_x(col)
        var top_y: int = MackerelShape.SLICES[col].x / 2
        var bot_y: int = -MackerelShape.SLICES[col].x / 2
        voxels[Vector3i(cx, top_y, 0)] = MackerelPalette.FIN
        voxels[Vector3i(cx, bot_y - 1, 0)] = MackerelPalette.FIN

static func add_tail_fins(voxels: Dictionary) -> void:
    for col in [16, 17]:
        var cx: int = MackerelShape.col_x(col)
        voxels[Vector3i(cx, 1, 0)] = MackerelPalette.FIN
        voxels[Vector3i(cx, -2, 0)] = MackerelPalette.FIN
    var base_x: int = MackerelShape.col_x(19) - 1
    for step in range(4):
        var cx: int = base_x - step
        var y_off: int = step + 1
        voxels[Vector3i(cx, y_off, 0)] = MackerelPalette.FIN
        voxels[Vector3i(cx, -y_off - 1, 0)] = MackerelPalette.FIN
        if step > 0:
            voxels[Vector3i(cx, y_off - 1, 0)] = MackerelPalette.FIN
            voxels[Vector3i(cx, -y_off, 0)] = MackerelPalette.FIN
        if step == 0:
            voxels[Vector3i(cx, 0, 0)] = MackerelPalette.FIN
            voxels[Vector3i(cx, -1, 0)] = MackerelPalette.FIN

static func build_pectoral_voxels() -> Dictionary:
    var voxels: Dictionary = {}
    voxels[Vector3i(0, 0, 0)] = MackerelPalette.FIN
    voxels[Vector3i(-1, 0, 0)] = MackerelPalette.FIN
    return voxels
