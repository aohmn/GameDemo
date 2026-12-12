class_name ShipHullBuilder

const Z_START: float = -6.5
const Z_END: float = 7.5
const HALF_WIDTH: float = 2.3
const BOW_TAPER_START: float = 4.5

static func hull_half_width_at(z: float) -> float:
    if z <= BOW_TAPER_START:
        return HALF_WIDTH
    var t: float = clampf((Z_END - z) / (Z_END - BOW_TAPER_START), 0.08, 1.0)
    return HALF_WIDTH * pow(t, 0.85)

static func build(emitter: ShipMeshEmitter) -> void:
    var v: float = ShipPalette.VOXEL
    var levels: Array[float] = [0.58, 0.78, 0.92, 1.0]
    var steps: int = int(round((Z_END - Z_START) / v))
    for zi: int in range(steps):
        var z: float = Z_START + (float(zi) + 0.5) * v
        var hw: float = hull_half_width_at(z)
        for yi: int in range(4):
            var y: float = -0.6 + float(yi) * v
            var width: float = hw * 2.0 * levels[yi]
            var color: Color = ShipPalette.DARK_BLUE if yi < 2 else ShipPalette.HULL_WHITE
            emitter.add_box(Vector3(0.0, y, z), Vector3(width, v, v), color)
        emitter.add_box(
            Vector3(0.0, ShipPalette.DECK_Y - 0.05, z),
            Vector3(hw * 2.0 + 0.06, 0.1, v),
            ShipPalette.BLUE_TRIM
        )
    emitter.add_box(Vector3(0.0, 0.15, -6.45), Vector3(0.6, 0.5, 0.16), ShipPalette.DOOR_SHADOW)
    emitter.add_box(Vector3(0.0, -0.35, -6.55), Vector3(0.14, 0.55, 0.16), ShipPalette.STEEL_RAIL)
