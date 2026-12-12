class_name ShipDeckBuilder

const RAIL_HEIGHT: float = 0.9
const RAIL_STEP: float = 0.8
const RAIL_INSET: float = 0.14
const BOW_GAP_HALF_X: float = 0.35

static func build(emitter: ShipMeshEmitter) -> void:
    var v: float = ShipPalette.VOXEL
    var steps: int = int(round((ShipHullBuilder.Z_END - ShipHullBuilder.Z_START) / v))
    for zi: int in range(steps):
        var z: float = ShipHullBuilder.Z_START + (float(zi) + 0.5) * v
        var hw: float = ShipHullBuilder.hull_half_width_at(z) - 0.08
        var color: Color = ShipPalette.DECK_LIGHT if zi % 2 == 0 else ShipPalette.DECK_ALT
        emitter.add_box(
            Vector3(0.0, ShipPalette.DECK_Y - 0.04, z),
            Vector3(maxf(hw * 2.0, 0.3), 0.08, v * 0.96),
            color
        )
    _build_rails(emitter)

static func _build_rails(emitter: ShipMeshEmitter) -> void:
    var top_y: float = ShipPalette.DECK_Y + RAIL_HEIGHT
    var mid_y: float = ShipPalette.DECK_Y + RAIL_HEIGHT * 0.5
    var z: float = -2.4
    var prev_x: float = ShipHullBuilder.hull_half_width_at(z) - RAIL_INSET
    var prev_z: float = z
    while z <= ShipHullBuilder.Z_END - 0.25:
        var rx: float = ShipHullBuilder.hull_half_width_at(z) - RAIL_INSET
        if rx > BOW_GAP_HALF_X:
            for side: float in [-1.0, 1.0]:
                emitter.add_box(
                    Vector3(side * rx, mid_y, z),
                    Vector3(0.08, RAIL_HEIGHT, 0.08),
                    ShipPalette.STEEL_RAIL
                )
            if z > -2.4:
                _add_rail_span(emitter, top_y, prev_x, prev_z, rx, z)
                _add_rail_span(emitter, mid_y, prev_x, prev_z, rx, z)
            prev_x = rx
            prev_z = z
        z += RAIL_STEP

static func _add_rail_span(
    emitter: ShipMeshEmitter,
    y: float,
    x0: float,
    z0: float,
    x1: float,
    z1: float
) -> void:
    var cx: float = (x0 + x1) * 0.5
    var cz: float = (z0 + z1) * 0.5
    var span_z: float = maxf(absf(z1 - z0), 0.08)
    var span_x: float = maxf(absf(x1 - x0), 0.08)
    for side: float in [-1.0, 1.0]:
        emitter.add_box(
            Vector3(side * cx, y, cz),
            Vector3(span_x, 0.07, span_z),
            ShipPalette.STEEL_RAIL
        )
